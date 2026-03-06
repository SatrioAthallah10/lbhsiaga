import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/domain/entities/earnings.dart';
import 'package:driver_delivery_app/presentation/providers/earnings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

String _formatCurrency(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}

class WithdrawEarningsScreen extends ConsumerStatefulWidget {
  const WithdrawEarningsScreen({super.key});

  @override
  ConsumerState<WithdrawEarningsScreen> createState() =>
      _WithdrawEarningsScreenState();
}

class _WithdrawEarningsScreenState extends ConsumerState<WithdrawEarningsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountHolderController = TextEditingController();

  String _selectedPaymentMethod = 'Bank Transfer';
  final List<String> _paymentMethods = ['Bank Transfer', 'PayPal', 'GoPay'];

  @override
  void dispose() {
    _amountController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  double get _transactionFee {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    return amount * 0.015;
  }

  Future<void> _onWithdrawPressed(double availableBalance) async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final request = WithdrawalInput(
      amount: amount,
      paymentMethod: _selectedPaymentMethod,
      bankName: _bankNameController.text.trim(),
      accountNumber: _accountNumberController.text.trim(),
      accountHolderName: _accountHolderController.text.trim(),
    );

    final result =
        await ref.read(withdrawalControllerProvider.notifier).submit(request);
    if (!mounted) return;

    if (result == null) {
      final error = ref.read(withdrawalControllerProvider).error;
      final message = error?.toString() ?? 'Failed to submit withdrawal.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message.replaceFirst('Exception: ', ''))),
      );
      return;
    }

    _showSuccessDialog(amount: amount, message: result.message);

    if (amount >= availableBalance) {
      _amountController.clear();
    }
  }

  void _showSuccessDialog({required double amount, required String message}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.successContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.success,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text('Withdrawal Requested', style: AppTextStyles.titleMedium),
            const SizedBox(height: 8),
            Text(
              '${_formatCurrency(amount)} submitted. $message',
              style:
                  AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(withdrawalControllerProvider.notifier).clearState();
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overviewAsync = ref.watch(earningsOverviewProvider);
    final withdrawalState = ref.watch(withdrawalControllerProvider);
    final isSubmitting = withdrawalState.isLoading;

    final overview = overviewAsync.value;
    final isInitialLoading = overviewAsync.isLoading && overview == null;
    final hasInitialError = overviewAsync.hasError && overview == null;

    final availableBalance = overview?.availableBalance ?? 0.0;
    final withdrawals = (overview?.transactions ?? const [])
        .where((transaction) =>
            transaction.type == EarningsTransactionType.withdrawal)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Withdraw Earnings'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(earningsOverviewProvider.notifier).fetchOverview(),
          ),
        ],
      ),
      body: SafeArea(
        child: isInitialLoading
            ? const Center(child: CircularProgressIndicator())
            : hasInitialError
                ? _WithdrawErrorState(
                    onRetry: () =>
                        ref.read(earningsOverviewProvider.notifier).fetchOverview(),
                  )
            : SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BalanceCard(balance: availableBalance),
                      const SizedBox(height: 24),
                      Text('Withdraw Funds', style: AppTextStyles.titleSmall),
                      const SizedBox(height: 16),
                      _buildLabel('Withdrawal Amount'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _amountController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        decoration: _inputDecoration(
                          hint: '0.00',
                          prefixIcon:
                              const Icon(Icons.attach_money_rounded, size: 20),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an amount';
                          }
                          final amount = double.tryParse(value);
                          if (amount == null || amount <= 0) {
                            return 'Amount must be greater than zero';
                          }
                          if (amount < 10) {
                            return 'Minimum withdrawal is ${_formatCurrency(10)}';
                          }
                          if (amount > availableBalance) {
                            return 'Amount exceeds your available balance';
                          }
                          return null;
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Select Payment Method'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedPaymentMethod,
                        decoration: _inputDecoration(hint: 'Choose method'),
                        items: _paymentMethods
                            .map((method) =>
                                DropdownMenuItem(value: method, child: Text(method)))
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _selectedPaymentMethod = value!),
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Bank Name'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _bankNameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(hint: 'e.g. Chase Bank'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Bank name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Account Number'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _accountNumberController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: _inputDecoration(hint: 'Enter account number'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Account number is required';
                          }
                          if (value.trim().length < 6) {
                            return 'Account number is too short';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Account Holder Name'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _accountHolderController,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            _inputDecoration(hint: 'Full name on account'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Account holder name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      _InfoNotes(
                        minWithdrawal: 10.0,
                        transactionFee: _transactionFee,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isSubmitting
                              ? null
                              : () => _onWithdrawPressed(availableBalance),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Withdraw Funds',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Text('Withdraw History', style: AppTextStyles.titleSmall),
                          const Spacer(),
                          if (overviewAsync.isLoading && overviewAsync.value != null)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _WithdrawalHistoryList(transactions: withdrawals),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
      );

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;

  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Available Balance',
                style: AppTextStyles.labelLarge.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _formatCurrency(balance),
            style: AppTextStyles.headlineLarge.copyWith(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You can withdraw your earnings anytime.',
            style: AppTextStyles.bodySmall.copyWith(color: Colors.white60),
          ),
        ],
      ),
    );
  }
}

class _WithdrawErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _WithdrawErrorState({required this.onRetry});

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
          Text('Failed to load balance', style: AppTextStyles.titleMedium),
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

class _InfoNotes extends StatelessWidget {
  final double minWithdrawal;
  final double transactionFee;

  const _InfoNotes({
    required this.minWithdrawal,
    required this.transactionFee,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.info_outline_rounded,
            label: 'Min withdrawal amount: ${_formatCurrency(minWithdrawal)}',
          ),
          const SizedBox(height: 8),
          const _InfoRow(
            icon: Icons.access_time_rounded,
            label: 'Processing time: 1-3 business days',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.receipt_long_outlined,
            label: transactionFee > 0
                ? 'Transaction fee: ${_formatCurrency(transactionFee)} (1.5%)'
                : 'Transaction fee: 1.5% of withdrawal amount',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _WithdrawalHistoryList extends StatelessWidget {
  final List<EarningsTransaction> transactions;

  const _WithdrawalHistoryList({required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: transactions.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No withdrawal transactions yet',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            )
          : Column(
              children: List.generate(transactions.length, (index) {
                final transaction = transactions[index];
                final isLast = index == transactions.length - 1;
                return Column(
                  children: [
                    _WithdrawalTile(transaction: transaction),
                    if (!isLast) const Divider(height: 1, indent: 60),
                  ],
                );
              }),
            ),
    );
  }
}

class _WithdrawalTile extends StatelessWidget {
  final EarningsTransaction transaction;

  const _WithdrawalTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = transaction.status.toLowerCase();
    final isCompleted = normalizedStatus == 'completed' ||
        normalizedStatus == 'success' ||
        normalizedStatus == 'approved' ||
        normalizedStatus == 'paid';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isCompleted ? AppColors.successContainer : AppColors.warningContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.account_balance_outlined,
          size: 18,
          color: isCompleted ? AppColors.success : AppColors.warning,
        ),
      ),
      title: Text(
        transaction.title,
        style: AppTextStyles.titleSmall.copyWith(fontSize: 14),
      ),
      subtitle: Text(
        DateFormat('MMM d, yyyy').format(transaction.date),
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatCurrency(-transaction.amount.abs()),
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.error,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color:
                  isCompleted ? AppColors.successContainer : AppColors.warningContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isCompleted ? 'Completed' : 'Pending',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isCompleted ? AppColors.success : AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
