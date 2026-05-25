// =============================================================================
// Archivo      : lib/features/student/data/student_repository.dart
// Descripción  : Repositorio de datos para el módulo estudiante.
//                Obtiene el perfil del estudiante, sus calificaciones, actividades
//                LMS asignadas, entregas y participación en foros.
// Autor        : Jhonatan Felipe Vera Rico
// Creado       : 2026-05-25
// Dependencias : dio_client, api_constants, rector_repository, teacher_repository
// =============================================================================

import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../rector/data/rector_repository.dart';
import '../../teacher/data/teacher_repository.dart';

class StudentRepository {
  // ── Mis notas ─────────────────────────────────────────────────────────────

  Future<List<GradeRecord>> getMyGrades({String? periodId}) async {
    final res = await dio.get(
      ApiConstants.gradeRecords,
      queryParameters: {
        'my_grades': true,
        if (periodId != null) 'period_id': periodId,
      },
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list
        .cast<Map<String, dynamic>>()
        .map(GradeRecord.fromJson)
        .toList();
  }

  // ── Mis actividades ───────────────────────────────────────────────────────

  Future<List<Activity>> getMyActivities({String? courseId}) async {
    final res = await dio.get(
      ApiConstants.lmsActivities,
      queryParameters: {
        if (courseId != null) 'course_id': courseId,
      },
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Activity.fromJson).toList();
  }

  // ── Entregas ──────────────────────────────────────────────────────────────

  Future<Submission> submitActivity(Map<String, dynamic> data) async {
    // Remap client-side 'content' key to the backend field 'body_text'
    final payload = Map<String, dynamic>.from(data);
    if (payload.containsKey('content') && !payload.containsKey('body_text')) {
      payload['body_text'] = payload.remove('content');
    }
    final res = await dio.post(ApiConstants.lmsSubmissions, data: payload);
    return Submission.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<Submission>> getMySubmissions() async {
    // Backend auto-filters submissions for the authenticated student
    final res = await dio.get(ApiConstants.lmsSubmissions);
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list
        .cast<Map<String, dynamic>>()
        .map(Submission.fromJson)
        .toList();
  }

  // ── Cursos matriculados ───────────────────────────────────────────────────

  Future<List<Course>> getEnrolledCourses(String studentId) async {
    // Backend auto-filters by the authenticated student's group & institution
    final res = await dio.get(ApiConstants.courses);
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Course.fromJson).toList();
  }

  // ── Foro ──────────────────────────────────────────────────────────────────
  // Backend has one Forum per FORUM-type Activity; no separate thread concept.

  Future<List<ForumThread>> getForumThreads(String courseId) async {
    final res = await dio.get(
      ApiConstants.lmsActivities,
      queryParameters: {'course_id': courseId, 'type': 'FORUM'},
    );
    final list = res.data is List ? res.data as List : [];
    return list
        .cast<Map<String, dynamic>>()
        .map(ForumThread.fromJson)
        .toList();
  }

  Future<ForumThread> createForumThread(Map<String, dynamic> data) async {
    // Students cannot create activities; delegate to teacher method for staff.
    throw UnsupportedError('Los estudiantes no pueden crear hilos de foro.');
  }

  Future<List<ForumPost>> getForumPosts(String activityId) async {
    final res = await dio.get('/lms/activities/$activityId/forum/');
    final body = res.data;
    final List posts;
    if (body is Map<String, dynamic>) {
      posts = (body['posts'] as List?) ?? [];
    } else if (body is List) {
      posts = body;
    } else {
      posts = [];
    }
    return posts.cast<Map<String, dynamic>>().map(ForumPost.fromJson).toList();
  }

  Future<ForumPost> createForumPost(String activityId, String body) async {
    final res = await dio.post(
      '/lms/activities/$activityId/forum/',
      data: {'body': body},
    );
    return ForumPost.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Calendario ────────────────────────────────────────────────────────────

  Future<List<CalendarEvent>> getEvents(String institutionId) async {
    final res = await dio.get(
      '/calendar/',
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list
        .cast<Map<String, dynamic>>()
        .map(CalendarEvent.fromJson)
        .toList();
  }

  // ── Dashboard ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getDashboardData() async {
    final results = await Future.wait([getMyGrades(), getMyActivities(), getMySubmissions()]);
    final grades      = results[0] as List<GradeRecord>;
    final activities  = results[1] as List<Activity>;
    final submissions = results[2] as List<Submission>;
    final avg = grades.isEmpty
        ? 0.0
        : grades.map((g) => g.score).reduce((a, b) => a + b) / grades.length;
    final submittedIds = submissions.map((s) => s.activityId).toSet();
    final pending = activities.where((a) => !submittedIds.contains(a.id)).length;
    return {'grades_count': grades.length, 'average': avg, 'pending': pending};
  }
}

final studentRepository = StudentRepository();
