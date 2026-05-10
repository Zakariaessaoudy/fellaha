import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme2.dart';
import '../../../../shared/widgets/bottom_nav_bar.dart';
import '../../../../shared/widgets/top_app_bar.dart';
import '../../../../features/farmer/widgets/stat_card.dart';
import '../../../../features/farmer/widgets/order_card.dart';
import '../../../../features/farmer/widgets/harvest_insight_card.dart';
import 'package:mobile/core/router/app_router.dart';


class FarmerDashboardScreen extends StatefulWidget {
  const FarmerDashboardScreen({super.key});
  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}
 
class _FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  NavTab _activeTab = NavTab.tableau;
 
  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'CMD-20260414-0012',
      'client': 'Fatima Zahra E.',
      'articles': 3,
      'total': 85.00,
      'status': OrderStatus.enAttente,
    },
    {
      'id': 'CMD-20260414-0008',
      'client': 'Omar Benjelloun',
      'articles': 5,
      'total': 240.00,
      'status': OrderStatus.acceptee,
    },
    {
      'id': 'CMD-20260413-0941',
      'client': 'Driss Ait Ahmed',
      'articles': 2,
      'total': 45.50,
      'status': OrderStatus.acceptee,
    },
  ];
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const FellahTopAppBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroBanner(),
                  _buildQuickStats(),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildQuickActions(),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildRecentOrders(),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: HarvestInsightCard(
                      tag: 'Conseil récolte',
                      title: 'Optimisez vos ventes\nde tomates cerises.',
                      description: 'La demande est en hausse de 15% à Agadir cette semaine.',
                    ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: FellahBottomNavBar(
        activeTab: _activeTab,
        onTabSelected: (tab) {
          setState(() => _activeTab = tab);
          switch (tab) {
            case NavTab.marche:
              break;
            case NavTab.panier:
              Navigator.pushNamed(context, AppRouter.cart);
              break;
            case NavTab.tableau:
              break;
            case NavTab.profil:
              Navigator.pushNamed(context, AppRouter.voirProfile);
              break;
          }
        },
      ),
    );
  }
 
  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bonjour, Mohamed 🌱',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Souss-Massa, Agadir',
            style: TextStyle(
              fontFamily: 'WorkSans',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xCCF0FDF1),
            ),
          ),
        ],
      ),
    );
  }
 
  Widget _buildQuickStats() {
    return Transform.translate(
      offset: const Offset(0, -28),
      child: SizedBox(
        height: 100,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            StatCard(value: '5', label: "Commandes\naujourd'hui"),
            const SizedBox(width: 12),
            StatCard(value: '23', label: 'Produits\nactifs'),
            const SizedBox(width: 12),
            StatCard(
              value: '4.8',
              label: 'Note\nmoyenne',
              valueTrailing: const Icon(
                Icons.star_rounded,
                color: AppColors.tertiaryFixedDim,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _buildQuickActions() {
    return Row(
      children: [
        // ── Ajouter un produit
        Expanded(
          child: Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pushNamed(context, AppRouter.addProduct),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 22),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ajouter un produit',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // ── Voir mes produits
        Expanded(
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pushNamed(context, AppRouter.myProducts),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.secondary, width: 2),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.secondary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Voir mes produits',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
 
  Widget _buildRecentOrders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Commandes récentes',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppColors.primary,
              ),
            ),
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRouter.ordersList),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'Voir tout',
                  style: TextStyle(
                    fontFamily: 'WorkSans',
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: _orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = _orders[index];
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRouter.orderDetail,
                  arguments: order,
                ),
                child: OrderCard(
                  orderId: order['id'],
                  clientName: order['client'],
                  articleCount: order['articles'],
                  totalAmount: order['total'],
                  status: order['status'],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
 