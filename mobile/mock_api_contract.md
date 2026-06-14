# Contrat de Mock API pour le frontend mobile

## Objectif
Ce document décrit les mocks API que le frontend Flutter utilise aujourd'hui. Il sert de base au backend pour fournir les mêmes endpoints et les mêmes formes de données.

## Configuration actuelle
- `mobile/lib/main.dart` initialise le service mock :
  - `ApiService.instance = MockApiService();`
- Les écrans consultent ensuite `ApiService.instance` pour charger les données.
- Cela signifie que le frontend est déjà prêt à recevoir une implémentation backend en remplaçant simplement `MockApiService`.

## Services mock utilisés

### 1. `fetchDashboardStats()`
- Usage : écran `FarmerDashboardScreen`
- Données attendues : statistiques rapides (commandes, produits, note)

Exemple de réponse :
```json
{
  "today_orders": 5,
  "active_products": 23,
  "average_rating": 4.8
}
```

### 2. `fetchOrders()`
- Usage : écrans `OrdersListScreen` et `FarmerDashboardScreen`
- Données attendues : liste des commandes récentes

Exemple de réponse :
```json
[
  {
    "id": "CMD-20260414-0012",
    "client_name": "Fatima Zahra E.",
    "article_count": 3,
    "total": 85.0,
    "status": "pending",
    "created_at": "2026-04-14T12:34:56.000Z"
  },
  {
    "id": "CMD-20260414-0008",
    "client_name": "Omar Benjelloun",
    "article_count": 5,
    "total": 240.0,
    "status": "accepted",
    "created_at": "2026-04-14T11:05:30.000Z"
  }
]
```

Statuts supportés par le frontend :
- `pending` → `En attente`
- `accepted` → `Acceptée`
- `delivered` → `Livrée`
- `cancelled` → `Annulée`

### 3. `fetchMyProducts()`
- Usage : écran `MyProductsScreen`
- Données attendues : liste de produits du fermier

Exemple de réponse :
```json
[
  {
    "id": "1",
    "name": "Tomates Rondes",
    "category": "Légumes",
    "price": 4.5,
    "unit": "kg",
    "quantity": 150,
    "harvest_date": "2026-05-16T00:00:00.000Z",
    "description": "Tomates fraîches de qualité supérieure.",
    "image_url": null,
    "is_active": true
  }
]
```

### 4. `fetchCart()`
- Usage : écran panier, badge panier
- Données attendues : panier avec items et frais de livraison

Exemple de réponse :
```json
{
  "items": [
    {
      "id": "1",
      "product_id": "p1",
      "product_name": "Carottes Bio",
      "farmer_name": "Ferme Dar Benjelloun",
      "price": 6.0,
      "unit": "kg",
      "quantity": 2,
      "image_url": null
    }
  ],
  "delivery_fee": 0
}
```

## Comment tester le frontend

### 1. Vérifier le bon démarrage de l'app
```bash
cd mobile
flutter pub get
flutter run
```

### 2. Tester les écrans critiques
- `Dashboard` : vérifier les stats et la zone "Commandes récentes"
- `Commandes` : vérifier la liste, les filtres et l’ouverture d’un détail de commande
- `Mes produits` : vérifier le chargement et l’affichage des produits
- `Panier` : vérifier le badge et les données du panier si l’écran existe

### 3. Vérifier les mocks
- Le service mock est défini dans `mobile/lib/core/services/mock_api_service.dart`
- Si les écrans affichent bien les données sans erreur, la structure des mocks est bonne
- Pour tester des formats alternatifs, faites évoluer `MockApiService` et assurez-vous que les écrans continuent de fonctionner

### 4. Valider le code Flutter
```bash
cd mobile
flutter analyze --no-pub
```

## Ce qu’il faut fournir à l’équipe backend
- Le contrat des endpoints ci-dessus
- Les noms / types de champs JSON utilisés par le frontend
- Les statuts supportés (`pending`, `accepted`, `delivered`, `cancelled`)
- L’emplacement du service mock et le fait qu’il est déjà utilisé dans `main.dart`

## Astuce pratique
Si vous voulez simuler une erreur backend, préférez modifier `MockApiService` pour renvoyer une exception temporaire et vérifier que l’UI gère bien le cas d’erreur.
