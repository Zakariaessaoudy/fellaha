import 'package:flutter/material.dart';
import 'package:mobile/core/models/order_status.dart';
import 'package:mobile/core/theme/app_theme2.dart';
import '../../../../shared/widgets/bottom_nav_bar.dart';
import '../../../../shared/widgets/top_app_bar.dart';
import '../../client/services/commande_service.dart';

class OrderDetailScreen extends StatefulWidget {
  final dynamic order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late OrderStatus _currentStatus;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = OrderStatusHelpers.fromApi('${widget.order['status']}');
  }

  Future<void> _updateStatus(OrderStatus newStatus) async {
    setState(() => _isUpdating = true);
    try {
      final orderId = int.tryParse('${widget.order['id']}');
      if (orderId == null) {
        throw Exception('Identifiant commande invalide');
      }

      if (newStatus == OrderStatus.acceptee) {
        await CommandeService.accepter(orderId);
      } else if (newStatus == OrderStatus.livree) {
        if (_currentStatus == OrderStatus.acceptee) {
          await CommandeService.expedier(orderId);
        }
        await CommandeService.livrer(orderId);
      } else if (newStatus == OrderStatus.annulee) {
        await CommandeService.refuser(orderId, 'Refusé par le fellah');
      }

      setState(() {
        _currentStatus = newStatus;
        _isUpdating = false;
      });
      _showSnack(_statusActionLabel(newStatus));
    } catch (e) {
      setState(() => _isUpdating = false);
      _showSnack('Erreur mise à jour: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.primaryContainer,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _statusActionLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.acceptee:
        return 'Commande acceptée ✓';
      case OrderStatus.livree:
        return 'Commande marquée livrée ✓';
      case OrderStatus.annulee:
        return 'Commande annulée';
      default:
        return 'Statut mis à jour';
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const FellahTopAppBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Back + titre
                  Row(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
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
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order['id']}',
                              style: const TextStyle(
                                fontFamily: 'Montserrat',
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              '${order['articles'] ?? order['article_count'] ?? 0} articles',
                              style: const TextStyle(
                                fontFamily: 'WorkSans',
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StatusBadge(status: _currentStatus),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Timeline
                  _buildTimeline(),
                  const SizedBox(height: 24),

                  // ── Résumé commande
                  _buildSection(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Résumé de la commande',
                    child: _buildOrderSummary(order),
                  ),
                  const SizedBox(height: 16),

                  // ── Prix total
                  _buildPriceSummary(order),
                  const SizedBox(height: 24),

                  // ── Boutons d'action
                  if (_currentStatus != OrderStatus.livree &&
                      _currentStatus != OrderStatus.annulee)
                    _buildActionButtons(),
                ],
              ),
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

  // ── Timeline ───────────────────────────────────────────────────────────────
  Widget _buildTimeline() {
    final steps = [
      {
        'label': 'Reçue',
        'icon': Icons.inbox_outlined,
        'status': OrderStatus.enAttente,
      },
      {
        'label': 'Acceptée',
        'icon': Icons.check_circle_outline,
        'status': OrderStatus.acceptee,
      },
      {
        'label': 'Livrée',
        'icon': Icons.local_shipping_outlined,
        'status': OrderStatus.livree,
      },
    ];

    final order = [
      OrderStatus.enAttente,
      OrderStatus.acceptee,
      OrderStatus.livree,
    ];
    final currentIdx = _currentStatus == OrderStatus.annulee
        ? -1
        : order.indexOf(_currentStatus);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: _currentStatus == OrderStatus.annulee
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cancel_outlined,
                    color: AppColors.error,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Commande annulée',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.error,
                  ),
                ),
              ],
            )
          : Row(
              children: List.generate(steps.length * 2 - 1, (i) {
                if (i.isOdd) {
                  final isDone = (i ~/ 2) < currentIdx;
                  return Expanded(
                    child: Container(
                      height: 2,
                      color: isDone
                          ? AppColors.primary
                          : AppColors.outlineVariant,
                    ),
                  );
                }
                final idx = i ~/ 2;
                final step = steps[idx];
                final isDone = idx <= currentIdx;
                final isActive = idx == currentIdx;
                return Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDone
                            ? AppColors.primary
                            : AppColors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                        border: isActive
                            ? Border.all(color: AppColors.primary, width: 2)
                            : null,
                      ),
                      child: Icon(
                        step['icon'] as IconData,
                        size: 18,
                        color: isDone ? Colors.white : AppColors.outlineVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      step['label'] as String,
                      style: TextStyle(
                        fontFamily: 'WorkSans',
                        fontSize: 10,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isDone
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                      ),
                    ),
                  ],
                );
              }),
            ),
    );
  }

  // ── Section wrapper ────────────────────────────────────────────────────────
  Widget _buildSection({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(icon, size: 16, color: AppColors.secondary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: AppColors.outlineVariant.withOpacity(0.3), height: 1),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  // ── Order summary ──────────────────────────────────────────────────────────
  Widget _buildOrderSummary(dynamic order) {
    return Column(
      children: [
        _InfoRow(label: 'Commande', value: '${order['id']}'),
        const SizedBox(height: 10),
        _InfoRow(
          label: 'Client',
          value: '${order['client'] ?? order['client_name'] ?? ''}',
        ),
        const SizedBox(height: 10),
        _InfoRow(
          label: 'Articles',
          value: '${order['articles'] ?? order['article_count'] ?? 0} articles',
        ),
        const SizedBox(height: 10),
        _InfoRow(label: 'Paiement', value: 'À la livraison'),
      ],
    );
  }

  // ── Price summary ──────────────────────────────────────────────────────────
  Widget _buildPriceSummary(dynamic order) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Total',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: AppColors.primary,
            ),
          ),
          Text(
            '${((order['total'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} DH',
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Action buttons ─────────────────────────────────────────────────────────
  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_currentStatus == OrderStatus.enAttente) ...[
          _ActionButton(
            label: 'Accepter la commande',
            icon: Icons.check_circle_outline,
            color: AppColors.primary,
            isLoading: _isUpdating,
            onTap: () => _updateStatus(OrderStatus.acceptee),
          ),
          const SizedBox(height: 10),
          _ActionButton(
            label: 'Refuser la commande',
            icon: Icons.cancel_outlined,
            color: AppColors.error,
            isOutlined: true,
            isLoading: _isUpdating,
            onTap: () => _updateStatus(OrderStatus.annulee),
          ),
        ],
        if (_currentStatus == OrderStatus.acceptee)
          _ActionButton(
            label: 'Marquer comme livrée',
            icon: Icons.local_shipping_outlined,
            color: AppColors.primaryContainer,
            isLoading: _isUpdating,
            onTap: () => _updateStatus(OrderStatus.livree),
          ),
      ],
    );
  }
}

