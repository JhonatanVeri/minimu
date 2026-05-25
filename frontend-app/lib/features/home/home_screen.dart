// =============================================================================
// Archivo      : lib/features/home/home_screen.dart
// Descripción  : Pantalla pública de bienvenida (landing page) de MINIMU.
//                Contiene hero section, lista de características, roles del
//                sistema, banner CTA y footer. No requiere autenticación.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : go_router, app_theme, support_chat_screen
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../support/presentation/support_chat_screen.dart';

// -----------------------------------------------------------------------------
// Clase        : HomeScreen
// Tipo         : StatelessWidget (pantalla pública)
// Descripción  : Landing page de MINIMU. Compone las secciones: NavBar,
//                HeroSection, FeaturesSection, RolesSection, CtaBanner y Footer.
//                Accesible sin autenticación en la ruta '/'.
// Uso          : GoRoute(path: '/', builder: (_, _) => const HomeScreen())
// -----------------------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: const SupportFab(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            _NavBar(),
            _HeroSection(),
            _FeaturesSection(),
            _RolesSection(),
            _CtaBanner(),
            _Footer(),
          ],
        ),
      ),
    );
  }
}

// ── Navbar ────────────────────────────────────────────────────────────────────

class _NavBar extends StatelessWidget {
  const _NavBar();

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: isWide ? 80 : 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5EDE5))),
      ),
      child: Row(
        children: [
          Image.asset('assets/logo.png', height: 30),
          const SizedBox(width: 10),
          const Text(
            'MINIMU',
            style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 2),
          ),
          const Spacer(),
          FilledButton(
            onPressed: () => context.go('/login'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.darkGreen,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              textStyle: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 13),
            ),
            child: const Text('Ingresar'),
          ),
        ],
      ),
    );
  }
}

// ── Hero ──────────────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    return isWide ? const _WideHero() : const _MobileHero();
  }
}

class _WideHero extends StatelessWidget {
  const _WideHero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 560,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/escritorio.png', fit: BoxFit.cover),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xF21D3528), Color(0xBB1D3528), Colors.transparent],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 80),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: const _HeroContent(isWide: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileHero extends StatelessWidget {
  const _MobileHero();

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    return Column(
      children: [
        SizedBox(
          height: screenH * 0.32,
          width: double.infinity,
          child: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.white],
              stops: [0.45, 1.0],
            ).createShader(bounds),
            blendMode: BlendMode.dstOut,
            child: Image.asset('assets/escritorio.png', fit: BoxFit.cover),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
          child: const _HeroContent(isWide: false),
        ),
      ],
    );
  }
}

class _HeroContent extends StatelessWidget {
  final bool isWide;
  const _HeroContent({required this.isWide});

  @override
  Widget build(BuildContext context) {
    final textColor = isWide ? Colors.white : AppColors.darkGreen;
    final mutedColor = isWide
        ? Colors.white.withValues(alpha: 0.72)
        : AppColors.textMuted;
    final align = isWide ? TextAlign.start : TextAlign.center;
    final crossAxis =
        isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final wrapAlign = isWide ? WrapAlignment.start : WrapAlignment.center;

    return Column(
      crossAxisAlignment: crossAxis,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Eyebrow pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: isWide
                ? Colors.white.withValues(alpha: 0.15)
                : AppColors.mediumGreen.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isWide
                  ? Colors.white.withValues(alpha: 0.25)
                  : AppColors.mediumGreen.withValues(alpha: 0.25),
            ),
          ),
          child: Text(
            'Sistema de Gestión Académica',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: isWide ? Colors.white70 : AppColors.mediumGreen),
          ),
        ),
        const SizedBox(height: 18),

        Text(
          'Gestión académica\ninteligente para\ninstituciones modernas',
          textAlign: align,
          style: TextStyle(
            color: textColor,
            fontSize: isWide ? 40 : 26,
            fontWeight: FontWeight.w900,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'MINIMU centraliza estudiantes, docentes, notas, actividades '
          'y comunicación en una sola plataforma diseñada para colegios '
          'y universidades.',
          textAlign: align,
          style: TextStyle(
              color: mutedColor, fontSize: 14, height: 1.7),
        ),
        const SizedBox(height: 28),

        // Single CTA
        Builder(builder: (ctx) {
          return _HeroCta(
            onTap: () => ctx.go('/login'),
            isWide: isWide,
          );
        }),

        const SizedBox(height: 28),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: wrapAlign,
          children: [
            _Badge(label: 'Multi-rol', sub: 'Rector · Docente · Estudiante · Padre', onWhite: isWide),
            _Badge(label: '2FA', sub: 'Acceso seguro con verificación', onWhite: isWide),
            _Badge(label: 'Chat', sub: 'Mensajería en tiempo real', onWhite: isWide),
            _Badge(label: 'LMS', sub: 'Actividades y calificaciones', onWhite: isWide),
          ],
        ),
      ],
    );
  }
}

