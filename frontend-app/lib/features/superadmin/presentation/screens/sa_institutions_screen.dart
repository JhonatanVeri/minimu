// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_institutions_screen.dart
// Descripción  : Pantalla de listado y gestión de instituciones para el
//                superadmin. Permite buscar, ver detalles y crear nuevas
//                instituciones mediante un diálogo modal de creación.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, go_router, app_theme, sa_repository,
//                institution_model
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/sa_repository.dart';
import '../../../../features/auth/domain/institution_model.dart';

// ── Estado ────────────────────────────────────────────────────────────────────
sealed class _InstState {}
class _InstLoading extends _InstState {}
class _InstLoaded extends _InstState {
  final List<InstitutionModel> list;
  _InstLoaded(this.list);
}
class _InstError extends _InstState {
  final String msg;
  _InstError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _InstCubit extends Cubit<_InstState> {
  _InstCubit() : super(_InstLoading()) { _load(); }

  Future<void> _load() async {
    try {
      emit(_InstLoaded(await saRepositoryProvider.getInstitutions()));
    } catch (e) {
      emit(_InstError(e.toString()));
    }
  }

  Future<void> reload() async { emit(_InstLoading()); await _load(); }
}

class SaInstitutionsScreen extends StatefulWidget {
  const SaInstitutionsScreen({super.key});

  @override
  State<SaInstitutionsScreen> createState() => _SaInstitutionsScreenState();
}

class _SaInstitutionsScreenState extends State<SaInstitutionsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _InstCubit(),
      child: _SaInstitutionsView(
        search: _search,
        onSearchChanged: (v) => setState(() => _search = v.toLowerCase()),
      ),
    );
  }
}

class _SaInstitutionsView extends StatelessWidget {
  final String search;
  final ValueChanged<String> onSearchChanged;

  const _SaInstitutionsView({
    required this.search,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_InstCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Buscar institución...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => onSearchChanged(''),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: Builder(builder: (context) {
              if (state is _InstLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is _InstError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Error: ${state.msg}'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => context.read<_InstCubit>().reload(),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                );
              }
              final list = (state as _InstLoaded).list;
              final filtered = search.isEmpty
                  ? list
                  : list.where((i) =>
                      i.name.toLowerCase().contains(search) ||
                      (i.nit?.toLowerCase().contains(search) ?? false)).toList();

              if (filtered.isEmpty) {
                return const Center(
                  child: Text('No se encontraron instituciones'),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => context.read<_InstCubit>().reload(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) =>
                      _InstitutionCard(institution: filtered[i]),
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('Nueva institución'),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () => showDialog(
          context: context,
          builder: (_) => _CreateInstitutionDialog(
            onCreated: () => context.read<_InstCubit>().reload(),
          ),
        ),
      ),
    );
  }
}

// ── Create Institution Dialog ─────────────────────────────────────────────────

class _CreateInstitutionDialog extends StatefulWidget {
  final VoidCallback onCreated;
  const _CreateInstitutionDialog({required this.onCreated});

  @override
  State<_CreateInstitutionDialog> createState() =>
      _CreateInstitutionDialogState();
}

class _CreateInstitutionDialogState extends State<_CreateInstitutionDialog> {
  final _name = TextEditingController();
  final _nit = TextEditingController();
  final _city = TextEditingController();
  String _country = 'Colombia';
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _nit.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final nit = _nit.text.trim();
    if (name.isEmpty || nit.isEmpty) {
      setState(() => _error = 'Nombre y NIT son obligatorios');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await saRepositoryProvider.createInstitution({
        'name': name,
        'nit': nit,
        if (_city.text.trim().isNotEmpty) 'city': _city.text.trim(),
        'country': _country,
      });
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } catch (e) {
      setState(() { _loading = false; _error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Nueva institución',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre de la institución *',
                prefixIcon: Icon(Icons.business_outlined, size: 18),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nit,
              decoration: const InputDecoration(
                labelText: 'NIT *',
                prefixIcon: Icon(Icons.badge_outlined, size: 18),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _city,
              decoration: const InputDecoration(
                labelText: 'Ciudad (opcional)',
                prefixIcon: Icon(Icons.location_city_outlined, size: 18),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _country,
              decoration: const InputDecoration(
                labelText: 'País',
                prefixIcon: Icon(Icons.flag_outlined, size: 18),
              ),
              items: const [
                DropdownMenuItem(value: 'Colombia', child: Text('Colombia')),
                DropdownMenuItem(value: 'México', child: Text('México')),
                DropdownMenuItem(value: 'Argentina', child: Text('Argentina')),
                DropdownMenuItem(value: 'Otro', child: Text('Otro')),
              ],
              onChanged: (v) { if (v != null) setState(() => _country = v); },
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.mediumGreen),
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Crear'),
        ),
      ],
    );
  }
}

class _InstitutionCard extends StatelessWidget {
  final InstitutionModel institution;
  const _InstitutionCard({required this.institution});

  @override
  Widget build(BuildContext context) {
    final primary = _parseColor(institution.primaryColor);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () => context.push('/sa/instituciones/detail', extra: institution),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: primary.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.business, color: primary),
        ),
        title: Text(
          institution.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.darkGreen,
          ),
        ),
        subtitle: Text(
          'NIT: ${institution.nit ?? "-"}  ·  ${institution.periodMode}',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: institution.isActive
                    ? AppColors.lightGreen
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                institution.isActive ? 'Activa' : 'Suspendida',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: institution.isActive
                      ? AppColors.mediumGreen
                      : Colors.orange.shade700,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
    } catch (_) {
      return AppColors.mediumGreen;
    }
  }
}
