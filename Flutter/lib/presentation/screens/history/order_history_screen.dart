import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/order.dart';
import 'package:driver_delivery_app/presentation/providers/order_provider.dart';
import 'package:driver_delivery_app/presentation/widgets/order_history_tile.dart';
import 'package:driver_delivery_app/presentation/widgets/app_bottom_nav.dart';
import 'package:driver_delivery_app/routes/app_router.dart';

/// Order History Screen — list of all completed deliveries with filters
class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen>
    with WidgetsBindingObserver {
  String _filterStatus = 'All';
  final _filters = ['All', 'Completed'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderHistoryProvider.notifier).fetchHistory();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(orderHistoryProvider.notifier).fetchHistory();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(orderHistoryProvider);
    final history = historyAsync.value ?? [];
    final isInitialLoading =
        historyAsync.isLoading && historyAsync.value == null;

    final filtered = _filterStatus == 'Completed'
        ? history.where((o) => o.status == DeliveryStatus.completed).toList()
        : history;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Order History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(orderHistoryProvider.notifier).fetchHistory(),
          ),
        ],
      ),
      body: Column(
        children: [
          // ─── Filter Chips ───────────────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = _filters[i];
                final selected = _filterStatus == f;
                return FilterChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (_) => setState(() => _filterStatus = f),
                  backgroundColor: AppColors.surface,
                  selectedColor: AppColors.primaryContainer,
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    color:
                        selected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.outline,
                    width: 1.5,
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // ─── List ───────────────────────────────────────────────────
          Expanded(
            child: isInitialLoading
                ? const Center(child: CircularProgressIndicator())
                : historyAsync.hasError && historyAsync.value == null
                    ? _ErrorState(
                        onRetry: () => ref
                            .read(orderHistoryProvider.notifier)
                            .fetchHistory(),
                      )
                    : filtered.isEmpty
                        ? _EmptyState()
                        : RefreshIndicator(
                            onRefresh: () => ref
                                .read(orderHistoryProvider.notifier)
                                .fetchHistory(),
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) => OrderHistoryTile(
                                order: filtered[i],
                                onTap: () {},
                              ),
                            ),
                          ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 2,
        onTap: (i) {
          switch (i) {
            case 0:
              context.go(AppRoutes.home);
            case 1:
              context.go(AppRoutes.earnings);
            case 3:
              context.go(AppRoutes.profile);
          }
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history_rounded,
              size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text('No deliveries yet', style: AppTextStyles.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Complete your first delivery to see it here',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text('Failed to load history', style: AppTextStyles.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Please pull to refresh or try again.',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
