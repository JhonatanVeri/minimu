// =============================================================================
// Archivo      : lib/features/rector/data/rector_repository.dart
// Descripción  : Repositorio de datos para el módulo rector/admin/director.
//                Centraliza llamadas al API de staff, académico, estudiantes,
//                cursos, notas, calendario y analytics.
// Autor        : Jhonatan Felipe Vera Rico
// Creado       : 2026-05-25
// Dependencias : dio_client, api_constants, rector domain models
// =============================================================================

import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/domain/institution_model.dart';

class StaffMember {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String role;
  final bool isActive;

  const StaffMember({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
  });

  factory StaffMember.fromJson(Map<String, dynamic> j) => StaffMember(
    id: (j['id'] ?? '') as String,
    userId: (j['user'] ?? j['id'] ?? '') as String,
    name: (j['user_name'] ?? j['name'] ?? '') as String,
    email: (j['user_email'] ?? j['email'] ?? '') as String,
    role: (j['role'] ?? '') as String,
    isActive: (j['is_active'] ?? true) as bool,
  );
}

class AcademicPeriod {
  final String id;
  final String name;
  final int year;
  final int number;
  final String startDate;
  final String endDate;
  final bool isActive;

  const AcademicPeriod({
    required this.id,
    required this.name,
    required this.year,
    required this.number,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  factory AcademicPeriod.fromJson(Map<String, dynamic> j) => AcademicPeriod(
    id: j['id'] as String,
    name: (j['name'] ?? 'Período') as String,
    year: (j['year'] ?? 0) as int,
    number: (j['number'] ?? 1) as int,
    startDate: (j['start_date'] ?? '') as String,
    endDate: (j['end_date'] ?? '') as String,
    isActive: (j['is_active'] ?? false) as bool,
  );
}

class Grade {
  final String id;
  final String name;
  final int orderIndex;

  const Grade({required this.id, required this.name, required this.orderIndex});

  factory Grade.fromJson(Map<String, dynamic> j) => Grade(
    id: j['id'] as String,
    name: j['name'] as String,
    orderIndex: (j['order_index'] ?? 0) as int,
  );
}

class StudentRecord {
  final String userId;
  final String name;
  final String email;
  final String groupName;
  final String gradeName;

  const StudentRecord({
    required this.userId,
    required this.name,
    required this.email,
    required this.groupName,
    required this.gradeName,
  });

  factory StudentRecord.fromJson(Map<String, dynamic> j) => StudentRecord(
    userId: (j['user'] ?? '') as String,
    name: (j['name'] ?? '') as String,
    email: (j['email'] ?? '') as String,
    groupName: (j['group_name'] ?? '') as String,
    gradeName: (j['grade_name'] ?? '') as String,
  );
}

class Group {
  final String id;
  final String name;
  final String gradeId;
  final String gradeName;

  const Group({
    required this.id,
    required this.name,
    required this.gradeId,
    required this.gradeName,
  });

  factory Group.fromJson(Map<String, dynamic> j) => Group(
    id: (j['id'] ?? '') as String,
    name: (j['name'] ?? '') as String,
    gradeId: (j['grade'] ?? '') as String,
    gradeName: (j['grade_name'] ?? '') as String,
  );
}

class GradeRecord {
  final String id;
  final String studentId;
  final String studentName;
  final String courseName;
  final double score;
  final String createdAt;

  const GradeRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.courseName,
    required this.score,
    required this.createdAt,
  });

  factory GradeRecord.fromJson(Map<String, dynamic> j) => GradeRecord(
    id: j['id'] as String,
    studentId: (j['student'] ?? '') as String,
    studentName: (j['student_name'] ?? '') as String,
    courseName: (j['course_name'] ?? '') as String,
    score: ((j['score'] ?? 0) as num).toDouble(),
    createdAt: (j['created_at'] ?? '') as String,
  );
}

class CalendarEvent {
  final String id;
  final String title;
  final String? description;
  final String type;
  final String startsAt;
  final String? endsAt;

  const CalendarEvent({
    required this.id,
    required this.title,
    this.description,
    required this.type,
    required this.startsAt,
    this.endsAt,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> j) => CalendarEvent(
    id: j['id'] as String,
    title: (j['title'] ?? '') as String,
    description: j['description'] as String?,
    type: (j['type'] ?? 'INSTITUTIONAL') as String,
    startsAt: (j['starts_at'] ?? '') as String,
    endsAt: j['ends_at'] as String?,
  );
}

class GroupAvg {
  final String groupId;
  final double average;
  final int totalStudents;
  final double passRatePct;

  const GroupAvg({
    required this.groupId,
    required this.average,
    required this.totalStudents,
    required this.passRatePct,
  });

  factory GroupAvg.fromJson(Map<String, dynamic> j) => GroupAvg(
    groupId: (j['group_id'] ?? '') as String,
    average: ((j['average'] ?? 0) as num).toDouble(),
    totalStudents: (j['total_students'] ?? 0) as int,
    passRatePct: ((j['pass_rate_pct'] ?? 0) as num).toDouble(),
  );
}

class RectorRepository {
  // ── Staff ─────────────────────────────────────────────────────────────────

