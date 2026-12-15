import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../providers/school_registration_provider.dart';
import '../widgets/class_records_step.dart';
import '../widgets/registration_field.dart';
import '../widgets/registration_review_step.dart';
import '../widgets/registration_step_header.dart';
import '../widgets/representative_step.dart';
import '../widgets/school_details_step.dart';

class SchoolRegistrationPage extends ConsumerStatefulWidget {
  const SchoolRegistrationPage({super.key});

  @override
  ConsumerState<SchoolRegistrationPage> createState() =>
      _SchoolRegistrationPageState();
}

class _SchoolRegistrationPageState
    extends ConsumerState<SchoolRegistrationPage> {
  final _formFocus = FocusScopeNode(
    traversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
  );

  @override
  void dispose() {
    _formFocus.dispose();
    super.dispose();
  }

  RegistrationInputFocusNode? _nextInput(
    int step,
    Map<String, String> validationErrors,
  ) {
    final focused = FocusManager.instance.primaryFocus;
    final scope = switch (step) {
      0 || 1 when validationErrors.isNotEmpty => _formFocus,
      2 when focused is RegistrationInputFocusNode => focused.enclosingScope,
      _ => null,
    };
    if (scope == null) return null;

    final inputs = scope.traversalDescendants
        .whereType<RegistrationInputFocusNode>()
        .toList();
    final currentIndex = inputs.indexWhere((input) => input == focused);
    if (currentIndex >= 0 && currentIndex + 1 < inputs.length) {
      return inputs[currentIndex + 1];
    }
    return inputs
        .where((input) => validationErrors.containsKey(input.field))
        .firstOrNull;
  }

  Future<void> back() async {
    final state = ref.read(schoolRegistrationProvider);
    if (state.busy) return;
    if (state.receipt == null && !state.uncertain && state.step > 0) {
      ref.read(schoolRegistrationProvider.notifier).goTo(state.step - 1);
      return;
    }
    if (state.receipt == null) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('စာရင်းသွင်းမှုမှ ထွက်မလား။'),
          content: Text(
            state.uncertain
                ? 'သိမ်းဆည်းမှုကို အတည်မပြုရသေးပါ။ ထပ်ကြိုးစားပြီး ရလဒ်ကို စစ်ဆေးရန် အကြံပြုပါသည်။'
                : 'ဖြည့်ထားသော အချက်အလက်များ ပျောက်ဆုံးပါမည်။',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('ဆက်ဖြည့်ရန်'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('ထွက်ရန်'),
            ),
          ],
        ),
      );
      if (leave != true || !context.mounted) return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/more');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(schoolRegistrationProvider);
    final controller = ref.read(schoolRegistrationProvider.notifier);
    final draft = state.draft;
    final validationErrors = switch (state.step) {
      0 => draft.validateSchool(),
      1 => draft.validateRepresentative(),
      _ => const <String, String>{},
    };
    return PopScope(
      canPop: state.receipt != null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: back,
          ),
          title: const Text('ကျောင်းမှတ်ပုံတင်'),
        ),
        body: state.receipt != null
            ? Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 64,
                          color: DsfColors.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'စာရင်းသွင်းမှု အောင်မြင်ပါသည်။',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'အမှတ်စဉ် ${state.receipt!.id}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: back,
                          child: const Text('ပြီးပါပြီ'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : Column(
                children: [
                  RegistrationStepHeader(step: state.step),
                  Expanded(
                    child: FocusScope(
                      node: _formFocus,
                      child: state.step == 2
                          ? ClassRecordsStep(
                              rows: draft.rows,
                              errors: state.errors,
                              onChange: controller.updateRow,
                              onAdd: controller.addRow,
                              onRemove: controller.removeRow,
                            )
                          : SingleChildScrollView(
                              key: ValueKey(state.step),
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                20,
                                20,
                                12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (state.message != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: Text(
                                        state.message!,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.error,
                                        ),
                                      ),
                                    ),
                                  if (state.step == 0)
                                    SchoolDetailsStep(
                                      draft: draft,
                                      errors: state.errors,
                                      onChange: controller.update,
                                      onDate: controller.setDate,
                                    ),
                                  if (state.step == 1)
                                    RepresentativeStep(
                                      draft: draft,
                                      errors: state.errors,
                                      onChange: controller.update,
                                      onSignature: controller.setSignature,
                                    ),
                                  if (state.step == 3)
                                    RegistrationReviewStep(
                                      draft: draft,
                                      onEdit: controller.goTo,
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      decoration: const BoxDecoration(
                        color: DsfColors.surface,
                        border: Border(
                          top: BorderSide(color: DsfColors.border),
                        ),
                      ),
                      child: ListenableBuilder(
                        listenable: FocusManager.instance,
                        builder: (context, _) => LayoutBuilder(
                          builder: (context, constraints) {
                            final nextInput = _nextInput(
                              state.step,
                              validationErrors,
                            );
                            final showNextInput =
                                nextInput != null ||
                                validationErrors.isNotEmpty;
                            void advance() {
                              if (nextInput == null) {
                                controller.next();
                                return;
                              }
                              if (nextInput.hasPrimaryFocus) {
                                controller.next();
                              }
                              FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
                                nextInput,
                                alignment: 0.3,
                              );
                            }

                            final showBack = state.step > 0 && !state.uncertain;
                            final stacked =
                                showBack &&
                                (constraints.maxWidth < 320 ||
                                    MediaQuery.textScalerOf(context).scale(14) >
                                        21);
                            final backButton = OutlinedButton(
                              onPressed: state.busy ? null : back,
                              child: const Text('နောက်သို့'),
                            );
                            final primary = FilledButton(
                              onPressed: state.busy
                                  ? null
                                  : state.step == 3
                                  ? controller.submit
                                  : advance,
                              child: state.busy
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      state.step < 3
                                          ? showNextInput
                                                ? 'နောက်ထပ်ဖြည့်ရန်'
                                                : 'နောက်တစ်ဆင့်သို့'
                                          : state.uncertain
                                          ? 'ထပ်ကြိုးစားရန်'
                                          : 'စာရင်းသွင်းရန်',
                                    ),
                            );
                            if (stacked) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  primary,
                                  const SizedBox(height: 8),
                                  backButton,
                                ],
                              );
                            }
                            return Row(
                              children: [
                                if (showBack) ...[
                                  backButton,
                                  const SizedBox(width: 12),
                                ],
                                Expanded(child: primary),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
