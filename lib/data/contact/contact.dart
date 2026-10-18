class ContactModel {
  final String message;
  final SupportData data;

  ContactModel({
    required this.message,
    required this.data,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      message: json['message'] ?? '',
      data: SupportData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data.toJson(),
    };
  }
}

class SupportData {
  final String? phone;
  final String? telegram;
  final String? email;
  final String? instagram;
  final String? website;
  final String? supportHours;
  final String? address;

  SupportData({
    this.phone,
    this.telegram,
    this.email,
    this.instagram,
    this.website,
    this.supportHours,
    this.address,
  });

  factory SupportData.fromJson(Map<String, dynamic> json) {
    return SupportData(
      phone: json['phone'],
      telegram: json['telegram'],
      email: json['email'],
      instagram: json['instagram'],
      website: json['website'],
      supportHours: json['support_hours'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'telegram': telegram,
      'email': email,
      'instagram': instagram,
      'website': website,
      'support_hours': supportHours,
      'address': address,
    };
  }
}