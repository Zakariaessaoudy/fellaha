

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