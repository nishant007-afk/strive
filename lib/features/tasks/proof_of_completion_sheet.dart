import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import 'package:strive/core/theme/app_layout.dart';

class ProofOfCompletionSheet extends StatefulWidget {
  final String taskTitle;
  const ProofOfCompletionSheet({super.key, required this.taskTitle});

  @override
  State<ProofOfCompletionSheet> createState() => _ProofOfCompletionSheetState();
}

class _ProofOfCompletionSheetState extends State<ProofOfCompletionSheet> {
  final _reflectionController = TextEditingController();
  int _energyLevel = 5;

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: AppThemeColors.background(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: AppThemeColors.border(context),
                borderRadius: BorderRadius.circular(AppRadius.pill)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Proof of completion',
                    style: GoogleFonts.manrope(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: AppThemeColors.text(context))),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppThemeColors.card(context),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppThemeColors.border(context), width: 1),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 36, minHeight: 36),
                    icon: Icon(Icons.close_rounded,
                        size: 18, color: AppThemeColors.textSecondary(context)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.taskTitle,
                      style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppThemeColors.text(context))),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('Reflection',
                          style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppThemeColors.textSecondary(context))),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text('Optional',
                            style: GoogleFonts.manrope(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _reflectionController,
                    maxLines: 4,
                    style: GoogleFonts.manrope(
                        color: AppThemeColors.text(context)),
                    decoration: InputDecoration(
                      hintText: 'What did you learn? How did it go?',
                      hintStyle: GoogleFonts.manrope(
                          color: AppThemeColors.textTertiary(context)),
                      filled: true,
                      fillColor: AppThemeColors.card(context),
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: BorderSide(
                              color: AppThemeColors.border(context))),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: BorderSide(
                              color: AppThemeColors.border(context))),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5)),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Energy level',
                      style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppThemeColors.textSecondary(context))),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                        10,
                        (i) => GestureDetector(
                              onTap: () => setState(() => _energyLevel = i + 1),
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: i < _energyLevel
                                      ? AppColors.primary
                                      : AppThemeColors.card(context),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: i < _energyLevel
                                          ? AppColors.primary
                                          : AppThemeColors.border(context)),
                                ),
                                child: Text('${i + 1}',
                                    style: GoogleFonts.manrope(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: i < _energyLevel
                                            ? Colors.white
                                            : AppThemeColors.textSecondary(
                                                context))),
                              ),
                            )),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, {
                          'reflection': _reflectionController.text,
                          'energy': _energyLevel,
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill)),
                      ),
                      child: Text('Save proof',
                          style: GoogleFonts.manrope(
                              fontSize: 15.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
