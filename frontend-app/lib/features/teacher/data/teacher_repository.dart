// =============================================================================
// Archivo      : lib/features/teacher/data/teacher_repository.dart
// Descripción  : Repositorio de datos para el módulo docente.
//                Maneja cursos asignados, semanas LMS, actividades (TASK/FORM/
//                PDF/FORUM), entregas de estudiantes, calificaciones y foros.
// Autor        : Jhonatan Felipe Vera Rico
// Creado       : 2026-05-25
// Dependencias : dio_client, api_constants, rector_repository (modelos compartidos)
// =============================================================================

import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../rector/data/rector_repository.dart';

class Course {
  final String id;
  final String subjectName;
  final String groupName;
  final String gradeName;
  final String periodName;
  final String periodId;
  final String institutionId;

  const Course({
    required this.id,
    required this.subjectName,
    required this.groupName,
    required this.gradeName,
    required this.periodName,
    required this.periodId,
    required this.institutionId,
  });

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        id: j['id'] as String,
        subjectName: (j['subject_name'] ?? j['subject'] ?? '') as String,
        groupName: (j['group_name'] ?? j['group'] ?? '') as String,
        gradeName: (j['grade_name'] ?? '') as String,
        periodName: (j['period_name'] ?? '') as String,
        periodId: (j['academic_period'] ?? '') as String,
        institutionId: (j['institution'] ?? '') as String,
      );
}

class Activity {
  final String id;
  final String title;
  final String? description;
  final String courseId;
  final String? courseName;
  final String? dueDate;
  final double maxScore;
  final String type;

  const Activity({
    required this.id,
    required this.title,
    this.description,
    required this.courseId,
    this.courseName,
    this.dueDate,
    this.maxScore = 100.0,
    this.type = 'TASK',
  });

