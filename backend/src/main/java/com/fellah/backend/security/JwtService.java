package com.fellah.backend.security;

import com.fellah.backend.model.Utilisateur;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;





@Service
public class JwtService {
    
    @Value("${jwt.secret}")
    private String secretKey;
    
    @Value("${jwt.expiration}")
    private Long expiration;
    
    private SecretKey getSigningKey() {
        byte[] keyBytes = secretKey.getBytes(StandardCharsets.UTF_8);
        return Keys.hmacShaKeyFor(keyBytes);
    }
    
    // Génération du token
    public String generateToken(Utilisateur utilisateur) {
        return Jwts.builder()
            .subject(utilisateur.getEmail())
            .claim("userId", utilisateur.getId())
            .claim("telephone", utilisateur.getTelephone())
            .claim("nom", utilisateur.getNom())
            .claim("role", utilisateur.getRole().name())
            .issuedAt(new Date())
            .expiration(new Date(System.currentTimeMillis() + expiration))
            .signWith(getSigningKey())
            .compact();
    }
    
    // ✅ Version CORRECTE pour JJWT 0.12.5
    private Claims parseClaims(String token) {
        return Jwts.parser()
            .verifyWith(getSigningKey())  // Cette méthode existe dans 0.12.5
            .build()
            .parseSignedClaims(token)
            .getPayload();
    }
    
    // Extraction des informations
    public String extractEmail(String token) {
        return parseClaims(token).getSubject();
    }
    
    public Long extractUserId(String token) {
        return parseClaims(token).get("userId", Long.class);
    }
    
    public String extractRole(String token) {
        return parseClaims(token).get("role", String.class);
    }
    
    public String extractNom(String token) {
        return parseClaims(token).get("nom", String.class);
    }
    
    public String extractTelephone(String token) {
        return parseClaims(token).get("telephone", String.class);
    }
    
    public Date extractExpiration(String token) {
        return parseClaims(token).getExpiration();
    }
    
    public boolean isTokenValid(String token) {
        try {
            parseClaims(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
    
    public String refreshToken(String token) {
        if (!isTokenValid(token)) {
            throw new RuntimeException("Token invalide ou expiré");
        }
        
        String email = extractEmail(token);
        Long userId = extractUserId(token);
        String telephone = extractTelephone(token);
        String nom = extractNom(token);
        String role = extractRole(token);
        
        return Jwts.builder()
            .subject(email)
            .claim("userId", userId)
            .claim("telephone", telephone)
            .claim("nom", nom)
            .claim("role", role)
            .issuedAt(new Date())
            .expiration(new Date(System.currentTimeMillis() + expiration))
            .signWith(getSigningKey())
            .compact();
    }
}