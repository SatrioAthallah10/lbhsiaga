import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/presentation/providers/earnings_provider.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:driver_delivery_app/presentation/providers/driver_provider.dart';
import 'package:driver_delivery_app/presentation/widgets/primary_button.dart';
import 'package:driver_delivery_app/routes/app_router.dart';

/// Active Delivery Screen
/// Shows route map, receiver contact, instructions, Complete Delivery button
class DeliveryScreen extends ConsumerStatefulWidget {
  final Order order;
  const DeliveryScreen({super.key, required this.order});

  @override
  ConsumerState<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends ConsumerState<DeliveryScreen> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final driverPosition = LatLng(order.pickupLat, order.pickupLng);
    final destinationPosition = LatLng(order.deliveryLat, order.deliveryLng);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(
                (order.pickupLat + order.deliveryLat) / 2,
                (order.pickupLng + order.deliveryLng) / 2,
              ),
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'driver_delivery_app',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [driverPosition, destinationPosition],
                    color: AppColors.primary.withValues(alpha: 0.8),
                    strokeWidth: 4,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: driverPosition,
                    width: 44,
                    height: 44,
                    child: _MapMarker(
                      color: AppColors.primary,
                      icon: Icons.delivery_dining_rounded,
                    ),
                  ),
                  Marker(
                    point: destinationPosition,
                    width: 40,
                    height: 40,
                    child: _MapMarker(
                      color: AppColors.error,
                      icon: Icons.home_rounded,
                    ),
                  ),
                ],
              ),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          Positioned(
            top: MediaQuery.of(context).size.height * 0.1,
            right: MediaQuery.of(context).size.width * 0.12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: AppColors.shadowMedium, blurRadius: 4),
                ],
              ),
              child: Text(
                order.receiverName,
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),

          // ─── Top bar ─────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _GlassButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.pop(),
                  ),
                  const Spacer(),
                  _GlassChip(
                    icon: Icons.navigation_rounded,
                    label: '${order.distance} km remaining',
                  ),
                  const SizedBox(width: 8),
                  _GlassButton(
                    icon: Icons.my_location_rounded,
                    onTap: () => _mapController.move(driverPosition, 15),
                  ),
                ],
              ),
            ),
          ),

          // ─── Bottom Sheet ─────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag indicator
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Delivering to
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.location_on,
                            color: AppColors.error, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Delivering to',
                                style: AppTextStyles.sectionHeader),
                            Text(order.receiverName,
                                style: AppTextStyles.titleSmall),
                            Text(
                              order.deliveryAddress,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      // Call button
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.successContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.phone_rounded,
                              color: AppColors.success, size: 20),
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Delivery instructions box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Leave at the door if no answer. Take a photo for confirmation.',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Delivery stats row
                  Row(
                    children: [
                      _StatChip(
                          icon: Icons.timer_outlined,
                          label: 'ETA',
                          value: '${(order.distance / 30 * 60).ceil()} min'),
                      const SizedBox(width: 8),
                      _StatChip(
                          icon: Icons.attach_money,
                          label: 'Earning',
                          value: '\$${order.price.toStringAsFixed(2)}',
                          highlight: true),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Complete Delivery Button
                  PrimaryButton(
                    label: 'Complete Delivery',
                    icon: Icons.check_circle_outline_rounded,
                    backgroundColor: AppColors.success,
                    onPressed: () async {
                      try {
                        await ref
                            .read(activeOrderProvider.notifier)
                            .completeDelivery();
                        await ref
                            .read(driverProvider.notifier)
                            .addEarnings(order.price);

                        ref.invalidate(earningsOverviewProvider);

                        if (!context.mounted) return;
                        final completed = order.copyWith(
                          status: DeliveryStatus.completed,
                          completedAt: DateTime.now(),
                        );
                        context.go(AppRoutes.deliverySuccess, extra: completed);
                      } catch (error) {
                        if (!context.mounted) return;
                        final message = error
                            .toString()
                            .replaceFirst('Exception: ', '')
                            .trim();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              message.isEmpty
                                  ? 'Failed to complete delivery. Please try again.'
                                  : message,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  final Color color;
  final IconData icon;

  const _MapMarker({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: AppColors.shadowMedium, blurRadius: 8),
          ],
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _GlassChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: AppColors.shadowMedium, blurRadius: 8),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label,
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color:
              highlight ? AppColors.primaryContainer : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 16,
                color: highlight ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.textTertiary)),
                Text(value,
                    style: AppTextStyles.labelMedium.copyWith(
                        color: highlight
                            ? AppColors.primary
                            : AppColors.textPrimary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
