import 'package:flutter/material.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:intl/intl.dart';

/// Order history list tile — used in OrderHistoryScreen
class OrderHistoryTile extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;

  const OrderHistoryTile({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline, width: 1),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: order.status.backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _statusIcon,
                color: order.status.color,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(order.id, style: AppTextStyles.titleSmall),
                      const Spacer(),
                      Text(
                        '\$${order.price.toStringAsFixed(2)}',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order.deliveryAddress,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _SmallBadge(status: order.status),
                      const Spacer(),
                      Text(
                        order.completedAt != null
                            ? DateFormat('MMM d, h:mm a').format(order.completedAt!)
                            : DateFormat('MMM d, h:mm a').format(order.createdAt),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  IconData get _statusIcon {
    switch (order.status) {
      case DeliveryStatus.completed:
        return Icons.check_circle_outline_rounded;
      case DeliveryStatus.cancelled:
        return Icons.cancel_outlined;
      case DeliveryStatus.delivering:
        return Icons.delivery_dining_rounded;
      default:
        return Icons.local_shipping_outlined;
    }
  }
}

class _SmallBadge extends StatelessWidget {
  final DeliveryStatus status;
  const _SmallBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.statusBadge.copyWith(
          fontSize: 10,
          color: status.color,
        ),
      ),
    );
  }
}
