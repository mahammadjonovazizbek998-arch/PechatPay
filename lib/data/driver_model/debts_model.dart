class DebtCreateResponse {
  final String message;

  /// Faqat message kelganda yoki data [] bo'lganda null bo'ladi
  final DebtCreateData? data;

  DebtCreateResponse({required this.message, this.data});

  factory DebtCreateResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return DebtCreateResponse(
      message: json['message']?.toString() ?? '',
      // data: Map bo'lsagina o'qiladi. null yoki [] bo'lsa null qoladi.
      data: rawData is Map && rawData.isNotEmpty
          ? DebtCreateData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

class DebtCreateData {
  final DebtItem? debt;
  final DebtSummary? summary;

  DebtCreateData({this.debt, this.summary});

  factory DebtCreateData.fromJson(Map<String, dynamic> json) {
    final rawDebt = json['debt'];
    final rawSummary = json['summary'];
    return DebtCreateData(
      debt: rawDebt is Map && rawDebt.isNotEmpty
          ? DebtItem.fromJson(Map<String, dynamic>.from(rawDebt))
          : null,
      summary: rawSummary is Map && rawSummary.isNotEmpty
          ? DebtSummary.fromJson(Map<String, dynamic>.from(rawSummary))
          : null,
    );
  }
}

class DebtItem {
  final int id;
  final String type;
  final String status;
  final int totalAmount;
  final int paidAmount;
  final int remainingAmount;
  final String? note;
  final String createdBy;
  final DateTime? createdAt;

  DebtItem({
    required this.id,
    required this.type,
    required this.status,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.note,
    required this.createdBy,
    required this.createdAt,
  });

  factory DebtItem.fromJson(Map<String, dynamic> json) {
    return DebtItem(
      id: _toInt(json['id']),
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      totalAmount: _toInt(json['total_amount']),
      paidAmount: _toInt(json['paid_amount']),
      remainingAmount: _toInt(json['remaining_amount']),
      note: json['note']?.toString(),
      createdBy: json['created_by']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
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
  };
}

class DebtSummary {
  final int totalDebt;
  final int paidAmount;
  final int remainingAmount;

  DebtSummary({
    required this.totalDebt,
    required this.paidAmount,
    required this.remainingAmount,
  });

  factory DebtSummary.fromJson(Map<String, dynamic> json) {
    return DebtSummary(
      totalDebt: _toInt(json['total_debt']),
      paidAmount: _toInt(json['paid_amount']),
      remainingAmount: _toInt(json['remaining_amount']),
    );
  }

  Map<String, dynamic> toJson() => {
    'total_debt': totalDebt,
    'paid_amount': paidAmount,
    'remaining_amount': remainingAmount,
  };
}

/// Server int, double yoki String yuborsa ham xato bermaydi
int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
