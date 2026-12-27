import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../data/providers/app_state.dart';

class SkincareScreen extends StatefulWidget {
  const SkincareScreen({super.key});

  @override
  State<SkincareScreen> createState() => _SkincareScreenState();
}

class _SkincareScreenState extends State<SkincareScreen> {
  static const List<String> _skinTypes = [
    'Oily',
    'Dry',
    'Combination',
    'Sensitive'
  ];
  static const List<String> _concerns = [
    'Acne',
    'Dryness',
    'Oiliness',
    'Dullness'
  ];
  static const List<String> _budgets = ['Low', 'Medium'];
  static const List<String> _environments = ['Humid', 'Dry', 'Cold'];

  String? _skinType;
  final Set<String> _pickedConcerns = {};
  String? _budget;
  String? _environment;
  bool _saving = false;

  Map<String, dynamic> get _profile => context.read<AppState>().rpg.skinProfile;

  bool get _quizReady =>
      _skinType != null && _budget != null && _environment != null;

  Future<void> _save() async {
    if (!_quizReady || _saving) return;
    setState(() => _saving = true);
    final am = <String>[
      if (_pickedConcerns.contains('Oiliness')) 'Foam cleanse',
      'Gentle cleanser',
      'Moisturizer',
      'Sunscreen',
    ];
    final pm = <String>[
      'Cleanser',
      if (_pickedConcerns.contains('Acne')) 'Acne treatment (salicylic acid)',
      if (_pickedConcerns.contains('Dullness')) 'Exfoliation (2 nights a week)',
      'Moisturizer',
    ];
    await context.read<AppState>().rpg.setSkinProfile({
      'skinType': _skinType,
      'concerns': _pickedConcerns.toList(),
      'budget': _budget,
      'environment': _environment,
      'amRoutine': am,
      'pmRoutine': pm,
    });
    if (!mounted) return;
    setState(() => _saving = false);
  }

  static const Map<String, List<Map<String, String>>> _productDb = {
    'cleanser': [
      {
        'brand': 'Cetaphil',
        'product': 'Gentle Skin Cleanser',
        'tier': 'low',
        'tags': 'dry sensitive'
      },
      {
        'brand': 'CeraVe',
        'product': 'Foaming Facial Cleanser',
        'tier': 'low',
        'tags': 'oily'
      },
      {
        'brand': 'Himalaya',
        'product': 'Neem Face Wash',
        'tier': 'low',
        'tags': 'acne'
      },
      {
        'brand': 'Foxtale',
        'product': 'Hydrating Cleanser',
        'tier': 'med',
        'tags': 'dry'
      },
    ],
    'moisturizer': [
      {
        'brand': 'Cetaphil',
        'product': 'Moisturising Lotion',
        'tier': 'low',
        'tags': 'dry'
      },
      {
        'brand': 'CeraVe',
        'product': 'PM Facial Moisturizing Lotion',
        'tier': 'med',
        'tags': ''
      },
      {
        'brand': 'Neutrogena',
        'product': 'Hydro Boost Water Gel',
        'tier': 'med',
        'tags': 'oily'
      },
      {
        'brand': 'Emolene',
        'product': 'Cream',
        'tier': 'med',
        'tags': 'dry sensitive'
      },
    ],
    'sunscreen': [
      {
        'brand': 'La Shield',
        'product': 'SPF 40 PA+++',
        'tier': 'med',
        'tags': ''
      },
      {
        'brand': 'Minimalist',
        'product': 'SPF 50 PA++++',
        'tier': 'low',
        'tags': 'oily'
      },
      {
        'brand': 'Neutrogena',
        'product': 'Ultra Sheer SPF 50+',
        'tier': 'med',
        'tags': ''
      },
      {
        'brand': 'Aqualogica',
        'product': 'Glow+ Sunscreen SPF 50',
        'tier': 'low',
        'tags': ''
      },
    ],
    'acne': [
      {
        'brand': 'Benzac',
        'product': 'Benzoyl Peroxide 2.5% Gel',
        'tier': 'low',
        'tags': 'acne night'
      },
      {
        'brand': 'Minimalist',
        'product': 'Salicylic Acid 2% Serum',
        'tier': 'low',
        'tags': 'acne oily night'
      },
      {
        'brand': 'Differin',
        'product': 'Adapalene 0.1% Gel',
        'tier': 'med',
        'tags': 'acne night'
      },
    ],
    'exfoliation': [
      {
        'brand': 'Minimalist',
        'product': 'AHA 10% Exfoliant',
        'tier': 'low',
        'tags': 'dull dry'
      },
      {
        'brand': 'Cosrx',
        'product': 'BHA Blackhead Power Liquid',
        'tier': 'med',
        'tags': 'oily dull'
      },
    ],
  };

