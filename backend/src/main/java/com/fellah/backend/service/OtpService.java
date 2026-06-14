package com.fellah.backend.service;

import com.fellah.backend.model.OtpCode;
import com.fellah.backend.repository.OtpCodeRepository;
import com.twilio.Twilio;
import com.twilio.rest.api.v2010.account.Message;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Random;

@Slf4j
@Service
@Transactional
public class OtpService {

    private final OtpCodeRepository otpCodeRepository;

    @Value("${twilio.account-sid}")
    private String accountSid;

    @Value("${twilio.auth-token}")
    private String authToken;

    @Value("${twilio.phone-number}")
    private String fromNumber;

    public OtpService(OtpCodeRepository otpCodeRepository) {
        this.otpCodeRepository = otpCodeRepository;
    }

    /**
     * Génère, sauvegarde et envoie un OTP par SMS
     */
    public void generateAndSend(String telephone) {
        // Invalider les anciens OTPs non utilisés pour ce numéro
        otpCodeRepository.invalidateByTelephone(telephone);

        // Générer un code à 6 chiffres
        String code = String.format("%06d", new Random().nextInt(999999));

        // Sauvegarder en base
        OtpCode otp = new OtpCode();
        otp.setTelephone(telephone);
        otp.setCode(code);
        otp.setExpiration(LocalDateTime.now().plusMinutes(10)); // valide 10 min
        otp.setUtilise(false);
        otpCodeRepository.save(otp);

        if (!isTwilioConfigured()) {
            log.warn("Twilio is not configured. Local dev OTP for {} is {}", telephone, code);
            return;
        }

        Twilio.init(accountSid, authToken);
        Message.creator(
            new com.twilio.type.PhoneNumber(telephone),
            new com.twilio.type.PhoneNumber(fromNumber),
            "Votre code de vérification Fellah est : " + code + " (valide 10 minutes)"
        ).create();

        log.info("OTP envoyé au : {}", telephone);
    }

    private boolean isTwilioConfigured() {
        return hasText(accountSid) && hasText(authToken) && hasText(fromNumber);
    }

    private boolean hasText(String value) {
        return value != null && !value.isBlank();
    }

    /**
     * Vérifie si le code est valide
     */
    public boolean verify(String telephone, String code) {
        return otpCodeRepository
            .findValidOtp(telephone, code, LocalDateTime.now())
            .map(otp -> {
                otp.setUtilise(true);
                otpCodeRepository.save(otp);
                return true;
            })
            .orElse(false);
    }
}
