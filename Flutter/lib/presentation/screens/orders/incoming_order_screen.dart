import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:driver_delivery_app/routes/app_router.dart';

/// Incoming Order Screen — shown when a new order arrives
/// Has countdown timer and Accept/Reject buttons
class IncomingOrderScreen extends ConsumerStatefulWidget {
  final Order order;
  const IncomingOrderScreen({super.key, required this.order});

  @override
  ConsumerState<IncomingOrderScreen> createState() => _IncomingOrderScreenState();
}

class _IncomingOrderScreenState extends ConsumerState<IncomingOrderScreen>
    with SingleTickerProviderStateMixin {
  static const int _countdownSec = 30;
  int _remaining = _countdownSec;
  Timer? _timer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 0) {
        t.cancel();
        if (mounted) {
          unawaited(_reject());
        }
      } else {
        if (mounted) setState(() => _remaining--);
      }
    });
  }

  void _accept() {
    _timer?.cancel();
    ref.read(activeOrderProvider.notifier).acceptOrder(widget.order);
    if (mounted) {
      context.go(AppRoutes.orderDetail, extra: widget.order.copyWith(
        status: DeliveryStatus.accepted,
        acceptedAt: DateTime.now(),
      ));
    }
  }

  Future<void> _reject() async {
    _timer?.cancel();
    try {
      await ref.read(activeOrderProvider.notifier).rejectOrder(widget.order);
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to reject assignment: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _remaining / _countdownSec;
    final urgency = _remaining < 10;

    return Scaffold(
      backgroundColor: Colors.black54,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(
                scale: urgency ? _pulseAnim.value : 1.0,
                child: child,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ─── Header ───────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.notifications_active,
                              color: Colors.white, size: 24),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('New Delivery Order!',
                                  style: AppTextStyles.titleMedium.copyWith(
                                      color: Colors.white)),
                              Text(widget.order.id,
                                  style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.white70)),
                            ],
                          ),
                          const Spacer(),
                          // Countdown Ring
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 52,
                                height: 52,
                                child: CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 4,
                                  backgroundColor: Colors.white.withOpacity(0.3),
                                  valueColor: AlwaysStoppedAnimation(
                                    urgency ? Colors.redAccent : Colors.white,
                                  ),
                                ),
                              ),
                              Text(
                                '$_remaining',
                                style: AppTextStyles.titleSmall.copyWith(
                                  color: urgency ? Colors.redAccent : Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // ─── Body ─────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // From / To
                          _LocationRow(
                            icon: Icons.radio_button_checked,
                            iconColor: AppColors.primary,
                            title: 'Pickup',
                            subtitle: widget.order.storePickupName,
                            detail: widget.order.pickupAddress,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 11),
                            child: Column(
                              children: List.generate(
                                3,
                                (i) => Container(
                                  width: 2,
                                  height: 6,
                                  margin: const EdgeInsets.symmetric(vertical: 2),
                                  color: AppColors.outline,
                                ),
                              ),
                            ),
                          ),
                          _LocationRow(
                            icon: Icons.location_on,
                            iconColor: AppColors.error,
                            title: 'Dropoff',
                            subtitle: widget.order.receiverName,
                            detail: widget.order.deliveryAddress,
                          ),
                          const SizedBox(height: 16),
                          // Info Row
                          Row(
                            children: [
                              _InfoTile(
                                icon: Icons.straighten_rounded,
                                label: 'Distance',
                                value: '${widget.order.distance} km',
                              ),
                              const SizedBox(width: 12),
                              _InfoTile(
                                icon: Icons.attach_money_rounded,
                                label: 'Earnings',
                                value:
                                    '\$${widget.order.price.toStringAsFixed(2)}',
                                highlight: true,
                              ),
                              const SizedBox(width: 12),
                              _InfoTile(
                                icon: Icons.inventory_2_outlined,
                                label: 'Items',
                                value: '${widget.order.packageCount} pkg',
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.close_rounded,
                                      color: AppColors.error),
                                  label: Text('Reject',
                                      style: AppTextStyles.labelLarge.copyWith(
                                          color: AppColors.error)),
                                  onPressed: _reject,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                        color: AppColors.error, width: 1.5),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.check_rounded,
                                      color: Colors.white),
                                  label: Text('Accept Order',
                                      style: AppTextStyles.labelLarge.copyWith(
                                          color: Colors.white)),
                                  onPressed: _accept,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 14),
                                  ),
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
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String detail;

  const _LocationRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: AppTextStyles.sectionHeader.copyWith(fontSize: 10)),
              Text(subtitle, style: AppTextStyles.titleSmall),
              Text(detail,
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

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: highlight ? AppColors.primaryContainer : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 18,
                color: highlight ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(height: 4),
            Text(value,
                style: AppTextStyles.labelMedium.copyWith(
                    color: highlight ? AppColors.primary : AppColors.textPrimary)),
            Text(label,
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}
