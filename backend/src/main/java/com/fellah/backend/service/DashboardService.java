package com.fellah.backend.service;

import com.fellah.backend.dto.response.dashboard.ChartResponse;
import com.fellah.backend.dto.response.dashboard.ChartResponse.SeriesPoint;
import com.fellah.backend.dto.response.dashboard.NotificationsResponse;
import com.fellah.backend.dto.response.dashboard.NotificationsResponse.NotificationItem;
import com.fellah.backend.dto.response.dashboard.OverviewResponse;
import com.fellah.backend.dto.response.dashboard.OverviewResponse.*;
import com.fellah.backend.dto.response.dashboard.RecentOrdersResponse;
import com.fellah.backend.dto.response.dashboard.RecentOrdersResponse.OrderItem;
import com.fellah.backend.dto.response.dashboard.RecentOrdersResponse.PartyRef;
import com.fellah.backend.model.Commande;
import com.fellah.backend.model.NotificationAdmin;
import com.fellah.backend.model.enums.StatutCommande;
import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.repository.AvisProduitRepository;
import com.fellah.backend.repository.CommandeRepository;
import com.fellah.backend.repository.NotificationAdminRepository;
import com.fellah.backend.repository.ProduitRepository;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Timestamp;
import java.time.*;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DashboardService {

    private final CommandeRepository          commandeRepository;
    private final UtilisateurRepository       utilisateurRepository;
    private final ProduitRepository           produitRepository;
    private final AvisProduitRepository       avisProduitRepository;
    private final NotificationAdminRepository notificationAdminRepository;

    // =========================================================================
    // 1. GET /api/admin/dashboard/overview
    // =========================================================================

    public OverviewResponse getOverview() {

        // ── Utilisateurs inscrits + croissance ───────────────────────────────
        long totalUsers = utilisateurRepository.count();

        LocalDateTime now            = LocalDateTime.now(ZoneOffset.UTC);
        LocalDateTime thirtyDaysAgo = now.minusDays(30);
        LocalDateTime sixtyDaysAgo  = now.minusDays(60);

        long currentPeriod  = utilisateurRepository.countByDateCreationBetween(thirtyDaysAgo, now);
        long previousPeriod = utilisateurRepository.countByDateCreationBetween(sixtyDaysAgo, thirtyDaysAgo);

        int    changePercent   = computeGrowthPercent(currentPeriod, previousPeriod);
        String changeDirection = changePercent > 0 ? "UP" : changePercent < 0 ? "DOWN" : "STABLE";

        RegisteredUsersCard registeredUsers = new RegisteredUsersCard(
                totalUsers, Math.abs(changePercent), changeDirection);

        // ── Commandes aujourd'hui ─────────────────────────────────────────────
        LocalDateTime startOfDay = LocalDate.now(ZoneOffset.UTC).atStartOfDay();
        LocalDateTime endOfDay   = startOfDay.plusDays(1);

        long ordersToday = commandeRepository.countByDateCreationBetween(startOfDay, endOfDay);
        OrdersTodayCard ordersTodayCard = new OrdersTodayCard(ordersToday, "Aujourd'hui");

        // ── Produits actifs ───────────────────────────────────────────────────
        long activeProducts = produitRepository.countByStatut(StatutProduit.ACTIF);
        ActiveProductsCard activeProductsCard = new ActiveProductsCard(activeProducts);

        // ── Note moyenne globale ──────────────────────────────────────────────
        Double avgNote = avisProduitRepository.averageNote();
        double rating  = avgNote != null
                ? Math.round(avgNote * 10.0) / 10.0
                : 0.0;
        AverageRatingCard averageRatingCard = new AverageRatingCard(rating, 5);

        Cards cards = new Cards(registeredUsers, ordersTodayCard, activeProductsCard, averageRatingCard);
        return new OverviewResponse(cards);
    }

    // =========================================================================
    // 2. GET /api/admin/dashboard/orders-by-day?range=7d|30d
    // =========================================================================

    public ChartResponse getOrdersByDay(String range) {
        int days = parseRangeDays(range, 7);

        LocalDateTime from = LocalDate.now(ZoneOffset.UTC)
                .minusDays(days - 1L)
                .atStartOfDay();

        List<Object[]> rows = commandeRepository.countByDayNative(from);

        Map<LocalDate, Long> countByDate = new LinkedHashMap<>();
        for (Object[] row : rows) {
            countByDate.put(toLocalDate(row[0]), toLong(row[1]));
        }

        List<SeriesPoint> series = new ArrayList<>();
        LocalDate cursor = from.toLocalDate();
        LocalDate today  = LocalDate.now(ZoneOffset.UTC);
        Locale    french = Locale.FRENCH;

        while (!cursor.isAfter(today)) {
            String label = days <= 7
                    ? cursor.getDayOfWeek().getDisplayName(TextStyle.SHORT, french).toUpperCase()
                    : cursor.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM"));
            series.add(new SeriesPoint(label, countByDate.getOrDefault(cursor, 0L)));
            cursor = cursor.plusDays(1);
        }

        return new ChartResponse(range, series);
    }

    // =========================================================================
    // 3. GET /api/admin/dashboard/registrations-by-week?range=30d
    // =========================================================================

    public ChartResponse getRegistrationsByWeek(String range) {
        int days = parseRangeDays(range, 30);

        LocalDateTime from = LocalDate.now(ZoneOffset.UTC)
                .minusDays(days - 1L)
                .atStartOfDay();

        List<Object[]> rows = utilisateurRepository.countByWeekNative(from);

        List<SeriesPoint> series = new ArrayList<>();
        int weekNumber = 1;
        for (Object[] row : rows) {
            series.add(new SeriesPoint("S" + weekNumber, toLong(row[1])));
            weekNumber++;
        }

        int expectedWeeks = (int) Math.ceil(days / 7.0);
        while (series.size() < expectedWeeks) {
            series.add(new SeriesPoint("S" + (series.size() + 1), 0L));
        }

        return new ChartResponse(range, series);
    }

    // =========================================================================
    // 4. GET /api/admin/dashboard/recent-orders?limit=10
    // =========================================================================

    /**
     * Retourne les N dernières commandes toutes statuts confondus,
     * triées par date de création décroissante.
     *
     * @param limit nombre max de commandes à retourner (1–50, défaut 10)
     */
    public RecentOrdersResponse getRecentOrders(int limit) {
        int safeLimit = Math.min(Math.max(limit, 1), 50);

        PageRequest pageable = PageRequest.of(
                0, safeLimit,
                Sort.by(Sort.Direction.DESC, "dateCreation")
        );

        List<Commande> commandes = commandeRepository.findAll(pageable).getContent();

        List<OrderItem> items = commandes.stream()
                .map(this::toOrderItem)
                .collect(Collectors.toList());

        return new RecentOrdersResponse(items, items.size());
    }

    // =========================================================================
    // 5. GET /api/admin/dashboard/notifications
    // =========================================================================

    /**
     * Retourne les 20 dernières notifications admin avec le compteur de non-lues.
     */
    public NotificationsResponse getNotifications() {
        PageRequest pageable = PageRequest.of(0, 20);

        List<NotificationAdmin> notifs =
                notificationAdminRepository.findAllByOrderByDateCreationDesc(pageable);

        long unreadCount = notificationAdminRepository.countByLuFalse();

        List<NotificationItem> items = notifs.stream()
                .map(this::toNotificationItem)
                .collect(Collectors.toList());

        return new NotificationsResponse(unreadCount, items);
    }

    // =========================================================================
    // MAPPERS PRIVÉS
    // =========================================================================

    private OrderItem toOrderItem(Commande c) {
        PartyRef client = new PartyRef(
                c.getClient().getId(),
                c.getClient().getNom()
        );
        PartyRef farmer = new PartyRef(
                c.getFellah().getId(),
                c.getFellah().getNom()
        );
        return new OrderItem(
                c.getNumero(),
                client,
                farmer,
                c.getMontantTotal().doubleValue(),
                "MAD",
                mapStatut(c.getStatut()),
                c.getDateCreation()
        );
    }

    private NotificationItem toNotificationItem(NotificationAdmin n) {
        return new NotificationItem(
                n.getId(),
                n.getType().name(),          // "ORDER" | "REPORT"
                n.getTitre(),
                n.getMessage(),
                n.isLu(),
                n.getDateCreation()
        );
    }

    /**
     * Traduit les statuts internes vers les valeurs attendues par le contrat API admin.
     *
     * Mapping :
     *  EN_ATTENTE → PENDING
     *  ACCEPTEE   → CONFIRMED
     *  EXPEDIEE   → CONFIRMED   (pas de statut SHIPPED dans l'API admin v1)
     *  LIVREE     → DELIVERED
     *  REFUSEE    → CANCELLED
     *  ANNULEE    → CANCELLED
     */
    private String mapStatut(StatutCommande statut) {
        return switch (statut) {
            case EN_ATTENTE          -> "PENDING";
            case ACCEPTEE, EXPEDIEE  -> "CONFIRMED";
            case LIVREE              -> "DELIVERED";
            case REFUSEE, ANNULEE    -> "CANCELLED";
        };
    }

    // =========================================================================
    // UTILITAIRES PRIVÉS
    // =========================================================================

    private int parseRangeDays(String range, int defaultDays) {
        if (range == null) return defaultDays;
        return switch (range.toLowerCase()) {
            case "7d"  -> 7;
            case "30d" -> 30;
            default    -> defaultDays;
        };
    }

    private int computeGrowthPercent(long current, long previous) {
        if (previous == 0) return current > 0 ? 100 : 0;
        return (int) Math.round(((double)(current - previous) / previous) * 100);
    }

    private LocalDate toLocalDate(Object val) {
        if (val instanceof java.sql.Date d)   return d.toLocalDate();
        if (val instanceof Timestamp ts)       return ts.toLocalDateTime().toLocalDate();
        if (val instanceof LocalDate ld)       return ld;
        if (val instanceof LocalDateTime ldt)  return ldt.toLocalDate();
        throw new IllegalArgumentException("Type de date inattendu : " + val.getClass());
    }

    private long toLong(Object val) {
        if (val instanceof Number n) return n.longValue();
        throw new IllegalArgumentException("Type numérique inattendu : " + val.getClass());
    }
}