  Future<List<StaffMember>> getStaff(String institutionId) async {
    final res = await dio.get(
      ApiConstants.staff,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(StaffMember.fromJson).toList();
  }

  Future<StaffMember> createStaff(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.staff, data: data);
    return StaffMember.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> getInstitutionCourses(
      String institutionId) async {
    final res = await dio.get(
      ApiConstants.courses,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().toList();
  }

  // ── Académico ─────────────────────────────────────────────────────────────

  Future<List<AcademicPeriod>> getPeriods(String institutionId) async {
    final res = await dio.get(
      ApiConstants.periods,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(AcademicPeriod.fromJson).toList();
  }

  Future<List<Grade>> getGrades(String institutionId) async {
    final res = await dio.get(
      ApiConstants.grades,
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Grade.fromJson).toList();
  }

  Future<AcademicPeriod> createPeriod(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.periods, data: data);
    return AcademicPeriod.fromJson(res.data as Map<String, dynamic>);
  }

  Future<AcademicPeriod> updatePeriod(
      String id, Map<String, dynamic> data) async {
    final res =
        await dio.patch('${ApiConstants.periods}$id/', data: data);
    return AcademicPeriod.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Grade> createGrade(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.grades, data: data);
    return Grade.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteGrade(String id) async {
    await dio.delete('${ApiConstants.grades}$id/');
  }

  Future<Map<String, dynamic>> createCourse(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.courses, data: data);
    return res.data as Map<String, dynamic>;
  }

  // ── Grupos ────────────────────────────────────────────────────────────────

  Future<List<Group>> getGroups(String institutionId, {String? gradeId}) async {
    final res = await dio.get(
      ApiConstants.groups,
      queryParameters: {
        'institution_id': institutionId,
        if (gradeId != null) 'grade_id': gradeId,
      },
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Group.fromJson).toList();
  }

  Future<Group> createGroup(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.groups, data: data);
    return Group.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteGroup(String id) async {
    await dio.delete('${ApiConstants.groups}$id/');
  }

  // ── Estudiantes ───────────────────────────────────────────────────────────

  Future<StudentRecord> createStudent(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.students, data: data);
    return StudentRecord.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<StudentRecord>> getStudents(
    String institutionId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final res = await dio.get(
      ApiConstants.students,
      queryParameters: {
        'institution_id': institutionId,
        'page': page,
        'page_size': pageSize,
      },
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().map(StudentRecord.fromJson).toList();
  }

  // ── Notas ─────────────────────────────────────────────────────────────────

  Future<List<GradeRecord>> getGradeRecords(
    String institutionId, {
    String? periodId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final res = await dio.get(
      ApiConstants.gradeRecords,
      queryParameters: {
        'institution_id': institutionId,
        'page': page,
        'page_size': pageSize,
        if (periodId != null) 'period_id': periodId,
      },
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().map(GradeRecord.fromJson).toList();
  }

  // ── Analytics ────────────────────────────────────────────────────────────

  Future<List<GroupAvg>> getGroupAverages(String institutionId, String periodId) async {
    final res = await dio.get(
      '${ApiConstants.analytics}group-avg/',
      queryParameters: {'institution_id': institutionId, 'period_id': periodId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(GroupAvg.fromJson).toList();
  }

  // ── Calendario ────────────────────────────────────────────────────────────

  Future<List<CalendarEvent>> getEvents(String institutionId) async {
    final res = await dio.get(
      '/calendar/',
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(CalendarEvent.fromJson).toList();
  }

  Future<CalendarEvent> createEvent(Map<String, dynamic> data) async {
    final res = await dio.post('/calendar/', data: data);
    return CalendarEvent.fromJson(res.data as Map<String, dynamic>);
  }

  Future<CalendarEvent> updateEvent(
      String id, Map<String, dynamic> data) async {
    final res = await dio.patch('/calendar/$id/', data: data);
    return CalendarEvent.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteEvent(String id) async {
    await dio.delete('/calendar/$id/');
  }

  Future<StaffMember> toggleStaff(String staffId, bool isActive) async {
    final res = await dio.patch(
      '${ApiConstants.staff}$staffId/',
      data: {'is_active': isActive},
    );
    return StaffMember.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Institución ───────────────────────────────────────────────────────────

  Future<InstitutionModel> updateInstitution(String id, Map<String, dynamic> data) async {
    final res = await dio.patch('${ApiConstants.institutions}$id/', data: data);
    return InstitutionModel.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Dashboard stats ───────────────────────────────────────────────────────

  Future<Map<String, int>> getDashboardStats(String institutionId) async {
    final results = await Future.wait([
      dio.get(ApiConstants.staff, queryParameters: {'institution_id': institutionId}),
      dio.get(ApiConstants.students, queryParameters: {'institution_id': institutionId}),
      dio.get(ApiConstants.periods, queryParameters: {'institution_id': institutionId}),
    ]);

    final staff = results[0].data is List ? (results[0].data as List).length : 0;
    final students = results[1].data is List
        ? (results[1].data as List).length
        : ((results[1].data as Map?)?['count'] as int? ?? 0);
    final periods = results[2].data is List ? (results[2].data as List).length : 0;

    return {
      'staff': staff,
      'students': students,
      'periods': periods,
    };
  }
}

final rectorRepository = RectorRepository();
