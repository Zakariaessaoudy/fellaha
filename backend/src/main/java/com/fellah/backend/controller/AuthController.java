package com.fellah.backend.controller;

import com.fellah.backend.dto.request.LoginRequest;
// import com.fellah.backend.dto.request.RegisterInitiateRequest;
import com.fellah.backend.dto.request.RegisterRequest;
// import com.fellah.backend.dto.request.RegisterVerifyRequest;
import com.fellah.backend.dto.response.AuthResponse;
import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.security.JwtService;
// import com.fellah.backend.service.OtpService;
import com.fellah.backend.service.UtilisateurService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {
    
    private final UtilisateurService utilisateurService;
    private final JwtService jwtService;

    // private final OtpService otpService;
    
    /**
     * Endpoint de connexion
     */
    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
        log.info("Requête de connexion pour : {}", request.email());
        
        try {
            // Authentification via le service
            Utilisateur utilisateur = utilisateurService.authenticate(request.email(), request.password());
            
            // Génération du token JWT
            String token = jwtService.generateToken(utilisateur);
            
            // Réponse avec les informations utilisateur
            AuthResponse response = new AuthResponse(
                token,
                utilisateur.getId(),
                utilisateur.getEmail(),
                utilisateur.getNom(),
                utilisateur.getTelephone(),
                utilisateur.getRole()
            );
            
            return ResponseEntity.ok(response);
            
        } catch (RuntimeException e) {
            log.error("Erreur lors de la connexion : {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(new AuthResponse(null, null, null, null, null, null, e.getMessage()));
        }
    }


    
    /**
     * Endpoint d'inscription
     */


    /**
     * Étape 1 : Initier l'inscription → envoie l'OTP
     */
    // @PostMapping("/register/initiate")
    // public ResponseEntity<?> initiateRegister(@Valid @RequestBody RegisterInitiateRequest request) {
    //     try {
    //         utilisateurService.initiateRegistration(request);
    //         otpService.generateAndSend(request.telephone());
    //         return ResponseEntity.ok(Map.of(
    //             "message", "Code OTP envoyé au " + request.telephone()
    //         ));
    //     } catch (RuntimeException e) {
    //         return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
    //     }
    // }

    // /**
    //  * Étape 2 : Vérifier l'OTP → crée le compte
    //  */
    // @PostMapping("/register/verify")
    // public ResponseEntity<AuthResponse> verifyAndRegister(@Valid @RequestBody RegisterVerifyRequest request) {
    //     try {
    //         if (!otpService.verify(request.telephone(), request.otpCode()))
    //             return ResponseEntity.badRequest()
    //                 .body(new AuthResponse(null, null, null, null, null, null, "OTP invalide ou expiré"));

    //         Utilisateur utilisateur = utilisateurService.completeRegistration(request.telephone());
    //         String token = jwtService.generateToken(utilisateur);

    //         return ResponseEntity.status(HttpStatus.CREATED).body(new AuthResponse(
    //             token, utilisateur.getId(), utilisateur.getEmail(),
    //             utilisateur.getNom(), utilisateur.getRole()
    //         ));
    //     } catch (RuntimeException e) {
    //         return ResponseEntity.badRequest()
    //             .body(new AuthResponse(null, null, null, null, null, null, e.getMessage()));
    //     }
    // }


    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody RegisterRequest request) {
        log.info("Requête d'inscription pour : {}", request.email());
        
        try {
            // Inscription via le service
            Utilisateur utilisateur = utilisateurService.register(
                request.email(),
                request.telephone(),
                request.nom(),
                request.password(),
                request.role()
            );
            
            // Génération du token JWT
            String token = jwtService.generateToken(utilisateur);
            
            // Réponse avec les informations utilisateur
            AuthResponse response = new AuthResponse(
                token,
                utilisateur.getId(),
                utilisateur.getEmail(),
                utilisateur.getNom(),
                utilisateur.getRole()
            );
            
            return ResponseEntity.status(HttpStatus.CREATED).body(response);
            
        } catch (RuntimeException e) {
            log.error("Erreur lors de l'inscription : {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(new AuthResponse(null, null, null, null, null, null, e.getMessage()));
        }
    }
    
    /**
     * Endpoint pour récupérer le profil de l'utilisateur connecté
     */
    @GetMapping("/profile")
    public ResponseEntity<?> getProfile(@RequestAttribute("userId") Long userId) {
        try {
            Utilisateur utilisateur = utilisateurService.findById(userId);
            
            Map<String, Object> profile = new HashMap<>();
            profile.put("id", utilisateur.getId());
            profile.put("email", utilisateur.getEmail());
            profile.put("telephone", utilisateur.getTelephone());
            profile.put("nom", utilisateur.getNom());
            profile.put("role", utilisateur.getRole());
            profile.put("localisation", utilisateur.getLocalisation());
            profile.put("description", utilisateur.getDescription());
            profile.put("photoUrl", utilisateur.getPhotoUrl());
            profile.put("actif", utilisateur.isActif());
            profile.put("dateCreation", utilisateur.getDateCreation());
            
            return ResponseEntity.ok(profile);
            
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(Map.of("error", e.getMessage()));
        }
    }
    
    /**
     * Endpoint pour mettre à jour le profil
     */
    @PutMapping("/profile")
    public ResponseEntity<?> updateProfile(
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, String> updates) {
        
        try {
            Utilisateur utilisateur = utilisateurService.updateProfile(
                userId,
                updates.get("nom"),
                updates.get("localisation"),
                updates.get("description"),
                updates.get("photoUrl")
            );
            
            Map<String, Object> response = new HashMap<>();
            response.put("id", utilisateur.getId());
            response.put("nom", utilisateur.getNom());
            response.put("localisation", utilisateur.getLocalisation());
            response.put("description", utilisateur.getDescription());
            response.put("photoUrl", utilisateur.getPhotoUrl());
            response.put("message", "Profil mis à jour avec succès");
            
            return ResponseEntity.ok(response);
            
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(Map.of("error", e.getMessage()));
        }
    }
    
    /**
     * Endpoint pour changer le mot de passe
     */
    @PostMapping("/change-password")
    public ResponseEntity<?> changePassword(
            @RequestAttribute("userId") Long userId,
            @RequestBody Map<String, String> passwords) {
        
        try {
            utilisateurService.changePassword(
                userId,
                passwords.get("oldPassword"),
                passwords.get("newPassword")
            );
            
            return ResponseEntity.ok(Map.of("message", "Mot de passe changé avec succès"));
            
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(Map.of("error", e.getMessage()));
        }
    }
    
    /**
     * Endpoint pour rafraîchir le token
     */
    @PostMapping("/refresh-token")
    public ResponseEntity<?> refreshToken(@RequestHeader("Authorization") String authHeader) {
        try {
            String token = authHeader.substring(7);
            String newToken = jwtService.refreshToken(token);
            
            return ResponseEntity.ok(Map.of("token", newToken));
            
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(Map.of("error", "Token invalide ou expiré"));
        }
    }
    
    /**
     * Endpoint de déconnexion (côté client, le token est simplement supprimé)
     */
    @PostMapping("/logout")
    public ResponseEntity<?> logout() {
        // Pour l'instant, la déconnexion est gérée côté client
        return ResponseEntity.ok(Map.of("message", "Déconnexion réussie"));
    }
}