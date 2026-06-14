# Class Diagram

This document is generated from the actual source code in [backend/src/main/java/com/fellah/backend](../backend/src/main/java/com/fellah/backend).
The project currently exposes only a JPA domain model (Spring Boot + Jakarta Persistence) — there are no DTOs, no repositories, no controllers, and the `service`/`filter` packages contain empty stubs.

Three views are provided:

1. A **global high-level diagram** with every entity and enum.
2. **Module-level diagrams** grouped by functional area (Users & Auth, Catalogue, Orders, Reviews & Notifications).
3. A **short explanation** of the main classes and relationships.

---

## 1. Global class diagram

```mermaid
classDiagram
    direction LR

    class Utilisateur {
        -Long id
        -String telephone
        -String email
        -String motDePasseHash
        -String nom
        -Role role
        -String localisation
        -String photoUrl
        -String description
        -boolean actif
        -LocalDateTime dateCreation
        -List~Produit~ produits
        -List~Commande~ commandesPassees
        -List~Commande~ commandesRecues
        -List~Notification~ notifications
        -List~AvisProduit~ avisProduitsEcrits
        -List~AvisFellah~ avisFellahEcrits
        -List~AvisFellah~ avisRecus
    }

    class Produit {
        -Long id
        -String nom
        -String description
        -BigDecimal prix
        -Unite unite
        -Integer quantiteDisponible
        -StatutProduit statut
        -LocalDateTime dateCreation
        -Utilisateur fellah
        -Categorie categorie
        -List~PhotoProduit~ photos
        -List~AvisProduit~ avis
        +ajouterPhoto(PhotoProduit)
        +retirerPhoto(PhotoProduit)
    }

    class Categorie {
        -Long id
        -String nom
        -String icone
        -List~Produit~ produits
    }

    class PhotoProduit {
        -Long id
        -String url
        -Integer ordre
        -Produit produit
    }

    class Commande {
        -Long id
        -String numero
        -StatutCommande statut
        -BigDecimal montantTotal
        -String adresseLivraison
        -String villeLivraison
        -LocalDateTime dateCreation
        -LocalDateTime dateAcceptation
        -LocalDateTime dateLivraison
        -String motifRefus
        -Utilisateur client
        -Utilisateur fellah
        -List~LigneCommande~ lignes
        -List~Notification~ notifications
        +ajouterLigne(LigneCommande)
        +retirerLigne(LigneCommande)
    }

    class LigneCommande {
        -Long id
        -Integer quantite
        -BigDecimal prixUnitaire
        -BigDecimal sousTotal
        -Commande commande
        -Produit produit
    }

    class Notification {
        -Long id
        -TypeNotif type
        -String message
        -StatutNotif statut
        -LocalDateTime dateEnvoi
        -Utilisateur destinataire
        -Commande commande
    }

    class AvisProduit {
        -Long id
        -Integer note
        -String commentaire
        -LocalDateTime dateCreation
        -Utilisateur client
        -Produit produit
    }

    class AvisFellah {
        -Long id
        -Integer note
        -String commentaire
        -LocalDateTime dateCreation
        -Utilisateur client
        -Utilisateur fellah
    }

    class OtpCode {
        -Long id
        -String telephone
        -String code
        -LocalDateTime expiration
        -boolean utilise
        -LocalDateTime dateCreation
    }

    class Role {
        <<enumeration>>
        FELLAH
        CLIENT
        ADMIN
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

    class StatutCommande {
        <<enumeration>>
        EN_ATTENTE
        ACCEPTEE
        REFUSEE
        EXPEDIEE
        LIVREE
        ANNULEE
    }

    class StatutNotif {
        <<enumeration>>
        EN_ATTENTE
        ENVOYE
        ECHEC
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

    Utilisateur "1" --> "*" Produit : produits (fellah)
    Utilisateur "1" --> "*" Commande : commandesPassees (client)
    Utilisateur "1" --> "*" Commande : commandesRecues (fellah)
    Utilisateur "1" *-- "*" Notification : notifications
    Utilisateur "1" --> "*" AvisProduit : avisProduitsEcrits
    Utilisateur "1" --> "*" AvisFellah : avisFellahEcrits
    Utilisateur "1" --> "*" AvisFellah : avisRecus

    Produit "*" --> "1" Categorie : categorie
    Produit "1" *-- "*" PhotoProduit : photos
    Produit "1" --> "*" AvisProduit : avis

    Commande "1" *-- "*" LigneCommande : lignes
    Commande "1" --> "*" Notification : notifications
    LigneCommande "*" --> "1" Produit : produit

    Utilisateur ..> Role : uses
    Produit ..> Unite : uses
    Produit ..> StatutProduit : uses
    Commande ..> StatutCommande : uses
    Notification ..> TypeNotif : uses
    Notification ..> StatutNotif : uses
```

