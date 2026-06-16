# FELLah Backend API Contract

Base URL for local WiFi development:

```text
http://<LOCAL_WIFI_IP>:8080
```

Demo credentials seeded by startup and `POST /api/debug/seed`:

| Role | Email | Password |
| --- | --- | --- |
| ADMIN | `admin1@fellaha.com` | `password123` |
| ADMIN | `admin2@fellaha.com` | `password123` |
| CLIENT | `client@fellaha.com` | `password123` |
| FELLAH | `fellah@fellaha.com` | `password123` |

## Auth

| Endpoint | Method | Body | Response | Required role |
| --- | --- | --- | --- | --- |
| `/api/auth/login` | POST | `{ "email": "...", "password": "..." }` | ADMIN: `{ accessToken, refreshToken, tokenType, expiresIn, user }`; CLIENT/FELLAH: `{ token, userId, email, nom, telephone, role, message }` | Public |
| `/api/auth/register` | POST | `{ "email": "...", "telephone": "+212612345678", "nom": "...", "password": "...", "role": "CLIENT" \| "FELLAH" }` | `{ token, userId, email, nom, telephone, role, message }` | Public |
| `/api/auth/refresh` | POST | `{ "refreshToken": "..." }` | `{ accessToken, tokenType, expiresIn }` | Public |
| `/api/auth/me` | GET | none | `{ id, fullName, email, role, jobTitle, avatarUrl, permissions }` | ADMIN |
| `/api/auth/profile` | GET | none | `{ id, email, telephone, nom, role, localisation, description, photoUrl, actif, dateCreation }` | CLIENT/FELLAH/ADMIN |
| `/api/auth/profile` | PUT | `{ "nom"?: "...", "localisation"?: "...", "description"?: "...", "photoUrl"?: "..." }` | Updated profile fields | CLIENT/FELLAH/ADMIN |
| `/api/auth/change-password` | POST | `{ "oldPassword": "...", "newPassword": "..." }` | status message | CLIENT/FELLAH/ADMIN |
| `/api/auth/logout` | POST | none | status message | CLIENT/FELLAH/ADMIN |

## Health And Debug

| Endpoint | Method | Body | Response | Required role |
| --- | --- | --- | --- | --- |
| `/api/health` | GET | none | `{ service, timestamp, status }` | Public |
| `/api/debug/seed` | POST | none | Seeded account/category/product/order summary | Public dev only |
| `/api/debug/me` | GET | none | `{ authenticated, userId, email, role, timestamp }` | CLIENT/FELLAH/ADMIN |

## Catalog

| Endpoint | Method | Body | Response | Required role |
| --- | --- | --- | --- | --- |
| `/api/v1/categories` | GET | none | list of categories | Authenticated |
| `/api/v1/categories/{id}` | GET | none | category | Authenticated |
| `/api/v1/categories` | POST | `{ "nom": "...", "icone": "..." }` | created category | Authenticated |
| `/api/v1/categories/{id}` | PUT | `{ "nom": "...", "icone": "..." }` | updated category | Authenticated |
| `/api/v1/categories/{id}` | DELETE | none | no body | Authenticated |
| `/api/v1/produits` | GET | query: `page`, `size` | paginated products | CLIENT/FELLAH/ADMIN |
| `/api/v1/produits/recherche` | GET | query: `nom`, `categorieId`, `prixMin`, `prixMax`, `localisation`, `page`, `size` | paginated active products | CLIENT/FELLAH/ADMIN |
| `/api/v1/produits/{id}` | GET | none | product detail | CLIENT/FELLAH/ADMIN |
| `/api/v1/produits` | POST | `{ "nom": "...", "description": "...", "prix": 18.00, "unite": "KG", "quantiteDisponible": 10, "categorieId": 1 }` | created product | FELLAH/ADMIN |
| `/api/v1/produits/{id}` | PUT | same as product create | updated product | FELLAH/ADMIN |
| `/api/v1/produits/{id}/statut` | PATCH | status parameter/body depending controller call | updated product | FELLAH/ADMIN |
| `/api/v1/produits/{id}` | DELETE | none | no body | FELLAH/ADMIN |
| `/api/v1/produits/mes-produits` | GET | query: `page`, `size` | current fellah products | FELLAH/ADMIN |

## Cart And Orders

