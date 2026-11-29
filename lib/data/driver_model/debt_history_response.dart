/// Haydovchi qarz va to'lov tarixi javobi
class DebtHistoryResponse {
  final String message;
  final List<DebtHistoryItem> data;
  final DebtHistoryMeta meta;

  DebtHistoryResponse({
    required this.message,
    required this.data,
    required this.meta,
  });

  factory DebtHistoryResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final rawMeta = json['meta'];
    return DebtHistoryResponse(
      message: json['message']?.toString() ?? '',
      data: rawData is List
          ? rawData
          .whereType<Map>()
          .map(
            (e) => DebtHistoryItem.fromJson(Map<String, dynamic>.from(e)),
      )
          .toList()
          : [],
      meta: DebtHistoryMeta.fromJson(
        rawMeta is Map ? Map<String, dynamic>.from(rawMeta) : {},
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'message': message,
    'data': data.map((e) => e.toJson()).toList(),
    'meta': meta.toJson(),
  };
}

/// Ro'yxatdagi bitta element: "payment" yoki "debt".
/// type ga qarab faqat bittasi (payment yoki debt) to'ldiriladi.
class DebtHistoryItem {
  final String type;
  final DateTime? createdAt;
  final HistoryPayment? payment;
  final HistoryDebt? debt;

  DebtHistoryItem({
    required this.type,
    required this.createdAt,
    required this.payment,
    required this.debt,
  });

  bool get isPayment => type == 'payment';
  bool get isDebt => type == 'debt';

  factory DebtHistoryItem.fromJson(Map<String, dynamic> json) {
    final type = json['type']?.toString() ?? '';
    final raw = json['data'];
    final map = raw is Map ? Map<String, dynamic>.from(raw) : null;

    return DebtHistoryItem(
      type: type,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      payment: type == 'payment' && map != null
          ? HistoryPayment.fromJson(map)
          : null,
      debt: type == 'debt' && map != null ? HistoryDebt.fromJson(map) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'created_at': createdAt?.toIso8601String(),
    'data': isPayment ? payment?.toJson() : debt?.toJson(),
  };
}

// ---------------------------------------------------------------------------
// type == "payment"
// ---------------------------------------------------------------------------

/// To'lov va u yopgan qarzlar
class HistoryPayment {
  final int id;
  final int amount;
  final String receivedBy;
  final DateTime? createdAt;
  final List<HistoryPaymentDebt> debts;

  HistoryPayment({
    required this.id,
    required this.amount,
    required this.receivedBy,
    required this.createdAt,
    required this.debts,
  });

  factory HistoryPayment.fromJson(Map<String, dynamic> json) {
    final rawDebts = json['debts'];
    return HistoryPayment(
      id: _toInt(json['id']),
      amount: _toInt(json['amount']),
      receivedBy: json['received_by']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      debts: rawDebts is List
          ? rawDebts
          .whereType<Map>()
          .map(
            (e) =>
            HistoryPaymentDebt.fromJson(Map<String, dynamic>.from(e)),
      )
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'received_by': receivedBy,
    'created_at': createdAt?.toIso8601String(),
    'debts': debts.map((e) => e.toJson()).toList(),
  };
}

/// To'lov ichidagi qarz (applied_amount: shu to'lovdan shu qarzga ketgan summa)
class HistoryPaymentDebt {
  final int id;
  final String? note;
  final String status;
  final int totalAmount;
  final int paidAmount;
  final int remainingAmount;
  final int appliedAmount;
  final DateTime? createdAt;

  HistoryPaymentDebt({
    required this.id,
    required this.note,
    required this.status,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.appliedAmount,
    required this.createdAt,
  });

  factory HistoryPaymentDebt.fromJson(Map<String, dynamic> json) {
    return HistoryPaymentDebt(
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

// ---------------------------------------------------------------------------
// type == "debt"
// ---------------------------------------------------------------------------

/// Qarz va uni yopgan to'lovlar
class HistoryDebt {
  final int id;
  final String type;
  final String status;
  final int totalAmount;
  final int paidAmount;
  final int remainingAmount;
  final String? note;
  final String createdBy;
  final DateTime? createdAt;
  final List<HistoryDebtPayment> payments;

  HistoryDebt({
    required this.id,
    required this.type,
    required this.status,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.note,
    required this.createdBy,
    required this.createdAt,
    required this.payments,
  });

  /// To'liq to'langanmi
  bool get isPaid => status == 'paid';

  factory HistoryDebt.fromJson(Map<String, dynamic> json) {
    final rawPayments = json['payments'];
    return HistoryDebt(
      id: _toInt(json['id']),
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      totalAmount: _toInt(json['total_amount']),
      paidAmount: _toInt(json['paid_amount']),
      remainingAmount: _toInt(json['remaining_amount']),
      note: json['note']?.toString(),
      createdBy: json['created_by']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      payments: rawPayments is List
          ? rawPayments
          .whereType<Map>()
          .map(
            (e) =>
            HistoryDebtPayment.fromJson(Map<String, dynamic>.from(e)),
      )
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'status': status,
    'total_amount': totalAmount,
    'paid_amount': paidAmount,
    'remaining_amount': remainingAmount,
    'note': note,
    'created_by': createdBy,
    'created_at': createdAt?.toIso8601String(),
    'payments': payments.map((e) => e.toJson()).toList(),
  };
}

/// Qarz ichidagi to'lov (applied_amount: shu to'lovdan shu qarzga ketgan summa)
class HistoryDebtPayment {
  final int id;
  final int amount;
  final int appliedAmount;
  final String receivedBy;
  final DateTime? createdAt;

  HistoryDebtPayment({
    required this.id,
    required this.amount,
    required this.appliedAmount,
    required this.receivedBy,
    required this.createdAt,
  });

  factory HistoryDebtPayment.fromJson(Map<String, dynamic> json) {
    return HistoryDebtPayment(
      id: _toInt(json['id']),
      amount: _toInt(json['amount']),
      appliedAmount: _toInt(json['applied_amount']),
      receivedBy: json['received_by']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'applied_amount': appliedAmount,
    'received_by': receivedBy,
    'created_at': createdAt?.toIso8601String(),
  };
}

// ---------------------------------------------------------------------------
// meta
// ---------------------------------------------------------------------------

class DebtHistoryMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  DebtHistoryMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  /// Keyingi sahifa bormi
  bool get hasMore => currentPage < lastPage;

  factory DebtHistoryMeta.fromJson(Map<String, dynamic> json) {
    return DebtHistoryMeta(
      currentPage: _toInt(json['current_page']),
      lastPage: _toInt(json['last_page']),
      perPage: _toInt(json['per_page']),
      total: _toInt(json['total']),
    );
  }

  Map<String, dynamic> toJson() => {
    'current_page': currentPage,
    'last_page': lastPage,
    'per_page': perPage,
    'total': total,
  };
}

/// Server int, double yoki String yuborsa ham xato bermaydi
int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}