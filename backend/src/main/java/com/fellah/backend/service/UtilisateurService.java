package com.fellah.backend.service;

import com.fellah.backend.dto.request.RegisterInitiateRequest;
import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import com.fellah.backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class UtilisateurService {
    
    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;

    private final Map<String, RegisterInitiateRequest> pendingRegistrations = new ConcurrentHashMap<>();

    /**
     * Étape 1 : Valider les données et mettre en attente
     */
    public void initiateRegistration(RegisterInitiateRequest request) {
        if (utilisateurRepository.existsByEmail(request.email()))
            throw new RuntimeException("Un compte existe déjà avec cet email");

        if (utilisateurRepository.existsByTelephone(request.telephone()))
            throw new RuntimeException("Un compte existe déjà avec ce téléphone");

        if (request.role() == Role.ADMIN)
            throw new RuntimeException("Création de compte administrateur non autorisée");

        // Stocker temporairement en mémoire
        pendingRegistrations.put(request.telephone(), request);
    }

    /**
     * Étape 2 : Créer le compte après vérification OTP
     */
    public Utilisateur completeRegistration(String telephone) {
        RegisterInitiateRequest req = pendingRegistrations.remove(telephone);
        if (req == null)
            throw new RuntimeException("Aucune inscription en attente pour ce numéro");

        // Réutilise votre méthode register() existante
        return register(req.email(), req.telephone(), req.nom(), req.password(), req.role());
    }
    
    /**
     * Authentification d'un utilisateur
     */
    public Utilisateur authenticate(String email, String password) {
        log.debug("Tentative d'authentification pour : {}", email);
        
        Utilisateur utilisateur = utilisateurRepository.findByEmail(email)
            .orElseThrow(() -> new RuntimeException("Email ou mot de passe incorrect"));
        
        if (!passwordEncoder.matches(password, utilisateur.getMotDePasseHash())) {
            log.warn("Tentative d'authentification échouée pour : {} - Mot de passe incorrect", email);
            throw new RuntimeException("Email ou mot de passe incorrect");
        }
        
        if (!utilisateur.isActif()) {
            log.warn("Tentative d'authentification pour compte désactivé : {}", email);
            throw new RuntimeException("Compte désactivé. Veuillez contacter l'administrateur.");
        }
        
        log.info("Utilisateur authentifié : {} ({})", email, utilisateur.getRole());
        return utilisateur;
    }
    
    /**
     * Inscription d'un nouvel utilisateur
     */
    public Utilisateur register(String email, String telephone, String nom, String password, Role role) {
        log.debug("Inscription d'un nouvel utilisateur : {}", email);
        
        // Vérification des doublons
        if (utilisateurRepository.existsByEmail(email)) {
            throw new RuntimeException("Un compte existe déjà avec cet email");
        }
        
        if (utilisateurRepository.existsByTelephone(telephone)) {
            throw new RuntimeException("Un compte existe déjà avec ce numéro de téléphone");
        }
        
        // Validation du rôle (un simple utilisateur ne peut pas créer un compte ADMIN)
        if (role == Role.ADMIN) {
            log.warn("Tentative de création d'un compte ADMIN via inscription publique");
            throw new RuntimeException("Création de compte administrateur non autorisée");
        }
        
        // Création du nouvel utilisateur
        Utilisateur utilisateur = new Utilisateur();
        utilisateur.setEmail(email);
        utilisateur.setTelephone(telephone);
        utilisateur.setNom(nom);
        utilisateur.setMotDePasseHash(passwordEncoder.encode(password));
        utilisateur.setRole(role);
        utilisateur.setActif(true);
        
        Utilisateur saved = utilisateurRepository.save(utilisateur);
        log.info("Nouvel utilisateur créé : {} avec rôle {}", email, role);
        
        return saved;
    }
    
    /**
     * Recherche d'un utilisateur par son ID
     */
    public Utilisateur findById(Long id) {
        return utilisateurRepository.findById(id)
            .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé avec l'ID : " + id));
    }
    
    /**
     * Recherche d'un utilisateur par son email
     */
    public Utilisateur findByEmail(String email) {
        return utilisateurRepository.findByEmail(email)
            .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé avec l'email : " + email));
    }
    
    /**
     * Mise à jour du profil utilisateur
     */
    public Utilisateur updateProfile(Long userId, String nom, String localisation, String description, String photoUrl) {
        Utilisateur utilisateur = findById(userId);
        
        if (nom != null && !nom.isBlank()) {
            utilisateur.setNom(nom);
        }
        if (localisation != null) {
            utilisateur.setLocalisation(localisation);
        }
        if (description != null) {
            utilisateur.setDescription(description);
        }
        if (photoUrl != null) {
            utilisateur.setPhotoUrl(photoUrl);
        }
        
        Utilisateur updated = utilisateurRepository.save(utilisateur);
        log.info("Profil mis à jour pour l'utilisateur : {}", utilisateur.getEmail());
        
        return updated;
    }
    
    /**
     * Changement de mot de passe
     */
    public void changePassword(Long userId, String oldPassword, String newPassword) {
        Utilisateur utilisateur = findById(userId);
        
        if (!passwordEncoder.matches(oldPassword, utilisateur.getMotDePasseHash())) {
            throw new RuntimeException("Ancien mot de passe incorrect");
        }
        
        if (oldPassword.equals(newPassword)) {
            throw new RuntimeException("Le nouveau mot de passe doit être différent de l'ancien");
        }
        
        utilisateur.setMotDePasseHash(passwordEncoder.encode(newPassword));
        utilisateurRepository.save(utilisateur);
        log.info("Mot de passe changé pour l'utilisateur : {}", utilisateur.getEmail());
    }
    
    /**
     * Mise à jour du rôle (admin seulement)
     */
    @Transactional
    public void updateRole(Long userId, Role newRole) {
        Utilisateur utilisateur = findById(userId);
        Role oldRole = utilisateur.getRole();
        
        utilisateur.setRole(newRole);
        utilisateurRepository.save(utilisateur);
        
        log.info("Rôle changé pour {} : {} -> {}", utilisateur.getEmail(), oldRole, newRole);
    }
    
    /**
     * Désactivation d'un compte (admin seulement)
     */
    public void desactiverCompte(Long userId) {
        Utilisateur utilisateur = findById(userId);
        
        if (!utilisateur.isActif()) {
            throw new RuntimeException("Le compte est déjà désactivé");
        }
        
        utilisateur.setActif(false);
        utilisateurRepository.save(utilisateur);
        log.warn("Compte désactivé : {}", utilisateur.getEmail());
    }
    
    /**
     * Activation d'un compte (admin seulement)
     */
    public void activerCompte(Long userId) {
        Utilisateur utilisateur = findById(userId);
        
        if (utilisateur.isActif()) {
            throw new RuntimeException("Le compte est déjà activé");
        }
        
        utilisateur.setActif(true);
        utilisateurRepository.save(utilisateur);
        log.info("Compte activé : {}", utilisateur.getEmail());
    }
    
    /**
     * Récupération de tous les fellahs actifs
     */
    public List<Utilisateur> getAllFellahs() {
        return utilisateurRepository.findByRoleAndActifTrue(Role.FELLAH);
    }
    
    /**
     * Récupération de tous les clients actifs
     */
    public List<Utilisateur> getAllClients() {
        return utilisateurRepository.findByRoleAndActifTrue(Role.CLIENT);
    }
    
    /**
     * Vérification des droits d'accès
     */
    public void verifyRole(Long userId, Role requiredRole) {
        Utilisateur user = findById(userId);
        
        if (user.getRole() != requiredRole && user.getRole() != Role.ADMIN) {
            throw new RuntimeException("Accès refusé. Rôle " + requiredRole + " requis.");
        }
    }
    
    /**
     * Vérification si un utilisateur est actif
     */
    public boolean isActive(Long userId) {
        Utilisateur user = findById(userId);
        return user.isActif();
    }
}