---

## 2. Module-level diagrams

### 2.1 Users & Authentication

```mermaid
classDiagram
    direction LR

    class Utilisateur {
        -Long id
        -String telephone
        -String email
        -String motDePasseHash
        -String nom
        -Role role
        -String localisation
        -String photoUrl
        -String description
        -boolean actif
        -LocalDateTime dateCreation
    }

    class OtpCode {
        -Long id
        -String telephone
        -String code
        -LocalDateTime expiration
        -boolean utilise
        -LocalDateTime dateCreation
    }

    class Role {
        <<enumeration>>
        FELLAH
        CLIENT
        ADMIN
    }

    Utilisateur ..> Role : role
```

There is no FK between `OtpCode` and `Utilisateur`; the OTP table is keyed only by `telephone`.

### 2.2 Catalogue (Products & Categories)

```mermaid
classDiagram
    direction LR

    class Categorie {
        -Long id
        -String nom
        -String icone
    }

    class Produit {
        -Long id
        -String nom
        -String description
        -BigDecimal prix
        -Unite unite
        -Integer quantiteDisponible
        -StatutProduit statut
        -LocalDateTime dateCreation
        +ajouterPhoto(PhotoProduit)
        +retirerPhoto(PhotoProduit)
    }

    class PhotoProduit {
        -Long id
        -String url
        -Integer ordre
    }

    class Utilisateur

    class Unite {
        <<enumeration>>
    }
    class StatutProduit {
        <<enumeration>>
    }

    Produit "*" --> "1" Categorie : categorie
    Produit "*" --> "1" Utilisateur : fellah
    Produit "1" *-- "*" PhotoProduit : photos
    Produit ..> Unite
    Produit ..> StatutProduit
```

### 2.3 Orders

```mermaid
classDiagram
    direction LR

    class Commande {
        -Long id
        -String numero
        -StatutCommande statut
        -BigDecimal montantTotal
        -String adresseLivraison
        -String villeLivraison
        -LocalDateTime dateCreation
        -LocalDateTime dateAcceptation
        -LocalDateTime dateLivraison
        -String motifRefus
        +ajouterLigne(LigneCommande)
        +retirerLigne(LigneCommande)
    }

    class LigneCommande {
        -Long id
        -Integer quantite
        -BigDecimal prixUnitaire
        -BigDecimal sousTotal
    }

    class Utilisateur
    class Produit

    class StatutCommande {
        <<enumeration>>
    }

    Commande "*" --> "1" Utilisateur : client
    Commande "*" --> "1" Utilisateur : fellah
    Commande "1" *-- "*" LigneCommande : lignes
    LigneCommande "*" --> "1" Produit : produit
    Commande ..> StatutCommande
```

### 2.4 Reviews & Notifications

```mermaid
classDiagram
    direction LR

    class AvisProduit {
        -Long id
        -Integer note
        -String commentaire
        -LocalDateTime dateCreation
    }

    class AvisFellah {
        -Long id
        -Integer note
        -String commentaire
        -LocalDateTime dateCreation
    }

    class Notification {
        -Long id
        -TypeNotif type
        -String message
        -StatutNotif statut
        -LocalDateTime dateEnvoi
    }

    class Utilisateur
    class Produit
    class Commande

    class TypeNotif {
        <<enumeration>>
    }
    class StatutNotif {
        <<enumeration>>
    }

    AvisProduit "*" --> "1" Utilisateur : client
    AvisProduit "*" --> "1" Produit : produit

    AvisFellah "*" --> "1" Utilisateur : client
    AvisFellah "*" --> "1" Utilisateur : fellah

    Notification "*" --> "1" Utilisateur : destinataire
    Notification "*" --> "0..1" Commande : commande
    Notification ..> TypeNotif
    Notification ..> StatutNotif
```

---

## 3. Explanation

### Main domain classes

