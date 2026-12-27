import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/data/strive_rpg.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class NewFocusAreaPage extends StatefulWidget {
  final List<String> existingAreas;

  const NewFocusAreaPage({super.key, required this.existingAreas});

  @override
  State<NewFocusAreaPage> createState() => _NewFocusAreaPageState();
}

class _NewFocusAreaPageState extends State<NewFocusAreaPage> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _ready => _controller.text.trim().isNotEmpty;

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    await context.read<AppState>().addFocusArea(value);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = kFocusAreas
        .where((a) => !widget.existingAreas.contains(a))
        .toList(growable: false);
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('New focus area',
            style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppLayout.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name',
                  style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppThemeColors.textSecondary(context))),
              const SizedBox(height: AppLayout.sm),
              TextField(
                controller: _controller,
                autofocus: true,
                style: GoogleFonts.manrope(
                    fontSize: 14, color: AppThemeColors.text(context)),
                decoration: InputDecoration(
                  hintText: 'e.g. Public speaking',
                  hintStyle: GoogleFonts.manrope(
                      fontSize: 14,
                      color: AppThemeColors.textTertiary(context)),
                  filled: true,
                  fillColor: AppThemeColors.card(context),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide:
                          BorderSide(color: AppThemeColors.border(context))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 1.4)),
                ),
              ),
              if (suggestions.isNotEmpty) ...[
                const SizedBox(height: AppLayout.sectionGap),
                SectionTitle('Suggestions'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in suggestions)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _controller.text = s),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppThemeColors.card(context),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                                color: AppThemeColors.border(context),
                                width: 0.5),
                          ),
                          child: Text(s,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color:
                                      AppThemeColors.textSecondary(context))),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
              AppLayout.sm, AppLayout.pageHorizontal, AppLayout.md),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _ready ? _save : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AppThemeColors.border(context).withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md)),
              ),
              child: Text('Save',
                  style: GoogleFonts.manrope(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}
