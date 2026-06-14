// lib/features/client/screens/product_detail_screen.dart
/*
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


import '../../farmer/screens/Product.dart';
import '../models/commande_model.dart';

import 'cart_manager.dart';

class ProductDetailScreen extends StatefulWidget {
  final Produit produit;

  const ProductDetailScreen({super.key, required this.produit});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int quantity = 1;
  int _currentImageIndex = 0;

  // ── Design System Colors ──
  static const Color primary                 = Color(0xFF00450D);
  static const Color primaryContainer        = Color(0xFF1B5E20);
  static const Color secondary               = Color(0xFF1B6D24);
  static const Color secondaryContainer      = Color(0xFFA0F399);
  static const Color onSecondaryContainer    = Color(0xFF217128);
  static const Color onSecondaryFixedVariant = Color(0xFF005312);
  static const Color surfaceContainerLowest  = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow     = Color(0xFFEAF7EB);
  static const Color surfaceContainerHighest = Color(0xFFD9E6DA);
  static const Color onSurface              = Color(0xFF131E17);
  static const Color onSurfaceVariant       = Color(0xFF41493E);
  static const Color onTertiaryContainer    = Color(0xFFFFB751);

  // ── Note moyenne du fellah depuis MockData.avisFellahs ──
  String _noteFellah(int? fellahId) {
    if (fellahId == null) return '—';
    final avis = MockData.avisFellahs
        .where((a) => a.fellah?.id == fellahId)
        .toList();
    if (avis.isEmpty) return '—';
    final total = avis.fold<int>(0, (sum, a) => sum + a.note);
    return (total / avis.length).toStringAsFixed(1);
  }

  // ── Temps depuis la dateCreation du produit (utilisée comme proxy récolte) ──
  String _tempsDepuisRecolte(DateTime dateCreation) {
    final diff = DateTime.now().difference(dateCreation);
    if (diff.inMinutes < 60) return "${diff.inMinutes} minutes environ";
    if (diff.inHours < 24)   return "${diff.inHours} heures environ";
    return "${diff.inDays} jours environ";
  }

  @override
  Widget build(BuildContext context) {
    final Produit produit = widget.produit;
    final fellah = produit.fellah;

    return Scaffold(
      backgroundColor: surfaceContainerLowest,
      body: Stack(
        children: [

          // ── SCROLLABLE CONTENT ──
          SingleChildScrollView(
            child: Column(
              children: [

                // ── HERO IMAGE (353px) ──
                Stack(
                  children: [
                    SizedBox(
                      height: 353,
                      width: double.infinity,
                      child: produit.photos.isNotEmpty
                          ? PageView.builder(
                        itemCount: produit.photos.length,
                        onPageChanged: (i) =>
                            setState(() => _currentImageIndex = i),
                        itemBuilder: (context, i) => Image.network(
                          produit.photos[i].url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                        ),
                      )
                          : _imagePlaceholder(),
                    ),

                    // Dots carousel
                    if (produit.photos.length > 1)
                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            produit.photos.length,
                                (i) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width:  i == _currentImageIndex ? 10 : 8,
                              height: i == _currentImageIndex ? 10 : 8,
                              decoration: BoxDecoration(
                                color: i == _currentImageIndex
                                    ? onTertiaryContainer
                                    : Colors.white.withOpacity(0.6),
                                shape: BoxShape.circle,
                                boxShadow: i == _currentImageIndex
                                    ? [const BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 2)]
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // ── CONTENT CARD ──
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: surfaceContainerLowest,
                      borderRadius: BorderRadius.only(
                        topLeft:  Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // ── NOM PRODUIT ──
                        Text(
                          produit.nom,
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF212121),
                            height: 1.3,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── INFOS FELLAH ──
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: surfaceContainerHighest,
                              backgroundImage: fellah?.photoUrl != null
                                  ? NetworkImage(fellah!.photoUrl!)
                                  : null,
                              child: fellah?.photoUrl == null
                                  ? const Icon(Icons.person,
                                  color: Colors.grey, size: 16)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Nom + étoile + note depuis MockData.avisFellahs
                                  Row(
                                    children: [
                                      Text(
                                        fellah?.nom ?? 'Fellah inconnu',
                                        style: GoogleFonts.openSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF212121),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.star_rounded,
                                          color: Color(0xFFFDD835), size: 16),
                                      const SizedBox(width: 2),
                                      Text(
                                        _noteFellah(fellah?.id),
                                        style: GoogleFonts.openSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF212121),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Localisation
                                  if (fellah?.localisation != null)
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on,
                                            size: 14,
                                            color: Color(0xFF616161)),
                                        const SizedBox(width: 4),
                                        Text(
                                          fellah!.localisation!,
                                          style: const TextStyle(
                                              color: Color(0xFF616161),
                                              fontSize: 12),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // ── PRIX + STOCK + STATUT ──
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        "${produit.prix.toStringAsFixed(2)} DH",
                                        style: GoogleFonts.montserrat(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: primaryContainer,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "/${produit.unite.name.toLowerCase()}",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: secondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Quantité disponible : ${produit.quantiteDisponible} ${produit.unite.name.toLowerCase()}",
                                    style: const TextStyle(
                                        color: Color(0xFF616161),
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _statutColor(produit.statut),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _statutLabel(produit.statut),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── DESCRIPTION ──
                        Text(
                          'Description',
                          style: GoogleFonts.openSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          produit.description ?? 'Aucune description disponible.',
                          style: const TextStyle(
                            color: Color(0xFF424242),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── INDICATEUR FRAÎCHEUR ──
                        // Utilise dateCreation comme proxy de la date de récolte
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: secondaryContainer.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: const Border(
                              left: BorderSide(color: secondary, width: 4),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.eco, color: secondary, size: 24),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'RÉCOLTÉ IL Y A',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                      color: onSecondaryFixedVariant,
                                    ),
                                  ),
                                  Text(
                                    _tempsDepuisRecolte(produit.dateCreation),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: onSecondaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── DIVIDER ──
                        const Divider(color: surfaceContainerHighest, thickness: 1),

                        const SizedBox(height: 24),

                        // ── SÉLECTEUR QUANTITÉ + TOTAL ──
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                _quantityBtn(Icons.remove, () {
                                  setState(() {
                                    if (quantity > 1) quantity--;
                                  });
                                }),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Text(
                                    "$quantity ${produit.unite.name.toLowerCase()}",
                                    style: GoogleFonts.openSans(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: onSurface,
                                    ),
                                  ),
                                ),
                                _quantityBtn(Icons.add, () {
                                  setState(() {
                                    if (quantity < produit.quantiteDisponible) {
                                      quantity++;
                                    }
                                  });
                                }),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'TOTAL',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: onSurfaceVariant,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  "${(produit.prix * quantity).toStringAsFixed(2)} DH",
                                  style: GoogleFonts.montserrat(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── TOP NAV BAR (fixe, transparent) ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _navBtn(Icons.arrow_back, () => Navigator.pop(context)),
                    _navBtn(Icons.share, () {}),
                  ],
                ),
              ),
            ),
          ),

          // ── BOTTOM ACTION BAR (fixe) ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 24,
                    offset: const Offset(0, -4),
                  ),
                ],
                border: const Border(
                  top: BorderSide(color: surfaceContainerHighest, width: 1),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                16, 16, 16,
                16 + MediaQuery.of(context).padding.bottom,
              ),
              child: SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: produit.statut == StatutProduit.EPUISE
                      ? null
                      : () {
                    CartManager.add(produit, quantity);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${produit.nom} ajouté au panier !"),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart,
                      color: Colors.white, size: 20),
                  label: Text(
                    produit.statut == StatutProduit.EPUISE
                        ? 'Produit épuisé'
                        : 'Ajouter au panier',
                    style: GoogleFonts.openSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: produit.statut == StatutProduit.EPUISE
                        ? Colors.grey
                        : primaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    shadowColor: primaryContainer.withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──

  Widget _imagePlaceholder() => Container(
    color: const Color(0xFFF0F4F0),
    child: const Center(
      child: Text('🌿', style: TextStyle(fontSize: 60)),
    ),
  );

  Widget _navBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    ),
  );

  Widget _quantityBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: secondary, width: 2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: secondary),
    ),
  );

  String _statutLabel(StatutProduit statut) {
    switch (statut) {
      case StatutProduit.ACTIF:    return 'DISPONIBLE';
      case StatutProduit.EPUISE:   return 'ÉPUISÉ';
      case StatutProduit.SUSPENDU: return 'SUSPENDU';
    }
  }

  Color _statutColor(StatutProduit statut) {
    switch (statut) {
      case StatutProduit.ACTIF:    return const Color(0xFF4CAF50);
      case StatutProduit.EPUISE:   return Colors.red;
      case StatutProduit.SUSPENDU: return Colors.orange;
    }
  }
}*/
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
  static const Color primary                 = Color(0xFF00450D);
  static const Color primaryContainer        = Color(0xFF1B5E20);
  static const Color secondary               = Color(0xFF1B6D24);
  static const Color secondaryContainer      = Color(0xFFA0F399);
  static const Color onSecondaryContainer    = Color(0xFF217128);
  static const Color onSecondaryFixedVariant = Color(0xFF005312);
  static const Color surfaceContainerLowest  = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow     = Color(0xFFEAF7EB);
  static const Color surfaceContainerHighest = Color(0xFFD9E6DA);
  static const Color onSurface              = Color(0xFF131E17);
  static const Color onSurfaceVariant       = Color(0xFF41493E);
  static const Color onTertiaryContainer    = Color(0xFFFFB751);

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
    if (diff.inHours < 24)   return "${diff.inHours} h";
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
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(produit.nom, style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold)),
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
          Positioned(top: 40, left: 20, child: _navBtn(Icons.arrow_back, () => Navigator.pop(context))),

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
          : Container(color: Colors.grey[200], child: const Icon(Icons.eco, size: 50, color: primary)),
    );
  }

  Widget _buildFellahInfo(dynamic fellah) {
    return Row(
      children: [
        CircleAvatar(radius: 18, backgroundColor: surfaceContainerHighest, child: const Icon(Icons.person, size: 18)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fellah?.nom ?? 'Fellah', style: const TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 14),
                Text(" ${_noteLabel()}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            )
          ],
        )
      ],
    );
  }

  Widget _buildPriceCard(Produit p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("${p.prix.toStringAsFixed(2)} DH / ${p.unite.name}",
              style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: primaryContainer)),
          _badgeStatut(p.statut),
        ],
      ),
    );
  }

  Widget _buildDescription(Produit p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        Text(p.description ?? "Pas de description.", style: const TextStyle(color: Colors.grey, height: 1.5)),
      ],
    );
  }

  Widget _buildQuantitySelector(Produit p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _quantityCircleBtn(Icons.remove, () => setState(() { if(quantity > 1) quantity--; })),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 15), child: Text("$quantity", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            _quantityCircleBtn(Icons.add, () => setState(() { if(quantity < p.quantiteDisponible) quantity++; })),
          ],
        ),
        Text("Total: ${(p.prix * quantity).toStringAsFixed(2)} DH", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: primary)),
      ],
    );
  }

  Widget _buildBottomAction(Produit p) {
    bool isStock = p.statut == StatutProduit.ACTIF && p.quantiteDisponible > 0;

    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey[200]!))),
        child: SizedBox(
          height: 55,
          child: ElevatedButton(
            onPressed: (isStock && !_addingToCart) ? _ajouterAuPanier : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryContainer,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _addingToCart
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(isStock ? "PASSER COMMANDE" : "RUPTURE DE STOCK",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
          ),
        ),
      ),
    );
  }

  Widget _badgeStatut(StatutProduit s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: s == StatutProduit.ACTIF ? Colors.green : Colors.red, borderRadius: BorderRadius.circular(20)),
      child: Text(s.name, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) => IconButton(
    onPressed: onTap, icon: Icon(icon, color: Colors.black), style: IconButton.styleFrom(backgroundColor: Colors.white),
  );

  Widget _quantityCircleBtn(IconData icon, VoidCallback onTap) => IconButton(
    onPressed: onTap, icon: Icon(icon, size: 20), style: IconButton.styleFrom(side: const BorderSide(color: primary)),
  );
}