| Endpoint | Method | Body | Response | Required role |
| --- | --- | --- | --- | --- |
| `/api/v1/client/panier` | GET | none | current client cart | CLIENT/ADMIN |
| `/api/v1/client/panier/ajouter` | POST | `{ "produitId": 1, "quantite": 2 }` | updated cart | CLIENT/ADMIN |
| `/api/v1/client/panier/produits/{produitId}/quantite` | PATCH | `{ "quantite": 3 }` | updated cart | CLIENT/ADMIN |
| `/api/v1/client/panier/produits/{produitId}` | DELETE | none | updated cart | CLIENT/ADMIN |
| `/api/v1/client/panier/vider` | DELETE | none | empty cart | CLIENT/ADMIN |
| `/api/v1/commandes` | POST | `{ "adresseLivraison": "...", "villeLivraison": "..." }` | created order from cart | CLIENT/ADMIN |
| `/api/v1/commandes/mes-commandes` | GET | query: `page`, `size` | client orders | CLIENT/ADMIN |
| `/api/v1/commandes/recues` | GET | query: `page`, `size` | fellah received orders | FELLAH/ADMIN |
| `/api/v1/commandes/{id}` | GET | none | order detail | CLIENT/FELLAH/ADMIN |
| `/api/v1/commandes/{id}/annuler` | PATCH | none | updated order | CLIENT/ADMIN |
| `/api/v1/commandes/{id}/accepter` | PATCH | none | updated order | FELLAH/ADMIN |
| `/api/v1/commandes/{id}/refuser` | PATCH | `{ "motif": "..." }` | updated order | FELLAH/ADMIN |
| `/api/v1/commandes/{id}/expedier` | PATCH | none | updated order | FELLAH/ADMIN |
| `/api/v1/commandes/{id}/livrer` | PATCH | none | updated order | FELLAH/ADMIN |

## Admin Dashboard

| Endpoint | Method | Body | Response | Required role |
| --- | --- | --- | --- | --- |
| `/api/admin/dashboard/overview` | GET | none | KPI summary | ADMIN |
| `/api/admin/dashboard/orders-by-day` | GET | query: `range=7d\|30d` | chart series | ADMIN |
| `/api/admin/dashboard/registrations-by-week` | GET | query: `range=30d` | chart series | ADMIN |
| `/api/admin/dashboard/recent-orders` | GET | query: `limit` | recent orders | ADMIN |
| `/api/admin/dashboard/notifications` | GET | none | notifications | ADMIN |
| `/api/admin/users` | GET | query: `page`, `size`, `search`, `status` | paginated users | ADMIN |
| `/api/admin/users/{id}` | GET | none | user detail | ADMIN |
| `/api/admin/users/{id}/status` | PATCH | `{ "status": "ACTIVE" \| "SUSPENDED", "reason"?: "..." }` | updated status | ADMIN |
| `/api/admin/products` | GET | query filters | paginated products | ADMIN |
| `/api/admin/products` | POST | admin product body | created product | ADMIN |
| `/api/admin/products/{id}` | PUT | admin product body | updated product | ADMIN |
| `/api/admin/products/{id}/status` | PATCH | `{ "status": "ACTIVE" \| "SUSPENDED" \| "OUT_OF_STOCK" }` | updated status | ADMIN |
| `/api/admin/orders` | GET | query filters | paginated orders | ADMIN |
| `/api/admin/orders/stats` | GET | none | order stats | ADMIN |
| `/api/admin/orders/{id}` | GET | none | order detail | ADMIN |
| `/api/admin/orders/{id}/status` | PATCH | `{ "status": "PENDING" \| "CONFIRMED" \| "CANCELLED" \| "DELIVERED" }` | updated order | ADMIN |
| `/api/admin/categories` | GET | none | categories | ADMIN |
| `/api/admin/categories` | POST | `{ "name": "...", "icon": "..." }` | created category | ADMIN |
| `/api/admin/categories/{id}` | PUT | `{ "name": "...", "icon": "..." }` | updated category | ADMIN |
| `/api/admin/categories/{id}` | DELETE | none | no body | ADMIN |
| `/api/admin/reports` | GET | query filters | paginated reports | ADMIN |
| `/api/admin/reports/{id}/status` | PATCH | `{ "status": "...", "adminNote"?: "..." }` | updated report | ADMIN |
| `/api/admin/logs` | GET | query filters | logs | ADMIN |
| `/api/admin/search` | GET | query: `q`, `page`, `limit` | search results | ADMIN |

## Immediate Contract Risks

- Dashboard admin DTOs use English statuses, while backend domain enums are French. Keep adapter code in backend admin services.
- Mobile auth must accept both `{ token }` and `{ accessToken }` because admin and mobile login responses differ by role.
- Mobile must always run with `--dart-define=API_BASE_URL=http://<LOCAL_WIFI_IP>:8080`; `localhost` is wrong on a physical phone.
- `POST /api/debug/seed` is public for local demo speed and should be disabled or protected before production.
