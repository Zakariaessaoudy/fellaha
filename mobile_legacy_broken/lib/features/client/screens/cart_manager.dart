import '../../farmer/screens/Product.dart';


class CartManager {
  // Liste globale partagée par toute l'application
  static List<Map<String, dynamic>> items = [];

  static void add(Produit produit, int quantite) {
    // On vérifie si le produit est déjà là pour augmenter la quantité au lieu de dupliquer
    int index = items.indexWhere((item) => item['produit'].id == produit.id);

    if (index != -1) {
      items[index]['quantite'] += quantite;
    } else {
      items.add({
        'produit': produit,
        'quantite': quantite,
      });
    }
  }

  static double getTotal() {
    return items.fold(0, (sum, item) => sum + (item['produit'].prix * item['quantite']));
  }
}