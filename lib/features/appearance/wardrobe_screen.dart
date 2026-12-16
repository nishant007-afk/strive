import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/navigation/route_transitions.dart';
import '../../data/providers/app_state.dart';
import 'add_wardrobe_item_page.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  static const List<String> _occasions = [
    'College', 'Casual', 'Date', 'Formal', 'Presentation',
  ];
  static const Map<String, List<String>> _occasionFormality = {
    'College': ['Casual', 'Smart'],
    'Casual': ['Casual'],
    'Date': ['Smart'],
    'Formal': ['Formal'],
    'Presentation': ['Smart', 'Formal'],
  };

  String? _occasion;
  Map<String, dynamic>? _combo;

  List<Map<String, dynamic>> get _items =>
      (context.read<AppState>().rpg.wardrobe);

  Future<void> _removeItem(String id) async {
    final app = context.read<AppState>();
    final items = app.rpg.wardrobe..removeWhere((i) => i['id'] == id);
    await app.rpg.setWardrobe(items);
    if (!mounted) return;
    setState(() => _combo = null);
  }

  void _confirmDelete(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppThemeColors.surface(context),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppThemeColors.border(context), width: 0.5)),
        title: Text('Remove item?',
            style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppThemeColors.text(context))),
        content: Text('It will be removed from your wardrobe.',
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppThemeColors.textSecondary(context))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 13)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _removeItem(item['id'] as String);
            },
            child: Text('Remove',
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddPage() async {
    await Navigator.push(
      context,
      SlideUpRoute(page: const AddWardrobeItemPage()),
    );
    if (!mounted) return;
    setState(() {});
  }

  Map<String, dynamic>? _pickFrom(List<String> cats, List<String> formalities) {
    final pool = _items
        .where((i) =>
            cats.contains(i['category']) &&
            formalities.contains(i['formality']))
        .toList();
    if (pool.isEmpty) return null;
    return pool[Random().nextInt(pool.length)];
  }

  void _buildCombo(String occasion) {
    final f = _occasionFormality[occasion]!;
    setState(() {
      _occasion = occasion;
      _combo = {
        'top': _pickFrom(['T-shirts', 'Shirts'], f),
        'bottom': _pickFrom(['Pants'], f),
        'shoes': _pickFrom(['Shoes'], f),
        'accessory': _pickFrom(['Accessories'], f),
      };
    });
  }

  String? get _missingPiece {
    if (_combo == null) return null;
    if (_combo!['top'] == null) return 'Add top items to get combos';
    if (_combo!['bottom'] == null) return 'Add bottom items to get combos';
    if (_combo!['shoes'] == null) return 'Add shoes to get combos';
    return null;
  }

  Widget _hero(BuildContext context, int count, int categories) {
    return AppSurface(
      showShadow: true,
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$count',
                    style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        color: AppThemeColors.text(context))),
                const SizedBox(height: 8),
                Text('PIECES LOGGED',
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppThemeColors.textTertiary(context))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$categories',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: AppThemeColors.text(context))),
              const SizedBox(height: 8),
              Text('CATEGORIES',
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppThemeColors.textTertiary(context))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _comboPiece(String slotKey, String fallbackLabel) {
    final item = _combo![slotKey] as Map<String, dynamic>?;
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppThemeColors.border(context), width: 0.5),
            ),
            child: item != null
                ? ((item['imagePath'] as String? ?? '').isEmpty
                    ? Icon(Icons.checkroom_rounded,
                        color: AppThemeColors.textTertiary(context))
                    : Image.file(File(item['imagePath'] as String),
                        fit: BoxFit.cover))
                : Icon(Icons.close_rounded,
                    size: 20, color: AppThemeColors.textTertiary(context)),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 28,
            child: Text(
              item == null ? fallbackLabel : (item['category'] as String),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppThemeColors.textSecondary(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pieceRow(Map<String, dynamic> item) {
    final formality = (item['formality'] ?? '').toString();
    return AppSurface(
      showShadow: true,
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppThemeColors.border(context), width: 0.5),
            ),
            child: (item['imagePath'] as String? ?? '').isEmpty
                ? Icon(Icons.checkroom_rounded,
                    size: 20, color: AppThemeColors.textTertiary(context))
                : Image.file(File(item['imagePath'] as String),
                    fit: BoxFit.cover),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item['category'] as String,
                    softWrap: true,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context))),
                if (formality.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(formality,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppThemeColors.textTertiary(context))),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              tooltip: 'Remove',
              onPressed: () => _confirmDelete(item),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.close_rounded,
                  size: 18, color: AppThemeColors.textTertiary(context)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final categories = items.map((i) => i['category']).toSet().length;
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
        title: Text('Wardrobe',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: items.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Build your wardrobe',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppThemeColors.text(context))),
                    const SizedBox(height: AppLayout.md),
                    ElevatedButton.icon(
                      onPressed: _openAddPage,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text('Add first item',
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 54),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999)),
                      ),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: AppLayout.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(context, items.length, categories),
                    const SizedBox(height: 28),
                    _Eyebrow('Occasion Builder',
                        trailing: IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          color: AppColors.primary,
                          tooltip: 'Rebuild combo',
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                              minWidth: 48, minHeight: 48),
                          onPressed:
                              _occasion == null ? null : () => _buildCombo(_occasion!),
                        )),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _occasions.map((o) {
                        final active = _occasion == o;
                        return GestureDetector(
                          onTap: () => _buildCombo(o),
                          child: Container(
                            constraints:
                                const BoxConstraints(minHeight: 44),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary.withValues(alpha: 0.10)
                                  : AppThemeColors.card(context),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: active
                                    ? AppColors.primary
                                    : AppThemeColors.border(context),
                                width: active ? 1.2 : 1,
                              ),
                            ),
                            child: Text(o,
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: active
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: active
                                        ? AppColors.primary
                                        : AppThemeColors
                                            .textSecondary(context))),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppLayout.md),
                    if (_combo != null) ...[
                      if (_missingPiece != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppLayout.sm),
                          child: Text(_missingPiece!,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  height: 1.4,
                                  color:
                                      AppThemeColors.textSecondary(context))),
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _comboPiece('top', 'Top'),
                            _comboPiece('bottom', 'Bottom'),
                            _comboPiece('shoes', 'Shoes'),
                            _comboPiece('accessory', 'None'),
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: IconButton(
                                tooltip: 'Regenerate',
                                onPressed: () => _buildCombo(_occasion!),
                                icon: const Icon(Icons.refresh_rounded,
                                    size: 20),
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                    ],
                    const SizedBox(height: 28),
                    _Eyebrow(
                      'Pieces',
                      trailing: TextButton(
                        onPressed: _openAddPage,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 48),
                        ),
                        child: Text('+ Add piece',
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ),
                    ),
                    Column(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          _pieceRow(items[i]),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _Eyebrow(this.title, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: AppThemeColors.text(context))),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
