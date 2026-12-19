import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/school_registration/domain/entities/school_registration_draft.dart';

void main() {
  test('starts with today and three empty class records', () {
    final now = DateTime(2026, 12, 15);
    final draft = SchoolRegistrationDraft.initial(now: now);
    expect(draft.applicationDate, now);
    expect(draft.academicYear, '2026-2027');
    expect(draft.rows, hasLength(3));
    expect(draft.rows.first.className, isEmpty);
    expect(draft.validateSchool(), isNotEmpty);
  });

  test('validates optional row counts and preserves zero', () {
    expect(ClassRecord({'maleStudentCount': '0'}).validate(), isEmpty);
    expect(ClassRecord({'femaleStudentCount': '-1'}).validate(), isNotEmpty);
    expect(ClassRecord({'totalStudentCount': 'abc'}).validate(), isNotEmpty);
  });
}
