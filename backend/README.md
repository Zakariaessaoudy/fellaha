# FELLah — Backend

Application Spring Boot permettant aux **fellahs** (agriculteurs marocains) de vendre leurs produits directement aux **clients**, sans intermédiaires.

## Stack

- Spring Boot 3.2+ / Java 17+
- Spring Data JPA (Hibernate)
- PostgreSQL
- Lombok
- Jakarta Persistence + Jakarta Validation

## Architecture

```
controller → service → repository → entity (model)
```

---

## Diagramme de classes

```mermaid
classDiagram
    direction LR

    class Utilisateur {
        +Long id
        +String telephone
        +String email
        +String motDePasseHash
        +String nom
        +Role role
        +String localisation
        +String photoUrl
        +String description
        +boolean actif
        +LocalDateTime dateCreation
    }

    class Produit {
        +Long id
        +String nom
        +String description
        +BigDecimal prix
        +Unite unite
        +Integer quantiteDisponible
        +StatutProduit statut
        +LocalDateTime dateCreation
        +ajouterPhoto(PhotoProduit)
        +retirerPhoto(PhotoProduit)
    }

    class PhotoProduit {
        +Long id
        +String url
        +Integer ordre
    }

    class Categorie {
        +Long id
        +String nom
        +String icone
    }

    class Commande {
        +Long id
        +String numero
        +StatutCommande statut
        +BigDecimal montantTotal
        +String adresseLivraison
        +String villeLivraison
        +LocalDateTime dateCreation
        +LocalDateTime dateAcceptation
        +LocalDateTime dateLivraison
        +String motifRefus
        +ajouterLigne(LigneCommande)
        +retirerLigne(LigneCommande)
    }

    class LigneCommande {
        +Long id
        +Integer quantite
        +BigDecimal prixUnitaire
        +BigDecimal sousTotal
    }

    class AvisProduit {
        +Long id
        +Integer note
        +String commentaire
        +LocalDateTime dateCreation
    }

    class AvisFellah {
        +Long id
        +Integer note
        +String commentaire
        +LocalDateTime dateCreation
    }

    class Notification {
        +Long id
        +TypeNotif type
        +String message
        +StatutNotif statut
        +LocalDateTime dateEnvoi
    }

    class OtpCode {
        +Long id
        +String telephone
        +String code
        +LocalDateTime expiration
        +boolean utilise
        +LocalDateTime dateCreation
    }

    class Role {
        <<enumeration>>
        FELLAH
        CLIENT
        ADMIN
    }

    class StatutCommande {
        <<enumeration>>
        EN_ATTENTE
        ACCEPTEE
        REFUSEE
        EXPEDIEE
        LIVREE
        ANNULEE
    }

    class StatutProduit {
        <<enumeration>>
        ACTIF
        EPUISE
        SUSPENDU
    }

    class Unite {
        <<enumeration>>
        KG
        UNITE
        LITRE
        BOTTE
        CAISSE
    }

    class TypeNotif {
        <<enumeration>>
        OTP
        NOUVELLE_COMMANDE
        COMMANDE_ACCEPTEE
        COMMANDE_REFUSEE
        COMMANDE_EXPEDIEE
        COMMANDE_LIVREE
        COMMANDE_ANNULEE
    }

    class StatutNotif {
        <<enumeration>>
        EN_ATTENTE
        ENVOYE
        ECHEC
    }

    Utilisateur "1" --> "*" Produit : fellah
    Utilisateur "1" --> "*" Commande : passe
    Utilisateur "1" --> "*" Commande : recoit
    Utilisateur "1" --> "*" Notification : destinataire
    Utilisateur "1" --> "*" AvisProduit : ecrit
    Utilisateur "1" --> "*" AvisFellah : ecrit
    Utilisateur "1" --> "*" AvisFellah : recoit

    Produit "1" --> "*" PhotoProduit
    Produit "1" --> "*" AvisProduit
    Produit "*" --> "1" Categorie
    Produit "1" --> "*" LigneCommande

    Commande "1" --> "*" LigneCommande
    Commande "1" --> "*" Notification

    Utilisateur ..> Role
    Produit ..> StatutProduit
    Produit ..> Unite
    Commande ..> StatutCommande
    Notification ..> TypeNotif
    Notification ..> StatutNotif
```

