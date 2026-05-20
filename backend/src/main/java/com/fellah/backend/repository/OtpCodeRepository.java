package com.fellah.backend.repository;

import com.fellah.backend.model.OtpCode;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Optional;

@Repository
public interface OtpCodeRepository extends JpaRepository<OtpCode, Long> {

    @Query("""
        SELECT o FROM OtpCode o
        WHERE o.telephone = :telephone
          AND o.code = :code
          AND o.utilise = false
          AND o.expiration > :now
        """)
    Optional<OtpCode> findValidOtp(
        @Param("telephone") String telephone,
        @Param("code") String code,
        @Param("now") LocalDateTime now
    );

    @Modifying
    @Transactional
    @Query("UPDATE OtpCode o SET o.utilise = true WHERE o.telephone = :telephone AND o.utilise = false")
    void invalidateByTelephone(@Param("telephone") String telephone);
}