import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/data/strive_rpg.dart';
import '../../data/providers/app_state.dart';

const Color _accent = Color(0xFF5B5CFF);
const Color _hairline = Color(0x14FFFFFF);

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
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppThemeColors.text(context)),
        ),
        title: Text('Future Me', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppThemeColors.text(context))),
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

          Widget stat(String label, String numeral, String suffix) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label.toUpperCase(),
                      style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                          color: AppThemeColors.textTertiary(context))),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(numeral,
                          softWrap: false,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              height: 1,
                              letterSpacing: -1,
                              color: AppThemeColors.text(context))),
                      const SizedBox(width: 6),
                      Text(suffix,
                          softWrap: false,
                          maxLines: 1,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppThemeColors.textSecondary(context))),
                    ],
                  ),
                ],
              );

          return ListView(
            padding: AppLayout.pagePadding,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Projections',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppThemeColors.text(context),
                      )),
                  const SizedBox(height: AppLayout.lg),
                  _buildHorizonSelector(),
                ],
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: AppLayout.xl),

              // Projection headline + stacked stat numerals.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('In $_horizon days you will be\u2026',
                      softWrap: true,
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          height: 1.5,
                          color: AppThemeColors.textSecondary(context))),
                  const SizedBox(height: AppLayout.xl),
                  stat('XP incoming by $dateStr', '+$projXp', 'XP'),
                  const SizedBox(height: AppLayout.xl),
                  stat('Projected level', '$projLevel',
                      'from Level ${user?.level ?? 1}'),
                  const SizedBox(height: AppLayout.xl),
                  stat('Streak trajectory', '$streakThen',
                      'day streak \u00B7 $streakNow today'),
                ],
              )
                  .animate()
                  .fadeIn(duration: 450.ms)
                  .slideY(begin: 0.1, end: 0),

              const SizedBox(height: AppLayout.xxl),

              // Timeline: vertical hairline with dot milestones.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TimelineStep(
                    label: dateStr,
                    value: '$topLabel reaches ~Lv $attrLvl',
                  ),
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
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: AppLayout.xl),
              const Divider(height: 1, thickness: 1, color: _hairline),
              const SizedBox(height: AppLayout.md),
              Text(
                'Coach: estimates from your last 14 days. Not promises.',
                softWrap: true,
                style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                    color: AppThemeColors.textTertiary(context)),
                textAlign: TextAlign.start,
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _hairline, width: 1),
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
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? _accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${d}d',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    letterSpacing: 1,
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
                  child: Container(width: 1, color: _hairline),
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
                      style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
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
