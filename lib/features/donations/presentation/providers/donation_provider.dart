import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../donation_dependencies.dart';
import '../../domain/entities/donation_models.dart';
import '../../domain/repositories/donation_repository.dart';

final donationMethodsProvider =
    FutureProvider.autoDispose<List<DonationMethod>>(
      (ref) => withLoadingDeadlineFor(
        ref,
        () => ref.watch(donationRepositoryProvider).methods(),
      ),
    );

class DonationState {
  const DonationState(
    this.draft, {
    this.busy = false,
    this.uncertain = false,
    this.errors = const {},
    this.message,
    this.status,
    this.receipt,
    this.retryAt,
  });
  final DonationDraft draft;
  final bool busy, uncertain;
  final Map<String, String> errors;
  final String? message;
  final int? status;
  final DonationReceipt? receipt;
  final DateTime? retryAt;
}

final donationProvider = NotifierProvider<DonationController, DonationState>(
  DonationController.new,
);

class DonationController extends Notifier<DonationState> {
  int formRevision = 0;
  @override
  DonationState build() {
    final user = ref.read(authStateProvider).asData?.value;
    ref.listen(authStateProvider, (previous, next) {
      if (next is! AsyncData) return;
      final current = next.value;
      final draft = state.draft;
      if (current == null) {
        if (draft.userId != null) {
          formRevision++;
          state = DonationState(DonationDraft());
        }
      } else if (draft.userId != null && draft.userId != current.id) {
        formRevision++;
        state = DonationState(
          DonationDraft(
            name: current.name,
            email: current.email,
            userId: current.id,
          ),
        );
      } else if (draft.userId == current.id &&
          (state.status == 401 || state.status == 419)) {
        state = DonationState(
          draft,
          uncertain: state.uncertain,
          retryAt: state.retryAt,
        );
      } else if (draft.userId == null) {
        state = DonationState(
          draft.copyWith(
            userId: current.id,
            email: current.email,
            name: draft.name.isEmpty ? current.name : draft.name,
          ),
        );
      }
    });
    return DonationState(
      DonationDraft(
        name: user?.name ?? '',
        email: user?.email ?? '',
        userId: user?.id,
      ),
    );
  }

  void edit({
    String? name,
    String? phone,
    String? amount,
    String? message,
    int? methodId,
    List<int>? slipBytes,
    String? slipName,
  }) {
    if (state.busy || state.uncertain) return;
    state = DonationState(
      state.draft.copyWith(
        name: name,
        phone: phone,
        amount: amount,
        message: message,
        methodId: methodId,
        slipBytes: slipBytes,
        slipName: slipName,
        key: newDonationKey(),
      ),
      retryAt: state.retryAt,
    );
  }

  void clear() {
    formRevision++;
    final user = ref.read(authStateProvider).asData?.value;
    state = DonationState(
      DonationDraft(
        name: user?.name ?? '',
        email: user?.email ?? '',
        userId: user?.id,
      ),
    );
  }

  Future<void> submit(List<DonationMethod> methods, String language) async {
    if (state.busy ||
        (state.retryAt != null && DateTime.now().isBefore(state.retryAt!))) {
      return;
    }
    final user = ref.read(authStateProvider).asData?.value;
    if (user == null) {
      state = DonationState(
        state.draft,
        status: 401,
        uncertain: state.uncertain,
      );
      return;
    }
    var draft = state.draft;
    if (!state.uncertain) {
      draft = draft.copyWith(
        email: user.email,
        userId: user.id,
        language: language,
      );
    }
    if (draft.userId != user.id) return;
    final errors = draft.validate();
    if (!state.uncertain &&
        !methods.any((m) => m.id == draft.methodId && m.available)) {
      errors['method'] = 'unavailable';
    }
    if (errors.isNotEmpty) {
      state = DonationState(draft, errors: errors);
      return;
    }
    final wasUncertain = state.uncertain;
    state = DonationState(draft, busy: true, uncertain: wasUncertain);
    try {
      final receipt = await withLoadingDeadlineFor(
        ref,
        () => ref.read(donationRepositoryProvider).submit(draft),
      );
      if (!ref.mounted || state.draft.key != draft.key) return;
      formRevision++;
      state = DonationState(
        DonationDraft(name: user.name, email: user.email, userId: user.id),
        receipt: receipt,
      );
      ref.invalidate(notificationInboxProvider);
    } on DonationFailure catch (e) {
      if (!ref.mounted || state.draft.key != draft.key) return;
      if (e.status == 503) ref.invalidate(donationMethodsProvider);
      final uncertain =
          wasUncertain ||
          e.status == null ||
          (e.status! >= 500 && !e.unavailable);
      state = DonationState(
        draft,
        uncertain: uncertain,
        errors: e.fields,
        status: e.status,
        retryAt: e.status == 429
            ? DateTime.now().add(e.retryAfter ?? const Duration(minutes: 1))
            : null,
      );
    } catch (_) {
      if (!ref.mounted || state.draft.key != draft.key) return;
      state = DonationState(draft, uncertain: true);
    }
  }
}
