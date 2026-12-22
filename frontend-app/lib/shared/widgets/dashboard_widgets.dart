// =============================================================================
// Archivo      : lib/shared/widgets/dashboard_widgets.dart
// Descripción  : Piezas de los dashboards (Glass Design Pro) para todos los
//                roles: DashboardPage, WelcomeBanner, StatCard/StatGrid (con
//                esqueleto), QuickTile, SectionHeader, DashboardErrorCard (con
//                reintento) y friendlyError (errores Dio → mensaje legible).
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/theme/glass_theme.dart';
import '../../l10n/app_localizations.dart';
import 'glass/glass.dart';

/// Convierte cualquier excepción a un mensaje corto y legible para el usuario.
String friendlyError(Object e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map) {
      return data['error']?.toString()
          ?? data['detail']?.toString()
          ?? 'Error al cargar datos (${e.response?.statusCode})';
    }
    final code = e.response?.statusCode;
    if (code == 401) return 'Sesión expirada. Vuelve a iniciar sesión.';
    if (code == 403) return 'No tienes permisos para ver esta información.';
    if (code != null) return 'Error del servidor ($code).';
    return 'Sin conexión al servidor.';
  }
  return 'Error inesperado.';
}

/// Contenedor de un dashboard: pull-to-refresh, ancho máximo y márgenes.
/// Es transparente: el fondo mesh lo pone el shell.
class DashboardPage extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final List<Widget> children;
  const DashboardPage({super.key, required this.onRefresh, required this.children});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
            children: children,
          ),
        ),
      ),
    );
  }
}

// ── Saludo ────────────────────────────────────────────────────────────────────

class WelcomeBanner extends StatelessWidget {
  final String userName;
  final String? institutionName;
  final String roleLabel;

  const WelcomeBanner({
    super.key,
    required this.userName,
    required this.roleLabel,
    this.institutionName,
  });

  String _greeting(AppLocalizations l) {
    final h = DateTime.now().hour;
    if (h < 12) return l.dashboardGoodMorning;
    if (h < 19) return l.dashboardGoodAfternoon;
    return l.dashboardGoodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final first = userName.trim().split(RegExp(r'\s+')).first;
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : '?';

    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1D3528), Color(0xFF2E5E1E)],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          boxShadow: [BoxShadow(color: g.shadow, blurRadius: 32, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_greeting(l10n),
                      style: TextStyle(
                          fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
                  const SizedBox(height: 2),
                  Text(first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  if (institutionName != null) ...[
                    const SizedBox(height: 2),
                    Text(institutionName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13, color: Colors.white.withValues(alpha: 0.75))),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: g.accent.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: g.accent.withValues(alpha: 0.5)),
                    ),
                    child: Text(roleLabel.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            ExcludeSemantics(
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                ),
                child: Text(initial,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Métricas ──────────────────────────────────────────────────────────────────

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? hint;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Semantics(
      button: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: GlassCard(
        blur: false,
        onTap: onTap,
        radius: AppRadius.lg,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: 22, color: color),
                ),
                Icon(Icons.chevron_right, size: 20, color: g.mutedForeground),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value,
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: g.foreground)),
            ),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: g.foreground)),
            if (hint != null)
              Text(hint!,
                  style: TextStyle(fontSize: 12, color: g.mutedForeground)),
          ],
        ),
      ),
    );
  }
}

/// Rejilla responsiva de tarjetas: 2 columnas en móvil, 4 en pantallas anchas.
class StatGrid extends StatelessWidget {
  final List<Widget> children;
  const StatGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 720 ? 4 : 2;
      const gap = AppSpacing.md;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    });
  }
}

/// Esqueleto de carga con la forma de [StatGrid].
class StatGridSkeleton extends StatelessWidget {
  final int count;
  const StatGridSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Semantics(
      label: AppLocalizations.of(context).commonLoading,
      child: ExcludeSemantics(
        child: StatGrid(
          children: [
            for (var i = 0; i < count; i++)
              GlassCard(
                blur: false,
                radius: AppRadius.lg,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SizedBox(
                  height: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Bone(44, 44, g, radius: AppRadius.md),
                      const Spacer(),
                      _Bone(56, 26, g),
                      const SizedBox(height: 6),
                      _Bone(90, 12, g),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  final double w, h, radius;
  final GlassTheme g;
  const _Bone(this.w, this.h, this.g, {this.radius = 8});

  @override
  Widget build(BuildContext context) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: g.mutedForeground.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

// ── Acceso rápido / títulos / error ──────────────────────────────────────────

class QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  const QuickTile({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        button: true,
        label: '$label. $subtitle',
        excludeSemantics: true,
        child: GlassCard(
          blur: false,
          onTap: onTap,
          radius: AppRadius.md,
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinTouchTarget),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(icon, size: 20, color: accentColor),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: g.foreground)),
                      Text(subtitle,
                          style: TextStyle(fontSize: 12, color: g.mutedForeground)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: g.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Semantics(
      header: true,
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: g.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(title,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: g.foreground)),
        ],
      ),
    );
  }
}

/// Error de carga con botón de reintento.
class DashboardErrorCard extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;
  const DashboardErrorCard({super.key, this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: GlassCard(
        radius: AppRadius.lg,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: g.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(Icons.error_outline, size: 28, color: g.danger),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(message ?? l10n.dashboardLoadError,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: g.foreground)),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: 180,
                child: GlassButton(
                  variant: GlassButtonVariant.glass,
                  label: l10n.commonRetry,
                  icon: Icons.refresh,
                  onPressed: onRetry,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