---

## Diagramme de base de données (ER)

```mermaid
erDiagram
    UTILISATEUR {
        bigint id PK
        varchar telephone UK "+212XXXXXXXXX"
        varchar email UK
        varchar mot_de_passe_hash
        varchar nom
        varchar role "FELLAH|CLIENT|ADMIN"
        varchar localisation
        varchar photo_url
        varchar description
        boolean actif
        timestamp date_creation
    }

    CATEGORIE {
        bigint id PK
        varchar nom UK
        varchar icone
    }

    PRODUIT {
        bigint id PK
        varchar nom
        varchar description
        decimal prix
        varchar unite
        int quantite_disponible
        varchar statut
        timestamp date_creation
        bigint fellah_id FK
        bigint categorie_id FK
    }

    PHOTO_PRODUIT {
        bigint id PK
        varchar url
        int ordre "0..3"
        bigint produit_id FK
    }

    COMMANDE {
        bigint id PK
        varchar numero UK "CMD-YYYYMMDD-XXXX"
        varchar statut
        decimal montant_total
        varchar adresse_livraison
        varchar ville_livraison
        timestamp date_creation
        timestamp date_acceptation
        timestamp date_livraison
        varchar motif_refus
        bigint client_id FK
        bigint fellah_id FK
    }

    LIGNE_COMMANDE {
        bigint id PK
        int quantite
        decimal prix_unitaire
        decimal sous_total
        bigint commande_id FK
        bigint produit_id FK
    }

    AVIS_PRODUIT {
        bigint id PK
        int note "1..5"
        varchar commentaire
        timestamp date_creation
        bigint client_id FK
        bigint produit_id FK
    }

    AVIS_FELLAH {
        bigint id PK
        int note "1..5"
        varchar commentaire
        timestamp date_creation
        bigint client_id FK
        bigint fellah_id FK
    }

    NOTIFICATION {
        bigint id PK
        varchar type
        varchar message
        varchar statut
        timestamp date_envoi
        bigint destinataire_id FK
        bigint commande_id FK "nullable"
    }

    OTP_CODE {
        bigint id PK
        varchar telephone
        varchar code "6 digits"
        timestamp expiration
        boolean utilise
        timestamp date_creation
    }

    UTILISATEUR ||--o{ PRODUIT          : "fellah_id"
    UTILISATEUR ||--o{ COMMANDE         : "client_id"
    UTILISATEUR ||--o{ COMMANDE         : "fellah_id"
    UTILISATEUR ||--o{ NOTIFICATION     : "destinataire_id"
    UTILISATEUR ||--o{ AVIS_PRODUIT     : "client_id"
    UTILISATEUR ||--o{ AVIS_FELLAH      : "client_id (auteur)"
    UTILISATEUR ||--o{ AVIS_FELLAH      : "fellah_id (cible)"

    CATEGORIE   ||--o{ PRODUIT          : "categorie_id"
    PRODUIT     ||--o{ PHOTO_PRODUIT    : "produit_id"
    PRODUIT     ||--o{ AVIS_PRODUIT     : "produit_id"
    PRODUIT     ||--o{ LIGNE_COMMANDE   : "produit_id"

    COMMANDE    ||--o{ LIGNE_COMMANDE   : "commande_id"
    COMMANDE    ||--o{ NOTIFICATION     : "commande_id"
```

---

## Contraintes principales

- **Utilisateur** — `telephone` et `email` uniques. Auth via mot de passe + (téléphone OU email).
- **Commande** — montant minimum 20.00 MAD, numéro unique au format `CMD-YYYYMMDD-XXXX`.
- **AvisProduit** — un client ne peut noter un produit qu'une seule fois (UK `client_id, produit_id`).
- **AvisFellah** — un client ne peut noter un fellah qu'une seule fois (UK `client_id, fellah_id`).
- **PhotoProduit** — entre 1 et 4 photos par produit (champ `ordre` ∈ [0, 3]).
- **Note** — entre 1 et 5 sur les deux types d'avis.

## Configuration

```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/fellah_db
spring.datasource.username=fellah
spring.datasource.password=changeme

spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.PostgreSQLDialect
```
