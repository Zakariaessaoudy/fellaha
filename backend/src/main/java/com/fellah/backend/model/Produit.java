package com.fellah.backend.model;

import com.fellah.backend.model.enums.StatutProduit;
import com.fellah.backend.model.enums.Unite;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(
    name = "produit",
    indexes = {
        @Index(name = "idx_produit_fellah_statut", columnList = "fellah_id, statut"),
        @Index(name = "idx_produit_categorie_statut", columnList = "categorie_id, statut")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@ToString(exclude = {"fellah", "categorie", "photos", "avis"})
@EntityListeners(AuditingEntityListener.class)
public class Produit {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @NotBlank
    @Size(min = 3, max = 100)
    @Column(name = "nom", nullable = false, length = 100)
    private String nom;

    @Size(max = 500)
    @Column(name = "description", length = 500)
    private String description;

    @NotNull
    @DecimalMin("0.50")
    @DecimalMax("10000.00")
    @Column(name = "prix", nullable = false, precision = 10, scale = 2)
    private BigDecimal prix;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "unite", nullable = false, length = 20)
    private Unite unite;

    @NotNull
    @Min(0)
    @Column(name = "quantite_disponible", nullable = false)
    private Integer quantiteDisponible;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "statut", nullable = false, length = 20)
    private StatutProduit statut = StatutProduit.ACTIF;

    @CreatedDate
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;

    // ─────────── Relations ───────────

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "fellah_id", nullable = false)
    private Utilisateur fellah;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "categorie_id", nullable = false)
    private Categorie categorie;

    @OneToMany(
        mappedBy = "produit",
        cascade = CascadeType.ALL,
        orphanRemoval = true,
        fetch = FetchType.LAZY
    )
    private List<PhotoProduit> photos = new ArrayList<>();

    @OneToMany(mappedBy = "produit", fetch = FetchType.LAZY)
    private List<AvisProduit> avis = new ArrayList<>();

    // ─────────── Méthodes helper (sync bidirectionnelle) ───────────

    public void ajouterPhoto(PhotoProduit photo) {
        photos.add(photo);
        photo.setProduit(this);
    }

    public void retirerPhoto(PhotoProduit photo) {
        photos.remove(photo);
        photo.setProduit(null);
    }
}
