import 'models/vendor_transaction.dart';

/// In-memory state store for Vendor Earnings, Transactions, and Payout Records.
/// Strictly follows honest data policy: starts with an empty collection.
class VendorFinanceStore {
  static final VendorFinanceStore instance = VendorFinanceStore._internal();

  VendorFinanceStore._internal() {
    _transactions =
        []; // Strictly empty: zero fabricated transactions or earnings
  }

  late List<VendorTransaction> _transactions;

  /// The balance the server holds (set after the earnings are loaded). When
  /// set, it is the truth: it already counts withdrawals that are waiting.
  double? serverBalance;
  double minPayout = 100;

  /// Replaces the ledger with the server's (earnings, withdrawals).
  void replaceAll(
    List<VendorTransaction> items, {
    double? balance,
    double? min,
  }) {
    _transactions = items;
    serverBalance = balance;
    if (min != null) minPayout = min;
  }

  List<VendorTransaction> get transactions => List.unmodifiable(_transactions);

  bool get hasTransactions => _transactions.isNotEmpty;

  // Honest metrics derived strictly from actual local transaction records (starts at 0.0)
  double get totalEarnings {
    double total = 0.0;
    for (final t in _transactions.where(
      (tx) => tx.status == TransactionStatus.completed,
    )) {
      if (t.type.isCredit) {
        total += t.amount;
      } else if (t.type == TransactionType.refund ||
          t.type == TransactionType.platformFee) {
        total -= t.amount;
      }
    }
    return total < 0 ? 0.0 : total;
  }

  double get availableBalance {
    if (serverBalance != null) return serverBalance!;
    double bal = 0.0;
    for (final t in _transactions.where(
      (tx) => tx.status == TransactionStatus.completed,
    )) {
      if (t.type.isCredit) {
        bal += t.amount;
      } else if (t.type == TransactionType.payout ||
          t.type == TransactionType.refund ||
          t.type == TransactionType.platformFee) {
        bal -= t.amount;
      }
    }
    return bal < 0 ? 0.0 : bal;
  }

  double get pendingSettlement {
    double pending = 0.0;
    for (final t in _transactions.where(
      (tx) => tx.status == TransactionStatus.pending,
    )) {
      if (t.type.isCredit) {
        pending += t.amount;
      }
    }
    return pending;
  }

  double get paidOutTotal {
    double paid = 0.0;
    for (final t in _transactions.where(
      (tx) =>
          tx.type == TransactionType.payout &&
          tx.status == TransactionStatus.completed,
    )) {
      paid += t.amount;
    }
    return paid;
  }

  VendorTransaction? findTransactionById(String id) {
    final matches = _transactions.where(
      (t) => t.id == id || t.referenceId == id,
    );
    return matches.isNotEmpty ? matches.first : null;
  }

  /// Empties all transactions (logout / account delete).
  void clear() {
    _transactions = [];
    serverBalance = null;
  }

  void addTransaction(VendorTransaction txn) {
    _transactions.add(txn);
  }
}
