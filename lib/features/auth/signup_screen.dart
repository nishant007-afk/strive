import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/services/auth_service.dart';
import '../../data/providers/app_state.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

// ── Obsidian Dark tokens ───────────────────────────────────────────
const Color _obsidianCanvas = Color(0xFF0B0B0F);
const Color _obsidianSurface = Color(0xFF17171F);
const Color _obsidianHairline = Color(0xFF1E1E2E);
const Color _obsidianHeroTop = Color(0xFF121218);
const Color _obsidianHeroBottom = Color(0xFF17171F);
const Color _obsidianIndigo = Color(0xFF5B5CFF);
const Color _obsidianMint = Color(0xFF10B981);
const Color _obsidianText = Color(0xFFFFFFFF);
const Color _obsidianTextSecondary = Color(0xFF9CA3AF);
const Color _obsidianTextPlaceholder = Color(0xFF6B7280);
const Color _obsidianMutedWhite = Color(0xFFD1D5DB);
const Color _obsidianDanger = Color(0xFFF87171);

/// Auth surface for Strive: a full-bleed Obsidian Dark hero over an
/// unboxed form canvas.
///
/// Tokens follow the flat Obsidian Dark system: #0B0B0F canvas, #17171F
/// surfaces, #1E1E2E hairlines, #5B5CFF electric indigo actions and
/// #10B981 mint for the streak motif and the keep-signed-in check.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _isSignUp = true;
  bool _busy = false;
  bool _showPassword = false;
  bool _keepSignedIn = true;
  bool _resetMode = false;
  bool _resetSent = false;
  bool _verifyMode = false;
  String? _error;
  String? _info;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFormChanged);
    _passwordController.addListener(_onFormChanged);
    _tokenController.addListener(_onFormChanged);
    _emailFocus.addListener(_onFocusChanged);
    _passwordFocus.addListener(_onFocusChanged);
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _emailController.removeListener(_onFormChanged);
    _passwordController.removeListener(_onFormChanged);
    _tokenController.removeListener(_onFormChanged);
    _emailFocus.removeListener(_onFocusChanged);
    _passwordFocus.removeListener(_onFocusChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _tokenController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool get _formValid {
    final email = _emailController.text.trim();
    final emailOk = email.contains('@') && email.length >= 3;
    if (_verifyMode) {
      return emailOk &&
          _tokenController.text.replaceAll(RegExp(r'[\s-]'), '').length == 8;
    }
    if (_resetMode) {
      if (!_resetSent) return emailOk;
      return emailOk &&
          _tokenController.text.trim().isNotEmpty &&
          _passwordController.text.length >= 6;
    }
    return emailOk && _passwordController.text.length >= 6;
  }

  // ── Input chrome ─────────────────────────────────────────────────
  InputDecoration _decoration(BuildContext context, String hint,
      {IconData? prefixIcon, Widget? suffixIcon}) {
    Widget? prefix;
    if (prefixIcon != null) {
      prefix = Padding(
        padding: const EdgeInsets.only(left: 18, right: 6),
        child: Icon(prefixIcon, size: 19, color: _obsidianTextPlaceholder),
      );
    }
    return InputDecoration(
      hintText: hint,
      filled: false,
      prefixIcon: prefix,
      prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 42),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      hintStyle: GoogleFonts.poppins(
        fontSize: 14.5,
        color: _obsidianTextPlaceholder,
      ),
    );
  }

  /// Pill input shell: 54px tall, #17171F fill, 1px #1E1E2E border and a
  /// #5B5CFF border while focused.
  Widget _field(BuildContext context, Widget child, {required bool focused}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      height: 54,
      decoration: BoxDecoration(
        color: _obsidianSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: focused ? _obsidianIndigo : _obsidianHairline,
          width: 1,
        ),
      ),
      child: child,
    );
  }

  String _errorText(String? error) => switch (error) {
        'exists' => 'Account already exists',
        'invalid' => 'Incorrect email or password',
        'invalid_token' =>
          'That code is invalid or has expired. Request a new one.',
        'invalid_code' => 'Incorrect code. Check your email and try again.',
        'unverified' => 'Enter the code we emailed you to finish signing in.',
        'network' => 'Cannot reach Strive servers. Check your internet.',
        'slow_down' => 'Too many attempts. Try again in a minute.',
        _ => 'Something went wrong. Please try again.',
      };

  // ── Flow ─────────────────────────────────────────────────────────
  Future<void> _submitReset() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _info = null;
    });
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (!_resetSent) {
      setState(() => _busy = true);
      final (error, token) = await AuthService.requestPasswordReset(email);
      if (!mounted) return;
      if (error != null) {
        setState(() {
          _busy = false;
          _error = _errorText(error == 'server' ? 'server' : error);
        });
        return;
      }
      setState(() {
        _busy = false;
        _resetSent = true;
        if (token != null) _tokenController.text = token;
        _info =
            'If an account exists for this email, a reset code is ready. Enter it below with your new password.';
      });
      return;
    }
    final token = _tokenController.text.trim();
    if (token.isEmpty) {
      setState(() => _error = 'Enter the reset code');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    setState(() => _busy = true);
    String? error;
    try {
      error = await AuthService.resetPassword(token, password);
    } catch (_) {
      error = 'server';
    }
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = _errorText(error);
      });
      return;
    }
    setState(() {
      _busy = false;
      _resetMode = false;
      _resetSent = false;
      _isSignUp = false;
      _passwordController.clear();
      _tokenController.clear();
      _info = 'Password updated. Sign in with your new password.';
    });
  }

  Future<void> _submitVerify() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _info = null;
    });
    final email = _emailController.text.trim();
    final code = _tokenController.text.trim();
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (code.replaceAll(RegExp(r'[\s-]'), '').length != 8) {
      setState(() => _error = 'Enter the 8-digit verification code');
      return;
    }
    setState(() => _busy = true);
    String? error;
    try {
      error = await AuthService.verifyEmail(email, code);
    } catch (_) {
      error = 'server';
    }
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = _errorText(error);
      });
      return;
    }
    try {
      await AuthService.setCurrent(email);
    } catch (_) {}
    if (!mounted) return;
    await context.read<AppState>().setAuthEmail(email);
    if (!mounted) return;
    await _applyKeepSignedIn();
    if (!mounted) return;
    try {
      await context.read<AppState>().switchToAuthedUser();
    } catch (_) {}
    if (!mounted) return;
    final profileComplete = context.read<AppState>().isOnboardingComplete;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => _isSignUp || !profileComplete
            ? const OnboardingScreen()
            : const HomeScreen(),
      ),
      (route) => false,
    );
  }

  Future<void> _resendVerification() async {
    if (_busy) return;
    final email = _emailController.text.trim();
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final error = await AuthService.requestVerification(email);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (error != null) {
        _error = _errorText(error);
      } else {
        _info = 'New code sent. It expires in 5 minutes.';
      }
    });
  }

  Future<void> _submit() async {
    if (_verifyMode) {
      await _submitVerify();
      return;
    }
    if (_resetMode) {
      await _submitReset();
      return;
    }
    if (_busy) return;
    setState(() => _error = null);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    setState(() => _busy = true);
    String? error;
    try {
      error = _isSignUp
          ? await AuthService.signUp(email, password)
          : await AuthService.signIn(email, password);
    } catch (_) {
      error = 'server';
    }
    if (!mounted) return;
    if (error == 'verification_required') {
      setState(() {
        _busy = false;
        _verifyMode = true;
        _error = null;
        _info = 'We emailed you a verification code. Enter it below.';
      });
      return;
    }
    if (error != null) {
      setState(() {
        _busy = false;
        _error = _errorText(error);
      });
      return;
    }
    try {
      await AuthService.setCurrent(email);
    } catch (_) {}
    if (!mounted) return;
    await context.read<AppState>().setAuthEmail(email);
    if (!mounted) return;
    await _applyKeepSignedIn();
    if (!mounted) return;
    try {
      await context.read<AppState>().switchToAuthedUser();
    } catch (_) {}
    if (!mounted) return;
    final profileComplete = context.read<AppState>().isOnboardingComplete;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => _isSignUp || !profileComplete
            ? const OnboardingScreen()
            : const HomeScreen(),
      ),
      (route) => false,
    );
  }

  /// Honours the "Keep me signed in" choice. When it is off we forget the
  /// remembered account on this device, so the next launch opens the auth
  /// screen instead of resuming the session. The live session is untouched.
  Future<void> _applyKeepSignedIn() async {
    if (_keepSignedIn) return;
    try {
      await AuthService.forgetRememberedAccount();
    } catch (_) {}
  }

  bool _motionOk(BuildContext context) =>
      !MediaQuery.of(context).disableAnimations;

  // ── Layout ───────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _obsidianCanvas,
      body: Column(
        children: [
          _hero(context),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                24,
                30,
                24,
                28 + MediaQuery.paddingOf(context).bottom,
              ),
              child: _form(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Full-bleed hero: 32px rounded bottom corners, a subtle vertical
  /// gradient from #121218 to #17171F and a 1px #1E1E2E bottom border.
  /// Copy lives in the left column, the streak graphic in the right 40%.
  Widget _hero(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final animate = _motionOk(context);

    Widget hero = LayoutBuilder(
      builder: (context, constraints) {
        final graphicWidth = constraints.maxWidth * 0.4;
        return Container(
          height: (constraints.maxHeight * 0.32).clamp(210.0, 300.0),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_obsidianHeroTop, _obsidianHeroBottom],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
            border: Border(
              bottom: BorderSide(color: _obsidianHairline, width: 1),
            ),
          ),
          child: Stack(
            children: [
              // Streak graphic, right 40% only.
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: graphicWidth,
                child: CustomPaint(painter: _StreakPainter()),
              ),
              // Wordmark and tagline, left column only.
              Positioned(
                left: 24,
                top: topInset + 18,
                width: constraints.maxWidth - graphicWidth - 44,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _wordmark(),
                    const SizedBox(height: 10),
                    Text(
                      'Build the version of you that ships.',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        height: 1.45,
                        color: _obsidianMutedWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!animate) return hero;
    return hero
        .animate()
        .fadeIn(duration: 340.ms, curve: Curves.easeOut)
        .slideY(begin: 0.05, curve: Curves.easeOutCubic);
  }

  Widget _wordmark() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Strive',
          style: GoogleFonts.sora(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: _obsidianText,
          ),
        ),
        Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.only(left: 3, bottom: 11),
          decoration: const BoxDecoration(
            color: _obsidianIndigo,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  // ── Form, directly on the canvas ─────────────────────────────────
  Widget _form(BuildContext context) {
    final heading = _verifyMode
        ? 'Verify your email'
        : _resetMode
            ? 'Reset password'
            : _isSignUp
                ? 'Create your account'
                : 'Welcome Back';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          heading,
          style: GoogleFonts.sora(
            fontSize: 26,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: _obsidianText,
          ),
        ),
        const SizedBox(height: 26),
        _field(
          context,
          TextField(
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            style: GoogleFonts.poppins(fontSize: 14.5, color: _obsidianText),
            decoration: _decoration(
              context,
              'you@example.com',
              prefixIcon: Icons.alternate_email_rounded,
            ),
          ),
          focused: _emailFocus.hasFocus,
        ),
        if (_verifyMode) ...[
          const SizedBox(height: 16),
          _OtpCodeField(controller: _tokenController),
        ],
        if (_resetMode && _resetSent) ...[
          const SizedBox(height: 16),
          _field(
            context,
            TextField(
              controller: _tokenController,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                letterSpacing: 1.4,
                color: _obsidianText,
              ),
              decoration: _decoration(
                context,
                'Paste your reset code',
                prefixIcon: Icons.key_rounded,
              ),
            ),
            focused: false,
          ),
        ],
        if (!_verifyMode && (!_resetMode || _resetSent)) ...[
          const SizedBox(height: 14),
          _field(
            context,
            TextField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: GoogleFonts.poppins(fontSize: 14.5, color: _obsidianText),
              decoration: _decoration(
                context,
                _resetMode ? 'New password' : 'Your password',
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: _obsidianTextPlaceholder,
                  ),
                ),
              ),
            ),
            focused: _passwordFocus.hasFocus,
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 14),
          _notice(context, _error!, isError: true),
        ],
        if (_info != null) ...[
          const SizedBox(height: 14),
          _notice(context, _info!, isError: false),
        ],
        const SizedBox(height: 18),
        _helperRow(context),
        const SizedBox(height: 24),
        _submitButton(context),
        if (_verifyMode)
          Center(
            child: TextButton(
              onPressed: _busy ? null : _resendVerification,
              child: Text(
                'Resend code',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _obsidianIndigo,
                ),
              ),
            ),
          ),
        if (_verifyMode || _resetMode) ...[
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              onPressed: _busy
                  ? null
                  : () {
                      setState(() {
                        if (_verifyMode) {
                          _verifyMode = false;
                        } else {
                          _resetMode = false;
                          _resetSent = false;
                        }
                        _info = null;
                        _error = null;
                      });
                    },
              icon: const Icon(Icons.arrow_back_rounded,
                  size: 16, color: _obsidianTextSecondary),
              label: Text(
                _verifyMode
                    ? 'Wrong email? Back'
                    : 'Remembered it? Back to sign in',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _obsidianTextSecondary,
                ),
              ),
            ),
          ),
        ],
        if (!_verifyMode && !_resetMode) ...[
          const SizedBox(height: 26),
          _divider(context),
          const SizedBox(height: 18),
          _socialRow(context),
          const SizedBox(height: 26),
          _modeLink(context),
        ],
      ],
    );
  }

  /// Sign in shows a keep-signed-in check plus a forgot-password link.
  /// Sign up shows the password hint in the same slot.
  Widget _helperRow(BuildContext context) {
    if (_isSignUp) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Use 8+ characters with a number',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: _obsidianTextSecondary,
          ),
        ),
      );
    }
    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _keepSignedIn = !_keepSignedIn),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: _keepSignedIn ? _obsidianMint : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: _keepSignedIn ? _obsidianMint : _obsidianHairline,
                    width: 1.5,
                  ),
                ),
                child: _keepSignedIn
                    ? const Icon(Icons.check_rounded,
                        size: 14, color: Color(0xFF0B0B0F))
                    : null,
              ),
              const SizedBox(width: 9),
              Text(
                'Keep me signed in',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: _obsidianTextSecondary,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: _busy
              ? null
              : () => setState(() {
                    _resetMode = true;
                    _resetSent = false;
                    _error = null;
                    _info = null;
                  }),
          child: Text(
            'Forgot Password?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _obsidianIndigo,
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider(BuildContext context) {
    Widget line() => Expanded(
          child: Container(height: 1, color: _obsidianHairline),
        );
    return Row(
      children: [
        line(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'Or continue with',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _obsidianTextPlaceholder,
            ),
          ),
        ),
        line(),
      ],
    );
  }

  Widget _socialRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _socialButton(
            context,
            label: 'Google',
            mark: const SizedBox(
              width: 18,
              height: 18,
              child: CustomPaint(painter: _GoogleMarkPainter()),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _socialButton(
            context,
            label: 'Apple',
            mark: const Icon(Icons.apple, size: 19, color: _obsidianText),
          ),
        ),
      ],
    );
  }

  Widget _socialButton(BuildContext context,
      {required String label, required Widget mark}) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: _busy
            ? null
            : () => setState(() {
                  _error = null;
                  _info = '$label sign in is not available yet. '
                      'Use your email and password.';
                }),
        style: OutlinedButton.styleFrom(
          backgroundColor: _obsidianSurface,
          foregroundColor: _obsidianText,
          side: const BorderSide(color: _obsidianHairline, width: 1),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            mark,
            const SizedBox(width: 9),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: _obsidianText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeLink(BuildContext context) {
    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _busy
            ? null
            : () => setState(() {
                  _isSignUp = !_isSignUp;
                  _error = null;
                  _info = null;
                }),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _isSignUp
                    ? 'Already have an account? '
                    : 'Don\u2019t have an account? ',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: _obsidianTextSecondary,
                ),
              ),
              TextSpan(
                text: _isSignUp ? 'Sign In' : 'Sign Up',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _obsidianIndigo,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notice(BuildContext context, String text, {required bool isError}) {
    final color = isError ? _obsidianDanger : _obsidianMint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _obsidianSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _obsidianHairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton(BuildContext context) {
    final label = _verifyMode
        ? 'Verify Email'
        : _resetMode
            ? (_resetSent ? 'Reset Password' : 'Send Reset Code')
            : _isSignUp
                ? 'Create Account'
                : 'Log In';
    final enabled = !_busy && _formValid;

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? _submit : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _obsidianIndigo,
          foregroundColor: _obsidianText,
          disabledBackgroundColor: const Color(0xFF1E1E2E),
          disabledForegroundColor: _obsidianTextPlaceholder,
          shape: const StadiumBorder(),
        ),
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.sora(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
              ),
      ),
    );
  }
}

