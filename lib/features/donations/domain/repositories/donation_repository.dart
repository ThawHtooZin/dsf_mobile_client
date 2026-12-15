import '../entities/donation_models.dart';

abstract interface class DonationRepository {
  Future<List<DonationMethod>> methods();
  Future<DonationReceipt> submit(DonationDraft draft);
}

class DonationFailure implements Exception {
  const DonationFailure(
    this.status, {
    this.fields = const {},
    this.retryAfter,
    this.unavailable = false,
  });
  final int? status;
  final bool unavailable;
  final Map<String, String> fields;
  final Duration? retryAfter;
}
