import 'dart:math';

String newDonationKey() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final h = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return [
    h.substring(0, 8),
    h.substring(8, 12),
    h.substring(12, 16),
    h.substring(16, 20),
    h.substring(20),
  ].join('-');
}

class DonationMethod {
  const DonationMethod({
    required this.id,
    required this.name,
    required this.available,
    this.accountName,
    this.phone,
  });
  final int id;
  final String name;
  final bool available;
  final String? accountName;
  final String? phone;

  factory DonationMethod.fromJson(Map<String, dynamic> json) => DonationMethod(
    id: json['id'] as int,
    name: (json['name'] ?? json['provider_name']) as String,
    available: json['available'] == true,
    accountName: json['account_name'] as String?,
    phone: json['phone_number'] as String?,
  );
}

class DonationDraft {
  DonationDraft({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.amount = '',
    this.message = '',
    this.methodId,
    this.slipBytes,
    this.slipName,
    this.language = 'my',
    String? key,
    this.userId,
  }) : key = key ?? newDonationKey();
  final String name, email, phone, amount, message, language, key;
  final int? methodId, userId;
  final List<int>? slipBytes;
  final String? slipName;

  DonationDraft copyWith({
    String? name,
    String? email,
    String? phone,
    String? amount,
    String? message,
    String? language,
    int? methodId,
    int? userId,
    List<int>? slipBytes,
    String? slipName,
    String? key,
  }) => DonationDraft(
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    amount: amount ?? this.amount,
    message: message ?? this.message,
    language: language ?? this.language,
    methodId: methodId ?? this.methodId,
    userId: userId ?? this.userId,
    slipBytes: slipBytes ?? this.slipBytes,
    slipName: slipName ?? this.slipName,
    key: key ?? this.key,
  );

  Map<String, String> validate() {
    final errors = <String, String>{};
    if (name.trim().isEmpty || name.length > 255) errors['name'] = 'required';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim()) ||
        email.length > 255) {
      errors['email'] = 'invalid';
    }
    if (phone.isNotEmpty &&
        (phone.length > 32 ||
            !RegExp(r'^\+?[0-9][0-9\s()-]{5,30}$').hasMatch(phone.trim()))) {
      errors['phone'] = 'invalid';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(amount.trim()) ||
        (int.tryParse(amount.trim()) ?? 0) < 1) {
      errors['amount'] = 'invalid';
    }
    if (message.length > 2000) errors['message'] = 'invalid';
    if (methodId == null) errors['method'] = 'required';
    if (slipBytes == null || slipName == null) errors['slip'] = 'required';
    return errors;
  }
}

class DonationReceipt {
  const DonationReceipt(this.id, this.status, this.submittedAt);
  final int id;
  final String status;
  final DateTime submittedAt;
}
