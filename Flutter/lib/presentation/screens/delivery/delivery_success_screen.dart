import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:driver_delivery_app/presentation/widgets/primary_button.dart';
import 'package:driver_delivery_app/routes/app_router.dart';

/// Delivery Success Screen — shown after completing a delivery
class DeliverySuccessScreen extends ConsumerStatefulWidget {
  final Order order;
  const DeliverySuccessScreen({super.key, required this.order});

  @override
  ConsumerState<DeliverySuccessScreen> createState() =>
      _DeliverySuccessScreenState();
}

class _DeliverySuccessScreenState extends ConsumerState<DeliverySuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkCtrl;
  late AnimationController _confettiCtrl;
  late Animation<double> _checkScale;
  late Animation<double> _earningsAnim;

  @override
  void initState() {
    super.initState();
    _checkCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _confettiCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3));

    _checkScale = CurvedAnimation(parent: _checkCtrl, curve: Curves.elasticOut);
    _earningsAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _checkCtrl, curve: const Interval(0.5, 1.0)),
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      _checkCtrl.forward();
      _confettiCtrl.forward();
    });
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Confetti animation
            AnimatedBuilder(
              animation: _confettiCtrl,
              builder: (_, __) => CustomPaint(
                painter: _ConfettiPainter(_confettiCtrl.value),
                size: Size(MediaQuery.of(context).size.width,
                    MediaQuery.of(context).size.height),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),

                  // ─── Success Icon ────────────────────────────────
                  ScaleTransition(
                    scale: _checkScale,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.success, AppColors.successLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withOpacity(0.4),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: Colors.white, size: 60),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ─── Title ────────────────────────────────────────
                  Text(
                    'Delivery Complete! 🎉',
                    style: AppTextStyles.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'You have successfully delivered\n${widget.order.id} to ${widget.order.receiverName}',
                    style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // ─── Earnings Card ────────────────────────────────
                  FadeTransition(
                    opacity: _earningsAnim,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.outline),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.shadow, blurRadius: 12,
                              offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text('You earned',
                              style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Text(
                            '\$${widget.order.price.toStringAsFixed(2)}',
                            style: AppTextStyles.headlineLarge.copyWith(
                              color: AppColors.success,
                              fontSize: 44,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _StatBlock(
                                label: 'Distance',
                                value: '${widget.order.distance} km',
                                icon: Icons.straighten_rounded,
                              ),
                              Container(
                                width: 1, height: 40,
                                color: AppColors.outline,
                                margin: const EdgeInsets.symmetric(horizontal: 24),
                              ),
                              _StatBlock(
                                label: 'Rating',
                                value: '⭐ 5.0',
                                icon: Icons.star_rounded,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  // ─── Buttons ──────────────────────────────────────
                  PrimaryButton(
                    label: 'Back to Home',
                    icon: Icons.home_rounded,
                    onPressed: () {
                      ref.read(activeOrderProvider.notifier).clearOrder();
                      context.go(AppRoutes.home);
                    },
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'View History',
                    isOutlined: true,
                    icon: Icons.history_rounded,
                    onPressed: () {
                      ref.read(activeOrderProvider.notifier).clearOrder();
                      context.go(AppRoutes.history);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatBlock({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTextStyles.titleMedium),
          const SizedBox(height: 4),
          Text(label,
              style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}

/// Simple confetti CustomPainter for the success animation
class _ConfettiPainter extends CustomPainter {
  final double progress;
  static final _rng = math.Random(42);
  static final _confetti = List.generate(60, (i) => _ConfettiParticle(
    x: _rng.nextDouble(),
    speed: 0.3 + _rng.nextDouble() * 0.7,
    rotation: _rng.nextDouble() * math.pi * 2,
    size: 4 + _rng.nextDouble() * 6,
    color: [
      AppColors.primary, AppColors.success, AppColors.goldTier,
      AppColors.error, AppColors.primaryLight,
    ][i % 5],
  ));

  _ConfettiPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress > 0.8) return;
    for (final p in _confetti) {
      final x = p.x * size.width;
      final y = -50.0 + p.speed * progress * (size.height + 100);
      final paint = Paint()..color = p.color.withOpacity(1.0 - progress * 1.2);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + progress * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero, width: p.size, height: p.size * 0.6),
            const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) =>
      old.progress != progress;
}

class _ConfettiParticle {
  final double x;
  final double speed;
  final double rotation;
  final double size;
  final Color color;
  _ConfettiParticle({
    required this.x,
    required this.speed,
    required this.rotation,
    required this.size,
    required this.color,
  });
}