  factory Activity.fromJson(Map<String, dynamic> j) => Activity(
        id: (j['id'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        description: (j['instructions'] ?? j['description']) as String?,
        courseId: (j['course'] ?? j['course_id'] ?? '') as String,
        courseName: j['course_name'] as String?,
        dueDate: (j['closes_at'] ?? j['due_date']) as String?,
        maxScore: 100.0,
        type: (j['type'] ?? 'TASK') as String,
      );
}

// ── Submission ────────────────────────────────────────────────────────────────

class Submission {
  final String id;
  final String activityId;
  final String activityTitle;
  final String studentId;
  final String studentName;
  final String content;
  final String submittedAt;
  final double? score;
  final String? feedback;
  final bool isGraded;
  final String status;

  const Submission({
    required this.id,
    required this.activityId,
    required this.activityTitle,
    required this.studentId,
    required this.studentName,
    required this.content,
    required this.submittedAt,
    this.score,
    this.feedback,
    required this.isGraded,
    this.status = '',
  });

  factory Submission.fromJson(Map<String, dynamic> j) {
    final status = (j['status'] ?? '') as String;
    return Submission(
      id: (j['id'] ?? '') as String,
      activityId: (j['activity'] ?? '') as String,
      activityTitle: (j['activity_title'] ?? '') as String,
      studentId: (j['student'] ?? '') as String,
      studentName: (j['student_name'] ?? '') as String,
      content: (j['body_text'] ?? j['content'] ?? '') as String,
      submittedAt: (j['submitted_at'] ?? '') as String,
      score: j['score'] != null ? (j['score'] as num).toDouble() : null,
      feedback: (j['observations'] ?? j['feedback']) as String?,
      isGraded: status == 'GRADED',
      status: status,
    );
  }
}

// ── Forum ─────────────────────────────────────────────────────────────────────

class ForumThread {
  final String id;
  final String courseId;
  final String courseName;
  final String title;
  final String body;
  final String authorId;
  final String authorName;
  final bool authorIsTeacher;
  final String createdAt;
  final int postCount;

  const ForumThread({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.title,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.authorIsTeacher,
    required this.createdAt,
    required this.postCount,
  });

  // Maps from an Activity with type=FORUM returned by the backend.
  factory ForumThread.fromJson(Map<String, dynamic> j) => ForumThread(
        id: (j['id'] ?? '') as String,
        courseId: (j['course'] ?? '') as String,
        courseName: (j['course_name'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        body: (j['instructions'] ?? j['description'] ?? j['body'] ?? '') as String,
        authorId: (j['created_by'] ?? '') as String,
        authorName: 'Docente',
        authorIsTeacher: true,
        createdAt: (j['opens_at'] ?? j['created_at'] ?? '') as String,
        postCount: (j['post_count'] ?? 0) as int,
      );
}

class ForumPost {
  final String id;
  final String threadId;
  final String body;
  final String authorId;
  final String authorName;
  final bool authorIsTeacher;
  final String createdAt;

  const ForumPost({
    required this.id,
    required this.threadId,
    required this.body,
    required this.authorId,
    required this.authorName,
    required this.authorIsTeacher,
    required this.createdAt,
  });

  factory ForumPost.fromJson(Map<String, dynamic> j) => ForumPost(
        id: (j['id'] ?? '') as String,
        threadId: (j['forum'] ?? j['thread'] ?? '') as String,
        body: (j['body'] ?? '') as String,
        authorId: (j['author'] ?? '') as String,
        authorName: (j['author_name'] ?? '') as String,
        authorIsTeacher: false,
        createdAt: (j['created_at'] ?? '') as String,
      );
}

// ── CourseWeek ────────────────────────────────────────────────────────────────

class CourseWeek {
  final String id;
  final String courseId;
  final int weekNumber;
  final String? title;
  final String? description;
  final bool isEnabled;

  const CourseWeek({
    required this.id,
    required this.courseId,
    required this.weekNumber,
    this.title,
    this.description,
    required this.isEnabled,
  });

  factory CourseWeek.fromJson(Map<String, dynamic> j) => CourseWeek(
        id: (j['id'] ?? '') as String,
        courseId: (j['course'] ?? '') as String,
        weekNumber: (j['week_number'] ?? 0) as int,
        title: j['title'] as String?,
        description: j['description'] as String?,
        isEnabled: (j['is_enabled'] ?? false) as bool,
      );
}

// ── Repository ────────────────────────────────────────────────────────────────

class TeacherRepository {
  // ── Cursos ────────────────────────────────────────────────────────────────

  // ── Semanas ───────────────────────────────────────────────────────────────

  Future<List<CourseWeek>> getCourseWeeks(String courseId) async {
    final res = await dio.get(
      ApiConstants.lmsWeeks,
      queryParameters: {'course_id': courseId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(CourseWeek.fromJson).toList();
  }

  Future<CourseWeek> createCourseWeek(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.lmsWeeks, data: data);
    return CourseWeek.fromJson(res.data as Map<String, dynamic>);
  }

  Future<CourseWeek> updateCourseWeek(String id, Map<String, dynamic> data) async {
    final res = await dio.patch('${ApiConstants.lmsWeeks}$id/', data: data);
    return CourseWeek.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteCourseWeek(String id) async {
    await dio.delete('${ApiConstants.lmsWeeks}$id/');
  }

  Future<List<Course>> getMyCourses(
      String institutionId, String teacherId) async {
    final res = await dio.get(
      ApiConstants.courses,
      queryParameters: {
        'institution_id': institutionId,
        'teacher_id': teacherId,
      },
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Course.fromJson).toList();
  }

  // ── Actividades ───────────────────────────────────────────────────────────

  Future<List<Activity>> getActivities(String courseId) async {
    final res = await dio.get(
      ApiConstants.lmsActivities,
      queryParameters: {'course_id': courseId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Activity.fromJson).toList();
  }

  Future<Activity> createActivity(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.lmsActivities, data: data);
    return Activity.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Entregas (submissions) ────────────────────────────────────────────────

  Future<List<Submission>> getSubmissions(String activityId) async {
    final res = await dio.get(
      ApiConstants.lmsSubmissions,
      queryParameters: {'activity_id': activityId},
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().map(Submission.fromJson).toList();
  }

  Future<Submission> gradeSubmission(
    String submissionId,
    double score, {
    String? feedback,
  }) async {
    final res = await dio.patch(
      '${ApiConstants.lmsSubmissions}$submissionId/',
      data: {
        'score': score,
        if (feedback != null && feedback.isNotEmpty) 'observations': feedback,
      },
    );
    return Submission.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Foro ──────────────────────────────────────────────────────────────────
  // The backend has one Forum per FORUM-type Activity (no separate thread model).
  // "Threads" = FORUM activities; "Posts" = ForumPost objects inside each forum.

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
    final now = DateTime.now().toUtc().toIso8601String();
    final farFuture = DateTime.now()
        .add(const Duration(days: 365))
        .toUtc()
        .toIso8601String();
    final res = await dio.post(ApiConstants.lmsActivities, data: {
      'title': data['title'] ?? '',
      if ((data['body'] as String? ?? '').isNotEmpty)
        'instructions': data['body'],
      'course': data['course'],
      if (data['institution'] != null) 'institution': data['institution'],
      'type': 'FORUM',
      'opens_at': now,
      'closes_at': farFuture,
    });
    return ForumThread.fromJson(res.data as Map<String, dynamic>);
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

  // ── Calificaciones ────────────────────────────────────────────────────────

  Future<List<GradeRecord>> getGrades(String courseId) async {
    final res = await dio.get(
      ApiConstants.gradeRecords,
      queryParameters: {'course_id': courseId},
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().map(GradeRecord.fromJson).toList();
  }

  Future<GradeRecord> createOrUpdateGrade(Map<String, dynamic> data) async {
    final res = await dio.post(ApiConstants.gradeRecords, data: data);
    return GradeRecord.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Estudiantes del curso ─────────────────────────────────────────────────

  Future<List<StudentRecord>> getCourseStudents(String courseId) async {
    final res = await dio.get(
      ApiConstants.students,
      queryParameters: {'course_id': courseId},
    );
    final list = res.data is List
        ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list
        .cast<Map<String, dynamic>>()
        .map(StudentRecord.fromJson)
        .toList();
  }

  // ── Calendario ────────────────────────────────────────────────────────────

  Future<Activity> updateActivity(String id, Map<String, dynamic> data) async {
    final res = await dio.patch('${ApiConstants.lmsActivities}$id/', data: data);
    return Activity.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteActivity(String id) async {
    await dio.delete('${ApiConstants.lmsActivities}$id/');
  }

  Future<ForumThread> updateForumThread(
      String id, Map<String, dynamic> data) async {
    final payload = <String, dynamic>{};
    if (data.containsKey('title')) payload['title'] = data['title'];
    if (data.containsKey('body')) payload['instructions'] = data['body'];
    final res =
        await dio.patch('${ApiConstants.lmsActivities}$id/', data: payload);
    return ForumThread.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteForumThread(String id) async {
    await dio.delete('${ApiConstants.lmsActivities}$id/');
  }

  Future<void> deleteForumPost(String postId) async {
    await dio.delete('/lms/forum-posts/$postId/');
  }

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

  Future<Map<String, int>> getDashboardStats(
      String institutionId, String teacherId) async {
    final res = await dio.get(
      ApiConstants.courses,
      queryParameters: {
        'institution_id': institutionId,
        'teacher_id': teacherId,
      },
    );
    final courseList = res.data is List ? res.data as List : [];
    final courseCount = courseList.length;

    if (courseList.isEmpty) return {'courses': 0, 'students': 0};

    final courseIds = courseList
        .cast<Map<String, dynamic>>()
        .map((c) => c['id'] as String)
        .toList();

    final studentResponses = await Future.wait(
      courseIds.map((id) => dio.get(
            ApiConstants.students,
            queryParameters: {'course_id': id},
          )),
    );

    final uniqueStudentIds = <String>{};
    for (final r in studentResponses) {
      final list = r.data is List
          ? r.data as List
          : (r.data as Map?)?['results'] as List? ?? [];
      for (final s in list.cast<Map<String, dynamic>>()) {
        final uid = (s['user'] ?? s['id'] ?? '') as String;
        if (uid.isNotEmpty) uniqueStudentIds.add(uid);
      }
    }

    return {'courses': courseCount, 'students': uniqueStudentIds.length};
  }
}

final teacherRepository = TeacherRepository();
