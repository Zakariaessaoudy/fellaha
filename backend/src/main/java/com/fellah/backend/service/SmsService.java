package com.fellah.backend.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Slf4j
@Service
public class SmsService {
    
    public void sendSms(String telephone, String message) {
        log.info("SMS fallback for {}: {}", telephone, message);
    }
}
