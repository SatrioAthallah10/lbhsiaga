import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/domain/entities/driver.dart';
import 'package:driver_delivery_app/presentation/providers/driver_provider.dart';
import 'package:driver_delivery_app/presentation/providers/earnings_provider.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:driver_delivery_app/presentation/utils/driver_onboarding_utils.dart';
import 'package:driver_delivery_app/presentation/widgets/driver_status_toggle.dart';
import 'package:driver_delivery_app/presentation/widgets/order_card.dart';
import 'package:driver_delivery_app/presentation/widgets/app_bottom_nav.dart';
import 'package:driver_delivery_app/routes/app_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:driver_delivery_app/core/services/location_service.dart';
import 'dart:async';

/// Driver Home Screen — Dashboard
/// Shows: status toggle, map preview, earnings, incoming order notification
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isUpdatingDriverStatus = false;
  final _locationService = LocationService();
  LatLng? _currentPosition;
  StreamSubscription<Position>? _locationSubscription;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _initLocationTracking();
  }

  Future<void> _initLocationTracking() async {
    final hasPermission = await _locationService.handlePermission();
    if (hasPermission) {
      final pos = await _locationService.getCurrentLocation();
      if (pos != null && mounted) {
        final currentLatLng = LatLng(pos.latitude, pos.longitude);
        setState(() {
          _currentPosition = currentLatLng;
        });
        _moveMapTo(currentLatLng);
      }

      _locationService.startTracking();
      _locationSubscription = _locationService.locationStream.listen((pos) {
        if (mounted) {
          setState(() {
            _currentPosition = LatLng(pos.latitude, pos.longitude);
          });
        }
      });
    }
  }

  void _moveMapTo(LatLng position, [double zoom = 14]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      try {
        _mapController.move(position, zoom);
      } on StateError {
        // MapController may not be attached during early init frames.
      }
    });
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _locationService.dispose();
    super.dispose();
  }

  Future<void> _handleDriverStatusToggle() async {
    if (_isUpdatingDriverStatus) {
      return;
    }

    final driver = ref.read(driverProvider);
    final targetState = !driver.isOnline;

    setState(() {
      _isUpdatingDriverStatus = true;
    });

    try {
      await ref
          .read(driverProvider.notifier)
          .toggleOnlineStatus(targetState: targetState);
    } catch (error) {
      if (!mounted) {
        return;
      }

      final rawMessage = error.toString().trim();
      final normalizedMessage = rawMessage.startsWith('Exception: ')
          ? rawMessage.substring('Exception: '.length).trim()
          : rawMessage;
      final message = normalizedMessage.isNotEmpty
          ? normalizedMessage
          : targetState
              ? 'Failed to go online. Please try again.'
              : 'Failed to go offline. Please try again.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingDriverStatus = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final driver = ref.watch(driverProvider);
    final earningsOverviewAsync = ref.watch(earningsOverviewProvider);
    final activeOrder = ref.watch(activeOrderProvider);
    final todayBalance =
        earningsOverviewAsync.value?.todayEarnings ?? driver.todayEarnings;

    // Listen to real-time order stream for new incoming orders
    ref.listen<AsyncValue<Order>>(incomingOrderStreamProvider, (prev, next) {
      next.whenData((order) {
        if (activeOrder == null && driver.isOnline) {
          context.push(AppRoutes.incomingOrder, extra: order);
        }
      });
    });

    // Handle incomplete registration redirect
    if (isDriverVehicleProfileIncomplete(driver)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('${AppRoutes.register}?step=2');
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ─── App Bar ───────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 0,
              floating: true,
              backgroundColor: AppColors.surface,
              elevation: 0,
              title: Row(
                children: [
                  // Avatar
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        const Icon(Icons.person, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome, ${driver.name.split(' ').first}',
                          style: AppTextStyles.titleSmall),
                      Row(
                        children: [
                          Icon(Icons.star, color: AppColors.goldTier, size: 12),
                          const SizedBox(width: 3),
                          Text(
                            '${driver.tier} Tier Driver',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined,
                        color: AppColors.textPrimary),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.bug_report_outlined,
                        color: AppColors.primary),
                    tooltip: 'Simulate Order',
                    onPressed: () {
                      ref
                          .read(activeOrderProvider.notifier)
                          .simulateIncomingOrder();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Dummy order simulated!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ─── Status Toggle ────────────────────────────────────
                  DriverStatusToggle(
                    isOnline: driver.isOnline,
                    onToggle: _handleDriverStatusToggle,
                  ),
                  const SizedBox(height: 20),

                  // ─── Map Preview ──────────────────────────────────────
                  _MapPreviewCard(
                    isOnline: driver.isOnline,
                    currentPosition: _currentPosition,
                    mapController: _mapController,
                  ),
                  const SizedBox(height: 20),

                  // ─── Earnings Summary ─────────────────────────────────
                  _EarningsSummaryCard(
                    driver: driver,
                    todayBalance: todayBalance,
                  ),
                  const SizedBox(height: 20),

                  // ─── Active Order ─────────────────────────────────────
                  if (activeOrder != null) ...[
                    Text('Active Order', style: AppTextStyles.titleMedium),
                    const SizedBox(height: 10),
                    OrderCard(
                      order: activeOrder,
                      onTap: () => context.push(AppRoutes.orderDetail,
                          extra: activeOrder),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ─── Hotspot Info ─────────────────────────────────────
                  if (driver.isOnline) _HotspotBanner(),

                  // ─── Offline notice ───────────────────────────────────
                  if (!driver.isOnline)
                    _OfflineNotice(
                      onGoOnline: () {
                        _handleDriverStatusToggle();
                      },
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: (i) {
          switch (i) {
            case 0:
              break;
            case 1:
              context.go(AppRoutes.earnings);
            case 2:
              context.go(AppRoutes.history);
            case 3:
              context.go(AppRoutes.profile);
          }
        },
      ),
    );
  }
}

class _MapPreviewCard extends StatefulWidget {
  final bool isOnline;
  final LatLng? currentPosition;
  final MapController mapController;

  const _MapPreviewCard({
    required this.isOnline,
    required this.currentPosition,
    required this.mapController,
  });

  @override
  State<_MapPreviewCard> createState() => _MapPreviewCardState();
}

class _MapPreviewCardState extends State<_MapPreviewCard> {
  bool _tileLoadFailed = false;

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (_tileLoadFailed) {
      return;
    }

    if (mounted) {
      setState(() {
        _tileLoadFailed = true;
      });
    }
  }

  void _retryMapTiles() {
    if (!_tileLoadFailed || !mounted) {
      return;
    }

    setState(() {
      _tileLoadFailed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Fallback location if real location is not yet available
    final displayLocation =
        widget.currentPosition ?? const LatLng(-6.200000, 106.816666);

    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: widget.mapController,
            options: MapOptions(
              initialCenter: displayLocation,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'driver_delivery_app',
                errorTileCallback: _onTileError,
              ),
              if (widget.currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.currentPosition!,
                      width: 44,
                      height: 44,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: widget.isOnline
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (widget.isOnline
                                      ? AppColors.primary
                                      : AppColors.textSecondary)
                                  .withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.person_pin_circle,
                            color: Colors.white, size: 24),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (_tileLoadFailed)
            Positioned.fill(
              child: GestureDetector(
                onTap: _retryMapTiles,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.12),
                  alignment: Alignment.topCenter,
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.warningLight),
                    ),
                    child: Text(
                      'Map unavailable. Tap to retry.',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.warning),
                    ),
                  ),
                ),
              ),
            ),
          // Center driver marker label
          if (widget.currentPosition != null)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 56), // offset below the marker
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: AppColors.shadow, blurRadius: 4),
                      ],
                    ),
                    child: Text(
                      'You are here',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Location button
          Positioned(
            bottom: 12,
            right: 12,
            child: GestureDetector(
              onTap: () {
                if (widget.currentPosition != null) {
                  _retryMapTiles();
                  widget.mapController.move(widget.currentPosition!, 14);
                }
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(color: AppColors.shadow, blurRadius: 4),
                  ],
                ),
                child: const Icon(Icons.my_location,
                    size: 18, color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningsSummaryCard extends StatelessWidget {
  final Driver driver;
  final double todayBalance;
  const _EarningsSummaryCard({
    required this.driver,
    required this.todayBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Today's Balance",
                style: AppTextStyles.labelLarge.copyWith(color: Colors.white70),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: AppColors.goldTier, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      driver.tier,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '\$${todayBalance.toStringAsFixed(2)}',
            style: AppTextStyles.headlineLarge.copyWith(
              color: Colors.white,
              fontSize: 36,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatItem(
                icon: Icons.local_shipping_outlined,
                label: 'Deliveries',
                value: driver.todayDeliveries.toString(),
              ),
              Container(
                  width: 1,
                  height: 36,
                  color: Colors.white24,
                  margin: const EdgeInsets.symmetric(horizontal: 20)),
              _StatItem(
                icon: Icons.star_outline,
                label: 'Rating',
                value: driver.formattedRating,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatItem(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: AppTextStyles.titleMedium.copyWith(color: Colors.white)),
            Text(label,
                style:
                    AppTextStyles.labelSmall.copyWith(color: Colors.white70)),
          ],
        ),
      ],
    );
  }
}

class _HotspotBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warningLight.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warningLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.local_fire_department,
                color: AppColors.warningLight, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nearby Hotspot 🔥',
                    style: AppTextStyles.labelLarge
                        .copyWith(color: AppColors.warning)),
                Text(
                  'Downtown area has high demand',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  final VoidCallback onGoOnline;
  const _OfflineNotice({required this.onGoOnline});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded,
              size: 40, color: AppColors.textTertiary),
          const SizedBox(height: 12),
          Text("You're Offline", style: AppTextStyles.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Go online to start receiving delivery orders',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onGoOnline,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.online,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Go Online',
                  style:
                      AppTextStyles.labelLarge.copyWith(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
