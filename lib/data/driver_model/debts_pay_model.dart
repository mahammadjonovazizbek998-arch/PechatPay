class DebtPayResponse {
  final String message;

  /// Faqat message kelganda yoki data [] bo'lganda null bo'ladi
  final DebtPayData? data;

  DebtPayResponse({required this.message, this.data});

  factory DebtPayResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return DebtPayResponse(
      message: json['message']?.toString() ?? '',
      data: rawData is Map && rawData.isNotEmpty
          ? DebtPayData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }


}

class DebtPayData {
  final int remainingAmount;
  final DebtPayment? payment;

  DebtPayData({required this.remainingAmount, this.payment});

  factory DebtPayData.fromJson(Map<String, dynamic> json) {
    final rawPayment = json['payment'];
    return DebtPayData(
      remainingAmount: _toInt(json['remaining_amount']),
      payment: rawPayment is Map && rawPayment.isNotEmpty
          ? DebtPayment.fromJson(Map<String, dynamic>.from(rawPayment))
          : null,
    );
  }


}

class DebtPayment {
  final int id;
  final int amount;
  final String receivedBy;
  final DateTime? createdAt;
  final List<PaidDebtItem> debts;

  DebtPayment({
    required this.id,
    required this.amount,
    required this.receivedBy,
    required this.createdAt,
    required this.debts,
  });

  factory DebtPayment.fromJson(Map<String, dynamic> json) {
    final rawDebts = json['debts'];
    return DebtPayment(
      id: _toInt(json['id']),
      amount: _toInt(json['amount']),
      receivedBy: json['received_by']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      // debts [] yoki yo'q bo'lsa ham bo'sh ro'yxat qaytadi
      debts: rawDebts is List
          ? rawDebts
          .whereType<Map>()
          .map((e) => PaidDebtItem.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }


}

class PaidDebtItem {
  final int id;
  final String? note;
  final String status;
  final int totalAmount;
  final int paidAmount;
  final int remainingAmount;

  /// Shu to'lovdan aynan shu qarzga yo'naltirilgan summa
  final int appliedAmount;
  final DateTime? createdAt;

  PaidDebtItem({
    required this.id,
    required this.note,
    required this.status,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.appliedAmount,
    required this.createdAt,
  });

  factory PaidDebtItem.fromJson(Map<String, dynamic> json) {
    return PaidDebtItem(
      id: _toInt(json['id']),
      note: json['note']?.toString(),
      status: json['status']?.toString() ?? '',
      totalAmount: _toInt(json['total_amount']),
      paidAmount: _toInt(json['paid_amount']),
      remainingAmount: _toInt(json['remaining_amount']),
      appliedAmount: _toInt(json['applied_amount']),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'note': note,
    'status': status,
    'total_amount': totalAmount,
    'paid_amount': paidAmount,
    'remaining_amount': remainingAmount,
    'applied_amount': appliedAmount,
    'created_at': createdAt?.toIso8601String(),
  };
}

/// Server int, double yoki String yuborsa ham xato bermaydi
int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}