// =============================================================================
// Archivo      : lib/features/auth/domain/institution_model.dart
// Descripción  : Modelo de dominio de una institución educativa (tenant).
//                Contiene la configuración de colores corporativos, escala de
//                calificaciones y modo de período. Se serializa/deserializa
//                desde el API y desde SecureStorage.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dart:convert
// =============================================================================

import 'dart:convert';

// -----------------------------------------------------------------------------
// Clase        : InstitutionModel
// Tipo         : Modelo de dominio (inmutable)
// Descripción  : Representa una institución educativa en el sistema multi-tenant
//                MINIMU. Incluye configuración visual (colores, logo), escala de
//                calificaciones y el estado operativo de la institución.
// Atributos    : id             — UUID de la institución
//                name           — nombre completo
//                nit            — NIT / número tributario (opcional)
//                logoUrl        — URL o base64 del logo (opcional)
//                primaryColor   — color primario en hex (default '#2E5E1E')
//                secondaryColor — color secundario en hex (default '#C9A84C')
//                gradingMin     — nota mínima aprobatoria (default 0.0)
//                gradingMax     — nota máxima posible (default 5.0)
//                periodMode     — 'SEMESTER' | 'QUARTER' | 'ANNUAL'
//                status         — 'ACTIVE' | 'INACTIVE' | 'SUSPENDED'
//                isActive       — computed: status == 'ACTIVE'
// Uso          : InstitutionModel.fromJson(responseData)
// -----------------------------------------------------------------------------
class InstitutionModel {
  final String id;
  final String name;
  final String? nit;
  final String? logoUrl;
  final String primaryColor;
  final String secondaryColor;
  final double gradingMin;
  final double gradingMax;
  final String periodMode;
  final String status;

  const InstitutionModel({
    required this.id,
    required this.name,
    this.nit,
    this.logoUrl,
    required this.primaryColor,
    required this.secondaryColor,
    required this.gradingMin,
    required this.gradingMax,
    required this.periodMode,
    required this.status,
  });

  factory InstitutionModel.fromJson(Map<String, dynamic> json) => InstitutionModel(
    id: json['id'] as String,
    name: json['name'] as String,
    nit: json['nit'] as String?,
    logoUrl: json['logo_url'] as String?,
    primaryColor: (json['primary_color'] as String?) ?? '#2E5E1E',
    secondaryColor: (json['secondary_color'] as String?) ?? '#C9A84C',
    gradingMin: double.tryParse(json['grading_min'].toString()) ?? 0,
    gradingMax: double.tryParse(json['grading_max'].toString()) ?? 5,
    periodMode: (json['period_mode'] as String?) ?? 'SEMESTER',
    status: (json['status'] as String?) ?? 'ACTIVE',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nit': nit,
    'logo_url': logoUrl,
    'primary_color': primaryColor,
    'secondary_color': secondaryColor,
    'grading_min': gradingMin,
    'grading_max': gradingMax,
    'period_mode': periodMode,
    'status': status,
  };

  String toJsonString() => jsonEncode(toJson());
  static InstitutionModel fromJsonString(String s) =>
      InstitutionModel.fromJson(jsonDecode(s) as Map<String, dynamic>);

  bool get isActive => status == 'ACTIVE';
}
