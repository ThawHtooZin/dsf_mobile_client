import 'dart:math';

String newRegistrationKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class ClassRecord {
  ClassRecord([this.values = const {}]) : id = Object();
  ClassRecord._(this.id, this.values);

  final Object id;
  final Map<String, String> values;
  String get className => values['className'] ?? '';
  String get(String key) => values[key] ?? '';
  ClassRecord update(String key, String value) =>
      ClassRecord._(id, {...values, key: value});
  Map<String, String> validate() {
    final errors = <String, String>{};
    for (final key in [
      'maleStudentCount',
      'femaleStudentCount',
      'totalStudentCount',
    ]) {
      final value = get(key).trim();
      if (value.isNotEmpty &&
          (int.tryParse(value) == null || int.parse(value) < 0)) {
        errors[key] = 'သုည သို့မဟုတ် အပေါင်းကိန်း ဖြည့်ပါ။';
      }
    }
    for (final entry in const {
      'className': 80,
      'teacherName': 255,
      'teacherTrainingStatus': 100,
      'remarks': 2000,
    }.entries) {
      if (get(entry.key).length > entry.value) {
        errors[entry.key] = 'စာလုံးရေ ကန့်သတ်ချက် ကျော်နေပါသည်။';
      }
    }
    return errors;
  }
}

class SchoolRegistrationDraft {
  SchoolRegistrationDraft({
    required this.applicationDate,
    required this.key,
    this.values = const {},
    List<ClassRecord>? rows,
    this.signatureBytes,
    this.signatureName,
  }) : rows = rows ?? List.generate(3, (_) => ClassRecord());

  factory SchoolRegistrationDraft.initial({DateTime? now}) {
    final date = now ?? DateTime.now();
    return SchoolRegistrationDraft(
      applicationDate: DateTime(date.year, date.month, date.day),
      key: newRegistrationKey(),
    );
  }

  final DateTime applicationDate;
  final String key;
  final Map<String, String> values;
  final List<ClassRecord> rows;
  final List<int>? signatureBytes;
  final String? signatureName;
  String get academicYear => '2026-2027';
  String get(String field) => values[field] ?? '';
  String get isoDate =>
      '${applicationDate.year.toString().padLeft(4, '0')}-${applicationDate.month.toString().padLeft(2, '0')}-${applicationDate.day.toString().padLeft(2, '0')}';

  SchoolRegistrationDraft copyWith({
    DateTime? applicationDate,
    String? key,
    Map<String, String>? values,
    List<ClassRecord>? rows,
    List<int>? signatureBytes,
    String? signatureName,
  }) => SchoolRegistrationDraft(
    applicationDate: applicationDate ?? this.applicationDate,
    key: key ?? this.key,
    values: values ?? this.values,
    rows: rows ?? this.rows,
    signatureBytes: signatureBytes ?? this.signatureBytes,
    signatureName: signatureName ?? this.signatureName,
  );

  Map<String, String> validateSchool() => _validate(
    required: [
      'schoolName',
      'township',
      'stateRegion',
      'establishedYear',
      'classCount',
      'studentCount',
    ],
    limits: const {
      'schoolName': 255,
      'village': 255,
      'township': 255,
      'stateRegion': 255,
      'establishedYear': 20,
    },
    numbers: const {'classCount': (1, 65535), 'studentCount': (0, null)},
  );

  Map<String, String> validateRepresentative() {
    final errors = _validate(
      required: ['schoolAddress', 'phone', 'signatoryName'],
      limits: const {
        'schoolAddress': 2000,
        'phone': 32,
        'signatoryName': 255,
        'signatoryRole': 100,
      },
      numbers: const {},
    );
    if (signatureBytes == null || signatureName == null) {
      errors['signatureImage'] = 'လက်မှတ်ပုံ ရွေးချယ်ပါ။';
    }
    return errors;
  }

  Map<String, String> _validate({
    required List<String> required,
    required Map<String, int> limits,
    required Map<String, (int, int?)> numbers,
  }) {
    final errors = <String, String>{};
    for (final field in required) {
      if (get(field).trim().isEmpty) errors[field] = 'မဖြစ်မနေ ဖြည့်သွင်းပါ။';
    }
    for (final entry in limits.entries) {
      if (get(entry.key).length > entry.value) {
        errors[entry.key] = 'စာလုံးရေ ကန့်သတ်ချက် ကျော်နေပါသည်။';
      }
    }
    for (final entry in numbers.entries) {
      final n = int.tryParse(get(entry.key).trim());
      if (n == null ||
          n < entry.value.$1 ||
          (entry.value.$2 != null && n > entry.value.$2!)) {
        errors[entry.key] = 'မှန်ကန်သော အရေအတွက် ဖြည့်ပါ။';
      }
    }
    return errors;
  }
}

class RegistrationReceipt {
  const RegistrationReceipt(this.id, this.submittedAt);
  final int id;
  final DateTime submittedAt;
}
