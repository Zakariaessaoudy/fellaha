package com.fellah.backend.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(
    name = "otp_code",
    indexes = {
        @Index(name = "idx_otp_telephone_utilise", columnList = "telephone, utilise"),
        @Index(name = "idx_otp_expiration", columnList = "expiration")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@ToString
@EntityListeners(AuditingEntityListener.class)
public class OtpCode {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @EqualsAndHashCode.Include
    private Long id;

    @NotBlank
    @Pattern(regexp = "^\\+212[0-9]{9}$")
    @Column(name = "telephone", nullable = false, length = 20)
    private String telephone;

    @NotBlank
    @Size(min = 6, max = 6)
    @Pattern(regexp = "^[0-9]{6}$")
    @Column(name = "code", nullable = false, length = 6)
    private String code;

    @NotNull
    @Column(name = "expiration", nullable = false)
    private LocalDateTime expiration;

    @Column(name = "utilise", nullable = false)
    private boolean utilise = false;

    @CreatedDate
    @Column(name = "date_creation", nullable = false, updatable = false)
    private LocalDateTime dateCreation;
}
