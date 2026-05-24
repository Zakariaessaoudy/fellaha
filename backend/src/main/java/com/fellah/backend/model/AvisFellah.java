package com.fellah.backend.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(
    name = "avis_fellah",
    uniqueConstraints = @UniqueConstraint(
        name = "uk_avis_fellah_client_fellah",
        columnNames = {"client_id", "fellah_id"}
    ),
    indexes = {
        @Index(name = "idx_avis_fellah_fellah_date", columnList = "fellah_id, date_creation DESC")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@ToString(exclude = {"client", "fellah"})
@EntityListeners(AuditingEntityListener.class)
public class AvisFellah {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @NotNull
    @Min(1)
    @Max(5)
    @Column(name = "note", nullable = false)
    private Integer note;

    @Size(max = 500)
    @Column(name = "commentaire", length = 500)
    private String commentaire;

    @CreatedDate
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;

    // ─────────── Relations ───────────

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "client_id", nullable = false)
    private Utilisateur client;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "fellah_id", nullable = false)
    private Utilisateur fellah;
}