/// Streak motif for the auth hero: ascending bars in electric indigo with a
/// mint momentum arrow and a faint mint ring. Painted, not bitmapped.
class _StreakPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Faint mint ring.
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.26),
      w * 0.24,
      Paint()
        ..color = _obsidianMint.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Ascending bars.
    const heights = [0.20, 0.32, 0.46, 0.60];
    const alphas = [0.35, 0.55, 0.78, 1.0];
    final barWidth = w * 0.105;
    final base = h * 0.86;
    for (var i = 0; i < heights.length; i++) {
      final left = w * (0.16 + i * 0.17);
      final barHeight = h * heights[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, base - barHeight, barWidth, barHeight),
          Radius.circular(barWidth / 2),
        ),
        Paint()..color = _obsidianIndigo.withValues(alpha: alphas[i]),
      );
    }

    // Mint momentum arrow rising over the bars.
    final arrow = Path()
      ..moveTo(w * 0.16, h * 0.68)
      ..lineTo(w * 0.38, h * 0.54)
      ..lineTo(w * 0.56, h * 0.60)
      ..lineTo(w * 0.84, h * 0.28);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = _obsidianMint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Arrow head.
    final head = Path()
      ..moveTo(w * 0.88, h * 0.19)
      ..lineTo(w * 0.85, h * 0.36)
      ..lineTo(w * 0.70, h * 0.27)
      ..close();
    canvas.drawPath(head, Paint()..color = _obsidianMint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Four-colour Google "G" mark, painted at any size.
class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = s * 0.38;
    final stroke = s * 0.18;
    final rect = Rect.fromCircle(center: center, radius: radius);

    void arc(double start, double sweep, Color color) {
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }

    arc(-1.5708, 1.5708, const Color(0xFF4285F4)); // top right, blue
    arc(1.5708, 1.5708, const Color(0xFF34A853)); // bottom right, green
    arc(3.1416, 1.5708, const Color(0xFFFBBC05)); // bottom left, yellow
    arc(4.7124, 1.5708, const Color(0xFFEA4335)); // top left, red

    // Blue crossbar.
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - stroke / 2,
        radius * 0.92,
        stroke,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Eight-box verification code entry. The real text field is transparent and
/// sits over the boxes, so typing, pasting and backspace all behave natively
/// while the boxes render the digits.
class _OtpCodeField extends StatelessWidget {
  final TextEditingController controller;

  const _OtpCodeField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final digits = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    return SizedBox(
      height: 54,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < 8; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _obsidianSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: i == digits.length
                            ? _obsidianIndigo
                            : _obsidianHairline,
                        width: i == digits.length ? 1.4 : 1,
                      ),
                    ),
                    child: Text(
                      i < digits.length ? digits[i] : '',
                      style: GoogleFonts.sora(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _obsidianText,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autocorrect: false,
              enableSuggestions: false,
              showCursor: false,
              textInputAction: TextInputAction.done,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
