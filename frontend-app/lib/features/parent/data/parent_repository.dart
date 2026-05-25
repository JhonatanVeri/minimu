// =============================================================================
// Archivo      : lib/features/parent/data/parent_repository.dart
// Descripción  : Repositorio de datos para el módulo padre/acudiente.
//                Obtiene los hijos vinculados, sus calificaciones y actividades.
//                El endpoint /students/my-children/ lista los hijos del padre.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dio_client, api_constants, rector_repository, Activity model
// =============================================================================

import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../rector/data/rector_repository.dart';
import '../../teacher/data/teacher_repository.dart' show Activity;

// -----------------------------------------------------------------------------
// Clase        : ChildInfo
// Tipo         : Modelo de datos (inmutable)
// Descripción  : Representa un hijo/estudiante vinculado al padre autenticado.
//                Contiene información académica básica como grupo, grado e
//                institución para filtrar datos en las pantallas del padre.
// Atributos    : userId        — UUID del estudiante
//                name          — nombre completo
//                email         — email del estudiante
//                groupId       — UUID del grupo
//                groupName     — nombre del grupo (ej. '10A')
//                gradeName     — nombre del grado (ej. 'Décimo')
//                institutionId — UUID de la institución
// -----------------------------------------------------------------------------
class ChildInfo {
  final String userId;
  final String name;
  final String email;
  final String groupId;
  final String groupName;
  final String gradeName;
  final String institutionId;

  const ChildInfo({
    required this.userId,
    required this.name,
    required this.email,
    required this.groupId,
    required this.groupName,
    required this.gradeName,
    required this.institutionId,
  });

  factory ChildInfo.fromJson(Map<String, dynamic> j) => ChildInfo(
    userId: (j['user'] ?? '') as String,
    name: (j['name'] ?? '') as String,
    email: (j['email'] ?? '') as String,
    groupId: (j['group'] ?? '') as String,
    groupName: (j['group_name'] ?? '') as String,
    gradeName: (j['grade_name'] ?? '') as String,
    institutionId: (j['institution_id'] ?? j['institution'] ?? '') as String,
  );
}

// -----------------------------------------------------------------------------
// Clase        : ParentRepository
// Tipo         : Repositorio de datos
// Descripción  : Encapsula las llamadas al API para el rol padre/acudiente.
//                Permite obtener la lista de hijos vinculados, sus calificaciones
//                por período, sus actividades pendientes y los eventos del
//                calendario de la institución.
// Atributos    : (sin estado — usa la instancia global `dio`)
// Uso          : parentRepository.getMyChildren()
// -----------------------------------------------------------------------------
class ParentRepository {
  Future<List<ChildInfo>> getMyChildren() async {
    final res = await dio.get('/students/my-children/');
    final list = res.data is List ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().map(ChildInfo.fromJson).toList();
  }

  Future<List<GradeRecord>> getChildGrades(String childId, {String? periodId}) async {
    final res = await dio.get(
      ApiConstants.gradeRecords,
      queryParameters: {
        'student_id': childId,
        if (periodId != null) 'period_id': periodId,
      },
    );
    final list = res.data is List ? res.data as List
        : (res.data as Map?)?['results'] as List? ?? [];
    return list.cast<Map<String, dynamic>>().map(GradeRecord.fromJson).toList();
  }

  Future<List<Activity>> getChildActivities(String groupId) async {
    final res = await dio.get(
      ApiConstants.lmsActivities,
      queryParameters: {'group_id': groupId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(Activity.fromJson).toList();
  }

  Future<List<CalendarEvent>> getEvents(String institutionId) async {
    final res = await dio.get(
      '/calendar/',
      queryParameters: {'institution_id': institutionId},
    );
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(CalendarEvent.fromJson).toList();
  }
}

final parentRepository = ParentRepository();