  String? _stepKeyOf(String step) {
    final s = step.toLowerCase();
    if (s.contains('cleanse')) return 'cleanser';
    if (s.contains('moisturiz')) return 'moisturizer';
    if (s.contains('sunscreen')) return 'sunscreen';
    if (s.contains('acne') ||
        s.contains('salicylic') ||
        s.contains('benzoyl') ||
        s.contains('adapalene')) {
      return 'acne';
    }
    if (s.contains('exfoli')) return 'exfoliation';
    return null;
  }

  Map<String, String>? _recommend(String step) {
    final key = _stepKeyOf(step);
    if (key == null) return null;
    final pool = _productDb[key];
    if (pool == null || pool.isEmpty) return null;
    final budget = (_profile['budget'] ?? 'Low').toString();
    final type = (_profile['skinType'] ?? '').toString();
    final concerns = ((_profile['concerns'] as List?) ?? [])
        .map((e) => e.toString())
        .toList();
    final oily = type == 'Oily' || concerns.contains('Oiliness');
    final dryish =
        type == 'Dry' || type == 'Sensitive' || concerns.contains('Dryness');
    int score(Map<String, String> e) {
      var s = 0;
      final tags = e['tags'] ?? '';
      if (oily && tags.contains('oily')) s -= 3;
      if (dryish && tags.contains('dry')) s -= 3;
      if (dryish && tags.contains('sensitive')) s -= 1;
      return s;
    }

    final tiers = budget == 'Medium' ? ['med', 'low'] : ['low', 'med'];
    for (final t in tiers) {
      final inTier = pool.where((e) => e['tier'] == t).toList()
        ..sort((a, b) => score(a).compareTo(score(b)));
      if (inTier.isNotEmpty) return inTier.first;
    }
    return pool.first;
  }

  Future<void> _retake() async {
    await context.read<AppState>().rpg.setSkinProfile({});
    if (!mounted) return;
    setState(() {
      _skinType = null;
      _pickedConcerns.clear();
      _budget = null;
      _environment = null;
    });
  }

