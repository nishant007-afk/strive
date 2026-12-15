import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/data/strive_rpg.dart';
import '../../data/providers/app_state.dart';

const Color _accent = Color(0xFF5B5CFF);

class FutureMeScreen extends StatefulWidget {
  const FutureMeScreen({super.key});

  @override
  State<FutureMeScreen> createState() => _FutureMeScreenState();
}

class _FutureMeScreenState extends State<FutureMeScreen> {
  static const List<int> _horizons = [30, 90, 365];
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  int _horizon = 30;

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
        title: Text('Future Me',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final user = appState.currentUser;
          final now = DateTime.now();
          final cutoff7 = now.subtract(const Duration(days: 7));
          final cutoff14 = now.subtract(const Duration(days: 14));

          var xpLast7 = 0;
          var questEvents14 = 0;
          final attrXp14 = <String, int>{};
          for (final e in appState.rpg.xpEvents) {
            final t = DateTime.tryParse((e['t'] ?? '').toString());
            if (t == null) continue;
            if (t.isAfter(cutoff7)) {
              xpLast7 += (e['xp'] as num).toInt();
            }
            if (t.isAfter(cutoff14)) {
              final attr = (e['attr'] ?? '').toString();
              attrXp14[attr] = (attrXp14[attr] ?? 0) + (e['xp'] as num).toInt();
              if ((e['source'] ?? '').toString() == 'Quest') questEvents14++;
            }
          }

          // Weekly avg pace -> projected XP gain over the horizon.
          final dailyPace = xpLast7 / 7.0;
          final projXp = (dailyPace * _horizon).round();

          // Projected level via xpForNextLevel loop from current level/xp.
          var projLevel = user?.level ?? 1;
          var remaining = projXp + (user?.currentXp ?? 0);
          while (remaining >= _xpForLevel(projLevel) && projLevel < 999) {
            remaining -= _xpForLevel(projLevel);
            projLevel++;
          }

          // Streak trajectory.
          final streakNow = user?.currentStreak ?? 0;
          final streakThen = streakNow + _horizon;

          // Top attribute by last-14-day XP, projected through its level curve.
          var topKey = '';
          var topRecent = 0;
          for (final a in kAttributes) {
            final v = attrXp14[a.key] ?? 0;
            if (topKey.isEmpty || v > topRecent) {
              topKey = a.key;
              topRecent = v;
            }
          }
          if (topKey.isEmpty) topKey = 'growth';
          var topLabel = 'Growth';
          for (final a in kAttributes) {
            if (a.key == topKey) topLabel = a.label;
          }
          final attrBase = appState.rpg.attrXp(topKey);
          final projAttrXp = attrBase + ((topRecent / 14.0) * _horizon).round();
          var attrLvl = appState.rpg.attrLevelFromXp(projAttrXp);
          if (attrLvl < 1) attrLvl = 1;

          // Routines -> check-ins over the horizon.
          final activeHabits = appState.habits.where((h) => h.isActive).length;
          final checkins = activeHabits * _horizon;

          // Quests closed at your last-14-day pace.
          final questsClosed = ((questEvents14 / 14.0) * _horizon).round();

          final target = now.add(Duration(days: _horizon));
          final dateStr = '${_months[target.month - 1]} ${target.day}';

          Widget stat(String label, String numeral, String suffix) => AppSurface(
                showShadow: true,
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label.toUpperCase(),
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: AppThemeColors.textTertiary(context))),
                    const SizedBox(height: 8),
                    Text(numeral,
                        softWrap: false,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            letterSpacing: -0.8,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: 4),
                    Text(suffix,
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppThemeColors.textSecondary(context))),
                  ],
                ),
              );

          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              _buildHorizonSelector()
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
              const SizedBox(height: AppLayout.md),

              // Projection hero + two stat cards.
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.all(22),
                color: _accent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('IN $_horizon DAYS',
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                            color: Colors.white.withValues(alpha: 0.75))),
                    const SizedBox(height: 8),
                    Text('Level $projLevel',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            height: 1.05,
                            color: Colors.white)),
                    const SizedBox(height: 6),
                    Text(
                        '+$projXp XP by $dateStr \u00B7 from Level ${user?.level ?? 1}',
                        softWrap: true,
                        style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: stat('Streak trajectory', '$streakThen',
                        'day streak \u00B7 $streakNow today'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: stat('Top attribute', '~Lv $attrLvl', topLabel),
                  ),
                ],
              ).animate(delay: 80.ms).fadeIn(duration: 450.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: AppLayout.xxl),

              // Timeline: vertical line with dot milestones inside a card.
              AppSurface(
                showShadow: true,
                borderRadius: 24,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TimelineStep(
                      label: 'Along the way',
                      value:
                          '$activeHabits routines \u00D7 $_horizon days = $checkins check-ins',
                    ),
                    _TimelineStep(
                      label: 'By then',
                      value: '~$questsClosed quests closed at your pace',
                      isLast: true,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: AppLayout.xl),
              Text(
                'Coach: estimates from your last 14 days. Not promises.',
                softWrap: true,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.5,
                    color: AppThemeColors.textTertiary(context)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppLayout.xl),
            ],
          );
        },
      ),
    );
  }

  static int _xpForLevel(int level) => (50 * level * (level + 1)).toInt();

  Widget _buildHorizonSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: AppThemeColors.border(context).withValues(alpha: 0.45),
      ),
      child: Row(
        children: _horizons.map((d) {
          final selected = d == _horizon;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _horizon = d),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                height: 44,
                decoration: BoxDecoration(
                  color: selected ? _accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$d days',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : AppThemeColors.textSecondary(context),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _TimelineStep({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _accent, width: 1.5),
                  color: Colors.transparent,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                      width: 1.5, color: AppThemeColors.border(context)),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppLayout.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label.toUpperCase(),
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: AppThemeColors.textTertiary(context))),
                  const SizedBox(height: 6),
                  Text(value,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: AppThemeColors.text(context))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
