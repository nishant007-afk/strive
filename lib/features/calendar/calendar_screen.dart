import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppThemeColors.card(context),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppThemeColors.border(context), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 17, color: AppThemeColors.text(context)),
            ),
          ),
        ),
        title: Text(
          'Calendar',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppThemeColors.text(context),
          ),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          return SingleChildScrollView(
            padding: AppLayout.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _head('01', 'This Month'),
                AppSurface(
                  showShadow: true,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    calendarFormat: _calendarFormat,
                    selectedDayPredicate: (day) =>
                        isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                    onFormatChanged: (format) {
                      setState(() => _calendarFormat = format);
                    },
                    headerStyle: HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      headerPadding:
                          const EdgeInsets.only(bottom: 8),
                      titleTextStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppThemeColors.text(context),
                      ),
                      leftChevronIcon: Icon(Icons.chevron_left_rounded,
                          size: 22,
                          color: AppThemeColors.textSecondary(context)),
                      rightChevronIcon: Icon(Icons.chevron_right_rounded,
                          size: 22,
                          color: AppThemeColors.textSecondary(context)),
                    ),
                    calendarStyle: CalendarStyle(
                      cellMargin: const EdgeInsets.all(4),
                      defaultTextStyle: GoogleFonts.poppins(
                          color: AppThemeColors.text(context), fontSize: 13),
                      weekendTextStyle: GoogleFonts.poppins(
                          color: AppThemeColors.textSecondary(context),
                          fontSize: 13),
                      todayDecoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w700),
                      selectedDecoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.transparent,
                        border:
                            Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      selectedTextStyle: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                      outsideDaysVisible: false,
                    ),
                    daysOfWeekStyle: DaysOfWeekStyle(
                      weekdayStyle: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: AppThemeColors.textTertiary(context)),
                      weekendStyle: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: AppThemeColors.textTertiary(context)),
                    ),
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(
                      begin: 0.08,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),
                const SizedBox(height: AppLayout.sectionGap),

                // Selected day agenda
                _head('02', 'Agenda'),
                if (_selectedDay == null)
                  Text('Pick a day. See what is coming for it.',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          height: 1.45,
                          color: AppThemeColors.textSecondary(context)))
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppLayout.sm),
                    child: Text(
                        'EVENTS FOR ${_formatDate(_selectedDay!).toUpperCase()}',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                            color:
                                AppThemeColors.textTertiary(context))),
                  ),
                  ..._getEventsForDay(context, _selectedDay!, appState),
                ],
                const SizedBox(height: AppLayout.xl),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _head(String index, String title) => Padding(
        padding: const EdgeInsets.only(bottom: AppLayout.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(index,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: AppThemeColors.text(context))),
            ),
          ],
        ),
      );

  String _weekdayShort(DateTime date) {
    const weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return weekdays[date.weekday - 1];
  }

  Widget _agendaRow({
    required int index,
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    final day = _selectedDay!;
    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('${day.day}',
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        height: 1.0,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 2),
                Text(_weekdayShort(day),
                    style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppThemeColors.textTertiary(context))),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: AppThemeColors.text(context))),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: AppThemeColors.textTertiary(context))),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    )
        .animate(delay: (40.ms * index))
        .fadeIn(duration: 320.ms)
        .slideY(begin: 0.12, end: 0, duration: 320.ms, curve: Curves.easeOut);
  }

  String _formatDate(DateTime date) {
    final months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month]} ${date.day}';
  }

  List<Widget> _getEventsForDay(BuildContext context, DateTime day, AppState appState) {
    final tasks = appState.tasks.where((t) =>
        t.deadline != null &&
        t.deadline!.year == day.year &&
        t.deadline!.month == day.month &&
        t.deadline!.day == day.day).toList();

    final acad = appState.rpg.academics;
    final exams = ((acad['exams'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((e) {
      final d = DateTime.tryParse((e['dateIso'] ?? '') as String? ?? '');
      return d != null &&
          d.year == day.year &&
          d.month == day.month &&
          d.day == day.day;
    }).toList();

    if (tasks.isEmpty && appState.habits.isEmpty && exams.isEmpty) {
      return [
        Text('Nothing on this day. Breathe.',
            softWrap: true,
            style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ];
    }

    Widget hairline() => Divider(
        height: 1,
        thickness: 0.5,
        color: AppThemeColors.border(context).withValues(alpha: 0.6));

    var row = 0;
    final List<Widget> out = [];

    // Tasks
    for (int i = 0; i < tasks.length; i++) {
      if (out.isNotEmpty) out.add(hairline());
      final task = tasks[i];
      out.add(_agendaRow(
        index: row++,
        title: task.title,
        subtitle: task.category.toUpperCase(),
        trailing: Icon(
          task.isCompleted ? Icons.check_rounded : Icons.chevron_right_rounded,
          size: 22,
          color: task.isCompleted
              ? AppColors.success
              : AppThemeColors.textTertiary(context),
        ),
      ));
    }

    // Exams on this day
    for (int i = 0; i < exams.length; i++) {
      if (out.isNotEmpty) out.add(hairline());
      out.add(_agendaRow(
        index: row++,
        title: exams[i]['name']?.toString() ?? '',
        subtitle: 'EXAM \u00B7 ${exams[i]['subject']?.toString() ?? ''}',
        trailing: const Icon(Icons.event_rounded,
            size: 20, color: AppColors.danger),
      ));
    }

    // Habits section
    if (appState.habits.isNotEmpty) {
      if (out.isNotEmpty) out.add(hairline());
      out.add(_agendaRow(
        index: row++,
        title:
            '${appState.habits.where((h) => h.isActive).length} habits to complete',
        subtitle: 'ROUTINE',
        trailing: const Icon(Icons.loop_rounded,
            size: 20, color: AppColors.warning),
      ));
    }

    return out;
  }
}
