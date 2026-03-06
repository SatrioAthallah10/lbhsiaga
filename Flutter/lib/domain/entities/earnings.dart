enum EarningsTransactionType { earning, withdrawal }

class EarningsTransaction {
  final String id;
  final String title;
  final DateTime date;
  final double amount;
  final EarningsTransactionType type;
  final String status;

  const EarningsTransaction({
    required this.id,
    required this.title,
    required this.date,
    required this.amount,
    required this.type,
    required this.status,
  });
}

class DailyEarnings {
  final DateTime date;
  final double amount;

  const DailyEarnings({
    required this.date,
    required this.amount,
  });
}

class EarningsOverview {
  final double totalEarnings;
  final double thisWeekEarnings;
  final double todayEarnings;
  final int totalTrips;
  final double availableBalance;
  final List<DailyEarnings> weeklyActivity;
  final List<EarningsTransaction> transactions;

  const EarningsOverview({
    required this.totalEarnings,
    required this.thisWeekEarnings,
    required this.todayEarnings,
    required this.totalTrips,
    required this.availableBalance,
    required this.weeklyActivity,
    required this.transactions,
  });
}

class WithdrawalInput {
  final double amount;
  final String paymentMethod;
  final String bankName;
  final String accountNumber;
  final String accountHolderName;

  const WithdrawalInput({
    required this.amount,
    required this.paymentMethod,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolderName,
  });
}

class WithdrawalResult {
  final String transactionId;
  final String status;
  final String message;

  const WithdrawalResult({
    required this.transactionId,
    required this.status,
    required this.message,
  });
}