- **Utilisateur** — the only "actor" entity. A single table backs three roles (`CLIENT`, `FELLAH`, `ADMIN`), distinguished by the `role` enum field. A code comment in [Utilisateur.java](../backend/src/main/java/com/fellah/backend/model/Utilisateur.java) notes that subclassing remains a future option. The same row plays both `client` and `fellah` parts in `Commande`, `Produit`, `AvisProduit`, and `AvisFellah` via different FK columns.
- **Produit** — a product offered by a `Utilisateur` acting as fellah. Carries price, stock (`quantiteDisponible`), unit (`Unite`) and lifecycle status (`StatutProduit`). Owns its photos (composition).
- **Categorie** — flat catalogue taxonomy referenced by every `Produit`.
- **PhotoProduit** — image entity owned by `Produit` (cascade `ALL` + `orphanRemoval`), ordered 0..3 via `ordre`.
- **Commande** — order placed by a client `Utilisateur` against a fellah `Utilisateur`. Tracks lifecycle dates (`dateAcceptation`, `dateLivraison`), shipping address, total, and status (`StatutCommande`).
- **LigneCommande** — order line; composition child of `Commande`, points to a `Produit`. Stores `prixUnitaire` and `sousTotal` so historical orders survive product price changes.
- **Notification** — outbound message to a `destinataire` (`Utilisateur`), optionally tied to a `Commande` (nullable FK, e.g. for OTP notifications).
- **AvisProduit / AvisFellah** — 1–5 star reviews. A unique constraint enforces one review per (client, target) pair on each table.
- **OtpCode** — phone-based one-time password. Not linked to `Utilisateur` by FK — only by phone number — because OTP can be issued before account creation.

### Relationship summary

| Relationship | Type | Source → Target | Notes |
|---|---|---|---|
| `Utilisateur.produits` | aggregation `1..*` | Utilisateur → Produit | mappedBy `fellah`, no cascade |
| `Utilisateur.commandesPassees` | aggregation `1..*` | Utilisateur → Commande | mappedBy `client` |
| `Utilisateur.commandesRecues` | aggregation `1..*` | Utilisateur → Commande | mappedBy `fellah` |
| `Utilisateur.notifications` | composition `1..*` | Utilisateur → Notification | cascade `ALL`, orphanRemoval |
| `Utilisateur.avisProduitsEcrits / avisFellahEcrits / avisRecus` | aggregation `1..*` | Utilisateur → Avis* | reviews authored or received |
| `Produit.fellah` | association `*..1` | Produit → Utilisateur | required FK |
| `Produit.categorie` | association `*..1` | Produit → Categorie | required FK |
| `Produit.photos` | composition `1..*` | Produit → PhotoProduit | cascade `ALL`, orphanRemoval, helper methods sync both sides |
| `Produit.avis` | aggregation `1..*` | Produit → AvisProduit | mappedBy `produit` |
| `Commande.client` / `Commande.fellah` | association `*..1` | Commande → Utilisateur | two distinct FKs to same entity |
| `Commande.lignes` | composition `1..*` | Commande → LigneCommande | cascade `ALL`, orphanRemoval, helper methods |
| `Commande.notifications` | aggregation `1..*` | Commande → Notification | mappedBy `commande` |
| `LigneCommande.produit` | association `*..1` | LigneCommande → Produit | snapshot via stored `prixUnitaire` |
| `Notification.commande` | association `*..0..1` | Notification → Commande | nullable FK |
| `AvisProduit.client / produit`, `AvisFellah.client / fellah` | association `*..1` | Avis* → Utilisateur/Produit | unique constraint per (client, target) |

There is **no inheritance and no interface implementation** in the domain model — the only "is‑a" relations are the JPA `@Entity` mapping itself. All enum usages are modelled as dependencies (`..>`).

### Cross-cutting / non-domain code

The following classes exist but have been intentionally excluded from the diagram because they do not currently affect the domain design:

- [BackendApplication.java](../backend/src/main/java/com/fellah/backend/BackendApplication.java) — Spring Boot entry point.
- [config/JpaAuditingConfig.java](../backend/src/main/java/com/fellah/backend/config/JpaAuditingConfig.java) — enables `@CreatedDate` auditing used by most entities.
- [config/SecurityConfig.java](../backend/src/main/java/com/fellah/backend/config/SecurityConfig.java) — Spring Security wiring.
- [filter/JwtFilter.java](../backend/src/main/java/com/fellah/backend/filter/JwtFilter.java) and [service/JwtService.java](../backend/src/main/java/com/fellah/backend/service/JwtService.java) — **empty class stubs** (no fields, no methods) at the time of writing; they appear to be placeholders for upcoming JWT auth.

### Caveats / things that are unclear from the code alone

- There are **no Spring Data repositories, no DTOs, no controllers, and no service implementations** in the codebase yet. The diagram therefore reflects only the persistence model, not the application layer.
- The `Utilisateur` table mixes three roles in a single table. Whether this will eventually become a JPA inheritance hierarchy (`@Inheritance` / `@MappedSuperclass`) is hinted at in a comment but not implemented.
- `OtpCode` is linked to users only by `telephone` (no FK), so the relationship to `Utilisateur` is implicit and not modelled in the diagram.
- The `gateway`, `dashboard`, and `mobile` directories at the repo root contain no Java sources relevant to this diagram (Flutter / front‑end / infra), so they are not represented.
