import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/loading_deadline.dart';

import '../../data/datasources/school_registration_remote_data_source.dart';
import '../../domain/entities/school_registration_draft.dart';
import '../../domain/repositories/school_registration_repository.dart';
import '../../school_registration_dependencies.dart';

class RegistrationState {
  const RegistrationState(
    this.draft, {
    this.step = 0,
    this.errors = const {},
    this.busy = false,
    this.uncertain = false,
    this.message,
    this.receipt,
  });
  final SchoolRegistrationDraft draft;
  final int step;
  final Map<String, String> errors;
  final bool busy;
  final bool uncertain;
  final String? message;
  final RegistrationReceipt? receipt;
}

final schoolRegistrationProvider =
    NotifierProvider.autoDispose<
      SchoolRegistrationController,
      RegistrationState
    >(SchoolRegistrationController.new);

class SchoolRegistrationController extends Notifier<RegistrationState> {
  DateTime? _retryAt;
  @override
  RegistrationState build() =>
      RegistrationState(SchoolRegistrationDraft.initial());

  void update(String field, String value) {
    if (state.busy || state.uncertain) return;
    final draft = state.draft;
    state = RegistrationState(
      draft.copyWith(values: {...draft.values, field: value}),
      step: state.step,
    );
  }

  void setDate(DateTime date) {
    if (state.busy || state.uncertain) return;
    state = RegistrationState(
      state.draft.copyWith(applicationDate: date),
      step: state.step,
    );
  }

  void setSignature(List<int> bytes, String name) {
    if (state.busy || state.uncertain) return;
    state = RegistrationState(
      state.draft.copyWith(signatureBytes: bytes, signatureName: name),
      step: state.step,
    );
  }

  void updateRow(int index, String field, String value) {
    if (state.busy || state.uncertain) return;
    final rows = [...state.draft.rows];
    rows[index] = rows[index].update(field, value);
    state = RegistrationState(
      state.draft.copyWith(rows: rows),
      step: state.step,
    );
  }

  void addRow() {
    if (state.busy || state.uncertain || state.draft.rows.length >= 100) return;
    state = RegistrationState(
      state.draft.copyWith(rows: [...state.draft.rows, ClassRecord()]),
      step: state.step,
    );
  }

  void removeRow(int index) {
    if (state.busy || state.uncertain || state.draft.rows.length <= 1) return;
    final rows = [...state.draft.rows]..removeAt(index);
    state = RegistrationState(
      state.draft.copyWith(rows: rows),
      step: state.step,
    );
  }

  void goTo(int step) {
    if (state.busy || state.uncertain || step < 0 || step > 3) return;
    state = RegistrationState(state.draft, step: step);
  }

  Map<String, String> _rowErrors() => {
    for (var i = 0; i < state.draft.rows.length; i++)
      for (final entry in state.draft.rows[i].validate().entries)
        'rows.$i.${entry.key}': entry.value,
  };

  void next() {
    if (state.busy || state.uncertain || state.step >= 3) return;
    final errors = switch (state.step) {
      0 => state.draft.validateSchool(),
      1 => state.draft.validateRepresentative(),
      _ => _rowErrors(),
    };
    state = errors.isEmpty
        ? RegistrationState(state.draft, step: state.step + 1)
        : RegistrationState(state.draft, step: state.step, errors: errors);
  }

  Future<void> submit() async {
    if (state.busy || state.step != 3 || state.receipt != null) return;
    if (_retryAt != null && DateTime.now().isBefore(_retryAt!)) {
      state = RegistrationState(
        state.draft,
        step: 3,
        message: 'တောင်းဆိုမှုများနေပါသည်။ ခဏစောင့်ပြီး ထပ်ကြိုးစားပါ။',
      );
      return;
    }
    final draft = state.draft;
    final schoolErrors = draft.validateSchool();
    final repErrors = draft.validateRepresentative();
    final rowErrors = _rowErrors();
    if (schoolErrors.isNotEmpty ||
        repErrors.isNotEmpty ||
        rowErrors.isNotEmpty) {
      state = RegistrationState(
        draft,
        step: schoolErrors.isNotEmpty
            ? 0
            : repErrors.isNotEmpty
            ? 1
            : 2,
        errors: {...schoolErrors, ...repErrors, ...rowErrors},
      );
      return;
    }
    state = RegistrationState(
      draft,
      step: 3,
      busy: true,
      uncertain: state.uncertain,
    );
    try {
      final receipt = await withLoadingDeadlineFor(
        ref,
        () => ref.read(schoolRegistrationRepositoryProvider).submit(draft),
      );
      if (!ref.mounted) return;
      state = RegistrationState(draft, step: 3, receipt: receipt);
    } on RegistrationFailure catch (error) {
      if (!ref.mounted) return;
      final status = error.status;
      if (status == 429) {
        _retryAt = DateTime.now().add(
          error.retryAfter ?? const Duration(minutes: 1),
        );
      }
      final uncertain = status == null || status >= 500;
      if (status == 422) {
        final reverse = {
          for (final e in SchoolRegistrationRemoteDataSource.fields.entries)
            e.value: e.key,
          'signature_image': 'signatureImage',
        };
        final rowReverse = {
          for (final e in SchoolRegistrationRemoteDataSource.rowFields.entries)
            e.value: e.key,
        };
        final mapped = <String, String>{};
        for (final entry in error.errors.entries) {
          final parts = entry.key.split('.');
          if (parts.length == 3 && parts.first == 'rows') {
            mapped['rows.${parts[1]}.${rowReverse[parts[2]] ?? parts[2]}'] =
                entry.value;
          } else {
            mapped[reverse[entry.key] ?? entry.key] = entry.value;
          }
        }
        final step =
            mapped.keys.any(
              (k) =>
                  draft.validateSchool().containsKey(k) ||
                  SchoolRegistrationRemoteDataSource.fields.keys
                      .take(6)
                      .contains(k) ||
                  k == 'application_date',
            )
            ? 0
            : mapped.keys.any((k) => !k.startsWith('rows.'))
            ? 1
            : 2;
        state = RegistrationState(
          draft,
          step: step,
          errors: mapped,
          message: 'အချက်အလက်များကို စစ်ဆေးပါ။',
        );
      } else {
        final message = switch (status) {
          419 => 'ချိတ်ဆက်မှု သက်တမ်းကုန်ပါသည်။ ထပ်ကြိုးစားပါ။',
          409 => 'ဤတောင်းဆိုမှုအမှတ်ကို အသုံးပြုပြီးဖြစ်ပါသည်။',
          429 => 'တောင်းဆိုမှုများနေပါသည်။ ခဏစောင့်ပြီး ထပ်ကြိုးစားပါ။',
          _ =>
            'သိမ်းဆည်းမှုကို အတည်မပြုနိုင်ပါ။ ထပ်ကြိုးစား၍ ရလဒ်ကို စစ်ဆေးပါ။',
        };
        state = RegistrationState(
          status == 409 ? draft.copyWith(key: newRegistrationKey()) : draft,
          step: 3,
          uncertain: uncertain,
          message: message,
        );
      }
    } catch (_) {
      if (!ref.mounted) return;
      state = RegistrationState(
        draft,
        step: 3,
        uncertain: true,
        message: 'သိမ်းဆည်းမှုကို အတည်မပြုနိုင်ပါ။ ထပ်ကြိုးစားပါ။',
      );
    }
  }
}
