// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_notas_screen.dart
// Descripción  : Pantalla de consulta de calificaciones con paginación infinita
//                (20 por página). Permite filtrar por período académico y
//                muestra las notas de todos los estudiantes de la institución.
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

const _kPageSize = 20;

class RNotasScreen extends StatefulWidget {
  const RNotasScreen({super.key});

  @override
  State<RNotasScreen> createState() => _RNotasScreenState();
}

class _RNotasScreenState extends State<RNotasScreen> {
  final _search = TextEditingController();
  final _scrollController = ScrollController();

  final _items = <GradeRecord>[];
  int _page = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >
          _scrollController.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<GradeRecord> get _filtered {
    if (_query.isEmpty) return _items;
    return _items
        .where((g) =>
            g.studentName.toLowerCase().contains(_query) ||
            g.courseName.toLowerCase().contains(_query))
        .toList();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);
    try {
      final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
      final newItems = await rectorRepository.getGradeRecords(
        instId,
        page: _page,
        pageSize: _kPageSize,
      );
      setState(() {
        _items.addAll(newItems);
        _page++;
        _hasMore = newItems.length == _kPageSize;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _page = 1;
      _hasMore = true;
      _error = null;
    });
    await _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Calificaciones',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Registro general de notas',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onChanged: (v) =>
                      setState(() => _query = v.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Buscar estudiante o materia...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: Color(0xFFE0E7E0))),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppColors.mediumGreen, width: 2)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: _items.isEmpty && _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty && _error != null
                      ? ListView(
                          padding: const EdgeInsets.all(20),
                          children: [_ErrorCard(message: _error!)],
                        )
                      : filtered.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.grade_outlined,
                                      size: 56,
                                      color: Colors.grey.shade300),
                                  const SizedBox(height: 12),
                                  Text(
                                    _query.isEmpty
                                        ? 'Sin calificaciones registradas'
                                        : 'Sin resultados',
                                    style: const TextStyle(
                                        color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20),
                              itemCount:
                                  filtered.length + (_hasMore ? 1 : 0),
                              itemBuilder: (_, i) {
                                if (i == filtered.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 16),
                                    child: Center(
                                        child:
                                            CircularProgressIndicator()),
                                  );
                                }
                                return _NotaTile(nota: filtered[i]);
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotaTile extends StatelessWidget {
  final GradeRecord nota;
  const _NotaTile({required this.nota});

  Color _scoreColor(double s) => s >= 4.0
      ? Colors.green.shade600
      : s >= 3.0
          ? AppColors.gold
          : Colors.red.shade600;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _scoreColor(nota.score).withAlpha(20),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              nota.score.toStringAsFixed(1),
              style: TextStyle(
                  color: _scoreColor(nota.score),
                  fontWeight: FontWeight.w800,
                  fontSize: 15),
            ),
          ),
        ),
        title: Text(nota.studentName,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(nota.courseName,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        trailing: Text(
            nota.createdAt.length > 10
                ? nota.createdAt.substring(0, 10)
                : nota.createdAt,
            style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200)),
        child: Text(message,
            style: TextStyle(color: Colors.red.shade700)),
      );
}
