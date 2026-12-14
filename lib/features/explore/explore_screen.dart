import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import '../../core/data/strive_rpg.dart';
import '../../core/services/ai_program_service.dart';
import '../../core/services/content_guard.dart';
import '../../widgets/animated_overlay.dart';
import 'new_focus_area_page.dart';

const Color _accent = Color(0xFF5B5CFF);
const Color _block = Color(0xFF14141B);
const Color _hairline = Color(0x14FFFFFF);

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final Set<String> _expandedAreas = {};
  String _programFilter = 'all';
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isForYou(AppState appState, dynamic c) {
    final rpg = appState.rpg;
    final area = c.area as String;
    if (!rpg.focusAreas.contains(area)) return false;
    if (rpg.activePrograms.any((p) => p['area'] == area)) return false;
    return !rpg.hasProgram(c.id as String);
  }

  Future<void> _addProgram(AppState appState, String catalogId, String title) async {
    await appState.addProgramFromCatalog(catalogId);
    if (!mounted) return;
    AnimatedOverlay.showSuccess(context, 'Added $title');
    setState(() {});
  }

  void _toggleArea(String area) {
    setState(() {
      _expandedAreas.contains(area)
          ? _expandedAreas.remove(area)
          : _expandedAreas.add(area);
    });
  }

  void _openCustomBuilder(AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CustomProgramSheet(
        appState: appState,
        onGenerated: () {
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _segment(BuildContext context, String label, String value) {
    final active = _programFilter == value;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _programFilter = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          height: 44,
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? AppThemeColors.text(context) : AppThemeColors.textTertiary(context),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final rpg = appState.rpg;

    final focusAreas = rpg.focusAreas;

    final byArea = <String, List<dynamic>>{};
    for (final c in kCatalog) {
      byArea.putIfAbsent(c.area, () => []).add(c);
    }

    final shownAreas = <String>[];
    final shownTemplates = <String, List<dynamic>>{};
    final shownHasForYou = <String, bool>{};
    for (final area in kFocusAreas) {
      if (!byArea.containsKey(area)) continue;
      List<dynamic> templates = byArea[area]!;
      if (_programFilter == 'my' && !focusAreas.contains(area)) continue;
      if (_programFilter == 'available') {
        templates =
            templates.where((c) => !rpg.hasProgram(c.id as String)).toList();
      }
      if (_query.isNotEmpty) {
        templates = templates
            .where((c) =>
                (c.title as String).toLowerCase().contains(_query.toLowerCase()))
            .toList();
      }
      if (templates.isEmpty) continue;
      final forYou =
          templates.where((c) => _isForYou(appState, c)).toList();
      final rest =
          templates.where((c) => !_isForYou(appState, c)).toList();
      if (forYou.isEmpty && rest.isEmpty) continue;
      shownAreas.add(area);
      shownTemplates[area] = [...forYou, ...rest];
      shownHasForYou[area] = forYou.isNotEmpty;
    }

    final areaOrder = <String, int>{
      for (var i = 0; i < kFocusAreas.length; i++) kFocusAreas.elementAt(i): i,
    };
    shownAreas.sort((a, b) {
      final fa = shownHasForYou[a] == true ? 0 : 1;
      final fb = shownHasForYou[b] == true ? 0 : 1;
      if (fa != fb) return fa - fb;
      return (areaOrder[a] ?? 999).compareTo(areaOrder[b] ?? 999);
    });

    return SafeArea(
      child: SingleChildScrollView(
        padding: AppLayout.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Explore',
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
            const SizedBox(height: AppLayout.md),

            SizedBox(
              height: 52,
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v.trim()),
                style: GoogleFonts.poppins(
                    fontSize: 14, color: AppThemeColors.text(context)),
                decoration: InputDecoration(
                  hintText: 'Search programs',
                  hintStyle: GoogleFonts.poppins(
                      fontSize: 14, color: AppThemeColors.textTertiary(context)),
                  prefixIcon: Icon(Icons.search_rounded,
                      size: 20, color: AppThemeColors.textTertiary(context)),
                  filled: true,
                  fillColor: _block,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: _accent),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppLayout.md),

            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: _hairline, width: 1),
                ),
              ),
              child: Row(
                children: [
                  _segment(context, 'All', 'all'),
                  _segment(context, 'My areas', 'my'),
                  _segment(context, 'Available', 'available'),
                ],
              ),
            ),
            const SizedBox(height: AppLayout.xxl),

            _NumberedHead('01', 'Start Here'),
            InkWell(
              onTap: () => _openCustomBuilder(appState),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Build a custom program',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppThemeColors.text(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Type any skill. The Coach builds the roadmap.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppThemeColors.textTertiary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: AppThemeColors.textTertiary(context)),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: _hairline),

            const SizedBox(height: AppLayout.xl),

            _NumberedHead('02', 'All Programs'),
            if (shownAreas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _query.isEmpty
                      ? 'Nothing here yet.'
                      : 'No programs match that search.',
                  softWrap: true,
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: AppThemeColors.textTertiary(context)),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: shownAreas.length,
                separatorBuilder: (_, __) => const AppDivider(),
                itemBuilder: (context, index) => _areaSection(
                    context, appState, shownAreas[index], shownTemplates[shownAreas[index]]!),
              ),

            const SizedBox(height: AppLayout.xxl),

            _NumberedHead('03', 'Focus Areas'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final area in focusAreas)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      area,
                      softWrap: true,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _accent,
                      ),
                    ),
                  ),
                if (focusAreas.length < 10)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        SlideUpRoute(
                            page: NewFocusAreaPage(existingAreas: focusAreas)),
                      );
                      if (!mounted) return;
                      setState(() {});
                    },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 36),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _hairline, width: 1),
                      ),
                      child: Text(
                        '+ New area',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppThemeColors.textTertiary(context),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: AppLayout.xl),
          ],
        ),
      ),
    );
  }

  Widget _areaTick(String area) {
    return Container(
      width: 3,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.getCategoryColor(area),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _areaSection(BuildContext context, AppState appState, String area, List<dynamic> templates) {
    final rpg = appState.rpg;
    final expanded = _expandedAreas.contains(area);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => _toggleArea(area),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    area.toUpperCase(),
                    softWrap: true,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context),
                    ),
                  ),
                ),
                Text(
                  '${templates.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedRotation(
                  turns: expanded ? 0.25 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  child: Icon(Icons.expand_more_rounded,
                      size: 18, color: AppThemeColors.textTertiary(context)),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          sizeCurve: Curves.easeOut,
          crossFadeState:
              expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity, height: 0),
          secondChild: Column(
            children: [
              for (final c in templates)
                _PressScale(
                  child: InkWell(
                  onTap: rpg.hasProgram(c.id as String)
                      ? null
                      : () => _addProgram(
                          appState, c.id as String, c.title as String),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _areaTick(c.area as String),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      c.title as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: false,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppThemeColors.text(context),
                                      ),
                                    ),
                                  ),
                                  if (_isForYou(appState, c)) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      'FOR YOU',
                                      softWrap: false,
                                      maxLines: 1,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.5,
                                        color: _accent,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${c.days} days · ${c.difficulty}',
                                softWrap: true,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppThemeColors.textTertiary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: rpg.hasProgram(c.id as String)
                              ? null
                              : () => _addProgram(
                                  appState, c.id as String, c.title as String),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(56, 40),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16),
                            elevation: 0,
                            backgroundColor: _accent,
                            disabledBackgroundColor:
                                AppThemeColors.border(context),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            rpg.hasProgram(c.id as String) ? 'Added' : 'Add',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: rpg.hasProgram(c.id as String)
                                  ? AppThemeColors.textTertiary(context)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
            ],
          ),
        ),
      ],
    );
  }

}