  Widget _optionCard({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool multi = false,
  }) {
    const c = AppColors.primary;
    return AppSurface(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.only(bottom: 10),
      color: selected ? c.withValues(alpha: 0.07) : null,
      onTap: onTap,
      child: Row(
        children: [
          _optionIndicator(selected: selected, multi: multi),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                softWrap: true,
                style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color:
                        selected ? c : AppThemeColors.textSecondary(context))),
          ),
        ],
      ),
    );
  }

  Widget _optionIndicator({required bool selected, required bool multi}) {
    const c = AppColors.primary;
    if (multi) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: selected ? c : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
              color: selected ? c : AppThemeColors.border(context), width: 1.4),
        ),
        child: selected
            ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
            : null,
      );
    }
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: selected ? c : AppThemeColors.border(context), width: 1.4),
      ),
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: c))
          : null,
    );
  }

  Widget _optionGroup(List<String> options,
      {bool multi = false,
      required bool Function(String) selected,
      required ValueChanged<String> onTap}) {
    return Column(
      children: [
        for (var i = 0; i < options.length; i++)
          _optionCard(
            label: options[i],
            multi: multi,
            selected: selected(options[i]),
            onTap: () => onTap(options[i]),
          ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final amSteps = ((_profile['amRoutine'] as List?) ?? []).length;
    final pmSteps = ((_profile['pmRoutine'] as List?) ?? []).length;
    final steps = amSteps + pmSteps;
    final skinType = (_profile['skinType'] ?? '').toString();
    final hasRoutine = steps > 0;
    return AppSurface(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$steps',
                  style: GoogleFonts.manrope(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: AppThemeColors.text(context))),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('Routine steps',
                    style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppThemeColors.textTertiary(context))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hasRoutine
                ? '$skinType skin \u00B7 ${_profile['budget']} budget. Run it daily, no skips.'
                : 'Answer four questions. Leave with a routine.',
            softWrap: true,
            style: GoogleFonts.manrope(
                fontSize: 12,
                height: 1.4,
                color: AppThemeColors.textTertiary(context)),
          ),
        ],
      ),
    );
  }

  Widget _numberedRow(int index, String text, {Map<String, String>? product}) {
    final rec = product;
    return AppSurface(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(index.toString().padLeft(2, '0'),
                style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    height: 1.5,
                    color: AppThemeColors.textTertiary(context))),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text,
                    style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppThemeColors.text(context),
                        height: 1.4)),
                if (rec != null) ...[
                  const SizedBox(height: 2),
                  Text('Try: ${rec['brand']} ${rec['product']}',
                      style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: AppThemeColors.textSecondary(context),
                          height: 1.35)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _routineList(String titleKey, int maxVisible) {
    final steps = ((_profile[titleKey] as List?) ?? [])
        .map((e) => e.toString())
        .take(maxVisible)
        .toList();
    if (steps.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Eyebrow(titleKey == 'amRoutine' ? 'Morning Routine' : 'Night Routine'),
        ...List.generate(
            steps.length,
            (i) =>
                _numberedRow(i + 1, steps[i], product: _recommend(steps[i]))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasProfile = _profile.isNotEmpty &&
        ((_profile['amRoutine'] as List?) ?? []).isNotEmpty;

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
        title: Text('Skincare', style: AppType.h1(context)),
      ),
      body: SafeArea(
        child: !hasProfile
            ? SingleChildScrollView(
                padding: AppLayout.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(context),
                    const SizedBox(height: 28),
                    const _Eyebrow('Skin Type'),
                    _optionGroup(
                      _skinTypes,
                      selected: (t) => _skinType == t,
                      onTap: (t) => setState(() => _skinType = t),
                    ),
                    const SizedBox(height: 28),
                    const _Eyebrow('Concerns'),
                    _optionGroup(
                      _concerns,
                      multi: true,
                      selected: (c) => _pickedConcerns.contains(c),
                      onTap: (c) => setState(() {
                        _pickedConcerns.contains(c)
                            ? _pickedConcerns.remove(c)
                            : _pickedConcerns.add(c);
                      }),
                    ),
                    const SizedBox(height: 28),
                    const _Eyebrow('Budget'),
                    _optionGroup(
                      _budgets,
                      selected: (b) => _budget == b,
                      onTap: (b) => setState(() => _budget = b),
                    ),
                    const SizedBox(height: 28),
                    const _Eyebrow('Environment'),
                    _optionGroup(
                      _environments,
                      selected: (e) => _environment == e,
                      onTap: (e) => setState(() => _environment = e),
                    ),
                    const SizedBox(height: AppLayout.xl),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _quizReady ? _save : null,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              AppThemeColors.border(context)
                                  .withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.pill)),
                        ),
                        child: Text('Build my routine',
                            style: GoogleFonts.manrope(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: AppLayout.xl),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: AppLayout.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(context),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_profile['skinType']} skin · ${_profile['budget']} budget · ${_profile['environment']} climate',
                            style: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppThemeColors.text(context)),
                          ),
                        ),
                        TextButton(
                          onPressed: _retake,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text('Retake quiz',
                              style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    _routineList('amRoutine', 4),
                    const SizedBox(height: AppLayout.md),
                    _routineList('pmRoutine', 4),
                    const SizedBox(height: 28),
                    Text(
                      'For persistent or painful skin issues see a dermatologist.',
                      style: GoogleFonts.manrope(
                          fontSize: 12,
                          height: 1.4,
                          color: AppThemeColors.textTertiary(context)),
                    ),
                    const SizedBox(height: AppLayout.xl),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String title;

  const _Eyebrow(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title,
          style: GoogleFonts.manrope(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppThemeColors.text(context))),
    );
  }
}
