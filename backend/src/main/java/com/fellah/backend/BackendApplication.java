package com.fellah.backend;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.password.PasswordEncoder;

import com.fellah.backend.model.Utilisateur;
import com.fellah.backend.model.enums.Role;
import com.fellah.backend.repository.UtilisateurRepository;

@SpringBootApplication
public class BackendApplication {
    public static void main(String[] args) {
        SpringApplication.run(BackendApplication.class, args);
    }

    @Bean
    CommandLineRunner initData(
            UtilisateurRepository utilisateurRepository,
            PasswordEncoder passwordEncoder
    ){
        return args -> {

            // ===== Admin1 =====
            if (!utilisateurRepository.existsByEmail("admin1@fellaha.com")) {
                Utilisateur admin1 = new Utilisateur();
                admin1.setEmail("admin1@fellaha.com");
                admin1.setTelephone("+212666666661");
                admin1.setNom("admin1");
                admin1.setMotDePasseHash(passwordEncoder.encode("password123"));
                admin1.setRole(Role.ADMIN);

                utilisateurRepository.save(admin1);
            }

            // ===== Admin2 =====
            if (!utilisateurRepository.existsByEmail("admin2@fellaha.com")) {
                Utilisateur admin2 = new Utilisateur();
                admin2.setEmail("admin2@fellaha.com");
                admin2.setTelephone("+212666666662");
                admin2.setNom("admin2");
                admin2.setMotDePasseHash(passwordEncoder.encode("password123"));
                admin2.setRole(Role.ADMIN);
                utilisateurRepository.save(admin2);
            }

        };

    }
}