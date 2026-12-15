import '../entities/school_registration_draft.dart';

abstract interface class SchoolRegistrationRepository {
  Future<RegistrationReceipt> submit(SchoolRegistrationDraft draft);
}

class RegistrationFailure implements Exception {
  const RegistrationFailure(this.status, this.errors, {this.retryAfter});
  final int? status;
  final Duration? retryAfter;
  final Map<String, String> errors;
}
