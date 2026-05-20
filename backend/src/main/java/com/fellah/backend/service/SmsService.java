package com.fellah.backend.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Slf4j
@Service
public class SmsService {
    
    // Pour la production, intégrez un service comme Twilio, OVH SMS, etc.
    public void sendSms(String telephone, String message) {
        // En développement, juste logguer
        log.info("SMS envoyé à {} : {}", telephone, message);
        
        // TODO: Intégrer un vrai service SMS (Twilio, Vonage, etc.)
        // Exemple avec Twilio: 
        // twilioService.send(telephone, message);
    }
}