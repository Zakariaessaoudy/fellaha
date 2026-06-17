package com.fellah.backend.service;

import com.fellah.backend.dto.response.admin.AdminOrderDetailResponse;
import com.fellah.backend.dto.response.admin.AdminOrderDetailResponse.CustomerRef;
import com.fellah.backend.dto.response.admin.AdminOrderDetailResponse.OrderLine;
import com.fellah.backend.dto.response.admin.AdminOrderDetailResponse.PartyRef;
import com.fellah.backend.dto.response.admin.AdminOrderDetailResponse.TimelineItem;
import com.fellah.backend.dto.response.admin.AdminOrderListResponse;
import com.fellah.backend.dto.response.admin.AdminOrderListResponse.OrderItem;
import com.fellah.backend.dto.response.admin.AdminOrderStatsResponse;
import com.fellah.backend.dto.response.admin.AdminSimpleStatusResponse;
import com.fellah.backend.exception.ResourceNotFoundException;
import com.fellah.backend.model.Commande;
import com.fellah.backend.model.LigneCommande;
import com.fellah.backend.model.Produit;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.repository.CommandeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneOffset;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminOrderService {

    private final CommandeRepository commandeRepository;

    public AdminOrderListResponse listOrders(int page, int size, String status, LocalDate dateFrom, LocalDate dateTo) {
        int safePage = Math.max(page - 1, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        StatutCommande parsedStatus = parseStatusNullable(status);
        LocalDateTime from = dateFrom == null ? null : dateFrom.atStartOfDay();
        LocalDateTime to = dateTo == null ? null : LocalDateTime.of(dateTo, LocalTime.MAX);

        List<Commande> filtered = commandeRepository
                .findAll(Sort.by(Sort.Direction.DESC, "dateCreation"))
                .stream()
                .filter(order -> parsedStatus == null || order.getStatut() == parsedStatus)
                .filter(order -> from == null || !order.getDateCreation().isBefore(from))
                .filter(order -> to == null || !order.getDateCreation().isAfter(to))
                .toList();

        List<OrderItem> items = filtered.stream()
                .skip((long) safePage * safeSize)
                .limit(safeSize)
                .map(this::toListItem)
                .toList();

        int totalPages = filtered.isEmpty()
                ? 1
                : (int) Math.ceil((double) filtered.size() / safeSize);

        return new AdminOrderListResponse(page, safeSize, filtered.size(), totalPages, items);
    }

    public AdminOrderDetailResponse getOrder(String id) {
        return toDetail(findOrder(id));
    }

    @Transactional
    public AdminSimpleStatusResponse updateStatus(String id, String status, String reason) {
        Commande commande = findOrder(id);
        StatutCommande target = parseStatusRequired(status);

        if (isCancelled(target) && !isCancelled(commande.getStatut())) {
            restoreStock(commande);
            commande.setMotifRefus(reason);
        }
        if (target == StatutCommande.ACCEPTEE && commande.getDateAcceptation() == null) {
            commande.setDateAcceptation(LocalDateTime.now(ZoneOffset.UTC));
        }
        if (target == StatutCommande.LIVREE && commande.getDateLivraison() == null) {
            commande.setDateLivraison(LocalDateTime.now(ZoneOffset.UTC));
        }

        commande.setStatut(target);
        Commande saved = commandeRepository.save(commande);
        return new AdminSimpleStatusResponse(saved.getNumero(), toApiStatus(saved.getStatut()),
                LocalDateTime.now(ZoneOffset.UTC));
    }

    public AdminOrderStatsResponse getStats() {
        long totalOrders = commandeRepository.count();
        BigDecimal revenue = commandeRepository.sumMontantTotal();
        Map<String, Long> byStatus = baseStatusMap();

        for (Object[] row : commandeRepository.countGroupByStatutAll()) {
            StatutCommande status = (StatutCommande) row[0];
            Number count = (Number) row[1];
            byStatus.merge(toApiStatus(status), count.longValue(), Long::sum);
        }

        double totalRevenue = revenue == null ? 0.0 : revenue.doubleValue();
        double average = totalOrders == 0 ? 0.0 : Math.round((totalRevenue / totalOrders) * 100.0) / 100.0;
        return new AdminOrderStatsResponse(totalOrders, byStatus, totalRevenue, "MAD", average);
    }

    private AdminOrderListResponse.OrderItem toListItem(Commande commande) {
        return new OrderItem(
                commande.getNumero(),
                new AdminOrderListResponse.PartyRef(commande.getClient().getId(), commande.getClient().getNom()),
                new AdminOrderListResponse.PartyRef(commande.getFellah().getId(), commande.getFellah().getNom()),
                commande.getMontantTotal().doubleValue(),
                "MAD",
                toApiStatus(commande.getStatut()),
                commande.getDateCreation()
        );
    }

    private AdminOrderDetailResponse toDetail(Commande commande) {
        List<OrderLine> lines = commande.getLignes().stream()
                .map(line -> new OrderLine(
                        line.getProduit().getId(),
                        line.getProduit().getNom(),
                        line.getQuantite(),
                        line.getPrixUnitaire().doubleValue(),
                        line.getSousTotal().doubleValue()
                ))
                .toList();

        List<TimelineItem> timeline = buildTimeline(commande);
        String address = commande.getAdresseLivraison() + ", " + commande.getVilleLivraison();
        double total = commande.getMontantTotal().doubleValue();

        return new AdminOrderDetailResponse(
                commande.getNumero(),
                new CustomerRef(commande.getClient().getId(), commande.getClient().getNom(),
                        commande.getClient().getTelephone()),
                new PartyRef(commande.getFellah().getId(), commande.getFellah().getNom()),
                lines,
                total,
                0.0,
                total,
                "MAD",
                toApiStatus(commande.getStatut()),
                address,
                timeline
        );
    }

    private List<TimelineItem> buildTimeline(Commande commande) {
        java.util.ArrayList<TimelineItem> timeline = new java.util.ArrayList<>();
        timeline.add(new TimelineItem("PENDING", commande.getDateCreation()));
        if (commande.getDateAcceptation() != null) {
            timeline.add(new TimelineItem("CONFIRMED", commande.getDateAcceptation()));
        }
        if (commande.getDateLivraison() != null) {
            timeline.add(new TimelineItem("DELIVERED", commande.getDateLivraison()));
        }
        if (isCancelled(commande.getStatut())) {
            timeline.add(new TimelineItem("CANCELLED", commande.getDateCreation()));
        }
        return timeline;
    }

    private void restoreStock(Commande commande) {
        for (LigneCommande line : commande.getLignes()) {
            Produit produit = line.getProduit();
            produit.setQuantiteDisponible(produit.getQuantiteDisponible() + line.getQuantite());
            if (produit.getStatut() == StatutProduit.EPUISE) {
                produit.setStatut(StatutProduit.ACTIF);
            }
        }
    }

    private Commande findOrder(String id) {
        if (id == null || id.isBlank()) {
            throw new ResourceNotFoundException("Commande introuvable : " + id);
        }
        try {
            Long numericId = Long.valueOf(id);
            return commandeRepository.findById(numericId)
                    .orElseGet(() -> findByNumero(id));
        } catch (NumberFormatException ignored) {
            return findByNumero(id);
        }
    }

    private Commande findByNumero(String numero) {
        return commandeRepository.findByNumero(numero)
                .orElseThrow(() -> new ResourceNotFoundException("Commande introuvable : " + numero));
    }

    private StatutCommande parseStatusNullable(String status) {
        return status == null || status.isBlank() ? null : parseStatusRequired(status);
    }

    private StatutCommande parseStatusRequired(String status) {
        if (status == null || status.isBlank()) {
            throw new IllegalArgumentException("status is required");
        }
        return switch (status.trim().toUpperCase()) {
            case "PENDING", "EN_ATTENTE" -> StatutCommande.EN_ATTENTE;
            case "CONFIRMED", "ACCEPTEE", "EXPEDIEE" -> StatutCommande.ACCEPTEE;
            case "DELIVERED", "LIVREE" -> StatutCommande.LIVREE;
            case "CANCELLED", "CANCELED", "ANNULEE", "REFUSEE" -> StatutCommande.ANNULEE;
            default -> throw new IllegalArgumentException("Invalid order status: " + status);
        };
    }

    private String toApiStatus(StatutCommande status) {
        return switch (status) {
            case EN_ATTENTE -> "PENDING";
            case ACCEPTEE, EXPEDIEE -> "CONFIRMED";
            case LIVREE -> "DELIVERED";
            case REFUSEE, ANNULEE -> "CANCELLED";
        };
    }

    private boolean isCancelled(StatutCommande status) {
        return status == StatutCommande.ANNULEE || status == StatutCommande.REFUSEE;
    }

    private Map<String, Long> baseStatusMap() {
        Map<String, Long> map = new LinkedHashMap<>();
        map.put("PENDING", 0L);
        map.put("CONFIRMED", 0L);
        map.put("DELIVERED", 0L);
        map.put("CANCELLED", 0L);
        return map;
    }
}
