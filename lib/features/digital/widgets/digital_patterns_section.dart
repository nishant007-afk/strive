import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_layout.dart';
import '../../../core/theme/app_theme_colors.dart';

/// Weekly usage patterns derived from the logged days in [week]
/// (each entry is `{'day': DateTime, 'log': Map?}`).
class DigitalPatternsSection extends StatelessWidget {
  final List<Map<String, dynamic>> week;

  const DigitalPatternsSection({super.key, required this.week});

  static String _dayName(DateTime d) {
    switch (d.weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      default:
        return 'Sun';
    }
  }

  Widget _patternLine(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 7),
            decoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                softWrap: true,
                style: GoogleFonts.manrope(
                    fontSize: 13,
                    height: 1.45,
                    color: AppThemeColors.textSecondary(context))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logged = week.where((e) => e['log'] != null).toList();
    if (logged.length < 3) {
      return Text('Log 3 days to unlock patterns.',
          softWrap: true,
          style: GoogleFonts.manrope(
              fontSize: 13,
              height: 1.45,
              color: AppThemeColors.textSecondary(context)));
    }
    var socialSum = 0;
    var focusSum = 0;
    var maxTotal = 0;
    String maxDayName = '';
    for (final e in logged) {
      final log = e['log'] as Map<String, dynamic>;
      final s = (log['social'] as num?)?.toInt() ?? 0;
      final g = (log['gaming'] as num?)?.toInt() ?? 0;
      final y = (log['youtube'] as num?)?.toInt() ?? 0;
      final f = (log['focus'] as num?)?.toInt() ?? 0;
      socialSum += s + g + y;
      focusSum += f;
      final total = s + g + y + f;
      if (total > maxTotal) {
        maxTotal = total;
        maxDayName = _dayName(e['day'] as DateTime);
      }
    }
    final avgSocial = (socialSum / logged.length).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _patternLine(context,
            'Social media averages $avgSocial min per logged day across ${logged.length} days.'),
        _patternLine(context, 'Focus time totals $focusSum min this week.'),
        if (maxTotal > 0)
          _patternLine(
              context, 'Heaviest day was $maxDayName at $maxTotal min.'),
      ],
    );
  }
}
