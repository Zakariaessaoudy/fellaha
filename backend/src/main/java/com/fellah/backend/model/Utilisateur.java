package com.fellah.backend.model;

import com.fellah.backend.model.enums.Role;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(
    name = "utilisateur",
    indexes = {
        @Index(name = "idx_utilisateur_telephone", columnList = "telephone", unique = true),
        @Index(name = "idx_utilisateur_email", columnList = "email", unique = true),
        @Index(name = "idx_utilisateur_role", columnList = "role")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@ToString(of = {"id", "telephone", "email", "nom", "role"})
@EntityListeners(AuditingEntityListener.class)
//pour le moment User est utilisé pour les clients et les fellahs et les admins (mais on peut faire des classes filles si besoin)
public class Utilisateur {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @NotBlank
    @Pattern(regexp = "^\\+212[0-9]{9}$")
    @Column(name = "telephone", nullable = false, unique = true, length = 13)
    private String telephone;

    @Email
    @Size(max = 150)
    @Column(name = "email", unique = true, length = 150)
    private String email;

    @NotBlank
    @Size(max = 255)
    @Column(name = "mot_de_passe_hash", nullable = false, length = 255)
    private String motDePasseHash;

    @NotBlank
    @Size(min = 2, max = 100)
    @Column(name = "nom", nullable = false, length = 100)
    private String nom;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "role", nullable = false, length = 20)
    private Role role;

    @Size(max = 150)
    @Column(name = "localisation", length = 150)
    private String localisation;

    @Size(max = 500)
    @Column(name = "photo_url", length = 500)
    private String photoUrl;

    @Size(max = 500)
    @Column(name = "description", length = 500)
    private String description;

    @Column(name = "actif", nullable = false)
    private boolean actif = true;

    @CreatedDate
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;

    // ─────────── Relations ───────────

    @OneToMany(mappedBy = "fellah", fetch = FetchType.LAZY)
    private List<Produit> produits = new ArrayList<>();

    @OneToMany(mappedBy = "client", fetch = FetchType.LAZY)
    private List<Commande> commandesPassees = new ArrayList<>();

    @OneToMany(mappedBy = "fellah", fetch = FetchType.LAZY)
    private List<Commande> commandesRecues = new ArrayList<>();

    @OneToMany(
        mappedBy = "destinataire",
        cascade = CascadeType.ALL,
        orphanRemoval = true,
        fetch = FetchType.LAZY
    )
    private List<Notification> notifications = new ArrayList<>();

    @OneToMany(mappedBy = "client", fetch = FetchType.LAZY)
    private List<AvisProduit> avisProduitsEcrits = new ArrayList<>();

    @OneToMany(mappedBy = "client", fetch = FetchType.LAZY)
    private List<AvisFellah> avisFellahEcrits = new ArrayList<>();

    @OneToMany(mappedBy = "fellah", fetch = FetchType.LAZY)
    private List<AvisFellah> avisRecus = new ArrayList<>();
}
