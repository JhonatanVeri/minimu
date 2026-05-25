// =============================================================================
// Archivo      : lib/features/superadmin/data/sa_repository.dart
// Descripción  : Repositorio de datos para el módulo superadmin.
//                Gestiona instituciones (CRUD global), solicitudes de onboarding,
//                usuarios del sistema y tickets de soporte.
// Autor        : Jhonatan Felipe Vera Rico
// Creado       : 2026-05-25
// Dependencias : dio_client, api_constants, InstitutionModel, rector/teacher models
// =============================================================================

import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/domain/institution_model.dart';
import '../../rector/data/rector_repository.dart';
import '../../teacher/data/teacher_repository.dart';

class InstitutionRequest {
  final String id;
  final String institutionName;
  final String nit;
  final String rectorName;
  final String rectorEmail;
  final String? rectorPhone;
  final String? city;
  final String country;
  final String status;
  final String? rejectionReason;
  final String createdAt;

  const InstitutionRequest({
    required this.id,
    required this.institutionName,
    required this.nit,
    required this.rectorName,
    required this.rectorEmail,
    this.rectorPhone,
    this.city,
    required this.country,
    required this.status,
    this.rejectionReason,
    required this.createdAt,
  });

  factory InstitutionRequest.fromJson(Map<String, dynamic> j) =>
      InstitutionRequest(
        id: j['id'] as String,
        institutionName: j['institution_name'] as String,
        nit: j['nit'] as String,
        rectorName: j['rector_name'] as String,
        rectorEmail: j['rector_email'] as String,
        rectorPhone: j['rector_phone'] as String?,
        city: j['city'] as String?,
        country: (j['country'] as String?) ?? 'Colombia',
        status: j['status'] as String,
        rejectionReason: j['rejection_reason'] as String?,
        createdAt: j['created_at'] as String,
      );

  bool get isPending => status == 'PENDING';
}

class SaRepository {
  // ── Instituciones ──────────────────────────────────────────────────────────

  Future<List<InstitutionModel>> getInstitutions() async {
    final res = await dio.get(ApiConstants.institutions);
    final list = res.data is List ? res.data as List : [];
    return list
        .cast<Map<String, dynamic>>()
        .map(InstitutionModel.fromJson)
        .toList();
  }

  Future<InstitutionModel> createInstitution(
      Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.institutions, data: data);
    return InstitutionModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<InstitutionModel> updateInstitution(
    String id,
    Map<String, dynamic> data,
  ) async {
    final res = await dio.patch('${ApiConstants.institutions}$id/', data: data);
    return InstitutionModel.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Solicitudes ────────────────────────────────────────────────────────────

  Future<List<InstitutionRequest>> getRequests({String? status}) async {
    final res = await dio.get(
      ApiConstants.requests,
      queryParameters: status != null ? {'status': status} : null,
    );
    final list = res.data is List ? res.data as List : [];
    return list
        .cast<Map<String, dynamic>>()
        .map(InstitutionRequest.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> reviewRequest(
    String id, {
    required String action, // 'approve' | 'reject'
    String? rejectionReason,
  }) async {
    final res = await dio.patch(
      '${ApiConstants.requests}$id/review/',
      data: {
        'action': action,
        if (rejectionReason != null) 'rejection_reason': rejectionReason,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  // ── Gestión de institución ────────────────────────────────────────────────

  Future<List<StaffMember>> getStaff(String institutionId) async {
    final res = await dio.get(
      ApiConstants.staff,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(StaffMember.fromJson).toList();
  }

  Future<Map<String, dynamic>> createTeacher(
    String institutionId,
    String name,
    String email,
  ) async {
    final res = await dio.post('/institutions/teachers/', data: {
      'institution_id': institutionId,
      'name': name,
      'email': email,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<List<AcademicPeriod>> getPeriods(String institutionId) async {
    final res = await dio.get(
      ApiConstants.periods,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(AcademicPeriod.fromJson).toList();
  }

  Future<AcademicPeriod> createPeriod(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.periods, data: data);
    return AcademicPeriod.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<Grade>> getGrades(String institutionId) async {
    final res = await dio.get(
      ApiConstants.grades,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Grade.fromJson).toList();
  }

  Future<Grade> createGrade(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.grades, data: data);
    return Grade.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Grade> updateGrade(String id, Map<String, dynamic> data) async {
    final res = await dio.patch('${ApiConstants.grades}$id/', data: data);
    return Grade.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<Course>> getCourses(String institutionId) async {
    final res = await dio.get(
      ApiConstants.courses,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Course.fromJson).toList();
  }

  Future<List<StudentRecord>> getStudents(String institutionId) async {
    final res = await dio.get(
      ApiConstants.students,
      queryParameters: {'institution_id': institutionId, 'page_size': 100},
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().map(StudentRecord.fromJson).toList();
  }

  // ── Stats para dashboard ───────────────────────────────────────────────────

  Future<Map<String, int>> getDashboardStats() async {
    final results = await Future.wait([
      dio.get(ApiConstants.institutions),
      dio.get(ApiConstants.requests, queryParameters: {'status': 'PENDING'}),
      dio.get('/auth/users/'),
    ]);

    final instList    = results[0].data is List ? results[0].data as List : [];
    final pendingList = results[1].data is List ? results[1].data as List : [];
    final userList    = results[2].data is List ? results[2].data as List : [];

    return {
      'institutions':     instList.length,
      'pending_requests': pendingList.length,
      'users':            userList.length,
    };
  }
}

final saRepositoryProvider = SaRepository();
