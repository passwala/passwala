/// Passwala – Transaction Model
///
/// Encapsulates wallet and payment transaction metadata.
/// Safe and non-sensitive; no raw banking or card numbers.
class TransactionModel {
  final String id;
  final String title;
  final String type; // 'Money Added', 'Payment', 'Refund'
  final String description;
  final double amount;
  final DateTime dateTime;
  final String status; // 'Success', 'Pending', 'Failed'
  final String? paymentMethodLabel; // e.g. 'UPI - GPay', 'HDFC Bank •••• 4242'
  final String? referenceId;
  final bool isCredit;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.amount,
    required this.dateTime,
    this.status = 'Success',
    this.paymentMethodLabel,
    this.referenceId,
    this.isCredit = false,
  });

  TransactionModel copyWith({
    String? id,
    String? title,
    String? type,
    String? description,
    double? amount,
    DateTime? dateTime,
    String? status,
    String? paymentMethodLabel,
    String? referenceId,
    bool? isCredit,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      paymentMethodLabel: paymentMethodLabel ?? this.paymentMethodLabel,
      referenceId: referenceId ?? this.referenceId,
      isCredit: isCredit ?? this.isCredit,
    );
  }
}

/// In-memory session store for user's transaction history.
/// Strictly empty by default to preserve zero-fake-data policy.
class TransactionSession {
  static final List<TransactionModel> transactions = [];
}
