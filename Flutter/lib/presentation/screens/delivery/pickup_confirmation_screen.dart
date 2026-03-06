import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:driver_delivery_app/presentation/widgets/primary_button.dart';
import 'package:driver_delivery_app/routes/app_router.dart';

/// Pickup Confirmation Screen — matches Stitch design
/// Shows package details, checklist, and "Start Delivery" button
class PickupConfirmationScreen extends ConsumerStatefulWidget {
  final Order order;
  const PickupConfirmationScreen({super.key, required this.order});

  @override
  ConsumerState<PickupConfirmationScreen> createState() =>
      _PickupConfirmationScreenState();
}

class _PickupConfirmationScreenState
    extends ConsumerState<PickupConfirmationScreen> {
  final List<bool> _checklist = [false, false, false];

  static const _checklistItems = [
    'Verify customer name & order ID',
    'Inspect for package damage or leaks',
    'Confirm secure loading in vehicle',
  ];

  bool get _allChecked => _checklist.every((e) => e);

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pickup Confirmation'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Order Header ────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order ${order.id}',
                      style: AppTextStyles.titleMedium.copyWith(
                          color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(
                    'Pickup from: ${order.storePickupName}',
                    style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person_outline, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.senderName,
                                style: AppTextStyles.titleSmall.copyWith(
                                    color: Colors.white),
                              ),
                              Text(
                                '${order.packageCount} item(s) • '
                                '${order.packageWeight.toStringAsFixed(1)} kg Total',
                                style: AppTextStyles.bodySmall.copyWith(
                                    color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ─── Store Address ────────────────────────────────────────
            _InfoCard(
              icon: Icons.store_outlined,
              title: 'Store Address',
              content: order.pickupAddress,
            ),
            const SizedBox(height: 12),

            // ─── Package Verification ─────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_outlined, color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text('Package Verification', style: AppTextStyles.titleSmall),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Package #PK-${order.id.substring(4)}',
                          style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.successContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.qr_code_scanner,
                                color: AppColors.success, size: 14),
                            const SizedBox(width: 4),
                            Text('Verified',
                                style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.success)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ─── Pickup Checklist ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.checklist_rounded,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text('Pickup Checklist', style: AppTextStyles.titleSmall),
                      const Spacer(),
                      Text(
                        '${_checklist.where((e) => e).length}/${_checklist.length}',
                        style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  ..._checklistItems.asMap().entries.map((entry) {
                    final i = entry.key;
                    final item = entry.value;
                    return CheckboxListTile(
                      value: _checklist[i],
                      onChanged: (v) =>
                          setState(() => _checklist[i] = v ?? false),
                      title: Text(
                        item,
                        style: AppTextStyles.bodyMedium.copyWith(
                          decoration: _checklist[i]
                              ? TextDecoration.lineThrough
                              : null,
                          color: _checklist[i]
                              ? AppColors.textTertiary
                              : AppColors.textPrimary,
                        ),
                      ),
                      activeColor: AppColors.success,
                      checkboxShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ─── Action button ─────────────────────────────────────────
            AnimatedOpacity(
              opacity: _allChecked ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 300),
              child: PrimaryButton(
                label: 'Start Delivery',
                icon: Icons.rocket_launch_rounded,
                onPressed: _allChecked
                    ? () {
                        ref.read(activeOrderProvider.notifier).startDelivering();
                        context.go(
                          AppRoutes.delivery,
                          extra: order.copyWith(status: DeliveryStatus.delivering),
                        );
                      }
                    : null,
              ),
            ),
            if (!_allChecked) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Complete the checklist above to start delivery',
                  style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textTertiary),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textTertiary)),
                const SizedBox(height: 4),
                Text(content, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
