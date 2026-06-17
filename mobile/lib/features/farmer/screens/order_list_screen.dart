import 'package:flutter/material.dart';
import 'package:mobile/core/models/model.dart';
import 'package:mobile/core/models/order_status.dart';
import 'package:mobile/core/services/api_service.dart';
import 'package:mobile/core/theme/app_theme2.dart';
import 'package:mobile/core/router/app_router.dart';
import '../../../../shared/widgets/bottom_nav_bar.dart';
import '../../../../shared/widgets/top_app_bar.dart';
import '../../../../features/farmer/widgets/order_card.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  String _selectedStatus = 'Tous';

  final _statusFilters = [
    'Tous',
    'En attente',
    'Acceptée',
    'Livrée',
    'Annulée',
  ];

  List<OrderModel> _orders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      _orders = await ApiService.instance.fetchOrders();
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<OrderModel> get _filtered {
    if (_selectedStatus == 'Tous') return _orders;
    final filter = _orderStatusForLabel(_selectedStatus);
    return _orders.where((o) => o.statusEnum == filter).toList();
  }

  OrderStatus _orderStatusForLabel(String label) {
    switch (label) {
      case 'En attente':
        return OrderStatus.enAttente;
      case 'Acceptée':
        return OrderStatus.acceptee;
      case 'Livrée':
        return OrderStatus.livree;
      case 'Annulée':
        return OrderStatus.annulee;
      default:
        return OrderStatus.enAttente;
    }
  }

  Color _filterColor(String filter) {
    switch (filter) {
      case 'En attente':
        return AppColors.tertiary;
      case 'Acceptée':
        return AppColors.secondary;
      case 'Livrée':
        return AppColors.primaryContainer;
      case 'Annulée':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 12),
          Text(
            _error ?? 'Erreur de chargement',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _loadOrders,
            child: const Text(
              'Réessayer',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const FellahTopAppBar(),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _error != null
                ? _buildError()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new,
                                  size: 16,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Text(
                              'Commandes',
                              style: TextStyle(
                                fontFamily: 'Montserrat',
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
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

                      // ── Filter chips
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: _statusFilters.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final s = _statusFilters[i];
                            final isActive = s == _selectedStatus;
                            final color = _filterColor(s);
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () =>
                                    setState(() => _selectedStatus = s),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? color
                                        : AppColors.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    s,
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
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── List
                      Expanded(
                        child: _filtered.isEmpty
                            ? const Center(
                                child: Text(
                                  'Aucune commande',
                                  style: TextStyle(
                                    fontFamily: 'WorkSans',
                                    fontSize: 14,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  4,
                                  24,
                                  24,
                                ),
                                itemCount: _filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, i) {
                                  final order = _filtered[i];
                                  return Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () => Navigator.pushNamed(
                                        context,
                                        AppRouter.orderDetail,
                                        arguments: order.toJson(),
                                      ),
                                      child: OrderCard(
                                        orderId: order.id,
                                        clientName: order.clientName,
                                        articleCount: order.articleCount,
                                        totalAmount: order.total,
                                        status: order.statusEnum,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: FellahBottomNavBar(
        activeTab: NavTab.tableau,
        onTabSelected: (tab) => navigateFellahTab(context, tab),
      ),
    );
  }
}