class _HeroCta extends StatelessWidget {
  final VoidCallback onTap;
  final bool isWide;
  const _HeroCta({required this.onTap, required this.isWide});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.login_rounded, size: 18),
      label: const Text('Ingresar al sistema'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: const Color(0xFF1D2A00),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30)),
        textStyle: const TextStyle(
            fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final String sub;
  final bool onWhite;
  const _Badge({required this.label, required this.sub, this.onWhite = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: onWhite
            ? Colors.white.withValues(alpha: 0.12)
            : const Color(0xFFF0F7EB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: onWhite
                ? Colors.white.withValues(alpha: 0.2)
                : const Color(0xFFD6EAD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: onWhite ? Colors.white : AppColors.darkGreen)),
          Text(sub,
              style: TextStyle(
                  fontSize: 10,
                  color: onWhite
                      ? Colors.white.withValues(alpha: 0.6)
                      : AppColors.textMuted)),
        ],
      ),
    );
  }
}

// ── Features ──────────────────────────────────────────────────────────────────

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection();

  static const _features = [
    _FeatureDef(Icons.school_outlined, 'Gestión de estudiantes',
        'Matrícula, historial, notas por período y seguimiento académico completo.'),
    _FeatureDef(Icons.co_present_outlined, 'Panel de docentes',
        'Cursos, semanas, actividades, calificaciones y comunicación directa.'),
    _FeatureDef(Icons.bar_chart_outlined, 'Analytics en tiempo real',
        'Promedios, rankings, estudiantes en riesgo y distribución de desempeño.'),
    _FeatureDef(Icons.family_restroom_outlined, 'Portal de padres',
        'Los padres consultan notas, actividades y calendario de sus hijos.'),
    _FeatureDef(Icons.chat_bubble_outline, 'Chat institucional',
        'Mensajería directa entre rector, docentes, estudiantes y staff.'),
    _FeatureDef(Icons.calendar_month_outlined, 'Calendario académico',
        'Eventos institucionales visibles para todos los roles.'),
    _FeatureDef(Icons.lock_outline, 'Acceso seguro con 2FA',
        'Verificación en dos pasos por correo para roles críticos.'),
    _FeatureDef(Icons.palette_outlined, 'Identidad personalizada',
        'Logo, colores y nombre propios para cada institución.'),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    final hPad = isWide ? 80.0 : 24.0;

    return Container(
      color: const Color(0xFFF8FAF7),
      padding: EdgeInsets.fromLTRB(hPad, 72, hPad, 72),
      child: Column(
        children: [
          _SectionLabel(label: 'FUNCIONALIDADES'),
          const SizedBox(height: 14),
          const Text(
            'Todo lo que tu institución\nnecesita en un solo lugar',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.darkGreen,
                height: 1.25),
          ),
          const SizedBox(height: 8),
          const Text(
            'Diseñado para colegios y universidades que quieren gestionar todo desde una sola plataforma.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
                height: 1.6),
          ),
          const SizedBox(height: 44),
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth > 800
                ? 4
                : constraints.maxWidth > 500
                    ? 2
                    : 2;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: _features.map((f) {
                final w = (constraints.maxWidth - (cols - 1) * 16) / cols;
                return SizedBox(width: w, child: _FeatureCard(feature: f));
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final _FeatureDef feature;
  const _FeatureCard({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDE5)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(4),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(feature.icon, color: AppColors.mediumGreen, size: 20),
          ),
          const SizedBox(height: 14),
          Text(feature.title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.darkGreen)),
          const SizedBox(height: 6),
          Text(feature.desc,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  height: 1.55)),
        ],
      ),
    );
  }
}

