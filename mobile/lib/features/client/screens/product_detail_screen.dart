// lib/features/client/screens/product_detail_screen.dart
// lib/features/client/services/avis_service.dart

// lib/features/client/screens/product_detail_screen.dart
// lib/features/client/screens/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../farmer/screens/Product.dart';
import '../models/commande_model.dart';
import '../services/panier_service.dart';
import '../services/avis_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Produit produit;

  const ProductDetailScreen({super.key, required this.produit});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;
  int _currentImageIndex = 0;
  bool _addingToCart = false;

  // ── Note fellah depuis API ──
  double? _noteFellah;
  bool _loadingNote = true;

  // ── Design System Colors ──
  static const Color primary = Color(0xFF00450D);
  static const Color primaryContainer = Color(0xFF1B5E20);
  static const Color secondary = Color(0xFF1B6D24);
  static const Color secondaryContainer = Color(0xFFA0F399);
  static const Color onSecondaryContainer = Color(0xFF217128);
  static const Color onSecondaryFixedVariant = Color(0xFF005312);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEAF7EB);
  static const Color surfaceContainerHighest = Color(0xFFD9E6DA);
  static const Color onSurface = Color(0xFF131E17);
  static const Color onSurfaceVariant = Color(0xFF41493E);
  static const Color onTertiaryContainer = Color(0xFFFFB751);

  @override
  void initState() {
    super.initState();
    _loadNoteFellah();
  }

  Future<void> _loadNoteFellah() async {
    final fellahId = widget.produit.fellah?.id;
    if (fellahId == null) {
      setState(() => _loadingNote = false);
      return;
    }
    try {
      final note = await AvisService.getNoteMoyenneFellah(fellahId);
      setState(() {
        _noteFellah = note;
        _loadingNote = false;
      });
    } catch (_) {
      setState(() => _loadingNote = false);
    }
  }

  String _noteLabel() {
    if (_loadingNote) return '...';
    if (_noteFellah == null) return '—';
    return _noteFellah!.toStringAsFixed(1);
  }

  String _tempsDepuisRecolte(DateTime dateCreation) {
    final diff = DateTime.now().difference(dateCreation);
    if (diff.inMinutes < 60) return "${diff.inMinutes} min";
    if (diff.inHours < 24) return "${diff.inHours} h";
    return "${diff.inDays} j";
  }

  // ── ACTION : AJOUTER AU PANIER (API) ──
  Future<void> _ajouterAuPanier() async {
    setState(() => _addingToCart = true);
    try {
      await PanierService.ajouterProduit(
        produitId: widget.produit.id,
        quantite: quantity,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${widget.produit.nom} ajouté au panier !"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de l'ajout au panier"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _addingToCart = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final produit = widget.produit;
    final fellah = produit.fellah;

    return Scaffold(
      backgroundColor: surfaceContainerLowest,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                _buildHeroImage(produit),
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: surfaceContainerLowest,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          produit.nom,
                          style: GoogleFonts.montserrat(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFellahInfo(fellah),
                        const SizedBox(height: 24),
                        _buildPriceCard(produit),
                        const SizedBox(height: 24),
                        _buildDescription(produit),
                        const SizedBox(height: 32),
                        _buildQuantitySelector(produit),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bouton flottant arrière
          Positioned(
            top: 40,
            left: 20,
            child: _navBtn(Icons.arrow_back, () => Navigator.pop(context)),
          ),

          // ── BARRE D'ACTION BAS ──
          _buildBottomAction(produit),
        ],
      ),
    );
  }

  Widget _buildHeroImage(Produit p) {
    return SizedBox(
      height: 350,
      width: double.infinity,
      child: p.photos.isNotEmpty
          ? Image.network(p.photos.first.url, fit: BoxFit.cover)
          : Container(
              color: Colors.grey[200],
              child: const Icon(Icons.eco, size: 50, color: primary),
            ),
    );
  }

  Widget _buildFellahInfo(dynamic fellah) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: surfaceContainerHighest,
          child: const Icon(Icons.person, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fellah?.nom ?? 'Fellah',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 14),
                Text(
                  " ${_noteLabel()}",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceCard(Produit p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "${p.prix.toStringAsFixed(2)} DH / ${p.unite.name}",
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryContainer,
            ),
          ),
          _badgeStatut(p.statut),
        ],
      ),
    );
  }

  Widget _buildDescription(Produit p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Description",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          p.description ?? "Pas de description.",
          style: const TextStyle(color: Colors.grey, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector(Produit p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _quantityCircleBtn(
              Icons.remove,
              () => setState(() {
                if (quantity > 1) quantity--;
              }),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "$quantity",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _quantityCircleBtn(
              Icons.add,
              () => setState(() {
                if (quantity < p.quantiteDisponible) quantity++;
              }),
            ),
          ],
        ),
        Text(
          "Total: ${(p.prix * quantity).toStringAsFixed(2)} DH",
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: primary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomAction(Produit p) {
    bool isStock = p.statut == StatutProduit.ACTIF && p.quantiteDisponible > 0;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey[200]!)),
        ),
        child: SizedBox(
          height: 55,
          child: ElevatedButton(
            onPressed: (isStock && !_addingToCart) ? _ajouterAuPanier : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _addingToCart
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    isStock ? "PASSER COMMANDE" : "RUPTURE DE STOCK",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _badgeStatut(StatutProduit s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: s == StatutProduit.ACTIF ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        s.name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) => IconButton(
    onPressed: onTap,
    icon: Icon(icon, color: Colors.black),
    style: IconButton.styleFrom(backgroundColor: Colors.white),
  );

  Widget _quantityCircleBtn(IconData icon, VoidCallback onTap) => IconButton(
    onPressed: onTap,
    icon: Icon(icon, size: 20),
    style: IconButton.styleFrom(side: const BorderSide(color: primary)),
  );
}
