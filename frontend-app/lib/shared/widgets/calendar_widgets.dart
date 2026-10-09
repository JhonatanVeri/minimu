// =============================================================================
// Archivo      : lib/shared/widgets/calendar_widgets.dart
// Descripción  : Widget de calendario académico compartido entre todos los roles.
//                Provee MinimulCalendar (TableCalendar configurado con el tema
//                de la app) y _EventCard para mostrar el detalle de cada evento.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : table_calendar, app_theme, rector_repository (CalendarEvent)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/app_theme.dart';
import '../../features/rector/data/rector_repository.dart';

// ── Helpers ───────────────────────────────────────────────────────────────────

DateTime? _parseDate(String? s) {
  if (s == null || s.length < 10) return null;
  return DateTime.tryParse(s.substring(0, 10));
}

bool _dayHasEvent(CalendarEvent e, DateTime day) {
  final start = _parseDate(e.startsAt);
  if (start == null) return false;
  final s = DateTime(start.year, start.month, start.day);
  final d = DateTime(day.year, day.month, day.day);
  final end = _parseDate(e.endsAt);
  if (end != null) {
    final en = DateTime(end.year, end.month, end.day);
    return !d.isBefore(s) && !d.isAfter(en);
  }
  return d == s;
}

Color _typeColor(String type, Color accent) => switch (type) {
      'GRADE_DEADLINE' => const Color(0xFFDC4E4E),
      'PROGRAM'        => const Color(0xFF0891B2),
      _                => accent,
    };

IconData _typeIcon(String type) => switch (type) {
      'GRADE_DEADLINE' => Icons.assignment_late_outlined,
      'PROGRAM'        => Icons.event_note_outlined,
      _                => Icons.event_outlined,
    };

String _typeLabel(String type) => switch (type) {
      'GRADE_DEADLINE' => 'Cierre de notas',
      'PROGRAM'        => 'Acto / programa',
      _                => 'Institucional',
    };

String _formatDateRange(CalendarEvent e) {
  final start = _parseDate(e.startsAt);
  if (start == null) return '';
  const months = [
    '', 'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  final end = _parseDate(e.endsAt);
  if (end == null || isSameDay(start, end)) {
    return '${start.day} ${months[start.month]}';
  }
  if (start.month == end.month) {
    return '${start.day}–${end.day} ${months[start.month]}';
  }
  return '${start.day} ${months[start.month]} – ${end.day} ${months[end.month]}';
}

// ── CalendarView ──────────────────────────────────────────────────────────────

class CalendarView extends StatefulWidget {
  final List<CalendarEvent> events;
  final Color accentColor;
  final void Function(CalendarEvent)? onEventEdit;
  final void Function(CalendarEvent)? onEventDelete;

  const CalendarView({
    super.key,
    required this.events,
    this.accentColor = AppColors.mediumGreen,
    this.onEventEdit,
    this.onEventDelete,
  });

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime _focusedDay  = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  List<CalendarEvent> _eventsForDay(DateTime day) =>
      widget.events.where((e) => _dayHasEvent(e, day)).toList();

  @override
  Widget build(BuildContext context) {
    final dayEvents = _eventsForDay(_selectedDay);
    final accent    = widget.accentColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Month grid ───────────────────────────────────────────────────────
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(12),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: TableCalendar<CalendarEvent>(
            firstDay:  DateTime(2020),
            lastDay:   DateTime(2040),
            focusedDay: _focusedDay,
            locale:     Localizations.localeOf(context).languageCode,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            eventLoader: _eventsForDay,
            onDaySelected: (selected, focused) =>
                setState(() { _selectedDay = selected; _focusedDay = focused; }),
            onPageChanged: (focused) => setState(() => _focusedDay = focused),
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const {CalendarFormat.month: 'Mes'},
            startingDayOfWeek: StartingDayOfWeek.monday,
            rowHeight: 48,
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              headerPadding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
              leftChevronIcon: _ChevronBtn(
                  icon: Icons.chevron_left, color: accent),
              rightChevronIcon: _ChevronBtn(
                  icon: Icons.chevron_right, color: accent),
              titleTextStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.darkGreen,
                letterSpacing: 0.3,
              ),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
              weekendStyle: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: accent.withAlpha(180),
                letterSpacing: 0.8,
              ),
            ),
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              todayDecoration: BoxDecoration(
                color: accent.withAlpha(30),
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(
                color: accent,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
              selectedDecoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accent.withAlpha(90),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              selectedTextStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
              defaultTextStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.darkGreen,
              ),
              weekendTextStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.darkGreen,
              ),
              markerDecoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
              ),
              markersMaxCount: 3,
              markerSize: 4,
              markerMargin: const EdgeInsets.symmetric(horizontal: 1),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // ── Selected day card ─────────────────────────────────────────────────
        _SelectedDayCard(
          day: _selectedDay,
          eventCount: dayEvents.length,
          accentColor: accent,
        ),

        const SizedBox(height: 14),

        // ── Event list ────────────────────────────────────────────────────────
        if (dayEvents.isEmpty)
          _EmptyDayCard(accentColor: accent)
        else
          Column(
            children: dayEvents
                .map((e) => _EventCard(
                      event: e,
                      accentColor: accent,
                      onEdit: widget.onEventEdit != null
                          ? () => widget.onEventEdit!(e)
                          : null,
                      onDelete: widget.onEventDelete != null
                          ? () => widget.onEventDelete!(e)
                          : null,
                    ))
                .toList(),
          ),
      ],
    );
  }
}

