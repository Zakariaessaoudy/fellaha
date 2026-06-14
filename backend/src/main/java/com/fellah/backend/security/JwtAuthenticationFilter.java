package com.fellah.backend.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Slf4j
@Component
@RequiredArgsConstructor
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;

    /**
     * Chemins publics qui ne nécessitent pas de token JWT.
     * <p>
     * Ajout de /api/auth/refresh (POST) : le refresh token est validé
     * directement dans le controller, pas ici.
     */
    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getServletPath();
        return path.equals("/api/auth/register")
                || path.equals("/api/auth/login")
                || path.equals("/api/auth/refresh")        // ← nouveau endpoint admin
                || path.equals("/api/auth/refresh-token")  // ← ancien endpoint (rétrocompat)
                || path.startsWith("/auth/")
                || path.startsWith("/v3/api-docs/");
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain chain
    ) throws ServletException, IOException {

        final String authHeader = request.getHeader("Authorization");

        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            chain.doFilter(request, response);
            return;
        }

        final String token = authHeader.substring(7);

        if (jwtService.isTokenValid(token)) {
            try {
                String email  = jwtService.extractEmail(token);
                String role   = jwtService.extractRole(token);
                Long   userId = jwtService.extractUserId(token);

                request.setAttribute("userId",    userId);
                request.setAttribute("userEmail", email);
                request.setAttribute("userRole",  role);

                UsernamePasswordAuthenticationToken authentication =
                        new UsernamePasswordAuthenticationToken(
                                email,
                                null,
                                List.of(new SimpleGrantedAuthority("ROLE_" + role))
                        );

                authentication.setDetails(Map.of(
                        "userId", userId,
                        "role",   role,
                        "email",  email
                ));

                SecurityContextHolder.getContext().setAuthentication(authentication);
                log.info("Utilisateur authentifié : {} avec rôle {}", email, role);

            } catch (Exception e) {
                log.error("Erreur lors de l'authentification JWT : {}", e.getMessage());
                SecurityContextHolder.clearContext();
            }
        } else {
            log.warn("Token JWT invalide ou expiré");
        }

        chain.doFilter(request, response);
    }
}









// package com.fellah.backend.security;

// import jakarta.servlet.FilterChain;
// import jakarta.servlet.ServletException;
// import jakarta.servlet.http.HttpServletRequest;
// import jakarta.servlet.http.HttpServletResponse;
// import lombok.RequiredArgsConstructor;
// import lombok.extern.slf4j.Slf4j;
// import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
// import org.springframework.security.core.authority.SimpleGrantedAuthority;
// import org.springframework.security.core.context.SecurityContextHolder;
// import org.springframework.stereotype.Component;
// import org.springframework.web.filter.OncePerRequestFilter;

// import java.io.IOException;
// import java.util.List;
// import java.util.Map;

// @Slf4j
// @Component
// @RequiredArgsConstructor
// public class JwtAuthenticationFilter extends OncePerRequestFilter {
    
//     private final JwtService jwtService;

//     @Override
//     protected boolean shouldNotFilter(HttpServletRequest request) {
//         String path = request.getServletPath();
//         return path.equals("/api/auth/register") 
//             || path.equals("/api/auth/login")
//             || path.equals("/api/auth/refresh-token")
//             || path.startsWith("/auth/")
//             || path.startsWith("/v3/api-docs/");
//     }
    
//     @Override
//     protected void doFilterInternal(
//             HttpServletRequest request,
//             HttpServletResponse response,
//             FilterChain chain
//     ) throws ServletException, IOException {
        
//         final String authHeader = request.getHeader("Authorization");
        
//         if (authHeader == null || !authHeader.startsWith("Bearer ")) {
//             chain.doFilter(request, response);
//             return;
//         }
        
//         final String token = authHeader.substring(7);
        
//         if (jwtService.isTokenValid(token)) {
//             try {
//                 String email = jwtService.extractEmail(token);
//                 String role = jwtService.extractRole(token);
//                 Long userId = jwtService.extractUserId(token);

//                 request.setAttribute("userId", userId);
//                 request.setAttribute("userEmail", email);
//                 request.setAttribute("userRole", role);
                
//                 // Créer l'authentification avec le rôle
//                 UsernamePasswordAuthenticationToken authentication = 
//                     new UsernamePasswordAuthenticationToken(
//                         email, 
//                         null, 
//                         List.of(new SimpleGrantedAuthority("ROLE_" + role))
//                     );
                
//                 // Ajouter les détails supplémentaires dans le contexte (optionnel)
//                 authentication.setDetails(Map.of(
//                     "userId", userId,
//                     "role", role,
//                     "email", email
//                 ));
                
//                 SecurityContextHolder.getContext().setAuthentication(authentication);
//                 log.info("Utilisateur authentifié : {} avec rôle {}", email, role);
                
//             } catch (Exception e) {
//                 log.error("Erreur lors de l'authentification JWT : {}", e.getMessage());
//                 SecurityContextHolder.clearContext();
//             }
//         } else {
//             log.warn("Token JWT invalide ou expiré");
//         }
        
//         chain.doFilter(request, response);
//     }
// }