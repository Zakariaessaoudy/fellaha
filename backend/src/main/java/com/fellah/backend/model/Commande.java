package com.fellah.backend.model;

import com.fellah.backend.model.enums.StatutCommande;
import jakarta.persistence.*;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(
    name = "commande",
    indexes = {
        @Index(name = "idx_commande_numero", columnList = "numero", unique = true),
        @Index(name = "idx_commande_client_date", columnList = "client_id, date_creation DESC"),
        @Index(name = "idx_commande_fellah_statut", columnList = "fellah_id, statut")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@ToString(exclude = {"client", "fellah", "lignes", "notifications"})
@EntityListeners(AuditingEntityListener.class)
public class Commande {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @NotBlank
    @Column(name = "numero", nullable = false, unique = true, length = 30)
    private String numero;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "statut", nullable = false, length = 20)
    private StatutCommande statut = StatutCommande.EN_ATTENTE;

    @NotNull
    @DecimalMin("20.00")
    @Column(name = "montant_total", nullable = false, precision = 12, scale = 2)
    private BigDecimal montantTotal;

    @NotBlank
    @Size(max = 300)
    @Column(name = "adresse_livraison", nullable = false, length = 300)
    private String adresseLivraison;

    @NotBlank
    @Size(max = 100)
    @Column(name = "ville_livraison", nullable = false, length = 100)
    private String villeLivraison;

    @CreatedDate
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;

    @Column(name = "date_acceptation")
    private LocalDateTime dateAcceptation;

    @Column(name = "date_livraison")
    private LocalDateTime dateLivraison;

    @Size(max = 300)
    @Column(name = "motif_refus", length = 300)
    private String motifRefus;

    // ─────────── Relations ───────────

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "client_id", nullable = false)
    private Utilisateur client;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "fellah_id", nullable = false)
    private Utilisateur fellah;

    @OneToMany(
        mappedBy = "commande",
        cascade = CascadeType.ALL,
        orphanRemoval = true,
        fetch = FetchType.LAZY
    )
    private List<LigneCommande> lignes = new ArrayList<>();

    @OneToMany(mappedBy = "commande", fetch = FetchType.LAZY)
    private List<Notification> notifications = new ArrayList<>();

    // ─────────── Méthodes helper (sync bidirectionnelle) ───────────

    public void ajouterLigne(LigneCommande ligne) {
        lignes.add(ligne);
        ligne.setCommande(this);
    }

    public void retirerLigne(LigneCommande ligne) {
        lignes.remove(ligne);
        ligne.setCommande(null);
    }
}
