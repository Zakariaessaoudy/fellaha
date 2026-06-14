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

/**
 * Service JWT — gère access tokens ET refresh tokens.
 *
 * Configuration attendue dans application.properties / variables d'env :
 *   jwt.secret           = <clé ≥ 32 caractères>
 *   jwt.expiration       = 3600000        (1 h en ms)
 *   jwt.refresh-expiration = 604800000    (7 j en ms)
 */
@Service
public class JwtService {

    // ─── Constantes ──────────────────────────────────────────────────────────

    private static final String CLAIM_USER_ID   = "userId";
    private static final String CLAIM_TELEPHONE = "telephone";
    private static final String CLAIM_NOM       = "nom";
    private static final String CLAIM_ROLE      = "role";
    /** Distingue le refresh token de l'access token dans les claims */
    private static final String CLAIM_TOKEN_TYPE   = "tokenType";
    private static final String TOKEN_TYPE_ACCESS  = "ACCESS";
    private static final String TOKEN_TYPE_REFRESH = "REFRESH";

    // ─── Configuration ───────────────────────────────────────────────────────

    @Value("${jwt.secret}")
    private String secretKey;

    /** Durée de vie de l'access token (ms). Défaut : 3 600 000 = 1 h */
    @Value("${jwt.expiration:3600000}")
    private Long expiration;

    /** Durée de vie du refresh token (ms). Défaut : 604 800 000 = 7 j */
    @Value("${jwt.refresh-expiration:604800000}")
    private Long refreshExpiration;

    // ─── Clé de signature ────────────────────────────────────────────────────

    private SecretKey getSigningKey() {
        byte[] keyBytes = secretKey.getBytes(StandardCharsets.UTF_8);
        return Keys.hmacShaKeyFor(keyBytes);
    }

    // ─── Génération ──────────────────────────────────────────────────────────

    /**
     * Génère un access token JWT (courte durée).
     */
    public String generateToken(Utilisateur utilisateur) {
        return buildToken(utilisateur, expiration, TOKEN_TYPE_ACCESS);
    }

    /**
     * Génère un refresh token JWT (longue durée).
     * Contient uniquement les claims minimaux nécessaires au renouvellement.
     */
    public String generateRefreshToken(Utilisateur utilisateur) {
        return buildToken(utilisateur, refreshExpiration, TOKEN_TYPE_REFRESH);
    }

    private String buildToken(Utilisateur utilisateur, long ttlMs, String type) {
        return Jwts.builder()
                .subject(utilisateur.getEmail())
                .claim(CLAIM_USER_ID,   utilisateur.getId())
                .claim(CLAIM_TELEPHONE, utilisateur.getTelephone())
                .claim(CLAIM_NOM,       utilisateur.getNom())
                .claim(CLAIM_ROLE,      utilisateur.getRole().name())
                .claim(CLAIM_TOKEN_TYPE, type)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + ttlMs))
                .signWith(getSigningKey())
                .compact();
    }

    // ─── Parsing ─────────────────────────────────────────────────────────────

    private Claims parseClaims(String token) {
        return Jwts.parser()
                .verifyWith(getSigningKey())
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    // ─── Extraction ──────────────────────────────────────────────────────────

    public String extractEmail(String token) {
        return parseClaims(token).getSubject();
    }

    public Long extractUserId(String token) {
        return parseClaims(token).get(CLAIM_USER_ID, Long.class);
    }

    public String extractRole(String token) {
        return parseClaims(token).get(CLAIM_ROLE, String.class);
    }

    public String extractNom(String token) {
        return parseClaims(token).get(CLAIM_NOM, String.class);
    }

    public String extractTelephone(String token) {
        return parseClaims(token).get(CLAIM_TELEPHONE, String.class);
    }

    public Date extractExpiration(String token) {
        return parseClaims(token).getExpiration();
    }

    private String extractTokenType(String token) {
        return parseClaims(token).get(CLAIM_TOKEN_TYPE, String.class);
    }

    // ─── Validation ──────────────────────────────────────────────────────────

    /**
     * Valide un access token (signature + expiration + type ACCESS).
     */
    public boolean isTokenValid(String token) {
        try {
            Claims claims = parseClaims(token);
            // Accepte les tokens sans claim tokenType pour rétrocompatibilité
            String type = claims.get(CLAIM_TOKEN_TYPE, String.class);
            return type == null || TOKEN_TYPE_ACCESS.equals(type);
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Valide un refresh token (signature + expiration + type REFRESH).
     */
    public boolean isRefreshTokenValid(String token) {
        try {
            Claims claims = parseClaims(token);
            String type = claims.get(CLAIM_TOKEN_TYPE, String.class);
            return TOKEN_TYPE_REFRESH.equals(type);
        } catch (Exception e) {
            return false;
        }
    }

    // ─── Renouvellement ──────────────────────────────────────────────────────

    /**
     * Renouvelle l'access token à partir d'un refresh token valide.
     * Utilisé par POST /api/auth/refresh.
     *
     * @throws IllegalArgumentException si le refresh token est invalide ou expiré
     */
    public String renewAccessTokenFromRefresh(String refreshToken) {
        if (!isRefreshTokenValid(refreshToken)) {
            throw new IllegalArgumentException("Refresh token invalide ou expiré");
        }

        String email     = extractEmail(refreshToken);
        Long   userId    = extractUserId(refreshToken);
        String telephone = extractTelephone(refreshToken);
        String nom       = extractNom(refreshToken);
        String role      = extractRole(refreshToken);

        return Jwts.builder()
                .subject(email)
                .claim(CLAIM_USER_ID,    userId)
                .claim(CLAIM_TELEPHONE,  telephone)
                .claim(CLAIM_NOM,        nom)
                .claim(CLAIM_ROLE,       role)
                .claim(CLAIM_TOKEN_TYPE, TOKEN_TYPE_ACCESS)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + expiration))
                .signWith(getSigningKey())
                .compact();
    }

    /**
     * @deprecated Utiliser {@link #renewAccessTokenFromRefresh(String)} à la place.
     *             Conservé pour rétrocompatibilité avec l'endpoint /refresh-token existant.
     */
    @Deprecated
    public String refreshToken(String token) {
        if (!isTokenValid(token)) {
            throw new RuntimeException("Token invalide ou expiré");
        }
        String email     = extractEmail(token);
        Long   userId    = extractUserId(token);
        String telephone = extractTelephone(token);
        String nom       = extractNom(token);
        String role      = extractRole(token);

        return Jwts.builder()
                .subject(email)
                .claim(CLAIM_USER_ID,   userId)
                .claim(CLAIM_TELEPHONE, telephone)
                .claim(CLAIM_NOM,       nom)
                .claim(CLAIM_ROLE,      role)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + expiration))
                .signWith(getSigningKey())
                .compact();
    }

    // ─── Utilitaires ─────────────────────────────────────────────────────────

    /** Retourne la durée de vie de l'access token en secondes. */
    public long getExpirationInSeconds() {
        return expiration / 1000;
    }
}









