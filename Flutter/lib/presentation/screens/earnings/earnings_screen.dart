import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/earnings.dart';
import 'package:driver_delivery_app/presentation/providers/earnings_provider.dart';
import 'package:driver_delivery_app/presentation/widgets/app_bottom_nav.dart';
import 'package:driver_delivery_app/routes/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Earnings Screen — Detailed breakdown of driver revenue
class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(earningsOverviewProvider);

    final isInitialLoading =
        overviewAsync.isLoading && overviewAsync.value == null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Earnings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(earningsOverviewProvider.notifier).fetchOverview(),
          ),
        ],
      ),
      body: isInitialLoading
          ? const Center(child: CircularProgressIndicator())
          : overviewAsync.hasError && overviewAsync.value == null
              ? _ErrorState(
                  onRetry: () =>
                      ref.read(earningsOverviewProvider.notifier).fetchOverview(),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      ref.read(earningsOverviewProvider.notifier).fetchOverview(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        _HeaderSummaryCard(
                          overview: overviewAsync.value!,
                          onWithdrawPressed: () => context.push(AppRoutes.withdraw),
                        ),
                        _ChartSection(weeklyActivity: overviewAsync.value!.weeklyActivity),
                        _TransactionsSection(
                          transactions: overviewAsync.value!.transactions,
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        onTap: (i) {
          switch (i) {
            case 0:
              context.go(AppRoutes.home);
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

class _HeaderSummaryCard extends StatelessWidget {
  final EarningsOverview overview;
  final VoidCallback onWithdrawPressed;

  const _HeaderSummaryCard({
    required this.overview,
    required this.onWithdrawPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(76),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Total Earnings',
            style: AppTextStyles.labelLarge.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${overview.totalEarnings.toStringAsFixed(2)}',
            style: AppTextStyles.headlineLarge.copyWith(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatColumn(
                label: 'This Week',
                value: '\$${overview.thisWeekEarnings.toStringAsFixed(2)}',
              ),
              Container(width: 1, height: 30, color: Colors.white24),
              _StatColumn(
                label: 'Today',
                value: '\$${overview.todayEarnings.toStringAsFixed(2)}',
              ),
              Container(width: 1, height: 30, color: Colors.white24),
              _StatColumn(
                label: 'Trips',
                value: overview.totalTrips.toString(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onWithdrawPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
              label: const Text(
                'Withdraw Earnings',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  const _StatColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.titleMedium.copyWith(color: Colors.white)),
        const SizedBox(height: 2),
        Text(label,
            style: AppTextStyles.labelSmall.copyWith(color: Colors.white70)),
      ],
    );
  }
}

class _ChartSection extends StatelessWidget {
  final List<DailyEarnings> weeklyActivity;

  const _ChartSection({required this.weeklyActivity});

  @override
  Widget build(BuildContext context) {
    final maxAmount = weeklyActivity.fold<double>(0, (max, day) {
      if (day.amount > max) return day.amount;
      return max;
    });
    final start = weeklyActivity.isNotEmpty ? weeklyActivity.first.date : null;
    final end = weeklyActivity.isNotEmpty ? weeklyActivity.last.date : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
              Text('Weekly Activity', style: AppTextStyles.titleSmall),
              const Spacer(),
              Text(
                  start != null && end != null
                      ? '${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d').format(end)}'
                      : '-',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textTertiary)),
            ],
          ),
          const SizedBox(height: 20),
          // Simple visual chart representation
          SizedBox(
            height: 132,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: weeklyActivity.map((item) {
                final ratio = maxAmount <= 0 ? 0 : (item.amount / maxAmount);
                return _Bar(
                  heightFactor: ratio.clamp(0.12, 1).toDouble(),
                  day: DateFormat('E').format(item.date),
                  isTarget: DateUtils.isSameDay(item.date, DateTime.now()),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double heightFactor;
  final String day;
  final bool isTarget;
  const _Bar(
      {required this.heightFactor, required this.day, this.isTarget = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 92 * heightFactor,
          decoration: BoxDecoration(
            color: isTarget ? AppColors.primary : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 8),
        Text(day,
            style: AppTextStyles.bodySmall
                .copyWith(fontSize: 10, color: AppColors.textTertiary)),
      ],
    );
  }
}

class _TransactionsSection extends StatelessWidget {
  final List<EarningsTransaction> transactions;

  const _TransactionsSection({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final visibleTransactions = transactions.take(3).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Recent Transactions', style: AppTextStyles.titleSmall),
              const Spacer(),
              TextButton(onPressed: () {}, child: const Text('View All')),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: visibleTransactions.isEmpty
                  ? const [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text('No transactions yet'),
                      ),
                    ]
                  : List.generate(visibleTransactions.length, (index) {
                      final tx = visibleTransactions[index];
                      final isNegative = tx.amount < 0;
                      final tile = _TransactionTile(
                        icon: tx.type == EarningsTransactionType.withdrawal
                            ? Icons.account_balance_wallet_outlined
                            : Icons.local_shipping_outlined,
                        title: tx.title,
                        date: DateFormat('MMM d, h:mm a').format(tx.date),
                        amount:
                            '${isNegative ? '-' : '+'}\$${tx.amount.abs().toStringAsFixed(2)}',
                        isNegative: isNegative,
                      );

                      if (index == visibleTransactions.length - 1) {
                        return tile;
                      }

                      return Column(
                        children: [
                          tile,
                          const Divider(height: 1, indent: 60),
                        ],
                      );
                    }),
            ),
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
          const Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 12),
          Text('Failed to load earnings', style: AppTextStyles.titleMedium),
          const SizedBox(height: 8),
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

class _TransactionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String date;
  final String amount;
  final bool isNegative;

  const _TransactionTile({
    required this.icon,
    required this.title,
    required this.date,
    required this.amount,
    this.isNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isNegative
              ? AppColors.errorContainer
              : AppColors.successContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            color: isNegative ? AppColors.error : AppColors.success, size: 20),
      ),
      title:
          Text(title, style: AppTextStyles.titleSmall.copyWith(fontSize: 14)),
      subtitle: Text(date,
          style:
              AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary)),
      trailing: Text(
        amount,
        style: AppTextStyles.titleMedium.copyWith(
          color: isNegative ? AppColors.error : AppColors.success,
          fontSize: 15,
        ),
      ),
    );
  }
}
