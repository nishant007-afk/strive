import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_secrets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/utils/coach_brain.dart';
import '../../core/utils/text_clean.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/animated_overlay.dart';
import '../../widgets/chat_blocks.dart';

class OutfitCheckScreen extends StatefulWidget {
  const OutfitCheckScreen({super.key});

  @override
  State<OutfitCheckScreen> createState() => _OutfitCheckScreenState();
}

class _OutfitCheckScreenState extends State<OutfitCheckScreen> {
  static const String _followPrefix =
      'You already rated this look. Answer briefly (max 60 words), plain text, no asterisks, reference the photo.';

  String? _photoPath;
  bool? _looksBlank;
  bool _noOutfit = false;
  bool _analyzing = false;
  bool _followBusy = false;
  String? _hint;

  int? _overall;
  int? _fitScore;
  int? _colorsScore;
  int? _shoesScore;
  int? _accessoriesScore;
  String _occasion = '';
  String _summary = '';
  List<String> _improve = [];
  List<String> _detected = [];
  int? _prevOverall;

  List<Map<String, String>> _thread = [];
  String? _lastImageB64;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _followController = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _followController.dispose();
    super.dispose();
  }

  String _plain(String s) => plainText(s);

  Future<bool> _computeLooksBlank(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 64,
        targetHeight: 64,
      );
      final frame = await codec.getNextFrame();
      final data =
          await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
      frame.image.dispose();
      codec.dispose();
      if (data == null) return false;
      final px = data.buffer.asUint8List();
      final n = px.length ~/ 4;
      if (n == 0) return false;
      var sum = 0.0;
      final lum = List<double>.filled(n, 0);
      for (var i = 0; i < n; i++) {
        final o = i * 4;
        final l = 0.299 * px[o] + 0.587 * px[o + 1] + 0.114 * px[o + 2];
        lum[i] = l;
        sum += l;
      }
      final mean = sum / n;
      var varSum = 0.0;
      for (var i = 0; i < n; i++) {
        final d = lum[i] - mean;
        varSum += d * d;
      }
      return math.sqrt(varSum / n) < 7.0;
    } catch (_) {
      return false;
    }
  }

  Color _scoreColor(int v) =>
      v >= 70 ? AppColors.success : (v >= 50 ? AppColors.warning : AppColors.danger);

  Map<String, dynamic> _miniFacts(AppState appState) {
    final facts = CoachBrain.build(appState);
    final nameFull = (appState.currentUser?.name ?? '').trim();
    final name = nameFull.isEmpty ? '' : nameFull.split(RegExp(r'\s+')).first;
    final focusAreas = List<String>.from(facts['focusAreas'] as List);
    final weakest = facts['attrWeakest'] as Map<String, dynamic>;
    final profileRaw = appState.rpg.styleProfile;
    final profile = <String, dynamic>{};
    for (final k in const ['vibes', 'top', 'bottom', 'shoe']) {
      final v = (profileRaw[k] ?? '').toString().trim();
      if (v.isNotEmpty) profile[k] = v;
    }
    final mini = <String, dynamic>{
      'name': name,
      'rankLabel': facts['rankLabel'],
      'styleFocus': focusAreas.contains('Style'),
      'weakestAttribute': (weakest['label'] ?? '').toString(),
    };
    if (profile.isNotEmpty) mini['styleProfile'] = profile;
    return mini;
  }

  /// Rates the attached image via the built-in proxy. Any failure (network,
  /// timeout, bad payload) returns null so the caller can show a hint.
  Future<Map<String, dynamic>?> _aiRate(String imageB64, AppState appState) async {
    try {
      final now = DateTime.now();
      final instruction =
          'Today is ${DateFormat('MMMM d, yyyy').format(now)}. '
          'You are a strict outfit rater. FIRST evaluate whether a person wearing '
          'an outfit is clearly visible in the photo. If not, reply with exactly '
          '{"error":"no_outfit"} and nothing else. If yes, look at the outfit '
          'photo and reply with STRICT minified JSON only, no markdown, no extra text: '
          '{"overall":<int 0-100>,"fit":<int 0-100>,"colors":<int 0-100>,'
          '"shoes":<int 0-100>,"accessories":<int 0-100>,'
          '"occasion":"2-3 word occasion",'
          '"detected":["short garment labels"],'
          '"improve":[exactly 3 short bullets, each max 8 words],'
          '"summary":"one plain sentence"}. '
          'Judge ONLY what is visible. Be honest, not flattering. '
          'Never use markdown asterisks or hashes anywhere. '
          'User context: ${jsonEncode(_miniFacts(appState))} '
          "Tailor wording to this user's context when relevant.";

      final res = await http
          .post(
            Uri.parse(AppSecrets.aiUrl),
            headers: {
              'x-app-token': AppSecrets.appToken,
              'Authorization': 'Bearer ${appState.authToken ?? ''}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': AppSecrets.aiModel,
              'messages': [
                {
                  'role': 'user',
                  'content': [
                    {'type': 'text', 'text': instruction},
                    {
                      'type': 'image_url',
                      'image_url': {'url': 'data:image/jpeg;base64,$imageB64'},
                    },
                  ],
                },
              ],
              'max_tokens': 500,
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body);
      final text = body['choices']?[0]?['message']?['content'];
      if (text is! String) return null;
      var t = text.trim();
      if (t.contains('```')) {
        t = t.replaceAll('```json', '').replaceAll('```', '').trim();
      }
      final sIdx = t.indexOf('{');
      final eIdx = t.lastIndexOf('}');
      if (sIdx < 0 || eIdx <= sIdx) return null;
      final parsed = jsonDecode(t.substring(sIdx, eIdx + 1));
      if (parsed is! Map) return null;
      final err = parsed['error'];
      if (err != null) return {'error': err.toString()};
      int score(String k) =>
          (((parsed[k] as num?) ?? 0).toInt()).clamp(0, 100).toInt();
      List<String> strList(String k, int limit) =>
          (parsed[k] as List?)
              ?.map((e) => _plain(e.toString()))
              .where((e) => e.isNotEmpty)
              .take(limit)
              .toList() ??
              <String>[];
      return {
        'overall': score('overall'),
        'fit': score('fit'),
        'colors': score('colors'),
        'shoes': score('shoes'),
        'accessories': score('accessories'),
        'occasion': _plain((parsed['occasion'] ?? '').toString()),
        'improve': strList('improve', 3),
        'detected': strList('detected', 8),
        'summary': _plain((parsed['summary'] ?? '').toString()),
      };
    } catch (_) {
      return null;
    }
  }

  Future<void> _analyze() async {
    if (_photoPath == null || _analyzing) return;
    final appState = context.read<AppState>();
    setState(() {
      _hint = null;
      _noOutfit = false;
      _analyzing = true;
    });

    final looksBlank = _looksBlank ?? await _computeLooksBlank(_photoPath!);
    _looksBlank = looksBlank;
    if (looksBlank) {
      if (!mounted) return;
      setState(() => _analyzing = false);
      AnimatedOverlay.showError(
          context, 'This photo looks blank. Use one showing your outfit.');
      return;
    }

    List<int> bytes;
    try {
      bytes = await File(_photoPath!).readAsBytes();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _analyzing = false;
        _hint = 'Could not read that photo. Pick another one.';
      });
      return;
    }

    final imageB64 = base64Encode(bytes);
    final rated = await _aiRate(imageB64, appState);
    if (!mounted) return;

    if (rated == null) {
      setState(() {
        _analyzing = false;
        _hint = 'Look analysis unavailable right now. Try again.';
      });
      return;
    }

    if (rated['error'] != null) {
      setState(() {
        _analyzing = false;
        _noOutfit = true;
        _overall = null;
        _fitScore = null;
        _colorsScore = null;
        _shoesScore = null;
        _accessoriesScore = null;
        _occasion = '';
        _summary = '';
        _improve = [];
        _detected = [];
        _prevOverall = null;
        _lastImageB64 = imageB64;
        _thread = [
          {
            'role': 'assistant',
            'content':
                'I could not see an outfit in this photo. Upload a clearer full-body look.',
          },
        ];
      });
      return;
    }

    final checks = appState.rpg.checks;
    final prev = checks.isNotEmpty
        ? ((checks.last['overall'] as num?) ?? 0).toInt()
        : null;

    await appState.rpg.addOutfitCheck({
      'dateIso': DateTime.now().toIso8601String(),
      'overall': rated['overall'],
      'fit': rated['fit'],
      'colors': rated['colors'],
      'shoes': rated['shoes'],
      'accessories': rated['accessories'],
      'photo': _photoPath ?? '',
      'occasion': rated['occasion'],
    });
    if (!mounted) return;

    final summary = rated['summary'] as String;
    final improve = List<String>.from(rated['improve'] as List);
    setState(() {
      _analyzing = false;
      _noOutfit = false;
      _overall = rated['overall'] as int;
      _fitScore = rated['fit'] as int;
      _colorsScore = rated['colors'] as int;
      _shoesScore = rated['shoes'] as int;
      _accessoriesScore = rated['accessories'] as int;
      _occasion = rated['occasion'] as String;
      _summary = summary;
      _improve = improve;
      _detected = List<String>.from(rated['detected'] as List);
      _prevOverall = prev;
      _lastImageB64 = imageB64;
      _thread = [
        {'role': 'assistant', 'content': '$summary ${improve.join(' ')}'},
      ];
    });
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picked =
          await ImagePicker().pickImage(source: source, imageQuality: 80);
      if (!mounted) return;
      setState(() {
        _photoPath = picked?.path;
        _hint = null;
        _looksBlank = null;
        _noOutfit = false;
      });
      if (_photoPath != null) {
        final blank = await _computeLooksBlank(_photoPath!);
        if (!mounted || _photoPath == null) return;
        setState(() => _looksBlank = blank);
      }
    } catch (_) {
      if (mounted) setState(() => _hint = 'Could not load that photo.');
    }
  }

  void _removePhoto() {
    setState(() {
      _photoPath = null;
      _hint = null;
      _looksBlank = null;
      _noOutfit = false;
    });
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
        title: Text('Outfit Check',
            style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppThemeColors.text(context))),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: AppLayout.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHero(),
              const SizedBox(height: AppLayout.md),
              const _Eyebrow('Your look'),
              _buildPhotoZone(),
              if (_hint != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppLayout.sm),
                  child: Text(_hint!,
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.warning)),
                ),
              const SizedBox(height: AppLayout.md),
              _buildAnalyzeButton(),
              if (_noOutfit) _buildNoOutfit(),
              if (_overall != null) ..._buildResult(),
              if (_thread.isNotEmpty) _buildFollowUp(),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    final checks = context.read<AppState>().rpg.checks;
    final lastOverall = checks.isNotEmpty
        ? ((checks.last['overall'] as num?) ?? 0).toInt()
        : null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppThemeColors.border(context), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
                alpha: AppThemeColors.isDark(context) ? 0.22 : 0.045),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lastOverall != null ? '$lastOverall' : '--',
                    style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        color: lastOverall != null
                            ? AppThemeColors.text(context)
                            : AppThemeColors.textTertiary(context))),
                const SizedBox(height: 8),
                Text('Last fit score',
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
              Text('${checks.length}',
                  style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: AppThemeColors.text(context))),
              const SizedBox(height: 8),
              Text('Checks',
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

  /// Parcel-style scan-frame corners over the photo zone.
  Widget _scanCorners(Color color) {
    Widget corner({required bool top, required bool left}) {
      final side = BorderSide(color: color, width: 2.5);
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          border: Border(
            top: top ? side : BorderSide.none,
            bottom: top ? BorderSide.none : side,
            left: left ? side : BorderSide.none,
            right: left ? BorderSide.none : side,
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
            top: 10, left: 10, child: corner(top: true, left: true)),
        Positioned(
            top: 10, right: 10, child: corner(top: true, left: false)),
        Positioned(
            bottom: 10, left: 10, child: corner(top: false, left: true)),
        Positioned(
            bottom: 10, right: 10, child: corner(top: false, left: false)),
      ],
    );
  }

  Widget _buildPhotoZone() {
    if (_photoPath == null) {
      return Stack(
        children: [
          Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 180),
        padding: const EdgeInsets.symmetric(
            horizontal: AppLayout.lg, vertical: AppLayout.xl),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border:
              Border.all(color: AppThemeColors.border(context), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined,
                size: 36, color: AppThemeColors.textTertiary(context)),
            const SizedBox(height: AppLayout.sm),
            Text('Add a photo',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppThemeColors.textSecondary(context))),
            const SizedBox(height: AppLayout.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _sourceButton(
                    'Camera', Icons.photo_camera_outlined, ImageSource.camera),
                const SizedBox(width: AppLayout.sm),
                _sourceButton('Gallery', Icons.photo_library_outlined,
                    ImageSource.gallery),
              ],
            ),
          ],
        ),
          ),
          Positioned.fill(
            child: _scanCorners(
                AppColors.primary.withValues(alpha: 0.55)),
          ),
        ],
      );
    }
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.file(
            File(_photoPath!),
            height: 240,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: _scanCorners(Colors.white.withValues(alpha: 0.9)),
          ),
        ),
        Positioned(
          top: AppLayout.sm,
          right: AppLayout.sm,
          child: Container(
            decoration: BoxDecoration(
              color: AppThemeColors.surface(context),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: _analyzing ? null : _removePhoto,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.close_rounded,
                  size: 16, color: AppThemeColors.textSecondary(context)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sourceButton(String label, IconData icon, ImageSource source) {
    return TextButton(
      onPressed: () => _pick(source),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildAnalyzeButton() {
    final enabled = _photoPath != null && !_analyzing;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: enabled ? _analyze : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              AppThemeColors.border(context).withValues(alpha: 0.4),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
        child: _analyzing
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white)),
                  const SizedBox(width: 10),
                  Text('Reviewing your look...',
                      style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              )
            : Text('Analyze look',
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildNoOutfit() {
    return Padding(
      padding: const EdgeInsets.only(top: AppLayout.sectionGap),
      child: Column(
        children: [
          Icon(Icons.visibility_off_rounded,
              size: 36, color: AppThemeColors.textTertiary(context)),
          const SizedBox(height: AppLayout.md),
          Text('No outfit detected in this photo.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppThemeColors.text(context))),
          const SizedBox(height: AppLayout.sm),
          Text('Try a mirror shot with your full look in frame.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppThemeColors.textTertiary(context))),
        ],
      ),
    );
  }

  List<Widget> _buildResult() {
    final s = _overall!;
    final checksCount = context.read<AppState>().rpg.checks.length;
    return [
      const SizedBox(height: 28),
      Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: CircularProgressIndicator(
                value: s / 100,
                strokeWidth: 10,
                backgroundColor: AppThemeColors.border(context),
                valueColor: AlwaysStoppedAnimation(_scoreColor(s)),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$s',
                    style: GoogleFonts.poppins(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: AppThemeColors.text(context))),
                Text('Overall',
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppThemeColors.textSecondary(context))),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: AppLayout.md),
      if (_summary.isNotEmpty)
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppLayout.sm),
            child: Text(_summary,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppThemeColors.text(context),
                    height: 1.45)),
          ),
        ),
      if (_occasion.isNotEmpty) ...[
        const SizedBox(height: AppLayout.sm),
        Center(
          child: Text('Occasion: $_occasion',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppThemeColors.textSecondary(context))),
        ),
      ],
      if (_detected.isNotEmpty) ...[
        const SizedBox(height: 28),
        const _Eyebrow('Detected'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _detected.map(_detectedChip).toList(),
        ),
      ],
      const SizedBox(height: 28),
      const _Eyebrow('Breakdown'),
      _metricRow('Fit', _fitScore ?? 0),
      const AppDivider(),
      _metricRow('Colors', _colorsScore ?? 0),
      const AppDivider(),
      _metricRow('Shoes', _shoesScore ?? 0),
      const AppDivider(),
      _metricRow('Accessories', _accessoriesScore ?? 0),
      if (_improve.isNotEmpty) ...[
        const SizedBox(height: 28),
        const _Eyebrow('Improve'),
        ..._improve.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: AppLayout.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tips_and_updates,
                      size: 16, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(t,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppThemeColors.textSecondary(context),
                            height: 1.45)),
                  ),
                ],
              ),
            )),
      ],
      if (checksCount >= 2 && _prevOverall != null)
        Padding(
          padding: const EdgeInsets.only(top: AppLayout.xs),
          child: Center(
            child: Text(_trendLine(s),
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppThemeColors.textTertiary(context))),
          ),
        ),
    ];
  }

  String _trendLine(int overall) {
    final d = overall - _prevOverall!;
    if (d > 0) return 'Up $d vs your last check.';
    if (d < 0) return 'Down ${-d}.';
    return 'Steady.';
  }

  Widget _detectedChip(String label) {
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
            color: AppThemeColors.textTertiary(context).withValues(alpha: 0.45),
            width: 0.5),
      ),
      child: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 12, color: AppThemeColors.textSecondary(context))),
    );
  }

  Widget _metricRow(String label, int v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppLayout.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppThemeColors.text(context))),
              Text('$v',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _scoreColor(v))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: v / 100,
              minHeight: 4,
              backgroundColor: AppThemeColors.border(context).withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation(_scoreColor(v)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        const _Eyebrow('Ask about this look'),
        ..._thread.map(_bubble),
        const SizedBox(height: AppLayout.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: _followField()),
            const SizedBox(width: AppLayout.sm),
            _followSendButton(),
          ],
        ),
      ],
    );
  }

  Widget _bubble(Map<String, String> m) {
    return m['role'] == 'user'
        ? UserBubble(text: m['content'] ?? '')
        : AssistantBlock(text: m['content'] ?? '');
  }

  Widget _followField() {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      alignment: Alignment.center,
      child: TextField(
        controller: _followController,
        minLines: 1,
        maxLines: 4,
        style: GoogleFonts.poppins(
            fontSize: 13, color: AppThemeColors.text(context)),
        decoration: InputDecoration(
          isDense: true,
          isCollapsed: false,
          filled: true,
          fillColor: AppThemeColors.card(context),
          hintText: 'Ask about this look',
          hintStyle: GoogleFonts.poppins(
              fontSize: 13, color: AppThemeColors.textTertiary(context)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _followSendButton() {
    return Material(
      color: _followBusy
          ? AppColors.primary.withValues(alpha: 0.5)
          : AppColors.primary,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _followBusy ? null : _sendFollowUp,
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.arrow_upward_rounded,
              color: Colors.white, size: 22),
        ),
      ),
    );
  }

  void _autoScroll() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendFollowUp() async {
    final q = _followController.text.trim();
    if (q.isEmpty || _followBusy || _lastImageB64 == null) return;
    setState(() {
      _thread.add({'role': 'user', 'content': q});
      _followController.clear();
      _followBusy = true;
    });
    _autoScroll();
    try {
      final prior = _thread.sublist(0, _thread.length - 1);
      final res = await http
          .post(
            Uri.parse(AppSecrets.aiUrl),
            headers: {
              'x-app-token': AppSecrets.appToken,
              'Authorization':
                  'Bearer ${context.read<AppState>().authToken ?? ''}',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': AppSecrets.aiModel,
              'messages': [
                for (final m in prior)
                  {
                    'role': m['role'] == 'assistant' ? 'assistant' : 'user',
                    'content': m['content'] ?? '',
                  },
                {
                  'role': 'user',
                  'content': [
                    {'type': 'text', 'text': '$_followPrefix\n$q'},
                    {
                      'type': 'image_url',
                      'image_url': {
                        'url': 'data:image/jpeg;base64,$_lastImageB64',
                      },
                    },
                  ],
                },
              ],
              'max_tokens': 300,
            }),
          )
          .timeout(const Duration(seconds: 45));

      final body = jsonDecode(res.body);
      final text = body['choices']?[0]?['message']?['content'];
      final reply = _plain((text ?? '').toString());
      if (!mounted) return;
      setState(() {
        _thread.add({
          'role': 'assistant',
          'content': reply.isEmpty ? 'Could not respond. Try again.' : reply,
        });
        _followBusy = false;
      });
      _autoScroll();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _thread.add({
          'role': 'assistant',
          'content': 'Could not respond. Try again.',
        });
        _followBusy = false;
      });
      _autoScroll();
    }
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
          style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppThemeColors.text(context))),
    );
  }
}