// package com.fellah.backend.service;

// import com.fellah.backend.dto.response.dashboard.ChartResponse;
// import com.fellah.backend.dto.response.dashboard.ChartResponse.SeriesPoint;
// import com.fellah.backend.dto.response.dashboard.OverviewResponse;
// import com.fellah.backend.dto.response.dashboard.OverviewResponse.*;
// import com.fellah.backend.model.enums.StatutProduit;
// import com.fellah.backend.repository.AvisProduitRepository;
// import com.fellah.backend.repository.CommandeRepository;
// import com.fellah.backend.repository.ProduitRepository;
// import com.fellah.backend.repository.UtilisateurRepository;
// import lombok.RequiredArgsConstructor;
// import lombok.extern.slf4j.Slf4j;
// import org.springframework.stereotype.Service;
// import org.springframework.transaction.annotation.Transactional;

// import java.sql.Timestamp;
// import java.time.*;
// import java.time.format.TextStyle;
// import java.util.*;

// @Slf4j
// @Service
// @RequiredArgsConstructor
// @Transactional(readOnly = true)
// public class DashboardService {

//     private final CommandeRepository     commandeRepository;
//     private final UtilisateurRepository  utilisateurRepository;
//     private final ProduitRepository      produitRepository;
//     private final AvisProduitRepository  avisProduitRepository;

