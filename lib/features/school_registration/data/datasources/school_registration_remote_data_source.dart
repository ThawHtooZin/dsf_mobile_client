import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

import '../../../../core/network/csrf_token_manager.dart';

import '../../domain/entities/school_registration_draft.dart';

class SchoolRegistrationRemoteDataSource {
  const SchoolRegistrationRemoteDataSource(this._dio, this._cookieJar);
  final Dio _dio;
  final CookieJar _cookieJar;

  static const fields = {
    'schoolName': 'school_name',
    'village': 'village',
    'township': 'township',
    'stateRegion': 'state_region',
    'establishedYear': 'established_year',
    'classCount': 'class_count',
    'studentCount': 'student_count',
    'schoolAddress': 'school_address',
    'phone': 'phone',
    'signatoryName': 'signatory_name',
    'signatoryRole': 'signatory_role',
  };
  static const rowFields = {
    'className': 'class_name',
    'maleStudentCount': 'male_student_count',
    'femaleStudentCount': 'female_student_count',
    'totalStudentCount': 'total_student_count',
    'teacherName': 'teacher_name',
    'teacherTrainingStatus': 'teacher_training_status',
    'remarks': 'remarks',
  };

  static Future<FormData> buildForm(
    SchoolRegistrationDraft draft,
    List<int> signature,
  ) async {
    final form = FormData();
    form.fields.addAll([
      MapEntry('academic_year', draft.academicYear),
      MapEntry('application_date', draft.isoDate),
      for (final entry in fields.entries)
        MapEntry(entry.value, draft.get(entry.key).trim()),
      for (var i = 0; i < draft.rows.length; i++)
        for (final entry in rowFields.entries)
          MapEntry(
            'rows[$i][${entry.value}]',
            draft.rows[i].get(entry.key).trim(),
          ),
    ]);
    form.files.add(
      MapEntry(
        'signature_image',
        MultipartFile.fromBytes(
          signature,
          filename: draft.signatureName ?? 'signature.jpg',
        ),
      ),
    );
    return form;
  }

  Future<RegistrationReceipt> submit(SchoolRegistrationDraft draft) async {
    final token = await CsrfTokenManager(
      dio: _dio,
      cookieJar: _cookieJar,
    ).prepareStateChangingRequest();
    final form = await buildForm(draft, draft.signatureBytes!);
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/school-registers',
      data: form,
      options: Options(
        headers: {'Idempotency-Key': draft.key, 'X-XSRF-TOKEN': token},
      ),
    );
    final data = response.data?['data'] as Map<String, dynamic>;
    return RegistrationReceipt(
      data['id'] as int,
      DateTime.parse(data['submitted_at'] as String),
    );
  }
}
