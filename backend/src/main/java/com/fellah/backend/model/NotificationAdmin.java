package com.fellah.backend.model;

import com.fellah.backend.model.enums.TypeNotifAdmin;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

/**
 * Notification destinée à la cloche du tableau de bord administrateur.
 * <p>
 * Entité distincte de {@link Notification} (qui gère les push/SMS utilisateurs).
 * Chaque événement métier notable (nouvelle commande, signalement…) génère
 * une entrée ici via {@link com.fellah.backend.service.NotificationAdminService}.
 *
 * Table : notification_admin
 */
@Entity
@Table(
    name = "notification_admin",
    indexes = {
        @Index(name = "idx_notif_admin_lu_date", columnList = "lu, date_creation DESC"),
        @Index(name = "idx_notif_admin_type",    columnList = "type")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@ToString
@EntityListeners(AuditingEntityListener.class)
public class NotificationAdmin {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    /** Catégorie de l'événement (ORDER | REPORT). */
    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 20)
    private TypeNotifAdmin type;

    /** Titre court affiché dans le dropdown (ex. "Nouvelle commande"). */
    @NotBlank
    @Size(max = 100)
    @Column(name = "titre", nullable = false, length = 100)
    private String titre;

    /** Corps du message (ex. "La commande FE-8925 vient d'être créée."). */
    @NotBlank
    @Size(max = 500)
    @Column(name = "message", nullable = false, length = 500)
    private String message;

    /** Référence optionnelle à l'entité source (id de commande, de signalement…). */
    @Column(name = "ref_id")
    private Long refId;

    /** Indique si l'admin a déjà vu cette notification. */
    @Column(name = "lu", nullable = false)
    @Builder.Default
    private boolean lu = false;

    @CreatedDate
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;

    // ─── Méthodes helper ─────────────────────────────────────────────────────

    /** Marque la notification comme lue. */
    public void marquerLue() {
        this.lu = true;
    }

    // ─── Factories ───────────────────────────────────────────────────────────

    /** Crée une notification admin de type ORDER. */
    public static NotificationAdmin pourCommande(String numero, Long commandeId) {
        return NotificationAdmin.builder()
                .type(TypeNotifAdmin.ORDER)
                .titre("Nouvelle commande")
                .message("La commande " + numero + " vient d'être créée.")
                .refId(commandeId)
                .build();
    }

    /** Crée une notification admin de type REPORT. */
    public static NotificationAdmin pourSignalement(Long signalementId) {
        return NotificationAdmin.builder()
                .type(TypeNotifAdmin.REPORT)
                .titre("Nouveau signalement")
                .message("Un produit a été signalé par un utilisateur.")
                .refId(signalementId)
                .build();
    }
}