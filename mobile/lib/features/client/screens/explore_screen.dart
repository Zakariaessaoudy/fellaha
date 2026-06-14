
/*
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../farmer/screens/Product.dart';
import '../models/mock_data.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  final Function(Produit)? onProduct;
  final Function(int)? onTabChange;
  const ExploreScreen({super.key,this.onProduct,this.onTabChange,});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  int _selectedCategorieIndex = 0;
  List<Produit> _produitsFiltres = [];

  // Catégories avec icônes Material
  final List<Map<String, dynamic>> _categories = [
    {'nom': 'Tous',      'icon': Icons.eco_outlined},
    {'nom': 'Légumes',   'icon': Icons.eco},
    {'nom': 'Fruits',    'icon': Icons.local_florist},
    {'nom': 'Céréales',  'icon': Icons.grass},
    {'nom': 'Huiles',    'icon': Icons.water_drop},
    {'nom': 'Miel',      'icon': Icons.hive},
  ];

  @override
  void initState() {
    super.initState();
    _produitsFiltres = MockData.produits;
    _searchCtrl.addListener(_filterProduits);
  }

  void _filterProduits() {
    final query = _searchCtrl.text.toLowerCase();
    setState(() {
      _produitsFiltres = MockData.produits.where((p) {
        final matchSearch = p.nom.toLowerCase().contains(query);
        final matchCat = _selectedCategorieIndex == 0 ||
            p.categorie?.nom == _categories[_selectedCategorieIndex]['nom'];
        return matchSearch && matchCat;
      }).toList();
    });
  }

  void _selectCategorie(int index) {
    setState(() => _selectedCategorieIndex = index);
    _filterProduits();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF1),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── HEADER ──
            SliverToBoxAdapter(child: _buildHeader()),

            // ── CATEGORIES ──
            SliverToBoxAdapter(child: _buildCategories()),

            // ── TITRE PRODUITS ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Produits populaires',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: const Color(0xFF131E17),
                      ),
                    ),
                    Text(
                      'Voir tout >',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1B6D24),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── GRILLE PRODUITS ──
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                      (context, index) => ProductCard(
                    produit: _produitsFiltres[index],
                  ),
                  childCount: _produitsFiltres.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.72,
                ),
              ),
            ),

            // ── BANNER SAISONNIER ──
            SliverToBoxAdapter(child: _buildSeasonBanner()),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  // ── HEADER : salutation + search ──
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, ${MockData.clientTest.nom.split(' ').first} 👋',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: const Color(0xFF131E17),
                    ),
                  ),
                  Text(
                    'Produits frais du terroir',
                    style: GoogleFonts.workSans(
                      fontSize: 12,
                      color: const Color(0xFF41493E),
                    ),
                  ),
                ],
              ),
              // Cloche notif
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: Color(0xFF00450D),
                      size: 26,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB957),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFF0FDF1), width: 2),
                      ),
                      child: Center(
                        child: Text(
                          '${MockData.notifications.length}',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF533400),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Barre de recherche
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7EB),
              borderRadius: BorderRadius.circular(999),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.search,
                    color: Color(0xFF717A6D), size: 22),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── CATEGORIES horizontales ──
  Widget _buildCategories() {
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
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final isSelected = _selectedCategorieIndex == index;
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
                              color: const Color(0xFF00450D)
                                  .withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ]
                              : [],
                        ),
                        child: Icon(
                          _categories[index]['icon'] as IconData,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF1B6D24),
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _categories[index]['nom'] as String,
                        style: GoogleFonts.workSans(
                          fontSize: 12,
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

  // ── BANNER saisonnier ──
  Widget _buildSeasonBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Image de fond
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Image.network(
                'https://images.unsplash.com/photo-1506484381205-f7945653044d?w=800',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF1B5E20),
                ),
              ),
            ),
            // Gradient overlay
            Container(
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00450D).withOpacity(0.85),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Texte
            Positioned(
              left: 20,
              top: 0,
              bottom: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB957),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'SAISON AUTOMNE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF533400),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Récolte fraîche du jour',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 180,
                    child: Text(
                      'Directement des fermes de Meknès à votre table.',
                      style: GoogleFonts.workSans(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── PRODUCT CARD ──────────────────────────────────────
class ProductCard extends StatefulWidget {
  final Produit produit;

  const ProductCard({super.key, required this.produit});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isFavorite = false;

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
          border: Border.all(
            color: const Color(0xFF1B6D24).withOpacity(0.1),
          ),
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
            // ── IMAGE + favoris ──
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
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFE4F1E5),
                        child: const Center(
                          child: Text('🌿',
                              style: TextStyle(fontSize: 36)),
                        ),
                      ),
                    )
                        : Container(
                      color: const Color(0xFFE4F1E5),
                      child: const Center(
                        child:
                        Text('🌿', style: TextStyle(fontSize: 36)),
                      ),
                    ),
                  ),
                  // Bouton favori
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _isFavorite = !_isFavorite),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 16,
                          color: _isFavorite
                              ? Colors.red
                              : Colors.grey.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── INFOS ──
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Nom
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

                    // Fellah + localisation
                    Text(
                      'Par ${produit.fellah?.nom ?? "Inconnu"}'
                          '${produit.fellah?.localisation != null ? ", ${produit.fellah!.localisation}" : ""}',
                      style: GoogleFonts.workSans(
                        fontSize: 11,
                        color: const Color(0xFF717A6D),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Note mock
                    Row(
                      children: [
                        const Icon(Icons.star,
                            size: 13, color: Color(0xFFFFB957)),
                        const SizedBox(width: 3),
                        Text(
                          '4.5',
                          style: GoogleFonts.workSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF131E17),
                          ),
                        ),
                      ],
                    ),

                    // Prix + bouton Ajouter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${produit.prix.toStringAsFixed(2)} DH/${produit.unite.name.toLowerCase()}',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: const Color(0xFF00450D),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // CartManager.add(produit, 1);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${produit.nom} ajouté !'),
                                backgroundColor: const Color(0xFF1B5E20),
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: const Color(0xFF1B6D24)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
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

// ── BOTTOM NAV BAR ────────────────────────────────────
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.home,         'label': 'ACCUEIL'},
      {'icon': Icons.search,       'label': 'EXPLORER'},
      {'icon': Icons.shopping_cart,'label': 'PANIER'},
      {'icon': Icons.receipt_long, 'label': 'COMMANDES'},
      {'icon': Icons.person,       'label': 'PROFIL'},
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF1B5E20),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x2600450D),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = currentIndex == index;
          return GestureDetector(
            onTap: () => onTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF00450D)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    items[index]['icon'] as IconData,
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withOpacity(0.55),
                    size: 24,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[index]['label'] as String,
                    style: GoogleFonts.plusJakartaSans(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withOpacity(0.55),
                      fontSize: 9,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
// lib/features/client/screens/explore_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


import '../../farmer/screens/Product.dart';

import '../services/auth_service.dart';
import '../services/categorie_service.dart';
import '../services/produit_service.dart';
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

  // ── State API ──
  List<CategorieDTO> _categories = [];
  List<Produit> _produits = [];
  int _selectedCategorieIndex = 0; // 0 = "Tous"
  bool _loading = true;
  bool _loadingProduits = false;
  String? _error;
  Map<String, dynamic>? _userProfile;
  int _notifCount = 0;

  // Icônes locales par nom de catégorie (fallback)
  static IconData _iconForCategorie(String nom) {
    switch (nom.toLowerCase()) {
      case 'légumes':  return Icons.eco;
      case 'fruits':   return Icons.local_florist;
      case 'céréales': return Icons.grass;
      case 'huiles':   return Icons.water_drop;
      case 'miel':     return Icons.hive;
      default:         return Icons.category_outlined;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchCtrl.addListener(_onSearchChanged);
  }

  Future<void> _loadData() async {
    try {
      setState(() { _loading = true; _error = null; });

      final results = await Future.wait([
        CategorieService.listerToutes(),
        ProduitService.listerActifs(),
        AuthService.getProfile(),
      ]);

      setState(() {
        _categories = results[0] as List<CategorieDTO>;
        _produits   = results[1] as List<Produit>;
        _userProfile = results[2] as Map<String, dynamic>;
        _loading    = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _onSearchChanged() {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty && _selectedCategorieIndex == 0) {
      _loadProduits();
    } else {
      _rechercher(query);
    }
  }

  Future<void> _loadProduits() async {
    try {
      setState(() => _loadingProduits = true);
      final produits = await ProduitService.listerActifs();
      setState(() { _produits = produits; _loadingProduits = false; });
    } catch (e) {
      setState(() => _loadingProduits = false);
    }
  }

  Future<void> _selectCategorie(int index) async {
    setState(() {
      _selectedCategorieIndex = index;
      _loadingProduits = true;
    });

    try {
      List<Produit> produits;

      if (index == 0) {
        // "Tous"
        final query = _searchCtrl.text.trim();
        produits = query.isEmpty
            ? await ProduitService.listerActifs()
            : await ProduitService.rechercher(nom: query);
      } else {
        final categorie = _categories[index - 1]; // -1 car index 0 = "Tous"
        produits = _searchCtrl.text.trim().isEmpty
            ? await ProduitService.parCategorie(categorieId: categorie.id)
            : await ProduitService.rechercher(
          nom: _searchCtrl.text.trim(),
          categorieId: categorie.id,
        );
      }

      setState(() { _produits = produits; _loadingProduits = false; });
    } catch (e) {
      setState(() => _loadingProduits = false);
    }
  }

  Future<void> _rechercher(String query) async {
    try {
      setState(() => _loadingProduits = true);

      final categorieId = _selectedCategorieIndex == 0
          ? null
          : _categories[_selectedCategorieIndex - 1].id;

      final produits = await ProduitService.rechercher(
        nom: query,
        categorieId: categorieId,
      );

      setState(() { _produits = produits; _loadingProduits = false; });
    } catch (e) {
      setState(() => _loadingProduits = false);
    }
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
              Text('Erreur de chargement',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _loadData,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00450D)),
                child: const Text('Réessayer',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF1),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: const Color(0xFF00450D),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildCategories()),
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
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: const Color(0xFF131E17),
                        ),
                      ),
                      Text(
                        '${_produits.length} produit(s)',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1B6D24),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── GRILLE ou loader ──
              if (_loadingProduits)
                const SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF00450D)),
                    ),
                  ),
                )
              else if (_produits.isEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🌿',
                              style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 8),
                          Text('Aucun produit trouvé',
                              style: GoogleFonts.workSans(
                                color: const Color(0xFF717A6D),
                                fontSize: 14,
                              )),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                          ProductCard(produit: _produits[index]),
                      childCount: _produits.length,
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

              SliverToBoxAdapter(child: _buildSeasonBanner()),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
      ),
    );
  }

  // ── HEADER ───────────────────────────────────────
  Widget _buildHeader() {
    final nom = _userProfile?['nom'] as String? ?? '';
    final prenom = nom.split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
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
                  Text(
                    'Produits frais du terroir',
                    style: GoogleFonts.workSans(
                      fontSize: 12,
                      color: const Color(0xFF41493E),
                    ),
                  ),
                ],
              ),
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: Color(0xFF00450D),
                      size: 26,
                    ),
                  ),
                  if (_notifCount > 0)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB957),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFFF0FDF1), width: 2),
                        ),
                        child: Center(
                          child: Text(
                            '$_notifCount',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF533400),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7EB),
              borderRadius: BorderRadius.circular(999),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.search,
                    color: Color(0xFF717A6D), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un produit...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                          color: Color(0xFF717A6D), fontSize: 14),
                    ),
                  ),
                ),
                if (_searchCtrl.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchCtrl.clear();
                      _selectCategorie(_selectedCategorieIndex);
                    },
                    child: const Icon(Icons.close,
                        color: Color(0xFF717A6D), size: 18),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── CATEGORIES depuis API ─────────────────────────
  Widget _buildCategories() {
    // Prepend "Tous"
    final items = [
      {'nom': 'Tous', 'icon': Icons.eco_outlined},
      ..._categories.map((c) => {
        'nom': c.nom,
        'icon': _iconForCategorie(c.nom),
      }),
    ];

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
            itemCount: items.length,
            itemBuilder: (context, index) {
              final isSelected = _selectedCategorieIndex == index;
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
                              color: const Color(0xFF00450D)
                                  .withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ]
                              : [],
                        ),
                        child: Icon(
                          items[index]['icon'] as IconData,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF1B6D24),
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        items[index]['nom'] as String,
                        style: GoogleFonts.workSans(
                          fontSize: 12,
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

  // ── BANNER ───────────────────────────────────────
  Widget _buildSeasonBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Image.network(
                'https://images.unsplash.com/photo-1506484381205-f7945653044d?w=800',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(color: const Color(0xFF1B5E20)),
              ),
            ),
            Container(
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00450D).withOpacity(0.85),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              top: 0,
              bottom: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB957),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'SAISON AUTOMNE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF533400),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Récolte fraîche du jour',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 180,
                    child: Text(
                      'Directement des fermes de Meknès à votre table.',
                      style: GoogleFonts.workSans(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class ProductCard extends StatefulWidget {
  final Produit produit;

  const ProductCard({super.key, required this.produit});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isFavorite = false;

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
          border: Border.all(
            color: const Color(0xFF1B6D24).withOpacity(0.1),
          ),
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
            // ── IMAGE + favoris ──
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
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFE4F1E5),
                        child: const Center(
                          child: Text('🌿',
                              style: TextStyle(fontSize: 36)),
                        ),
                      ),
                    )
                        : Container(
                      color: const Color(0xFFE4F1E5),
                      child: const Center(
                        child:
                        Text('🌿', style: TextStyle(fontSize: 36)),
                      ),
                    ),
                  ),
                  // Bouton favori
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _isFavorite = !_isFavorite),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 16,
                          color: _isFavorite
                              ? Colors.red
                              : Colors.grey.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── INFOS ──
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Nom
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

                    // Fellah + localisation
                    Text(
                      'Par ${produit.fellah?.nom ?? "Inconnu"}'
                          '${produit.fellah?.localisation != null ? ", ${produit.fellah!.localisation}" : ""}',
                      style: GoogleFonts.workSans(
                        fontSize: 11,
                        color: const Color(0xFF717A6D),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Note mock
                    Row(
                      children: [
                        const Icon(Icons.star,
                            size: 13, color: Color(0xFFFFB957)),
                        const SizedBox(width: 3),
                        Text(
                          '4.5',
                          style: GoogleFonts.workSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF131E17),
                          ),
                        ),
                      ],
                    ),

                    // Prix + bouton Ajouter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${produit.prix.toStringAsFixed(2)} DH/${produit.unite.name.toLowerCase()}',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: const Color(0xFF00450D),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // CartManager.add(produit, 1);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${produit.nom} ajouté !'),
                                backgroundColor: const Color(0xFF1B5E20),
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: const Color(0xFF1B6D24)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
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
}*/
/*
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../farmer/screens/Product.dart';
import '../services/produit_service.dart';
import 'product_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  final Function(int)? onTabChange;
  const ExploreScreen({super.key, this.onTabChange});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Produit> _produits = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProduits();
  }

  // ✅ Appel au service API
  Future<void> _fetchProduits() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await ProduitService.listerActifs();
      setState(() {
        _produits = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = "Impossible de charger les produits.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF1),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchProduits,
          child: CustomScrollView(
            slivers: [
              // Header avec barre de recherche
              SliverToBoxAdapter(child: _buildHeader()),

              // État de chargement ou Erreur
              if (_isLoading)
                const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
              else if (_errorMessage != null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(_errorMessage!),
                        ElevatedButton(onPressed: _fetchProduits, child: const Text("Réessayer"))
                      ],
                    ),
                  ),
                )
              else
              // Grille des produits
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, index) => ProductCard(produit: _produits[index]),
                      childCount: _produits.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FELLah', style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF1B5E20))),
          const SizedBox(height: 16),
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Rechercher un produit...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Produit produit;
  const ProductCard({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(produit: produit))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                child: produit.photos.isNotEmpty
                    ? Image.network(produit.photos.first.url, fit: BoxFit.cover, width: double.infinity)
                    : Container(color: Colors.grey[200], child: const Icon(Icons.image_not_supported)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(produit.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("${produit.prix} DH / ${produit.unite.name}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}*//*
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../farmer/screens/Product.dart'; // Import de votre modèle Produit fourni
import '../services/auth_service.dart';
import '../services/categorie_service.dart';
import '../services/produit_service.dart';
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

  // ── Données ──
  List<CategorieDTO> _categories = [];
  List<Produit> _tousLesProduits = [];
  List<Produit> _produitsAffiches = [];

  int _selectedCategorieIndex = 0; // 0 = "Tous"
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _userProfile;

  @override
  void initState() {
    super.initState();
    _loadData();
    // Activation de la recherche en temps réel (votre ancienne logique réactivée)
    _searchCtrl.addListener(_appliquerFiltrageLocal);
  }

  Future<void> _loadData() async {
    try {
      setState(() { _loading = true; _error = null; });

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
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  // ── LOGIQUE DE FILTRAGE RÉACTIVÉE ──
  void _appliquerFiltrageLocal() {
    final query = _searchCtrl.text.toLowerCase().trim();

    setState(() {
      _produitsAffiches = _tousLesProduits.where((p) {
        // 1. Recherche par nom
        final bool matchSearch = p.nom.toLowerCase().contains(query);

        // 2. Recherche par catégorie (Correction du getter categorie.id)
        bool matchCat = true;
        if (_selectedCategorieIndex != 0) {
          final idSelectionne = _categories[_selectedCategorieIndex - 1].id;
          // Accès via p.categorie?.id car categorieId n'existe pas en direct
          matchCat = (p.categorie?.id == idSelectionne);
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
        body: Center(child: CircularProgressIndicator(color: Color(0xFF00450D))),
      );
    }

    final String prenom = (_userProfile?['nom'] ?? "Ami").split(' ').first;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF1),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: const Color(0xFF00450D),
          child: CustomScrollView(
            slivers: [
              // Header avec barre de recherche
              SliverToBoxAdapter(child: _buildHeader(prenom)),

              // Section Catégories
              SliverToBoxAdapter(child: _buildCategoriesSection()),

              // Titre dynamique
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
                        style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text('${_produitsAffiches.length} produits',
                          style: const TextStyle(color: Color(0xFF1B6D24), fontSize: 13)),
                    ],
                  ),
                ),
              ),

              // Grille des produits
              _produitsAffiches.isEmpty
                  ? const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: Text("Aucun produit trouvé 🌿")),
                ),
              )
                  : SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) => ProductCard(produit: _produitsAffiches[index]),
                    childCount: _produitsAffiches.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.75,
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

  Widget _buildHeader(String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bonjour, $name 👋',
              style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
                color: const Color(0xFFEAF7EB),
                borderRadius: BorderRadius.circular(15)
            ),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Rechercher un produit...',
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Color(0xFF717A6D)),
              ),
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
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Text('Catégories',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: _categories.length + 1,
            itemBuilder: (context, index) {
              final isSelected = _selectedCategorieIndex == index;
              final String label = index == 0 ? "Tous" : _categories[index - 1].nom;

              return GestureDetector(
                onTap: () => _selectCategorie(index),
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF00450D) : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF00450D).withOpacity(0.1)),
                        ),
                        child: Icon(
                          index == 0 ? Icons.grid_view : Icons.eco,
                          color: isSelected ? Colors.white : const Color(0xFF00450D),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? const Color(0xFF00450D) : Colors.grey
                          )),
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
class ProductCard extends StatelessWidget {
  final Produit produit;
  const ProductCard({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => ProductDetailScreen(produit: produit))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 10)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15)),
                child: produit.photos.isNotEmpty
                    ? Image.network(produit.photos.first.url, fit: BoxFit.cover,
                    width: double.infinity)
                    : Container(color: Colors.grey[200],
                    child: const Icon(Icons.image_not_supported)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(produit.nom,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("${produit.prix} DH / ${produit.unite.name}",
                      style: const TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }}*/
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
      case 'légumes':   return Icons.eco;
      case 'fruits':    return Icons.apple;
      case 'céréales':  return Icons.grass;
      case 'huiles':    return Icons.water_drop;
      case 'miel':      return Icons.hive;
      case 'laitiers':  return Icons.egg_alt;
      case 'viandes':   return Icons.set_meal;
      case 'épices':    return Icons.spa;
      default:          return Icons.category_outlined;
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
      setState(() { _loading = true; _error = null; });
      final results = await Future.wait([
        CategorieService.listerToutes(),
        ProduitService.listerActifs(),
        AuthService.getProfile(),
      ]);
      setState(() {
        _categories       = results[0] as List<CategorieDTO>;
        _tousLesProduits  = results[1] as List<Produit>;
        _produitsAffiches = _tousLesProduits;
        _userProfile      = results[2] as Map<String, dynamic>;
        _loading          = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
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
        body: Center(child: CircularProgressIndicator(color: Color(0xFF00450D))),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF0FDF1),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off, size: 48, color: Color(0xFF00450D)),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadData,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00450D)),
              child: const Text('Réessayer', style: TextStyle(color: Colors.white)),
            ),
          ]),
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
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text('${_produitsAffiches.length} produits',
                          style: const TextStyle(
                              color: Color(0xFF1B6D24), fontSize: 13)),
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
          Text('Bonjour, $prenom 👋',
              style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: const Color(0xFF131E17))),
          const SizedBox(height: 4),
          Text('Produits frais du terroir',
              style: GoogleFonts.workSans(
                  fontSize: 12, color: const Color(0xFF41493E))),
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
                      hintStyle:
                      TextStyle(color: Color(0xFF717A6D), fontSize: 14),
                    ),
                  ),
                ),
                if (_searchCtrl.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchCtrl.clear();
                      _appliquerFiltrageLocal();
                    },
                    child: const Icon(Icons.close,
                        color: Color(0xFF717A6D), size: 18),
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
          child: Text('Catégories',
              style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: const Color(0xFF131E17))),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length + 1, // +1 pour "Tous"
            itemBuilder: (context, index) {
              final isSelected = _selectedCategorieIndex == index;
              final String label =
              index == 0 ? 'Tous' : _categories[index - 1].nom;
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
                              ? [BoxShadow(
                              color: const Color(0xFF00450D).withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4))]
                              : [],
                        ),
                        child: Icon(icon,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF1B6D24),
                            size: 24),
                      ),
                      const SizedBox(height: 6),
                      Text(label,
                          style: GoogleFonts.workSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? const Color(0xFF00450D)
                                  : const Color(0xFF41493E))),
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
          content: Row(children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text('${widget.produit.nom} ajouté au panier !'),
          ]),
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
      final msg = e.response?.data?['message']
          ?? e.response?.data?['error']
          ?? 'Erreur ajout au panier';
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
            builder: (_) => ProductDetailScreen(produit: produit)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border:
          Border.all(color: const Color(0xFF1B6D24).withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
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
                            child: Text('🌿',
                                style: TextStyle(fontSize: 36))),
                      ),
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: const Color(0xFFE4F1E5),
                          child: const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF1B5E20),
                                strokeWidth: 2),
                          ),
                        );
                      },
                    )
                        : Container(
                      color: const Color(0xFFE4F1E5),
                      child: const Center(
                          child: Text('🌿',
                              style: TextStyle(fontSize: 36))),
                    ),
                  ),
                  // Bouton favori
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _isFavorite = !_isFavorite),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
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
                          color: const Color(0xFF131E17)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Par ${produit.fellah?.nom ?? "Inconnu"}',
                      style: GoogleFonts.workSans(
                          fontSize: 11, color: const Color(0xFF717A6D)),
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
                                color: const Color(0xFF00450D)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // ✅ Bouton avec état de chargement
                        GestureDetector(
                          onTap: _ajouterAuPanier,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: _isAdding
                                  ? const Color(0xFF1B5E20)
                                  : Colors.transparent,
                              border: Border.all(
                                  color: const Color(0xFF1B6D24)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _isAdding
                                ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2),
                            )
                                : Text(
                              'Ajouter',
                              style: GoogleFonts.workSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1B6D24)),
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