class _NumberedHead extends StatelessWidget {
  final String index;
  final String title;

  const _NumberedHead(this.index, this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppLayout.md),
      child: Row(
        children: [
          Text(
            index,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: _accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title.toUpperCase(),
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                color: AppThemeColors.textTertiary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Press feedback wrapper: scales content to 0.98 while pressed.
class _PressScale extends StatefulWidget {
  final Widget child;

  const _PressScale({required this.child});

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// kAreaToAttr inverted: attr key -> focus area label for the AI request.
String _areaLabelForAttr(String attr) {
  for (final e in kAreaToAttr.entries) {
    if (e.value == attr) return e.key;
  }
  return 'Personal Growth';
}

class _CustomProgramSheet extends StatefulWidget {
  final AppState appState;
  final VoidCallback onGenerated;

  const _CustomProgramSheet({required this.appState, required this.onGenerated});

  @override
  State<_CustomProgramSheet> createState() => _CustomProgramSheetState();
}

class _CustomProgramSheetState extends State<_CustomProgramSheet> {
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_busy) return;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      AnimatedOverlay.showError(context, 'Type the skill you want.');
      return;
    }
    final guard = ContentGuard.check('$title ${_notesCtrl.text.trim()}');
    if (guard.blocked) {
      AnimatedOverlay.showError(context, guard.reason);
      return;
    }
    setState(() => _busy = true);
    final appState = widget.appState;
    final attr = appState.attrForKeyword(title);
    final areaLabel = _areaLabelForAttr(attr);
    final res = await AiProgramService.generate(
      token: appState.authToken!,
      requests: [
        {'title': title, 'area': areaLabel},
      ],
      profile: {
        'goals': appState.rpg.goals,
        'struggles': appState.rpg.struggles,
        'baselines': appState.rpg.baselines,
      },
    );
    if (!mounted) return;
    if (res.ok) {
      final program = StriveRpg.instantiateAi(res.programs.first);
      await appState.rpg.addProgramInstance(program);
      await appState.rpg.addInterest(title, areaLabel);
      AnimatedOverlay.showSuccess(context, 'Program ready. See Journey.');
      Navigator.of(context).pop();
      widget.onGenerated();
      return;
    }
    setState(() => _busy = false);
    AnimatedOverlay.showError(
      context,
      res.rejected ? 'That one we cannot support.' : 'Network issue. Try again.',
    );
  }

  InputDecoration _decoration(BuildContext context, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
          fontSize: 13, color: AppThemeColors.textTertiary(context)),
      filled: true,
      fillColor: _block,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: _accent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: AppThemeColors.surface(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppThemeColors.border(context),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Build a custom program',
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'The Coach turns any skill into a step-by-step roadmap.',
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppThemeColors.textSecondary(context),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              style: GoogleFonts.poppins(
                  fontSize: 14, color: AppThemeColors.text(context)),
              decoration: _decoration(context, 'e.g. Learn poetry writing'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              minLines: 2,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              style: GoogleFonts.poppins(
                  fontSize: 14, color: AppThemeColors.text(context)),
              decoration: _decoration(
                  context, 'Notes (optional): your level, time per day...'),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _busy ? null : _generate,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: _accent,
                  disabledBackgroundColor: _accent.withValues(alpha: 0.6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Generate program',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
