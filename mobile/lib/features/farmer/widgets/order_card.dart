import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme2.dart';


enum OrderStatus { enAttente, acceptee, livree, annulee }

class OrderCard extends StatelessWidget {
  final String orderId;
  final String clientName;
  final int articleCount;
  final double totalAmount;
  final OrderStatus status;

  const OrderCard({
    super.key,
    required this.orderId,
    required this.clientName,
    required this.articleCount,
    required this.totalAmount,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderId,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    clientName,
                    style: const TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              _StatusBadge(status: status),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            color: AppColors.outlineVariant.withOpacity(0.3),
            height: 1,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$articleCount articles',
                style: const TextStyle(
                  fontFamily: 'WorkSans',
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                '${totalAmount.toStringAsFixed(2)} DH',
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case OrderStatus.enAttente:
        bgColor = AppColors.tertiaryFixed;
        textColor = AppColors.tertiary;
        label = 'En attente';
        break;
      case OrderStatus.acceptee:
        bgColor = AppColors.secondary;
        textColor = Colors.white;
        label = 'Acceptée';
        break;
      case OrderStatus.livree:
        bgColor = AppColors.primaryContainer;
        textColor = Colors.white;
        label = 'Livrée';
        break;
      case OrderStatus.annulee:
        bgColor = AppColors.errorContainer;
        textColor = AppColors.error;
        label = 'Annulée';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'WorkSans',
          fontWeight: FontWeight.w700,
          fontSize: 10,
          letterSpacing: 1.0,
          color: textColor,
        ),
      ),
    );
  }
}