// package com.fellah.backend.security;

// import com.fellah.backend.model.Utilisateur;
// import io.jsonwebtoken.Claims;
// import io.jsonwebtoken.Jwts;
// import io.jsonwebtoken.security.Keys;
// import org.springframework.beans.factory.annotation.Value;
// import org.springframework.stereotype.Service;

// import javax.crypto.SecretKey;
// import java.nio.charset.StandardCharsets;
// import java.util.Date;





// @Service
// public class JwtService {
    
//     @Value("${jwt.secret}")
//     private String secretKey;
    
//     @Value("${jwt.expiration}")
//     private Long expiration;
    
//     private SecretKey getSigningKey() {
//         byte[] keyBytes = secretKey.getBytes(StandardCharsets.UTF_8);
//         return Keys.hmacShaKeyFor(keyBytes);
//     }
    
//     // Génération du token
//     public String generateToken(Utilisateur utilisateur) {
//         return Jwts.builder()
//             .subject(utilisateur.getEmail())
//             .claim("userId", utilisateur.getId())
//             .claim("telephone", utilisateur.getTelephone())
//             .claim("nom", utilisateur.getNom())
//             .claim("role", utilisateur.getRole().name())
//             .issuedAt(new Date())
//             .expiration(new Date(System.currentTimeMillis() + expiration))
//             .signWith(getSigningKey())
//             .compact();
//     }
    
//     // ✅ Version CORRECTE pour JJWT 0.12.5
//     private Claims parseClaims(String token) {
//         return Jwts.parser()
//             .verifyWith(getSigningKey())  // Cette méthode existe dans 0.12.5
//             .build()
//             .parseSignedClaims(token)
//             .getPayload();
//     }
    
//     // Extraction des informations
//     public String extractEmail(String token) {
//         return parseClaims(token).getSubject();
//     }
    
//     public Long extractUserId(String token) {
//         return parseClaims(token).get("userId", Long.class);
//     }
    
//     public String extractRole(String token) {
//         return parseClaims(token).get("role", String.class);
//     }
    
//     public String extractNom(String token) {
//         return parseClaims(token).get("nom", String.class);
//     }
    
//     public String extractTelephone(String token) {
//         return parseClaims(token).get("telephone", String.class);
//     }
    
//     public Date extractExpiration(String token) {
//         return parseClaims(token).getExpiration();
//     }
    
//     public boolean isTokenValid(String token) {
//         try {
//             parseClaims(token);
//             return true;
//         } catch (Exception e) {
//             return false;
//         }
//     }
    
//     public String refreshToken(String token) {
//         if (!isTokenValid(token)) {
//             throw new RuntimeException("Token invalide ou expiré");
//         }
        
//         String email = extractEmail(token);
//         Long userId = extractUserId(token);
//         String telephone = extractTelephone(token);
//         String nom = extractNom(token);
//         String role = extractRole(token);
        
//         return Jwts.builder()
//             .subject(email)
//             .claim("userId", userId)
//             .claim("telephone", telephone)
//             .claim("nom", nom)
//             .claim("role", role)
//             .issuedAt(new Date())
//             .expiration(new Date(System.currentTimeMillis() + expiration))
//             .signWith(getSigningKey())
//             .compact();
//     }
// }