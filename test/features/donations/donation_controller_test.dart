import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:dhamma_school_foundation/features/donations/donation_dependencies.dart';
import 'package:dhamma_school_foundation/features/donations/domain/entities/donation_models.dart';
import 'package:dhamma_school_foundation/features/donations/domain/repositories/donation_repository.dart';
import 'package:dhamma_school_foundation/features/donations/presentation/providers/donation_provider.dart';

class TestAuth extends AuthStateController {
  @override
  Future<AuthUser?> build() async =>
      const AuthUser(id: 1, name: 'Donor', email: 'donor@example.com');
}

class TestDonations implements DonationRepository {
  final requests = <DonationDraft>[];
  @override
  Future<List<DonationMethod>> methods() async => const [
    DonationMethod(id: 2, name: 'KBZPay', available: true),
  ];
  @override
  Future<DonationReceipt> submit(DonationDraft draft) async {
    requests.add(draft);
    if (requests.length == 1) throw const DonationFailure(null);
    return DonationReceipt(9, 'pending', DateTime(2026));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'uncertain submissions retain the original payload and key on retry',
    () async {
      final repository = TestDonations();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(TestAuth.new),
          donationRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authStateProvider.future);
      final controller = container.read(donationProvider.notifier);
      controller.edit(
        amount: '1000',
        methodId: 2,
        slipBytes: [1, 2],
        slipName: 'slip.png',
      );
      final methods = await repository.methods();
      await controller.submit(methods, 'my');
      expect(container.read(donationProvider).uncertain, isTrue);
      controller.edit(amount: '2000');
      await controller.submit(methods, 'en');
      expect(repository.requests, hasLength(2));
      expect(repository.requests[0].key, repository.requests[1].key);
      expect(repository.requests[1].amount, '1000');
      expect(repository.requests[1].language, 'my');
      expect(container.read(donationProvider).receipt?.id, 9);
    },
  );
}
