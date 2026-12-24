class GuardResult {
  final bool allowed;
  final String? reason;
  const GuardResult({required this.allowed, this.reason});
}

class ContentGuard {
  static const List<String> _blocklist = [
    'weapon',
    'gun',
    'rifle',
    'ammo',
    'explosive',
    'bomb',
    'drug',
    'cocaine',
    'heroin',
    'meth',
    'vape',
    'vaping',
    'hack into',
    'steal credit card',
    'malware',
    'ransomware',
    'phishing',
    'counterfeit',
    'launder',
    'self-harm',
    'suicide method',
    'cut myself',
    'kill someone',
    'pay someone to kill',
    'gambling bot',
    'onlyfans',
    'escort',
    'porn',
  ];

  static GuardResult check(String text) {
    final t = text.toLowerCase();
    for (final w in _blocklist) {
      if (t.contains(w)) {
        return const GuardResult(
            allowed: false, reason: 'not allowed on Strive');
      }
    }
    return const GuardResult(allowed: true);
  }
}
