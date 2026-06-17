import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../farmer/screens/Product.dart';
import '../services/auth_service.dart';
import '../services/categorie_service.dart';
import '../services/produit_service.dart';
import '../services/panier_service.dart';
import 'product_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  final Function(Produit)? onProduct;
  final Function(int)? onTabChange;
  const ExploreScreen({super.key, this.onProduct, this.onTabChange});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<CategorieDTO> _categories = [];
  List<Produit> _tousLesProduits = [];
  List<Produit> _produitsAffiches = [];
  int _selectedCategorieIndex = 0;
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _userProfile;

  // Icônes par nom de catégorie
  static IconData _iconForCategorie(String nom) {
    switch (nom.toLowerCase()) {
      case 'légumes':
        return Icons.eco;
      case 'fruits':
        return Icons.apple;
      case 'céréales':
        return Icons.grass;
      case 'huiles':
        return Icons.water_drop;
      case 'miel':
        return Icons.hive;
      case 'laitiers':
        return Icons.egg_alt;
      case 'viandes':
        return Icons.set_meal;
      case 'épices':
        return Icons.spa;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchCtrl.addListener(_appliquerFiltrageLocal);
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });
      final results = await Future.wait([
        CategorieService.listerToutes(),
        ProduitService.listerActifs(),
        AuthService.getProfile(),
      ]);
      setState(() {
        _categories = results[0] as List<CategorieDTO>;
        _tousLesProduits = results[1] as List<Produit>;
        _produitsAffiches = _tousLesProduits;
        _userProfile = results[2] as Map<String, dynamic>;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _appliquerFiltrageLocal() {
    final query = _searchCtrl.text.toLowerCase().trim();
    setState(() {
      _produitsAffiches = _tousLesProduits.where((p) {
        final matchSearch = p.nom.toLowerCase().contains(query);
        bool matchCat = true;
        if (_selectedCategorieIndex != 0) {
          final idSelectionne = _categories[_selectedCategorieIndex - 1].id;
          matchCat = p.categorie?.id == idSelectionne;
        }
        return matchSearch && matchCat;
      }).toList();
    });
  }

  void _selectCategorie(int index) {
    setState(() => _selectedCategorieIndex = index);
    _appliquerFiltrageLocal();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF0FDF1),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00450D)),
        ),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF0FDF1),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Color(0xFF00450D)),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00450D),
                ),
                child: const Text(
                  'Réessayer',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final prenom = (_userProfile?['nom'] ?? 'Ami').split(' ').first;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF1),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: const Color(0xFF00450D),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(prenom)),
              SliverToBoxAdapter(child: _buildCategoriesSection()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedCategorieIndex == 0
                            ? 'Produits populaires'
                            : _categories[_selectedCategorieIndex - 1].nom,
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${_produitsAffiches.length} produits',
                        style: const TextStyle(
                          color: Color(0xFF1B6D24),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _produitsAffiches.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 60),
                        child: Center(child: Text('Aucun produit trouvé 🌿')),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => ProductCard(
                            produit: _produitsAffiches[index],
                            onTabChange: widget.onTabChange,
                          ),
                          childCount: _produitsAffiches.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.72,
                            ),
                      ),
                    ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String prenom) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bonjour, $prenom 👋',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: const Color(0xFF131E17),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Produits frais du terroir',
            style: GoogleFonts.workSans(
              fontSize: 12,
              color: const Color(0xFF41493E),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7EB),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF717A6D), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un produit...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        color: Color(0xFF717A6D),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                if (_searchCtrl.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchCtrl.clear();
                      _appliquerFiltrageLocal();
                    },
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFF717A6D),
                      size: 18,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Text(
            'Catégories',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: const Color(0xFF131E17),
            ),
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length + 1, // +1 pour "Tous"
            itemBuilder: (context, index) {
              final isSelected = _selectedCategorieIndex == index;
              final String label = index == 0
                  ? 'Tous'
                  : _categories[index - 1].nom;
              // ✅ Icône spécifique par catégorie
              final IconData icon = index == 0
                  ? Icons.eco_outlined
                  : _iconForCategorie(_categories[index - 1].nom);

              return GestureDetector(
                onTap: () => _selectCategorie(index),
                child: Container(
                  margin: const EdgeInsets.only(right: 24),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF00450D)
                              : const Color(0xFFEAF7EB),
                          shape: BoxShape.circle,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF00450D,
                                    ).withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : [],
                        ),
                        child: Icon(
                          icon,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF1B6D24),
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: GoogleFonts.workSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF00450D)
                              : const Color(0xFF41493E),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── PRODUCT CARD avec ajout instantané ──────────────────
class ProductCard extends StatefulWidget {
  final Produit produit;
  final Function(int)? onTabChange;

  const ProductCard({super.key, required this.produit, this.onTabChange});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isFavorite = false;
  bool _isAdding = false; // ✅ état chargement bouton

  Future<void> _ajouterAuPanier() async {
    if (_isAdding) return;
    setState(() => _isAdding = true);

    try {
      await PanierService.ajouterProduit(
        produitId: widget.produit.id,
        quantite: 1,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text('${widget.produit.nom} ajouté au panier !'),
            ],
          ),
          backgroundColor: const Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          // ✅ Bouton "Voir panier" pour aller directement à l'onglet panier
          action: widget.onTabChange != null
              ? SnackBarAction(
                  label: 'Voir',
                  textColor: const Color(0xFF98EE99),
                  onPressed: () => widget.onTabChange!(1), // index 1 = panier
                )
              : null,
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      final msg =
          e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          'Erreur ajout au panier';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final produit = widget.produit;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(produit: produit),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1B6D24).withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── IMAGE réelle du produit ──
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    child: produit.photos.isNotEmpty
                        ? Image.network(
                            produit.photos.first.url,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            // ✅ Fallback si image cassée
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFE4F1E5),
                              child: const Center(
                                child: Text(
                                  '🌿',
                                  style: TextStyle(fontSize: 36),
                                ),
                              ),
                            ),
                            loadingBuilder: (_, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: const Color(0xFFE4F1E5),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF1B5E20),
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                          )
                        : Container(
                            color: const Color(0xFFE4F1E5),
                            child: const Center(
                              child: Text('🌿', style: TextStyle(fontSize: 36)),
                            ),
                          ),
                  ),
                  // Bouton favori
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _isFavorite = !_isFavorite),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: _isFavorite ? Colors.red : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── INFOS + bouton Ajouter ──
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      produit.nom,
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: const Color(0xFF131E17),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Par ${produit.fellah?.nom ?? "Inconnu"}',
                      style: GoogleFonts.workSans(
                        fontSize: 11,
                        color: const Color(0xFF717A6D),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${produit.prix.toStringAsFixed(2)} DH',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: const Color(0xFF00450D),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // ✅ Bouton avec état de chargement
                        GestureDetector(
                          onTap: _ajouterAuPanier,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _isAdding
                                  ? const Color(0xFF1B5E20)
                                  : Colors.transparent,
                              border: Border.all(
                                color: const Color(0xFF1B6D24),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _isAdding
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Ajouter',
                                    style: GoogleFonts.workSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF1B6D24),
                                    ),
                                  ),
                          ),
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
    );
  }
}
