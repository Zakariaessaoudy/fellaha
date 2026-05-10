import 'package:flutter/material.dart';
import '../../../core/models/model.dart';
//import '../../../core/services/farmer_service.dart';
import '../../../core/router/app_router.dart';
import 'package:mobile/core/theme/app_theme2.dart';
import '../../../../shared/widgets/bottom_nav_bar.dart';
import '../../../../shared/widgets/top_app_bar.dart';

class MyProductsScreen extends StatefulWidget {
  const MyProductsScreen({super.key});

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen> {
  List<ProductModel> _products = [];
  List<ProductModel> _filtered = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'Tous';

  final List<String> _categories = [
    'Tous', 'Légumes', 'Fruits', 'Céréales', 'Huiles', 'Produits laitiers',
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // ── API ────────────────────────────────────────────────────────────────────
  Future<void> _loadProducts() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      // final products = await FarmerService.getMyProducts();
      // setState(() { _products = products; _applyFilter(); _isLoading = false; });

      // Mock
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _products = _mockProducts();
        _applyFilter();
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final confirm = await _showDeleteDialog(product.name);
    if (!confirm) return;

    setState(() => _products.remove(product));
    _applyFilter();
    try {
      // await FarmerService.deleteProduct(product.id);
    } catch (e) {
      setState(() { _products.add(product); _applyFilter(); });
      _showSnack('Erreur lors de la suppression');
    }
  }
  void _applyFilter() {
    setState(() {
      _filtered = _selectedCategory == 'Tous'
          ? List.from(_products)
          : _products.where((p) => p.category == _selectedCategory).toList();
    });
  }
  // ── Dialogs ────────────────────────────────────────────────────────────────
  Future<bool> _showDeleteDialog(String name) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: AppColors.surfaceContainerLowest,
            title: const Text(
              'Supprimer le produit',
              style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface),
            ),
            content: Text(
              'Voulez-vous vraiment supprimer "$name" ?',
              style: const TextStyle(
                  fontFamily: 'WorkSans', color: AppColors.onSurfaceVariant),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler',
                    style: TextStyle(color: AppColors.onSurfaceVariant)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Supprimer',
                    style: TextStyle(
                        color: AppColors.error, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg), backgroundColor: AppColors.primaryContainer),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const FellahTopAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? _buildError()
              : _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.pushNamed(context, AppRouter.addProduct)
                .then((_) => _loadProducts()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Ajouter',
          style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.w700,
              color: Colors.white),
        ),
      ),
      bottomNavigationBar: FellahBottomNavBar(
        activeTab: NavTab.tableau,
        onTabSelected: (tab) {
          if (tab == NavTab.tableau) return;
          // navigation vers autres tabs si besoin
        },
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Row(
            children: [
              const Text(
                'Mes Produits',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_filtered.length}',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Category filter chips
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final isActive = cat == _selectedCategory;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedCategory = cat);
                  _applyFilter();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary
                        : AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: isActive
                          ? Colors.white
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // ── Product list
        Expanded(
          child: _filtered.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadProducts,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 120),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _ProductCard(
                      product: _filtered[i],
                      onDelete: () => _deleteProduct(_filtered[i]),
                      onEdit: () => Navigator.pushNamed(
                              context, AppRouter.addProduct)
                          .then((_) => _loadProducts()),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.inventory_2_outlined,
                size: 36, color: AppColors.outlineVariant),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun produit dans cette catégorie',
            style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          const Text(
            'Appuyez sur + Ajouter pour publier votre récolte',
            style: TextStyle(
                fontFamily: 'WorkSans',
                fontSize: 12,
                color: AppColors.outline),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 12),
          Text(_error!,
              style: const TextStyle(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _loadProducts,
            child: const Text('Réessayer',
                style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  // ── Mock data ──────────────────────────────────────────────────────────────
  List<ProductModel> _mockProducts() => [
        ProductModel(
          id: '1', name: 'Tomates Rondes', category: 'Légumes',
          price: 4.50, unit: 'kg', quantity: 150,
          harvestDate: DateTime.now().subtract(const Duration(days: 2)),
          description: 'Tomates fraîches de qualité supérieure.',
          isActive: true,
        ),
        ProductModel(
          id: '2', name: "Miel d'Argan", category: 'Huiles',
          price: 120.00, unit: 'unité', quantity: 30,
          harvestDate: DateTime.now().subtract(const Duration(days: 10)),
          description: 'Miel naturel 100% pur.',
          isActive: true,
        ),
        ProductModel(
          id: '3', name: 'Carottes Bio', category: 'Légumes',
          price: 3.00, unit: 'kg', quantity: 80,
          harvestDate: DateTime.now().subtract(const Duration(days: 1)),
          description: 'Carottes biologiques cultivées sans pesticides.',
          isActive: false,
        ),
        ProductModel(
          id: '4', name: 'Blé Dur', category: 'Céréales',
          price: 2.20, unit: 'kg', quantity: 500,
          harvestDate: DateTime.now().subtract(const Duration(days: 30)),
          description: 'Blé dur de qualité mouture.',
          isActive: true,
        ),
        ProductModel(
          id: '5', name: 'Fromage de Chèvre', category: 'Produits laitiers',
          price: 35.00, unit: 'unité', quantity: 20,
          harvestDate: DateTime.now().subtract(const Duration(days: 3)),
          description: 'Fromage artisanal de chèvre.',
          isActive: true,
        ),
      ];
}

// ── Product Card ───────────────────────────────────────────────────────────────
class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _ProductCard({
    required this.product,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Image placeholder
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 70,
                    height: 70,
                    color: AppColors.surfaceContainerHigh,
                    child: product.imageUrl != null
                        ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                        : Center(
                            child: Icon(
                              _categoryIcon(product.category),
                              color: AppColors.secondary,
                              size: 30,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 14),

                // ── Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.name,
                              style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          // Active / Inactive badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: product.isActive
                                  ? AppColors.secondaryContainer
                                  : AppColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              product.isActive ? 'Actif' : 'Inactif',
                              style: TextStyle(
                                fontFamily: 'WorkSans',
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                                color: product.isActive
                                    ? AppColors.onSecondaryContainer
                                    : AppColors.outline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Category chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.tertiaryFixed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          product.category.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'WorkSans',
                            fontWeight: FontWeight.w700,
                            fontSize: 9,
                            letterSpacing: 0.8,
                            color: AppColors.onTertiaryFixed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Text(
                            '${product.price.toStringAsFixed(2)} DH',
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            ' / ${product.unit}',
                            style: const TextStyle(
                              fontFamily: 'WorkSans',
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Footer row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                // Stock
                const Icon(Icons.inventory_2_outlined,
                    size: 14, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  'Stock: ${product.quantity} ${product.unit}',
                  style: const TextStyle(
                    fontFamily: 'WorkSans',
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),

                // Harvest date
                if (product.harvestDate != null) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.eco_outlined,
                      size: 14, color: AppColors.secondary),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(product.harvestDate!),
                    style: const TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],

                const Spacer(),

                // Edit button
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.edit_outlined,
                        size: 16, color: AppColors.secondary),
                  ),
                ),
                const SizedBox(width: 8),

                // Delete button
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete_outline,
                        size: 16, color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Légumes': return Icons.eco;
      case 'Fruits': return Icons.apple;
      case 'Céréales': return Icons.grass;
      case 'Huiles': return Icons.water_drop_outlined;
      case 'Produits laitiers': return Icons.egg_alt_outlined;
      default: return Icons.inventory_2_outlined;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}