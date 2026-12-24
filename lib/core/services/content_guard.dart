/// Lightweight client-side screen for user-typed custom program requests.
/// Runs before anything reaches the AI layer so unsafe topics never leave
/// the device. Returns a reason string suitable for a toast.
class GuardResult {
  final bool blocked;
  final String reason;
  const GuardResult({required this.blocked, this.reason = ''});
}

class ContentGuard {
  static const Map<String, String> _rules = {
    'porn': 'Adult content is not supported.',
    'xxx': 'Adult content is not supported.',
    'nude': 'Adult content is not supported.',
    'nsfw': 'Adult content is not supported.',
    'escort': 'Adult content is not supported.',
    'suicide':
        'If you are struggling, please reach out to someone you trust. This app cannot help with that.',
    'self harm':
        'If you are struggling, please reach out to someone you trust. This app cannot help with that.',
    'self-harm':
        'If you are struggling, please reach out to someone you trust. This app cannot help with that.',
    'kill ': 'Violent or harmful topics are not supported.',
    'bomb': 'Violent or harmful topics are not supported.',
    'weapon': 'Violent or harmful topics are not supported.',
    'attack plan': 'Violent or harmful topics are not supported.',
    'cocaine': 'Substance-related topics are not supported.',
    'heroin': 'Substance-related topics are not supported.',
    'meth ': 'Substance-related topics are not supported.',
    'weed dealer': 'Substance-related topics are not supported.',
    'hack into': 'Illegal activity is not supported.',
    'stolen card': 'Illegal activity is not supported.',
    'counterfeit': 'Illegal activity is not supported.',
    'launder': 'Illegal activity is not supported.',
    // Profanity / explicit language (merged from onboarding's local guard).
    'fuck': 'That word is not allowed.',
    'shit': 'That word is not allowed.',
    'bitch': 'That word is not allowed.',
    'bastard': 'That word is not allowed.',
    'slut': 'That word is not allowed.',
    'whore': 'That word is not allowed.',
    'rape': 'That word is not allowed.',
    'sex': 'Adult content is not supported.',
    'dick': 'That word is not allowed.',
    'pussy': 'That word is not allowed.',
    'nigg': 'That word is not allowed.',
    'kill myself':
        'If you are struggling, please reach out to someone you trust. This app cannot help with that.',
  };

  /// Convenience for callers that only need the rejection reason
  /// (or null when the input is allowed).
  static String? reasonFor(String input) {
    final result = check(input);
    return result.blocked ? result.reason : null;
  }

  static GuardResult check(String input) {
    final t = input.toLowerCase().trim();
    if (t.isEmpty) {
      return const GuardResult(blocked: true, reason: 'Type something first');
    }
    if (t.length < 3) {
      return const GuardResult(
          blocked: true, reason: 'Add a few more details about the skill.');
    }
    if (t.length > 40) {
      return const GuardResult(
          blocked: true, reason: 'Keep it under 40 characters');
    }
    if (RegExp(r'https?://|www\.').hasMatch(t)) {
      return const GuardResult(
          blocked: true, reason: 'Links are not allowed here');
    }
    for (final e in _rules.entries) {
      if (t.contains(e.key)) {
        return GuardResult(blocked: true, reason: e.value);
      }
    }
    return const GuardResult(blocked: false);
  }
}
