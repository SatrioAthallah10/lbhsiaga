import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:driver_delivery_app/presentation/widgets/primary_button.dart';
import 'package:driver_delivery_app/routes/app_router.dart';

/// Order Detail Screen — shows full order info and route preview map
class OrderDetailScreen extends ConsumerWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Order Details'),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Order ID + Status ─────────────────────────────────────
            _SectionCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.receipt_long_outlined,
                        color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.id, style: AppTextStyles.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          order.packageDescription,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  _StatusPill(status: order.status),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ─── Route Map Preview ─────────────────────────────────────
            _RouteMapCard(order: order),
            const SizedBox(height: 12),

            // ─── Route Info ────────────────────────────────────────────
            _SectionCard(
              child: Column(
                children: [
                  _RouteAddressRow(
                    icon: Icons.radio_button_checked,
                    color: AppColors.primary,
                    tag: 'Pickup from',
                    name: order.storePickupName,
                    address: order.pickupAddress,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 11, top: 4, bottom: 4),
                    child: Row(
                      children: [
                        Column(
                          children: List.generate(
                            4,
                            (_) => Container(
                              width: 2,
                              height: 5,
                              margin: const EdgeInsets.symmetric(vertical: 1.5),
                              color: AppColors.outline,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${order.distance} km • Est. ${(order.distance / 30 * 60).ceil()} min',
                            style: AppTextStyles.labelSmall
                                .copyWith(color: AppColors.textTertiary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _RouteAddressRow(
                    icon: Icons.location_on,
                    color: AppColors.error,
                    tag: 'Deliver to',
                    name: order.receiverName,
                    address: order.deliveryAddress,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ─── Sender Info ────────────────────────────────────────────
            _InfoSection(
              title: 'Sender',
              icon: Icons.storefront_outlined,
              children: [
                _InfoRow(label: 'Name', value: order.senderName),
                _InfoRow(label: 'Phone', value: order.senderPhone),
              ],
            ),
            const SizedBox(height: 12),

            // ─── Receiver Info ──────────────────────────────────────────
            _InfoSection(
              title: 'Receiver',
              icon: Icons.person_outline_rounded,
              children: [
                _InfoRow(label: 'Name', value: order.receiverName),
                _InfoRow(label: 'Phone', value: order.receiverPhone),
              ],
            ),
            const SizedBox(height: 12),

            // ─── Package Info ───────────────────────────────────────────
            _InfoSection(
              title: 'Package',
              icon: Icons.inventory_2_outlined,
              children: [
                _InfoRow(label: 'Description', value: order.packageDescription),
                _InfoRow(
                    label: 'Items', value: '${order.packageCount} item(s)'),
                _InfoRow(
                    label: 'Weight',
                    value: '${order.packageWeight.toStringAsFixed(1)} kg'),
                _InfoRow(
                    label: 'Earnings',
                    value: '\$${order.price.toStringAsFixed(2)}',
                    valueColor: AppColors.success),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Action Buttons ──────────────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                return PrimaryButton(
                  label: 'Navigate to Pickup',
                  icon: Icons.navigation_rounded,
                  height: 50,
                  onPressed: () {
                    ref.read(activeOrderProvider.notifier).startPickup();
                    context.go(
                      AppRoutes.pickupConfirmation,
                      extra: order.copyWith(status: DeliveryStatus.pickup),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _RouteMapCard extends StatelessWidget {
  final Order order;
  const _RouteMapCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final pickupPoint = LatLng(order.pickupLat, order.pickupLng);
    final destinationPoint = LatLng(order.deliveryLat, order.deliveryLng);

    return Container(
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(
                (order.pickupLat + order.deliveryLat) / 2,
                (order.pickupLng + order.deliveryLng) / 2,
              ),
              initialZoom: 13,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'driver_delivery_app',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [pickupPoint, destinationPoint],
                    color: AppColors.primary.withValues(alpha: 0.75),
                    strokeWidth: 4,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: pickupPoint,
                    width: 32,
                    height: 32,
                    child: _MapMarker(
                      color: AppColors.primary,
                      icon: Icons.radio_button_checked,
                    ),
                  ),
                  Marker(
                    point: destinationPoint,
                    width: 32,
                    height: 32,
                    child: _MapMarker(
                      color: AppColors.error,
                      icon: Icons.location_on,
                    ),
                  ),
                ],
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
          // "Route preview" label
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Route Preview',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.textTertiary)),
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
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 16),
    );
  }
}

// Shared components

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: child,
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _InfoSection({
    required this.title,
    required this.icon,
    required this.children,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textTertiary)),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: valueColor ?? AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteAddressRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tag;
  final String name;
  final String address;

  const _RouteAddressRow({
    required this.icon,
    required this.color,
    required this.tag,
    required this.name,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tag.toUpperCase(), style: AppTextStyles.sectionHeader),
              Text(name, style: AppTextStyles.titleSmall),
              Text(address,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final DeliveryStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status.label,
          style: AppTextStyles.statusBadge.copyWith(color: status.color)),
    );
  }
}
