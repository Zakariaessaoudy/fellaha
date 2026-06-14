
import '../../farmer/screens/Product.dart';

class CartItem {
  final Produit produit;
  int quantite;

  CartItem({
    required this.produit,
    this.quantite = 1,
  });

  // Getters directs depuis produit — plus besoin de champs séparés
  String get id        => produit.id.toString() ?? '';
  String get nom       => produit.nom;
  String get fellah    => produit.fellah?.nom ?? 'Inconnu';
  double get prix      => produit.prix;
  String get image     => produit.photos.isNotEmpty
      ? produit.photos.first.url
      : '';
  String get unite     => produit.unite.name.toLowerCase();
  double get sousTotal => produit.prix * quantite;
}