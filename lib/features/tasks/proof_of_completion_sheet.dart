import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';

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
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppThemeColors.textTertiary(context), borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Proof of Completion', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),
                IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: AppThemeColors.textSecondary(context))),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.taskTitle, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),
                  const SizedBox(height: 16),

                  Text('Reflection (optional)', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppThemeColors.textSecondary(context))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _reflectionController,
                    maxLines: 4,
                    style: GoogleFonts.poppins(color: AppThemeColors.text(context)),
                    decoration: InputDecoration(
                      hintText: 'What did you learn? How did it go?',
                      hintStyle: GoogleFonts.poppins(color: AppThemeColors.textTertiary(context)),
                      filled: true,
                      fillColor: AppThemeColors.card(context),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppThemeColors.border(context))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppThemeColors.border(context))),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text('Energy Level', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppThemeColors.textSecondary(context))),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(10, (i) => GestureDetector(
                      onTap: () => setState(() => _energyLevel = i + 1),
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: i < _energyLevel ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: i < _energyLevel ? AppColors.primary : Colors.transparent),
                        ),
                        child: Center(child: Text('${i + 1}', style: GoogleFonts.poppins(fontSize: 10, color: i < _energyLevel ? Colors.white : AppThemeColors.textSecondary(context)))),
                      ),
                    )),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, {
                          'reflection': _reflectionController.text,
                          'energy': _energyLevel,
                        });
                      },
                      child: const Text('Save Proof'),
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