//     // =========================================================================
//     // 1. GET /api/admin/dashboard/overview
//     // =========================================================================

//     /**
//      * Construit les 4 cartes KPI du tableau de bord.
//      */
//     public OverviewResponse getOverview() {

//         // ── Carte 1 : Utilisateurs inscrits + croissance mensuelle ────────────
//         long totalUsers = utilisateurRepository.count();

//         LocalDateTime now         = LocalDateTime.now(ZoneOffset.UTC);
//         LocalDateTime thirtyDaysAgo  = now.minusDays(30);
//         LocalDateTime sixtyDaysAgo   = now.minusDays(60);

//         long currentPeriod  = utilisateurRepository.countByDateCreationBetween(thirtyDaysAgo, now);
//         long previousPeriod = utilisateurRepository.countByDateCreationBetween(sixtyDaysAgo, thirtyDaysAgo);

//         int    changePercent    = computeGrowthPercent(currentPeriod, previousPeriod);
//         String changeDirection  = changePercent > 0 ? "UP" : changePercent < 0 ? "DOWN" : "STABLE";

//         RegisteredUsersCard registeredUsers = new RegisteredUsersCard(
//                 totalUsers, Math.abs(changePercent), changeDirection);

//         // ── Carte 2 : Commandes aujourd'hui ──────────────────────────────────
//         LocalDateTime startOfDay = LocalDate.now(ZoneOffset.UTC).atStartOfDay();
//         LocalDateTime endOfDay   = startOfDay.plusDays(1);

//         long ordersToday = commandeRepository.countByDateCreationBetween(startOfDay, endOfDay);
//         OrdersTodayCard ordersTodayCard = new OrdersTodayCard(ordersToday, "Aujourd'hui");

//         // ── Carte 3 : Produits actifs ─────────────────────────────────────────
//         long activeProducts = produitRepository.countByStatut(StatutProduit.ACTIF);
//         ActiveProductsCard activeProductsCard = new ActiveProductsCard(activeProducts);

//         // ── Carte 4 : Note moyenne globale ────────────────────────────────────
//         Double avgNote = avisProduitRepository.averageNote();
//         double rating  = avgNote != null
//                 ? Math.round(avgNote * 10.0) / 10.0   // arrondi à 1 décimale
//                 : 0.0;
//         AverageRatingCard averageRatingCard = new AverageRatingCard(rating, 5);

//         // ── Assemblage ────────────────────────────────────────────────────────
//         Cards cards = new Cards(registeredUsers, ordersTodayCard, activeProductsCard, averageRatingCard);
//         return new OverviewResponse(cards);
//     }

//     // =========================================================================
//     // 2. GET /api/admin/dashboard/orders-by-day?range=7d|30d
//     // =========================================================================