// ── Status Badge ───────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    switch (status) {
      case OrderStatus.enAttente:
        bg = AppColors.tertiaryFixed;
        fg = AppColors.tertiary;
        label = 'En attente';
        break;
      case OrderStatus.acceptee:
        bg = AppColors.secondary;
        fg = Colors.white;
        label = 'Acceptée';
        break;
      case OrderStatus.livree:
        bg = AppColors.primaryContainer;
        fg = Colors.white;
        label = 'Livrée';
        break;
      case OrderStatus.annulee:
        bg = AppColors.errorContainer;
        fg = AppColors.error;
        label = 'Annulée';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'WorkSans',
          fontWeight: FontWeight.w700,
          fontSize: 10,
          letterSpacing: 0.8,
          color: fg,
        ),
      ),
    );
  }
}

// ── Info Row ───────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 80,
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'WorkSans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ),
      Expanded(
        child: Text(
          value,
          style: const TextStyle(
            fontFamily: 'WorkSans',
            fontSize: 13,
            color: AppColors.onSurface,
          ),
        ),
      ),
    ],
  );
}

// ── Action Button ──────────────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isOutlined;
  final bool isLoading;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    this.isOutlined = false,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : color,
          border: isOutlined ? Border.all(color: color, width: 1.5) : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isOutlined
              ? null
              : [
                  BoxShadow(
                    color: color.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: isOutlined ? color : Colors.white,
                ),
              )
            else ...[
              Icon(icon, color: isOutlined ? color : Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: isOutlined ? color : Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
