import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';
import '../../core/data/strive_rpg.dart';
import '../../data/providers/app_state.dart';

class AttributesPage extends StatelessWidget {
  const AttributesPage({super.key});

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
        title: Text('Attributes',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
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
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.insights_rounded,
                            size: 32, color: AppColors.primary),
                      ),
                      const SizedBox(height: 16),
                      Text('No attribute data yet.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppThemeColors.text(context))),
                    ],
                  ),
                ),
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

          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.emoji_events_rounded,
                          size: 24, color: AppColors.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('STRONGEST ATTRIBUTE',
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                  color: AppThemeColors.textTertiary(context))),
                          const SizedBox(height: 3),
                          Text(strongestMeta.label,
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: AppThemeColors.text(context))),
                          const SizedBox(height: 2),
                          Text('Keep feeding it.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppThemeColors.textSecondary(context))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...shown.map((s) => _attributeRow(context, s)),
              const SizedBox(height: AppLayout.xl),
            ],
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

    return AppSurface(
      showShadow: true,
      borderRadius: 22,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Text('$level',
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meta.label,
                    softWrap: true,
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 2),
                Text('$xp XP',
                    style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: deltaColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text('${delta >= 0 ? '+' : ''}$delta%',
                softWrap: false,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: deltaColor)),
          ),
        ],
      ),
    );
  }
}