//     /**
//      * Retourne le nombre de commandes par jour pour la période donnée.
//      *
//      * @param range "7d" (7 derniers jours) ou "30d" (30 derniers jours)
//      */
//     public ChartResponse getOrdersByDay(String range) {
//         int days = parseRangeDays(range, 7);

//         LocalDateTime from = LocalDate.now(ZoneOffset.UTC)
//                 .minusDays(days - 1L)
//                 .atStartOfDay();

//         // Requête SQL agrégée → [date (Timestamp/Date), count (Long)]
//         List<Object[]> rows = commandeRepository.countByDayNative(from);

//         // Index les résultats par date locale
//         Map<LocalDate, Long> countByDate = new LinkedHashMap<>();
//         for (Object[] row : rows) {
//             LocalDate date = toLocalDate(row[0]);
//             long      cnt  = toLong(row[1]);
//             countByDate.put(date, cnt);
//         }

//         // Génère un point par jour (0 si aucune commande)
//         List<SeriesPoint> series = new ArrayList<>();
//         LocalDate cursor = from.toLocalDate();
//         LocalDate today  = LocalDate.now(ZoneOffset.UTC);
//         Locale    french = Locale.FRENCH;

//         while (!cursor.isAfter(today)) {
//             String label = days <= 7
//                     ? cursor.getDayOfWeek().getDisplayName(TextStyle.SHORT, french).toUpperCase()
//                     : cursor.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM"));
//             long count = countByDate.getOrDefault(cursor, 0L);
//             series.add(new SeriesPoint(label, count));
//             cursor = cursor.plusDays(1);
//         }

//         return new ChartResponse(range, series);
//     }

//     // =========================================================================
//     // 3. GET /api/admin/dashboard/registrations-by-week?range=30d
//     // =========================================================================

//     /**
//      * Retourne le nombre d'inscriptions par semaine ISO pour la période donnée.
//      *
//      * @param range actuellement "30d" (seule valeur supportée)
//      */
//     public ChartResponse getRegistrationsByWeek(String range) {
//         int days = parseRangeDays(range, 30);

//         LocalDateTime from = LocalDate.now(ZoneOffset.UTC)
//                 .minusDays(days - 1L)
//                 .atStartOfDay();

//         // Requête SQL agrégée → [semaine_debut (Timestamp), count (Long)]
//         List<Object[]> rows = utilisateurRepository.countByWeekNative(from);

//         // Construit la série avec labels S1, S2, …
//         List<SeriesPoint> series = new ArrayList<>();
//         int weekNumber = 1;
//         for (Object[] row : rows) {
//             long count = toLong(row[1]);
//             series.add(new SeriesPoint("S" + weekNumber, count));
//             weekNumber++;
//         }

//         // Complète jusqu'à 5 semaines si des semaines vides existent
//         int expectedWeeks = (int) Math.ceil(days / 7.0);
//         while (series.size() < expectedWeeks) {
//             series.add(new SeriesPoint("S" + (series.size() + 1), 0L));
//         }

//         return new ChartResponse(range, series);
//     }

//     // =========================================================================
//     // UTILITAIRES PRIVÉS
//     // =========================================================================

//     /** Parse "7d" → 7, "30d" → 30. Retourne defaultDays si non reconnu. */
//     private int parseRangeDays(String range, int defaultDays) {
//         if (range == null) return defaultDays;
//         return switch (range.toLowerCase()) {
//             case "7d"  -> 7;
//             case "30d" -> 30;
//             default    -> defaultDays;
//         };
//     }

//     /**
//      * Calcule le taux de croissance en % entre deux périodes.
//      * Retourne 100 si la période précédente est 0 (croissance infinie → +100%).
//      */
//     private int computeGrowthPercent(long current, long previous) {
//         if (previous == 0) return current > 0 ? 100 : 0;
//         return (int) Math.round(((double)(current - previous) / previous) * 100);
//     }

//     /**
//      * Convertit la valeur retournée par une requête native en LocalDate.
//      * PostgreSQL retourne java.sql.Date ou java.sql.Timestamp selon le cast.
//      */
//     private LocalDate toLocalDate(Object val) {
//         if (val instanceof java.sql.Date d)      return d.toLocalDate();
//         if (val instanceof Timestamp ts)          return ts.toLocalDateTime().toLocalDate();
//         if (val instanceof LocalDate ld)          return ld;
//         if (val instanceof LocalDateTime ldt)     return ldt.toLocalDate();
//         throw new IllegalArgumentException("Type de date inattendu : " + val.getClass());
//     }

//     /** Convertit une valeur numérique de requête native en long. */
//     private long toLong(Object val) {
//         if (val instanceof Number n) return n.longValue();
//         throw new IllegalArgumentException("Type numérique inattendu : " + val.getClass());
//     }
// }