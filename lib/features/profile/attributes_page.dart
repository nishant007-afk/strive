import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/data/strive_rpg.dart';
import '../../data/providers/app_state.dart';

Widget _hairline(BuildContext context) => Divider(
    height: 1,
    thickness: 0.5,
    color: AppThemeColors.border(context).withValues(alpha: 0.6));

class AttributesPage extends StatelessWidget {
  const AttributesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: AppThemeColors.background(context),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppThemeColors.text(context)),
        ),
        title: Text('Attributes',
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final rpg = appState.rpg;
          final focusAttrs =
              rpg.focusAreas.map((a) => kAreaToAttr[a] ?? 'growth').toSet();
          final shown = rpg.attributeSummaries().where((s) {
            final key = s['key'] as String;
            final xp = (s['xp'] as num?)?.toInt() ?? 0;
            return xp > 0 || focusAttrs.contains(key);
          }).toList();

          if (shown.isEmpty) {
            return ListView(
              padding: AppLayout.pagePadding,
              children: [
                Text('No attribute data yet.',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppThemeColors.textTertiary(context))),
              ],
            );
          }

          Map<String, dynamic> strongest = shown.first;
          for (final s in shown) {
            final sLevel = (s['level'] as num?)?.toInt() ?? 0;
            final bestLevel = (strongest['level'] as num?)?.toInt() ?? 0;
            final sXp = (s['xp'] as num?)?.toInt() ?? 0;
            final bestXp = (strongest['xp'] as num?)?.toInt() ?? 0;
            if (sLevel > bestLevel || (sLevel == bestLevel && sXp > bestXp)) {
              strongest = s;
            }
          }
          final strongestMeta = kAttributes.firstWhere(
              (a) => a.key == (strongest['key'] as String),
              orElse: () => AttrMeta(strongest['key'] as String,
                  strongest['key'] as String));

          return ListView.separated(
            padding: AppLayout.pagePadding,
            itemCount: shown.length + 1,
            separatorBuilder: (_, __) => _hairline(context),
            itemBuilder: (context, index) => index == 0
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 8, top: 4),
                    child: Text('Strongest: ${strongestMeta.label}. Keep feeding it.',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppThemeColors.text(context))),
                  )
                : _attributeRow(context, shown[index - 1]),
          );
        },
      ),
    );
  }

  Widget _attributeRow(BuildContext context, Map<String, dynamic> summary) {
    final key = summary['key'] as String;
    final meta = kAttributes.firstWhere((a) => a.key == key,
        orElse: () => AttrMeta(key, key));
    final level = (summary['level'] as num?)?.toInt() ?? 0;
    final xp = (summary['xp'] as num?)?.toInt() ?? 0;
    final delta = (summary['delta'] as num?)?.toInt() ?? 0;

    final deltaColor = delta > 0
        ? AppColors.success
        : (delta < 0 ? AppColors.danger : AppThemeColors.textTertiary(context));

    String? hint;
    if (delta < -20) {
      hint = 'Faded this month. Pick one mission.';
    } else if (delta > 40 && xp > 0) {
      hint = 'Strong month.';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            child: Text('$level',
                style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    color: AppThemeColors.text(context))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meta.label,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 2),
                Text('$xp XP',
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: AppThemeColors.textTertiary(context))),
                if (hint != null) ...[
                  const SizedBox(height: 4),
                  Text(hint,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          height: 1.4,
                          color: AppThemeColors.textTertiary(context))),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('${delta >= 0 ? '+' : ''}$delta%',
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  color: deltaColor)),
        ],
      ),
    );
  }
}
