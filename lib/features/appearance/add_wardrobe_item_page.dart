import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class AddWardrobeItemPage extends StatefulWidget {
  const AddWardrobeItemPage({super.key});

  @override
  State<AddWardrobeItemPage> createState() => _AddWardrobeItemPageState();
}

class _AddWardrobeItemPageState extends State<AddWardrobeItemPage> {
  XFile? _photo;
  String? _category;
  String? _formality;
  bool _saving = false;

  static const List<String> _categories = [
    'T-shirts', 'Shirts', 'Pants', 'Jackets', 'Shoes', 'Accessories',
  ];
  static const Map<String, Color> _categoryColors = {
    'T-shirts': AppColors.primary,
    'Shirts': AppColors.info,
    'Pants': AppColors.secondary,
    'Jackets': AppColors.warning,
    'Shoes': AppColors.success,
    'Accessories': AppColors.danger,
  };
  static const List<String> _formalities = ['Casual', 'Smart', 'Formal', 'Sport'];

  bool get _ready => _category != null && _formality != null;

  Future<void> _pick(ImageSource source) async {
    try {
      final x = await ImagePicker()
          .pickImage(source: source, imageQuality: 70);
      if (!mounted || x == null) return;
      setState(() => _photo = x);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Photo unavailable. You can still save without one.',
            style: GoogleFonts.poppins(fontSize: 13)),
      ));
    }
  }

  Future<void> _save() async {
    if (!_ready || _saving) return;
    setState(() => _saving = true);
    final app = context.read<AppState>();
    final item = {
      'id': '${DateTime.now().millisecondsSinceEpoch}',
      'imagePath': _photo?.path ?? '',
      'category': _category,
      'formality': _formality,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await app.rpg.setWardrobe([...app.rpg.wardrobe, item]);
    if (!mounted) return;
    Navigator.pop(context);
  }

  Widget _photoZone(BuildContext context) {
    final picked = _photo != null;
    return Container(
      width: double.infinity,
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: picked ? Colors.transparent : AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppThemeColors.border(context), width: 1),
      ),
      child: picked
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image.file(File(_photo!.path), fit: BoxFit.cover),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () => setState(() => _photo = null),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_outlined,
                    size: 32,
                    color: AppThemeColors.textSecondary(context)),
                const SizedBox(height: 10),
                Text('Add photo',
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 4),
                Text('Camera or gallery',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppThemeColors.textTertiary(context))),
              ],
            ),
    );
  }

  Widget _chip({
    required String label,
    required bool active,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: active
              ? activeColor.withValues(alpha: 0.14)
              : AppThemeColors.card(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? activeColor
                : AppThemeColors.border(context),
            width: active ? 1.2 : 0.5,
          ),
        ),
        child: Text(label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight:
                    active ? FontWeight.w600 : FontWeight.w400,
                color: active
                    ? activeColor
                    : AppThemeColors.textSecondary(context))),
      ),
    );
  }

  Widget _chipRow({
    required List<String> items,
    required String? selected,
    required Color Function(String) colorOf,
    required ValueChanged<String> onSelect,
  }) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final it = items[i];
          return _chip(
            label: it,
            active: selected == it,
            activeColor: colorOf(it),
            onTap: () => onSelect(it),
          );
        },
      ),
    );
  }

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
        title: Text('Add item',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: AppLayout.pagePadding.copyWith(bottom: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _photoZone(context),
                    const SizedBox(height: AppLayout.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: () => _pick(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_rounded,
                                size: 16),
                            label: Text('Camera',
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500)),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              minimumSize: const Size(0, 40),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextButton.icon(
                            onPressed: () => _pick(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_rounded,
                                size: 16),
                            label: Text('Gallery',
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500)),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              minimumSize: const Size(0, 40),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppLayout.sectionGap),
                    SectionTitle('Category'),
                    _chipRow(
                      items: _categories,
                      selected: _category,
                      colorOf: (c) =>
                          _categoryColors[c] ?? AppColors.primary,
                      onSelect: (c) => setState(() => _category = c),
                    ),
                    const SizedBox(height: AppLayout.sectionGap),
                    SectionTitle('Formality'),
                    _chipRow(
                      items: _formalities,
                      selected: _formality,
                      colorOf: (_) => AppColors.accent,
                      onSelect: (f) => setState(() => _formality = f),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppLayout.pageHorizontal,
              AppLayout.sm, AppLayout.pageHorizontal, AppLayout.md),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _ready ? _save : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AppThemeColors.border(context).withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999)),
              ),
              child: Text('Save item',
                  style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}