// ── Chevron button ─────────────────────────────────────────────────────────────

class _ChevronBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _ChevronBtn({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      );
}

// ── Selected day card ──────────────────────────────────────────────────────────

class _SelectedDayCard extends StatelessWidget {
  final DateTime day;
  final int eventCount;
  final Color accentColor;

  const _SelectedDayCard({
    required this.day,
    required this.eventCount,
    required this.accentColor,
  });

  static const _weekdays = [
    '', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo',
  ];
  static const _months = [
    '', 'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(day, DateTime.now());
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accentColor.withAlpha(28), accentColor.withAlpha(10)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withAlpha(45)),
      ),
      child: Row(
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: accentColor,
              height: 1,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isToday ? 'Hoy' : _weekdays[day.weekday],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
              Text(
                '${_months[day.month]} ${day.year}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (eventCount > 0)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withAlpha(70),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                '$eventCount evento${eventCount == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            Text(
              'Sin eventos',
              style: TextStyle(
                fontSize: 12,
                color: accentColor.withAlpha(140),
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Empty day card ─────────────────────────────────────────────────────────────

class _EmptyDayCard extends StatelessWidget {
  final Color accentColor;
  const _EmptyDayCard({required this.accentColor});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 36),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEAF0EA)),
        ),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F5F2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_available_outlined,
                size: 26,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sin eventos este día',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
}

// ── Event Card ────────────────────────────────────────────────────────────────

class _EventCard extends StatelessWidget {
  final CalendarEvent event;
  final Color accentColor;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _EventCard({
    required this.event,
    required this.accentColor,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(event.type, accentColor);
    final dateRange = _formatDateRange(event);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(7),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left accent bar
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 13, 6, 13),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withAlpha(22),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(_typeIcon(event.type),
                          color: color, size: 22),
                    ),
                    const SizedBox(width: 13),
                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            event.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          if (event.description != null &&
                              event.description!.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              event.description!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 7),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Type chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color.withAlpha(20),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _typeLabel(event.type),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              ),
                              // Date range
                              if (dateRange.isNotEmpty)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 10,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      dateRange,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Menu
                    if (onEdit != null || onDelete != null)
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert,
                            size: 18, color: AppColors.textMuted),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        onSelected: (v) {
                          if (v == 'edit') onEdit?.call();
                          if (v == 'delete') onDelete?.call();
                        },
                        itemBuilder: (_) => [
                          if (onEdit != null)
                            const PopupMenuItem(
                                value: 'edit', child: Text('Editar')),
                          if (onDelete != null)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Eliminar',
                                  style: TextStyle(color: Colors.red)),
                            ),
                        ],
                      ),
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

// ── Legacy tiles (kept for backwards compat) ─────────────────────────────────

class CalendarEventTile extends StatelessWidget {
  final CalendarEvent event;
  final Color accentColor;

  const CalendarEventTile({
    super.key,
    required this.event,
    this.accentColor = AppColors.mediumGreen,
  });

  @override
  Widget build(BuildContext context) =>
      _EventCard(event: event, accentColor: accentColor);
}

class CalendarEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const CalendarEmptyState({
    super.key,
    this.icon = Icons.event_outlined,
    required this.message,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Column(children: [
          const SizedBox(height: 48),
          Icon(icon, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(color: AppColors.textMuted)),
        ]),
      );
}