class _FeatureDef {
  final IconData icon;
  final String title;
  final String desc;
  const _FeatureDef(this.icon, this.title, this.desc);
}

// ── Roles ─────────────────────────────────────────────────────────────────────

class _RolesSection extends StatelessWidget {
  const _RolesSection();

  static const _roles = [
    _RoleDef(Icons.account_balance_outlined, 'Rector',
        'Gestión completa, analytics y configuración de la institución.',
        Color(0xFF1D3528)),
    _RoleDef(Icons.co_present_outlined, 'Docente',
        'Cursos, semanas, actividades, calificaciones y chat.',
        Color(0xFF075985)),
    _RoleDef(Icons.backpack_outlined, 'Estudiante',
        'Notas, actividades, entregas, foro y calendario.',
        Color(0xFF78350F)),
    _RoleDef(Icons.family_restroom_outlined, 'Padre / Acudiente',
        'Consulta notas y actividades de sus hijos en tiempo real.',
        Color(0xFF9D174D)),
    _RoleDef(Icons.admin_panel_settings_outlined, 'Superadmin',
        'Aprobación de instituciones y administración global.',
        Color(0xFF4C1D95)),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    final hPad = isWide ? 80.0 : 24.0;

    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(hPad, 72, hPad, 72),
      child: Column(
        children: [
          _SectionLabel(label: 'ROLES DEL SISTEMA'),
          const SizedBox(height: 14),
          const Text(
            'Una plataforma,\nmúltiples actores',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.darkGreen,
                height: 1.25),
          ),
          const SizedBox(height: 8),
          const Text(
            'Cada usuario accede solo a lo que necesita, con una experiencia adaptada a su rol.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 13, color: AppColors.textMuted, height: 1.6),
          ),
          const SizedBox(height: 44),
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth > 900
                ? 5
                : constraints.maxWidth > 600
                    ? 3
                    : 2;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: _roles.map((r) {
                final w = (constraints.maxWidth - (cols - 1) * 14) / cols;
                return SizedBox(width: w, child: _RoleCard(role: r));
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final _RoleDef role;
  const _RoleCard({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: role.color.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: role.color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: role.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(role.icon, color: role.color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(role.title,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: role.color)),
          const SizedBox(height: 6),
          Text(role.desc,
              style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  height: 1.55)),
        ],
      ),
    );
  }
}

class _RoleDef {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  const _RoleDef(this.icon, this.title, this.desc, this.color);
}

// ── CTA Banner ────────────────────────────────────────────────────────────────

class _CtaBanner extends StatelessWidget {
  const _CtaBanner();

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    final hPad = isWide ? 80.0 : 32.0;

    return Container(
      padding: EdgeInsets.fromLTRB(hPad, 72, hPad, 72),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3A0F), Color(0xFF1D3528)],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Text(
              'ACCESO INSTITUCIONAL',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                  letterSpacing: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '¿Ya tienes acceso?\nIngresa a tu plataforma',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.25),
          ),
          const SizedBox(height: 14),
          Text(
            'Accede con tu correo institucional y contraseña.\nTu administrador te habrá enviado las credenciales.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 14,
                height: 1.65),
          ),
          const SizedBox(height: 36),
          Builder(builder: (ctx) {
            return FilledButton.icon(
              onPressed: () => ctx.go('/login'),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('Ingresar al sistema'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: const Color(0xFF1D2A00),
                padding: const EdgeInsets.symmetric(
                    horizontal: 36, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                textStyle: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14),
              ),
            );
          }),
          const SizedBox(height: 16),
          Text(
            'Solo el superadministrador puede crear nuevas instituciones.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.35)),
          ),
        ],
      ),
    );
  }
}

// ── Footer ────────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      color: const Color(0xFF0F1A11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '© 2026 MINIMU · Sistema de Gestión Académica',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.3)),
          ),
        ],
      ),
    );
  }
}

// ── Shared ────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.mediumGreen.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.mediumGreen,
              letterSpacing: 1.5),
        ),
      );
}
