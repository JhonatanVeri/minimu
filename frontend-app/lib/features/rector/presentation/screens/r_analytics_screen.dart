// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_analytics_screen.dart
// Descripción  : Pantalla de analíticas académicas para el rector. Muestra
//                KPIs globales, promedios por grupo y lista de estudiantes en
//                riesgo filtrados por período académico.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_cubit, rector_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/rector_repository.dart';

class RAnalyticsScreen extends StatefulWidget {
  const RAnalyticsScreen({super.key});

  @override
  State<RAnalyticsScreen> createState() => _RAnalyticsScreenState();
}

class _RAnalyticsScreenState extends State<RAnalyticsScreen> {
  List<AcademicPeriod> _periods = [];
  String? _selectedPeriodId;
  List<GradeRecord> _records = [];
  List<GroupAvg> _groupAvgs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
    try {
      final periods = await rectorRepository.getPeriods(instId);
      if (!mounted) return;
      setState(() => _periods = periods);
      if (periods.isEmpty) { setState(() => _loading = false); return; }
      final active = periods.firstWhere(
        (p) => p.isActive,
        orElse: () => periods.first,
      );
      await _loadForPeriod(active.id);
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadForPeriod(String periodId) async {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
    setState(() { _selectedPeriodId = periodId; _loading = true; });
    try {
      final results = await Future.wait([
        rectorRepository.getGradeRecords(instId, periodId: periodId),
        rectorRepository.getGroupAverages(instId, periodId),
      ]);
      if (!mounted) return;
      setState(() {
        _records   = results[0] as List<GradeRecord>;
        _groupAvgs = results[1] as List<GroupAvg>;
        _loading   = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  double get _avgScore {
    if (_records.isEmpty) return 0;
    return _records.map((r) => r.score).reduce((a, b) => a + b) / _records.length;
  }

  double get _passRate {
    if (_records.isEmpty) return 0;
    return (_records.where((r) => r.score >= 3.0).length / _records.length) * 100;
  }

  int get _atRisk =>
      _records.where((r) => r.score < 3.0).map((r) => r.studentName).toSet().length;

  Color _avgColor(double v) {
    if (v >= 4.0) return const Color(0xFF16A34A);
    if (v >= 3.0) return AppColors.gold;
    return const Color(0xFFDC2626);
  }

  Map<String, double> get _atRiskMap {
    final map = <String, List<double>>{};
    for (final r in _records.where((r) => r.score < 3.0)) {
      map.putIfAbsent(r.studentName, () => []).add(r.score);
    }
    return {
      for (final e in map.entries)
        e.key: e.value.reduce((a, b) => a + b) / e.value.length,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Analítica',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
          const Text('Rendimiento académico institucional',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(height: 16),

          // Period chips
          if (_periods.isNotEmpty) ...[
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _periods.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final p = _periods[i];
                  final sel = p.id == _selectedPeriodId;
                  return ChoiceChip(
                    label: Text(p.name,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : AppColors.darkGreen)),
                    selected: sel,
                    selectedColor: AppColors.mediumGreen,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                        color: sel
                            ? AppColors.mediumGreen
                            : const Color(0xFFD0DDD0)),
                    onSelected: (_) => _loadForPeriod(p.id),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (_loading)
            const Center(
              child: Padding(
                  padding: EdgeInsets.all(48),
                  child: CircularProgressIndicator(
                      color: AppColors.mediumGreen)),
            )
          else ...[
            // KPI row 1
            Row(
              children: [
                Expanded(child: _KpiCard(
                  label: 'Promedio general',
                  value: _records.isEmpty
                      ? '—'
                      : _avgScore.toStringAsFixed(2),
                  icon: Icons.bar_chart_outlined,
                  color: _records.isEmpty
                      ? AppColors.textMuted
                      : _avgColor(_avgScore),
                )),
                const SizedBox(width: 12),
                Expanded(child: _KpiCard(
                  label: 'Tasa de aprobación',
                  value: _records.isEmpty
                      ? '—'
                      : '${_passRate.toStringAsFixed(0)}%',
                  icon: Icons.check_circle_outline,
                  color: AppColors.gold,
                )),
              ],
            ),
            const SizedBox(height: 12),

            // KPI row 2
            Row(
              children: [
                Expanded(child: _KpiCard(
                  label: 'Estudiantes en riesgo',
                  value: _records.isEmpty ? '—' : '$_atRisk',
                  icon: Icons.warning_amber_outlined,
                  color: Colors.red.shade400,
                )),
                const SizedBox(width: 12),
                Expanded(child: _KpiCard(
                  label: 'Calificaciones registradas',
                  value: '${_records.length}',
                  icon: Icons.assignment_outlined,
                  color: const Color(0xFF0891B2),
                )),
              ],
            ),
            const SizedBox(height: 20),

            // Group averages
            _Panel(
              title: 'Rendimiento por grupo',
              child: _groupAvgs.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            Icon(Icons.bar_chart_outlined,
                                size: 40, color: Colors.grey.shade300),
                            const SizedBox(height: 8),
                            const Text(
                              'Sin datos de grupos para este período',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: _groupAvgs
                          .map((g) => _GroupRow(avg: g))
                          .toList()),
            ),

            // At-risk list
            if (_records.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Panel(
                title: 'Estudiantes en riesgo (nota < 3.0)',
                child: _atRiskMap.isEmpty
                    ? const Text(
                        'Sin estudiantes en riesgo 🎉',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 13),
                      )
                    : Column(
                        children: _atRiskMap.entries
                            .toList()
                            .take(8)
                            .map((e) => _RecordRow(
                                name: e.key, score: e.value))
                            .toList()),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

// ── Widgets ──────────────────────────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EDE5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(value,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 10)),
          ],
        ),
      );
}

class _Panel extends StatelessWidget {
  final String title;
  final Widget child;
  const _Panel({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EDE5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.darkGreen)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
}

class _GroupRow extends StatelessWidget {
  final GroupAvg avg;
  const _GroupRow({required this.avg});

  Color _color(double v) {
    if (v >= 4.0) return const Color(0xFF16A34A);
    if (v >= 3.0) return AppColors.gold;
    return const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Grupo ${avg.groupId}',
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGreen)),
                      Text(
                        '${avg.totalStudents} estudiantes · '
                        '${avg.passRatePct.toStringAsFixed(0)}% aprobaron',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Text(avg.average.toStringAsFixed(2),
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _color(avg.average))),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (avg.passRatePct / 100).clamp(0.0, 1.0),
                backgroundColor: const Color(0xFFF0F0F0),
                color: _color(avg.average),
                minHeight: 4,
              ),
            ),
          ],
        ),
      );
}

class _RecordRow extends StatelessWidget {
  final String name;
  final double score;
  const _RecordRow({required this.name, required this.score});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor:
                  const Color(0xFFDC2626).withValues(alpha: 0.1),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDC2626)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Text(name,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.darkGreen))),
            Text(score.toStringAsFixed(1),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDC2626))),
          ],
        ),
      );
}
