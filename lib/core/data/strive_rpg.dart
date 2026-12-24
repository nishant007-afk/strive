import 'dart:convert';
import 'package:hive/hive.dart';

class AttrMeta {
  final String key;
  final String label;
  const AttrMeta(this.key, this.label);
}

const List<AttrMeta> kAttributes = [
  AttrMeta('academics', 'Academics'),
  AttrMeta('discipline', 'Discipline'),
  AttrMeta('digital', 'Digital Control'),
  AttrMeta('fitness', 'Fitness'),
  AttrMeta('sleep', 'Sleep'),
  AttrMeta('confidence', 'Confidence'),
  AttrMeta('social', 'Social Skills'),
  AttrMeta('style', 'Style'),
  AttrMeta('grooming', 'Grooming'),
  AttrMeta('skincare', 'Skincare'),
  AttrMeta('money', 'Money'),
  AttrMeta('knowledge', 'Knowledge'),
  AttrMeta('productivity', 'Productivity'),
  AttrMeta('growth', 'Personal Growth'),
];

const List<String> kFocusAreas = [
  'Academics',
  'Discipline',
  'Digital Control',
  'Fitness',
  'Sleep',
  'Confidence',
  'Social Skills',
  'Style',
  'Grooming',
  'Skincare',
  'Money',
  'Knowledge',
  'Productivity',
  'Personal Growth',
];

const Map<String, String> kAreaToAttr = {
  'Academics': 'academics',
  'Discipline': 'discipline',
  'Digital Control': 'digital',
  'Fitness': 'fitness',
  'Sleep': 'sleep',
  'Confidence': 'confidence',
  'Social Skills': 'social',
  'Style': 'style',
  'Grooming': 'grooming',
  'Skincare': 'skincare',
  'Money': 'money',
  'Knowledge': 'knowledge',
  'Productivity': 'productivity',
  'Personal Growth': 'growth',
};

const Map<String, List<String>> kStrugglesByArea = {
  'Academics': [
    'Procrastination',
    'Poor concentration',
    'Poor study methods',
    'Lack of motivation',
    'Weak subjects',
    'Poor time management',
    'Falling behind',
  ],
  'Confidence': [
    'Shyness',
    'Overthinking',
    'Fear of judgment',
    'Difficulty speaking',
    'Social discomfort',
    'Low self-confidence',
  ],
  'Social Skills': [
    'Shyness',
    'Fear of judgment',
    'Small talk feels hard',
    'Few close friends',
    'Avoid group settings',
  ],
  'Style': [
    "Don't know what suits me",
    'Poor color matching',
    'Poor fit',
    "Don't know what to wear",
    'Limited wardrobe',
  ],
  'Grooming': [
    'Unsure basics',
    'Inconsistent routine',
    'Hair care confusion',
    'Beard trouble'
  ],
  'Skincare': ["Don't know my skin type", 'Breakouts', 'Dryness', 'No routine'],
  'Digital Control': [
    'Too much social media',
    'Too much gaming',
    'Too much YouTube',
    'Phone distraction',
    "Can't focus without checking phone",
  ],
  'Fitness': ['No routine', 'Low energy', "Gym anxiety", 'Inconsistent'],
  'Sleep': [
    'Late nights',
    'Phone in bed',
    'Hard to wake up',
    'Irregular schedule'
  ],
  'Discipline': [
    'Procrastination',
    'No consistency',
    'Give up early',
    'Poor routines'
  ],
  'Productivity': [
    'Distractions',
    'Bad planning',
    'Task overload',
    'Slow starts'
  ],
  'Money': ['Impulse spending', 'No savings', 'No tracking'],
  'Knowledge': ['Not reading enough', 'Passive scrolling', 'No learning plan'],
  'Personal Growth': [
    'Unclear direction',
    'Overthinking',
    'Low self-awareness'
  ],
};

const Map<String, List<String>> kGoalsByArea = {
  'Academics': [
    'Improve grades',
    'Stop procrastinating',
    'Better study methods'
  ],
  'Discipline': ['Become more disciplined', 'Build consistency'],
  'Digital Control': ['Reduce phone usage', 'Cut social media time'],
  'Fitness': ['Get fitter', 'Build strength'],
  'Sleep': ['Sleep better', 'Fix late nights'],
  'Confidence': ['Become more confident', 'Speak up more'],
  'Social Skills': ['Become more social', 'Make new friends'],
  'Style': ['Dress better', 'Find my style'],
  'Grooming': ['Improve grooming', 'Look cleaner'],
  'Skincare': ['Clearer skin', 'Build a routine'],
  'Money': ['Save money', 'Control spending'],
  'Knowledge': ['Read more', 'Learn daily'],
  'Productivity': ['Become more productive', 'Manage time better'],
  'Personal Growth': ['Know myself better', 'Grow steadily'],
};

const Map<String, String> kGoalToProgram = {
  'Improve grades': 'academic_comeback',
  'Better study methods': 'study_methods',
  'Stop procrastinating': 'fix_procrastination',
  'Become more disciplined': 'discipline_core',
  'Reduce phone usage': 'digital_reset',
  'Cut social media time': 'digital_reset',
  'Get fitter': 'beginner_fitness',
  'Build strength': 'beginner_fitness',
  'Sleep better': 'fix_your_sleep',
  'Fix late nights': 'fix_your_sleep',
  'Become more confident': 'confidence_builder',
  'Speak up more': 'public_speaking',
  'Become more social': 'social_confidence',
  'Make new friends': 'social_confidence',
  'Dress better': 'personal_style',
  'Find my style': 'personal_style',
  'Improve grooming': 'better_grooming',
  'Look cleaner': 'better_grooming',
  'Clearer skin': 'skincare_basics',
  'Build a routine': 'skincare_basics',
  'Save money': 'money_basics',
  'Control spending': 'money_basics',
  'Read more': 'read_more',
  'Learn daily': 'read_more',
  'Become more productive': 'productivity_system',
  'Manage time better': 'productivity_system',
  'Know myself better': 'know_yourself',
  'Grow steadily': 'know_yourself',
};

const Map<String, String> kStruggleToProgram = {
  'Procrastination': 'fix_procrastination',
  'Poor study methods': 'study_methods',
  'Falling behind': 'academic_comeback',
  'Overthinking': 'stop_overthinking',
  'Fear of judgment': 'confidence_builder',
  'Difficulty speaking': 'public_speaking',
  'Too much social media': 'digital_reset',
  'Too much gaming': 'focus_recovery',
  'Too much YouTube': 'focus_recovery',
  "Can't focus without checking phone": 'focus_recovery',
  'Late nights': 'fix_your_sleep',
  'Phone in bed': 'fix_your_sleep',
  'Hard to wake up': 'better_morning',
  'Irregular schedule': 'fix_your_sleep',
  'No routine': 'beginner_fitness',
  'Low energy': 'beginner_fitness',
  'Give up early': 'discipline_core',
  'No consistency': 'discipline_core',
  'Distractions': 'focus_recovery',
  'Task overload': 'productivity_system',
  'Impulse spending': 'money_basics',
  'Not reading enough': 'read_more',
};

const List<String> _kAreaPriority = [
  'Academics',
  'Digital Control',
  'Sleep',
  'Confidence',
  'Fitness',
  'Style',
  'Discipline',
  'Social Skills',
  'Grooming',
  'Skincare',
  'Productivity',
  'Money',
  'Knowledge',
  'Personal Growth',
];

class _Prog {
  final String id;
  final String title;
  final String area;
  final int days;
  final String attr;
  final String difficulty;
  final List<Map<String, dynamic>> missions;
  const _Prog(this.id, this.title, this.area, this.days, this.attr,
      this.difficulty, this.missions);
}

Map<String, dynamic> _m(String title, int xp, {String diff = 'Medium'}) =>
    {'title': title, 'xp': xp, 'difficulty': diff};

final List<_Prog> kCatalog = [
  _Prog('academic_comeback', 'Academic Comeback', 'Academics', 42, 'academics',
      'Hard', [
    _m('List every subject and rate it honestly', 20, diff: 'Easy'),
    _m('Pick your weakest subject and write why', 15, diff: 'Easy'),
    _m('Study 45 min with phone in another room', 30),
    _m('Solve 10 problems from your weakest topic', 35),
    _m('Attend every class this week and take notes', 40),
    _m('Teach one hard concept out loud to yourself', 25),
    _m('Review the week: what moved, what did not', 20, diff: 'Easy'),
    _m('Complete all pending assignments', 50, diff: 'Hard'),
  ]),
  _Prog('exam_prep', 'Exam Preparation', 'Academics', 28, 'academics', 'Hard', [
    _m('Collect syllabus and past papers', 20, diff: 'Easy'),
    _m('Make a realistic revision calendar', 25),
    _m('Revise one chapter using active recall', 35),
    _m('Attempt a timed past paper section', 40),
    _m('Fix three mistakes from yesterday paper', 30),
    _m('Full mock exam under exam conditions', 50, diff: 'Hard'),
    _m('Final light review and early sleep', 25),
  ]),
  _Prog('study_methods', 'Better Study Methods', 'Academics', 21, 'academics',
      'Medium', [
    _m('Learn active recall, try it for 20 min', 20, diff: 'Easy'),
    _m('Try spaced repetition on one topic', 25),
    _m('Study 25 min, break 5, repeat four times', 30),
    _m('Convert notes into questions instead of rereading', 30),
    _m('Explain a topic in five sentences', 25),
    _m('Rate which method actually worked', 15, diff: 'Easy'),
  ]),
  _Prog('fix_procrastination', 'Fix Procrastination', 'Academics', 21,
      'productivity', 'Medium', [
    _m('Write the single most avoided task', 15, diff: 'Easy'),
    _m('Do it for just five minutes', 20, diff: 'Easy'),
    _m('Finish one small avoided task fully', 30),
    _m('Start your hardest task before noon', 35),
    _m('Work 50 min with zero tabs besides work', 35),
    _m('Plan tomorrow tonight in three lines', 20, diff: 'Easy'),
  ]),
  _Prog('confidence_builder', 'Confidence Builder', 'Confidence', 30,
      'confidence', 'Medium', [
    _m('Fix posture for one full hour', 15, diff: 'Easy'),
    _m('Hold eye contact in three conversations', 20),
    _m('Say hello to someone first', 20),
    _m('Ask one question in class or a meeting', 25),
    _m('Start one short conversation', 25),
    _m('Give a genuine specific compliment', 20),
    _m('Speak up once in a group setting', 35),
    _m('Record yourself speaking for one minute', 30),
    _m('Write what you handled well this month', 15, diff: 'Easy'),
  ]),
  _Prog('stop_overthinking', 'Stop Overthinking', 'Confidence', 21,
      'confidence', 'Medium', [
    _m('Name the worry in one sentence', 15, diff: 'Easy'),
    _m('Set a ten minute worry window, then stop', 20),
    _m('Send the message you keep drafting', 30),
    _m('Act on one decision within five minutes', 30),
    _m('Do ten minutes of movement when spiraling', 20),
    _m('Write one line: what actually happened vs fear', 15, diff: 'Easy'),
  ]),
  _Prog('public_speaking', 'Public Speaking', 'Confidence', 28, 'confidence',
      'Hard', [
    _m('Read one paragraph aloud daily', 15, diff: 'Easy'),
    _m('Record a two minute talk on any topic', 30),
    _m('Watch your recording, note two fixes', 20),
    _m('Speak first in one group discussion', 40),
    _m('Give a three minute talk to a friend', 40),
    _m('Volunteer for one class presentation', 50, diff: 'Hard'),
  ]),
  _Prog('digital_reset', 'Digital Reset', 'Digital Control', 21, 'digital',
      'Medium', [
    _m('Check today screen time number, write it down', 15, diff: 'Easy'),
    _m('Delete or move one addictive app off home screen', 20),
    _m('Set app timers for your top two apps', 25),
    _m('Phone free first hour after waking', 30),
    _m('No phone thirty minutes before sleep', 30),
    _m('Log a day under your target screen time', 35),
    _m('Replace one scroll session with a walk', 25),
    _m('Phone outside room for entire study block', 35),
    _m('Weekly review: compare screen time to day one', 20),
  ]),
  _Prog('focus_recovery', 'Focus Recovery', 'Digital Control', 14, 'digital',
      'Medium', [
    _m('One 25 min focus block, phone away', 25),
    _m('Two focus blocks in one day', 30),
    _m('Silence non essential notifications', 20, diff: 'Easy'),
    _m('Complete homework before touching games', 35),
    _m('Focus session without a single unlock', 40),
  ]),
  _Prog('personal_style', 'Personal Style', 'Style', 14, 'style', 'Medium', [
    _m('Photograph three current outfits honestly', 15, diff: 'Easy'),
    _m('Identify two colors you look good in', 20),
    _m('Check every pant fits at waist and ankle', 25),
    _m('Remove or fix one ill fitting item', 25),
    _m('Build one go-to clean outfit combo', 30),
    _m('Wear it and note reactions and comfort', 20),
    _m('Run one Outfit Check and apply one tip', 30),
  ]),
  _Prog('better_grooming', 'Better Grooming', 'Grooming', 21, 'grooming',
      'Easy', [
    _m('Set fixed shower and oral care times', 15, diff: 'Easy'),
    _m('Trim nails, clean up eyebrows', 20),
    _m('Sort hair: wash schedule and style', 25),
    _m('Handle facial hair or shave cleanly', 25),
    _m('Pick one subtle daily fragrance', 25),
    _m('Seven day grooming streak without missing', 40),
  ]),
  _Prog('skincare_basics', 'Skincare Basics', 'Skincare', 21, 'skincare',
      'Easy', [
    _m('Figure out your skin type, oily dry or mixed', 15, diff: 'Easy'),
    _m('Buy a gentle cleanser and moisturizer', 20),
    _m('Morning: cleanse and moisturize', 15, diff: 'Easy'),
    _m('Night routine without skipping', 20),
    _m('Add sunscreen every morning this week', 30),
    _m('Fourteen days of consistent routine', 45),
  ]),
  _Prog('beginner_fitness', 'Beginner Fitness', 'Fitness', 28, 'fitness',
      'Medium', [
    _m('Twenty minute walk today', 15, diff: 'Easy'),
    _m('Learn five basic bodyweight moves', 20),
    _m('First full home workout', 30),
    _m('Three workouts this week', 40),
    _m('Add push ups progressions', 30),
    _m('Track protein for one day', 20, diff: 'Easy'),
    _m('Week without skipping planned sessions', 50, diff: 'Hard'),
  ]),
  _Prog('fix_your_sleep', 'Fix Your Sleep', 'Sleep', 21, 'sleep', 'Medium', [
    _m('Note actual bedtime for three days', 15, diff: 'Easy'),
    _m('Set a fixed wake up alarm, no snooze', 20),
    _m('Phone stops charging beside bed', 25),
    _m('Screens off thirty minutes before bed', 30),
    _m('Bedtime moved earlier by 30 minutes', 30),
    _m('Five nights hitting sleep target', 45),
  ]),
  _Prog('better_morning', 'Better Morning', 'Sleep', 14, 'sleep', 'Easy', [
    _m('Feet on floor within one minute of alarm', 20),
    _m('Sunlight or window light in first hour', 15, diff: 'Easy'),
    _m('No phone first thirty minutes', 25),
    _m('Two minute stretch and water routine', 20, diff: 'Easy'),
    _m('Leave bed made and desk clear', 20),
  ]),
  _Prog('social_confidence', 'Social Confidence', 'Social Skills', 30, 'social',
      'Medium', [
    _m('Say hello to someone new', 10, diff: 'Easy'),
    _m('Ask someone a genuine question', 15),
    _m('Start one conversation', 20),
    _m('Hold a five minute conversation', 25),
    _m('Speak in a group', 25),
    _m('Sit with someone new at lunch', 25),
    _m('Invite someone to something', 30),
    _m('Reflect: which felt easiest, do that again', 15, diff: 'Easy'),
  ]),
  _Prog('discipline_core', 'Discipline Core', 'Discipline', 30, 'discipline',
      'Medium', [
    _m('Pick three non negotiables for tomorrow', 15, diff: 'Easy'),
    _m('Complete all three, nothing extra', 25),
    _m('Zero snooze morning', 25),
    _m('Finish the plan before entertainment', 30),
    _m('Say no to one distraction out loud', 20),
    _m('Full week: plans made nightly, kept daily', 50, diff: 'Hard'),
  ]),
  _Prog('productivity_system', 'Productivity System', 'Productivity', 21,
      'productivity', 'Medium', [
    _m('Brain dump everything onto one list', 15, diff: 'Easy'),
    _m('Mark top three for today only', 20, diff: 'Easy'),
    _m('Timebox the top one on calendar', 25),
    _m('Clear inbox and downloads to zero', 25),
    _m('One full deep work block, logged', 35),
    _m('Weekly shutdown review in ten minutes', 25),
  ]),
  _Prog('money_basics', 'Money Basics', 'Money', 21, 'money', 'Easy', [
    _m('Write where money went last month', 15, diff: 'Easy'),
    _m('Set one savings amount for this month', 20, diff: 'Easy'),
    _m('48 hour rule on one impulse buy', 25),
    _m('Track every expense for seven days', 35),
    _m('Cancel or cut one recurring cost', 30),
  ]),
  _Prog('read_more', 'Read More', 'Knowledge', 28, 'knowledge', 'Easy', [
    _m('Choose one book, set it visible', 10, diff: 'Easy'),
    _m('Read ten pages today', 15, diff: 'Easy'),
    _m('Twenty minutes phone-free reading', 25),
    _m('Finish one chapter, write two takeaway lines', 25),
    _m('Five reading days this week', 40),
  ]),
  _Prog('know_yourself', 'Know Yourself', 'Personal Growth', 28, 'growth',
      'Easy', [
    _m('Write your current top three priorities', 15, diff: 'Easy'),
    _m('Journal one honest page about this month', 25),
    _m('Ask one trusted person for real feedback', 30),
    _m('List five things you avoid and why', 25),
    _m('Pick one fear and take smallest step', 35),
  ]),
];

class StriveRpg {
  static const String _boxBaseName = 'strive_rpg';
  Box? _box;
  Map<String, dynamic> _data = {};

  static String boxNameFor(String? uid) =>
      uid == null || uid.isEmpty ? _boxBaseName : '${_boxBaseName}_$uid';

  Future<void> init(String? uid) async {
    _box = await Hive.openBox(boxNameFor(uid));
    final raw = _box?.get('data');
    if (raw is String && raw.isNotEmpty) {
      try {
        _data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        _data = {};
      }
    }
    _ensureDefaults();
    for (final p in programs) {
      final ms = p['missions'];
      if (ms is List && ms.isNotEmpty) {
        _registerAiMissions(p['id'] as String, ms);
      }
    }
  }

  /// Closes the current store and reopens the given account's store.
  Future<void> reopen(String uid) async {
    await close();
    await init(uid);
  }

  Future<void> close() async {
    try {
      await _box?.close();
    } catch (_) {}
    _box = null;
    _data = {};
  }

  void _ensureDefaults() {
    _data.putIfAbsent('focusAreas', () => <String>[]);
    _data.putIfAbsent('goals', () => <String>[]);
    _data.putIfAbsent('struggles', () => <String, List<String>>{});
    _data.putIfAbsent('baselines', () => <String, dynamic>{});
    _data.putIfAbsent('programs', () => <dynamic>[]);
    _data.putIfAbsent('xpEvents', () => <dynamic>[]);
    _data.putIfAbsent('digitalLogs', () => <String, dynamic>{});
    _data.putIfAbsent('digitalPlan', () => <String, dynamic>{});
    _data.putIfAbsent(
        'academics', () => <String, dynamic>{'subjects': [], 'exams': []});
    _data.putIfAbsent('wardrobe', () => <dynamic>[]);
    _data.putIfAbsent('skinProfile', () => <String, dynamic>{});
    _data.putIfAbsent('groomingLog', () => <String, dynamic>{});
    _data.putIfAbsent('styleProfile', () => <String, dynamic>{});
    _data.putIfAbsent('challengeLog', () => <String, dynamic>{});
    _data.putIfAbsent('outfitChecks', () => <dynamic>[]);
    _data.putIfAbsent('onboardV2', () => false);
    _data.putIfAbsent('interests', () => <dynamic>[]);
    _data.putIfAbsent('geminiKey', () => '');
  }

  Map exportState() {
    dynamic deepCopy(dynamic value) {
      if (value is Map) {
        return <String, dynamic>{
          for (final e in value.entries) e.key.toString(): deepCopy(e.value),
        };
      }
      if (value is List) return [for (final e in value) deepCopy(e)];
      return value;
    }

    final out = <String, dynamic>{
      for (final e in _data.entries) e.key.toString(): deepCopy(e.value),
    };
    out['v'] = 1;
    return out;
  }

  Future<void> importState(Map m) async {
    _data = Map<String, dynamic>.from(m);
    _ensureDefaults();
    for (final p in programs) {
      final ms = p['missions'];
      if (ms is List && ms.isNotEmpty) {
        _registerAiMissions(p['id'] as String, ms);
      }
    }
    await save();
  }

  Future<void> save() async {
    await _box?.put('data', jsonEncode(_data));
  }

  bool get onboardV2Done => _data['onboardV2'] == true;

  String get geminiKey => (_data['geminiKey'] ?? '') as String;

  Future<void> setGeminiKey(String k) async {
    _data['geminiKey'] = k.trim();
    await save();
  }

  List<String> get focusAreas => List<String>.from(_data['focusAreas'] as List);

  List<String> get goals => List<String>.from(_data['goals'] as List);
  List<String> get struggles => (_data['struggles'] as Map)
      .values
      .expand((l) => List<String>.from(l as List))
      .toList();
  Map get baselines => Map.from(_data['baselines'] as Map);

  Future<void> addFocusArea(String area) async {
    final areas = focusAreas;
    if (!areas.contains(area)) {
      areas.add(area);
      _data['focusAreas'] = areas;
      await save();
    }
  }

  Future<void> completeOnboardingV2({
    required List<String> areas,
    required Map<String, List<String>> struggles,
    required Map<String, dynamic> baselines,
    required List<String> goals,
    required String studentStatus,
  }) async {
    _data['focusAreas'] = areas;
    _data['struggles'] = struggles;
    _data['baselines'] = baselines;
    _data['goals'] = goals;
    _data['studentStatus'] = studentStatus;
    final strugglesFlat = <String>[
      for (final list in struggles.values) ...list
    ];
    _data['programs'] =
        generateInitialPath(areas, goals, strugglesFlat, baselines);
    _data['onboardV2'] = true;
    await save();
  }

  List<Map<String, dynamic>> get programs {
    final raw = _data['programs'] as List;
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  List<Map<String, dynamic>> get activePrograms =>
      programs.where((p) => p['status'] == 'active').toList();

  /// Personal path generation: candidates come from the user's own selected
  /// goals (scoped to their chosen areas), picked struggles, and low baseline
  /// nudges. Ranked by signal votes, then area priority, deduped, max 5.
  static List<Map<String, dynamic>> generateInitialPath(
    List<String> areas,
    List<String> goals,
    List<String> struggles,
    Map baselines,
  ) {
    final votes = <String, int>{};
    final goalSignal = <String, String>{};
    final struggleSignal = <String, String>{};
    final baselineIds = <String>{};

    void vote(String id) => votes[id] = (votes[id] ?? 0) + 1;

    // 1) Goals possible for the selected areas, intersected with what the
    //    user actually picked.
    final possibleGoals = <String>{
      for (final area in areas) ...(kGoalsByArea[area] ?? const <String>[]),
    };
    for (final g in goals) {
      if (!possibleGoals.contains(g)) continue;
      final id = kGoalToProgram[g];
      if (id == null) continue;
      goalSignal.putIfAbsent(id, () => g);
      vote(id);
    }

    // 2) Struggle strings the user picked.
    for (final s in struggles) {
      final id = kStruggleToProgram[s];
      if (id == null) continue;
      struggleSignal.putIfAbsent(id, () => s);
      vote(id);
    }

    // 3) Baseline nudges.
    void nudge(bool hit, String id) {
      if (!hit) return;
      baselineIds.add(id);
      if (!votes.containsKey(id)) vote(id);
    }

    final dc = baselines['Digital Control'];
    nudge(dc == '4-6h' || dc == '6h+', 'digital_reset');
    final sleep = baselines['Sleep'];
    nudge(sleep == 'Under 5h' || sleep == '5-6h', 'fix_your_sleep');
    int? slider(String key) =>
        baselines[key] is num ? (baselines[key] as num).toInt() : null;
    nudge((slider('Style') ?? 11) <= 4, 'personal_style');
    nudge((slider('Fitness') ?? 11) <= 4, 'beginner_fitness');
    nudge((slider('Confidence') ?? 11) <= 4, 'confidence_builder');
    nudge((slider('Academics') ?? 11) <= 4, 'academic_comeback');

    if (votes.isEmpty) {
      // 5) Fallback: old default-first-per-area behavior when no signal exists.
      final priority = _kAreaPriority;
      final ordered = [...areas]
        ..sort((a, b) => priority.indexOf(a).compareTo(priority.indexOf(b)));
      final usedDefaults = <String>{};
      final picked = <Map<String, dynamic>>[];
      for (final area in ordered.take(5)) {
        final options = kCatalog.where((p) => p.area == area).toList();
        if (options.isEmpty) continue;
        final prog = options.firstWhere((p) => !usedDefaults.contains(p.id),
            orElse: () => options.first);
        usedDefaults.add(prog.id);
        picked.add(instantiate(prog));
      }
      return picked;
    }

    // 4) Rank by votes desc, then area priority, then catalog order; max 5.
    int areaRank(String id) {
      final i = kCatalog.indexWhere((p) => p.id == id);
      if (i < 0) return _kAreaPriority.length;
      final a = _kAreaPriority.indexOf(kCatalog[i].area);
      return a == -1 ? _kAreaPriority.length : a;
    }

    int catalogRank(String id) => kCatalog.indexWhere((p) => p.id == id);

    final ranked = votes.keys.toList()
      ..sort((a, b) {
        final byVotes = (votes[b] ?? 0).compareTo(votes[a] ?? 0);
        if (byVotes != 0) return byVotes;
        final byArea = areaRank(a).compareTo(areaRank(b));
        if (byArea != 0) return byArea;
        return catalogRank(a).compareTo(catalogRank(b));
      });

    // 6) Instantiate with personal why / focusNote metadata.
    return [
      for (final id in ranked.take(5))
        if (kCatalog.indexWhere((p) => p.id == id) >= 0)
          _instantiatePersonal(
            kCatalog.firstWhere((p) => p.id == id),
            id,
            goalSignal,
            struggleSignal,
            baselineIds,
          )
    ];
  }

  static Map<String, dynamic> _instantiatePersonal(
    _Prog prog,
    String id,
    Map<String, String> goalSignal,
    Map<String, String> struggleSignal,
    Set<String> baselineIds,
  ) {
    String why;
    if (goalSignal.containsKey(id)) {
      why = 'Matches your goal: ${goalSignal[id]}';
    } else if (struggleSignal.containsKey(id)) {
      why = 'From struggle: ${struggleSignal[id]}';
    } else if (baselineIds.contains(id)) {
      why = 'Your starting point suggested this';
    } else {
      why = '';
    }
    return instantiate(prog,
        why: why, focusNote: _focusNoteFor(prog, struggleSignal[id]));
  }

  static String? _focusNoteFor(_Prog prog, String? struggle) {
    if (struggle == null) return null;
    final tokens = RegExp(r'[a-z0-9]+')
        .allMatches(struggle.toLowerCase())
        .map((m) => m.group(0)!)
        .where((w) => w.length >= 3)
        .toSet();
    if (tokens.isEmpty) return null;
    for (final m in prog.missions) {
      final titleTokens = RegExp(r'[a-z0-9]+')
          .allMatches((m['title'] as String? ?? '').toLowerCase())
          .toSet();
      if (titleTokens.any(tokens.contains)) return struggle;
    }
    return null;
  }

  static Map<String, dynamic> instantiate(_Prog p,
      {String why = '', String? focusNote}) {
    return {
      'id': p.id,
      'title': p.title,
      'area': p.area,
      'attr': p.attr,
      'difficulty': p.difficulty,
      'days': p.days,
      'startDate': DateTime.now().toIso8601String(),
      'status': 'active',
      'doneMissionIdx': <int>[],
      'adapted': false,
      'completedAt': null,
      'why': why,
      'focusNote': focusNote,
    };
  }

  static Map<String, dynamic> instantiateAi(
      Map<String, dynamic> normalizedRaw) {
    return {
      'id': normalizedRaw['id'],
      'title': normalizedRaw['title'],
      'area': normalizedRaw['area'],
      'attr': normalizedRaw['attr'],
      'difficulty': normalizedRaw['difficulty'],
      'days': normalizedRaw['days'],
      'why': normalizedRaw['why'] ?? '',
      if (normalizedRaw['focusNote'] != null)
        'focusNote': normalizedRaw['focusNote'],
      'missions': [
        for (final m in (normalizedRaw['missions'] as List))
          Map<String, dynamic>.from(m as Map)
      ],
      'startDate': DateTime.now().toIso8601String(),
      'status': 'active',
      'doneMissionIdx': <int>[],
      'adapted': false,
      'completedAt': null,
      'source': 'ai',
    };
  }

  Future<void> setPrograms(List<Map<String, dynamic>> list) async {
    for (final p in list) {
      final ms = p['missions'];
      if (ms is List && ms.isNotEmpty) {
        _registerAiMissions(p['id'] as String, ms);
      }
    }
    _data['programs'] = list;
    await save();
  }

  List<Map<String, dynamic>> get interests =>
      ((_data['interests'] as List?) ?? <dynamic>[])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  Future<void> addInterest(String title, [String area = '']) async {
    final rawList = (_data['interests'] as List?) ?? <dynamic>[];
    final exists = rawList.any((e) =>
        e is Map && e['title'] == title && (area.isEmpty || e['area'] == area));
    if (exists) return;
    rawList.add({'title': title, 'area': area});
    _data['interests'] = rawList;
    await save();
  }

  /// Missions for AI-generated programs live outside the static catalog, so
  /// they are registered here on load/add and missionsOf resolves them first.
  static final Map<String, List<Map<String, dynamic>>> _aiMissions = {};

  static void _registerAiMissions(String id, List<dynamic> missions) {
    _aiMissions[id] = [
      for (final m in missions)
        if (m is Map) Map<String, dynamic>.from(m),
    ];
  }

  static List<Map<String, dynamic>> missionsOf(String programId) {
    final ai = _aiMissions[programId];
    if (ai != null && ai.isNotEmpty) {
      return ai.map((m) => Map<String, dynamic>.from(m)).toList();
    }
    return kCatalog
        .firstWhere((p) => p.id == programId,
            orElse: () => const _Prog('', '', '', 0, '', 'Medium', []))
        .missions
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  Map<String, dynamic>? programById(String id) {
    for (final p in programs) {
      if (p['id'] == id) return p;
    }
    return null;
  }

  int currentMissionIndex(Map<String, dynamic> program) {
    final done = List<int>.from(program['doneMissionIdx'] as List);
    final all = missionsOf(program['id'] as String);
    var idx = 0;
    while (idx < all.length) {
      if (!done.contains(idx)) {
        if (program['adapted'] == true && idx % 3 == 2) {
          idx++;
          continue;
        }
        return idx;
      }
      idx++;
    }
    return -1;
  }

  bool isMissionDayDue(Map<String, dynamic> program) {
    if (program['lastCompletedDate'] == null) return true;
    final last = DateTime.parse(program['lastCompletedDate'] as String);
    final today = DateTime.now();
    return today.difference(last).inDays >= 1 ||
        today.day != last.day ||
        today.month != last.month ||
        today.year != last.year;
  }

  Future<Map<String, dynamic>?> completeMission(String programId) async {
    final list = programs;
    Map<String, dynamic>? prog;
    for (var i = 0; i < list.length; i++) {
      if (list[i]['id'] == programId && list[i]['status'] == 'active') {
        prog = list[i];
        break;
      }
    }
    if (prog == null) return null;
    final mi = currentMissionIndex(prog);
    if (mi < 0) return null;
    final mission = missionsOf(prog['id'] as String)[mi];
    (prog['doneMissionIdx'] as List).add(mi);
    prog['lastCompletedDate'] = DateTime.now().toIso8601String();
    final all = missionsOf(prog['id'] as String);
    final adapted = prog['adapted'] == true;
    final remaining = <int>[];
    for (var i = 0; i < all.length; i++) {
      if ((prog['doneMissionIdx'] as List).contains(i)) continue;
      if (adapted && i % 3 == 2) continue;
      remaining.add(i);
    }
    if (remaining.isEmpty) {
      prog['status'] = 'completed';
      prog['completedAt'] = DateTime.now().toIso8601String();
    }
    _checkAdaptation(prog);
    _data['programs'] = list;
    await save();
    return {'mission': mission, 'program': prog};
  }

  void _checkAdaptation(Map<String, dynamic> prog) {
    final start = DateTime.parse(prog['startDate'] as String);
    final daysActive = DateTime.now().difference(start).inDays + 1;
    final doneCount = (prog['doneMissionIdx'] as List).length;
    final expected = (daysActive * 0.55).floor();
    if (daysActive >= 5 && doneCount < expected && prog['adapted'] != true) {
      prog['adapted'] = true;
      prog['adjustNotice'] = true;
    } else if (daysActive >= 7 &&
        doneCount >= daysActive * 0.95 &&
        prog['difficultyBoosted'] != true) {
      prog['difficultyBoosted'] = true;
      prog['boostNotice'] = true;
    }
  }

  Future<void> pauseProgram(String id) async {
    final list = programs;
    for (final p in list) {
      if (p['id'] == id) p['status'] = 'paused';
    }
    _data['programs'] = list;
    await save();
  }

  Future<void> resumeProgram(String id) async {
    final list = programs;
    for (final p in list) {
      if (p['id'] == id) p['status'] = 'active';
    }
    _data['programs'] = list;
    await save();
  }

  Future<void> removeProgram(String id) async {
    final list = programs..removeWhere((p) => p['id'] == id);
    _data['programs'] = list;
    await save();
  }

  bool hasProgram(String id) => programs.any((p) => p['id'] == id);

  /// Appends a fully-formed program instance (catalog or AI-generated).
  Future<void> addProgramInstance(Map<String, dynamic> program) async {
    final ms = program['missions'];
    if (ms is List && ms.isNotEmpty) {
      _registerAiMissions(program['id'] as String, ms);
    }
    final list = programs..removeWhere((e) => e['id'] == program['id']);
    list.add(program);
    _data['programs'] = list;
    await save();
  }

  Future<void> addProgram(String catalogId) async {
    _Prog? p;
    for (final c in kCatalog) {
      if (c.id == catalogId) {
        p = c;
        break;
      }
    }
    if (p == null) return;
    final list = programs..removeWhere((e) => e['id'] == catalogId);
    list.add(instantiate(p));
    _data['programs'] = list;
    await save();
  }

  double programProgress(Map<String, dynamic> program) {
    final all = missionsOf(program['id'] as String);
    if (all.isEmpty) return 0;
    return (program['doneMissionIdx'] as List).length / all.length;
  }

  void consumeAdjustNotice(String id) {
    final list = programs;
    for (final p in list) {
      if (p['id'] == id) {
        p['adjustNotice'] = false;
        p['boostNotice'] = false;
      }
    }
    _data['programs'] = list;
    save();
  }

  Future<void> addXpEvent(int xp, String source, String attr) async {
    final events = List<dynamic>.from(_data['xpEvents'] as List);
    events.add({
      't': DateTime.now().toIso8601String(),
      'xp': xp,
      'source': source,
      'attr': attr
    });
    while (events.length > 800) {
      events.removeAt(0);
    }
    _data['xpEvents'] = events;
    await save();
  }

  List<Map<String, dynamic>> get xpEvents => (_data['xpEvents'] as List)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();

  int weekXp() {
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(days: 7));
    var sum = 0;
    for (final e in xpEvents) {
      final t = DateTime.tryParse(e['t'] as String? ?? '');
      if (t != null && t.isAfter(cutoff)) sum += (e['xp'] as num).toInt();
    }
    return sum;
  }

  int prevWeekXp() {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 14));
    final end = now.subtract(const Duration(days: 7));
    var sum = 0;
    for (final e in xpEvents) {
      final t = DateTime.tryParse(e['t'] as String? ?? '');
      if (t != null && t.isAfter(start) && t.isBefore(end))
        sum += (e['xp'] as num).toInt();
    }
    return sum;
  }

  int attrXp(String key) {
    var sum = 0;
    for (final e in xpEvents) {
      if ((e['attr'] ?? '') == key) sum += (e['xp'] as num).toInt();
    }
    return sum;
  }

  int attrLevelFromXp(int xp) {
    if (xp <= 0) return 0;
    final lvl = (((xp / 60) + 1) * 0.62).toStringAsFixed(0);
    return (int.parse(lvl)).clamp(1, 50);
  }

  double attrProgressInLevel(int xp) {
    if (xp <= 0) return 0;
    final lvl = attrLevelFromXp(xp);
    final floorXp = _xpFloorForLevel(lvl);
    final ceilXp = _xpFloorForLevel(lvl + 1);
    if (ceilXp <= floorXp) return 1;
    return ((xp - floorXp) / (ceilXp - floorXp)).clamp(0.0, 1.0);
  }

  static int _xpFloorForLevel(int level) {
    if (level <= 1) return 0;
    var total = 0;
    for (var l = 1; l < level; l++) {
      total += 60 + l * 12;
    }
    return total;
  }

  int attrMonthDeltaPct(String key) {
    final now = DateTime.now();
    final monthAgo = now.subtract(const Duration(days: 30));
    var recent = 0;
    var older = 0;
    for (final e in xpEvents) {
      final t = DateTime.tryParse(e['t'] as String? ?? '');
      if (t == null) continue;
      if ((e['attr'] ?? '') != key) continue;
      if (t.isAfter(monthAgo)) {
        recent += (e['xp'] as num).toInt();
      } else if (t.isAfter(now.subtract(const Duration(days: 60)))) {
        older += (e['xp'] as num).toInt();
      }
    }
    if (older == 0) return recent > 0 ? 100 : 0;
    return (((recent - older) / older) * 100).round().clamp(-100, 200);
  }

  Map<String, dynamic> attrSummary(String key) {
    final xp = attrXp(key);
    final lvl = attrLevelFromXp(xp);
    return {
      'key': key,
      'level': lvl,
      'xp': xp,
      'progress': attrProgressInLevel(xp),
      'delta': attrMonthDeltaPct(key),
    };
  }

  List<Map<String, dynamic>> attributeSummaries() {
    final keys = <String>{};
    for (final a in focusAreas) {
      keys.add(kAreaToAttr[a] ?? 'growth');
    }
    for (final p in programs) {
      keys.add(p['attr'] as String);
    }
    final ordered = kAttributes.where((a) => keys.contains(a.key)).toList();
    return ordered.map((a) => attrSummary(a.key)).toList();
  }

  static String rankLabel(int level) {
    const names = [
      'Bronze',
      'Silver',
      'Gold',
      'Platinum',
      'Diamond',
      'Master',
      'Grandmaster',
      'Epic',
      'Legend',
      'Mythic',
      'Eternal',
    ];
    if (level >= 50) return 'Eternal';
    final idx = (level ~/ 5).clamp(0, names.length - 2);
    final within = level % 5;
    final tier = within <= 1 ? 'III' : (within <= 3 ? 'II' : 'I');
    return '${names[idx]} $tier';
  }

  void setDigitalLog(DateTime day, Map<String, dynamic> log) {
    final logs = Map<String, dynamic>.from(_data['digitalLogs'] as Map);
    logs[_dayKey(day)] = log;
    _data['digitalLogs'] = logs;
    save();
  }

  Map<String, dynamic>? digitalLog(DateTime day) {
    final logs = _data['digitalLogs'] as Map;
    final v = logs[_dayKey(day)];
    return v == null ? null : Map<String, dynamic>.from(v);
  }

  Map<String, dynamic> get academics =>
      Map<String, dynamic>.from(_data['academics'] as Map);

  Map get challengeLog =>
      Map<String, dynamic>.from(_data['challengeLog'] as Map);

  Future<void> setChallengeDone(String id) async {
    final log = Map<String, dynamic>.from(_data['challengeLog'] as Map);
    log[id] = {'id': _dayKey(DateTime.now())};
    _data['challengeLog'] = log;
    await save();
  }

  bool challengeDoneToday(String id) {
    final log = _data['challengeLog'] as Map;
    final entry = log[id];
    if (entry is! Map) return false;
    return entry['id'] == _dayKey(DateTime.now());
  }

  Future<void> setAcademics(Map<String, dynamic> value) async {
    _data['academics'] = value;
    await save();
  }

  List<Map<String, dynamic>> get wardrobe => (_data['wardrobe'] as List)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();

  Future<void> setWardrobe(List<Map<String, dynamic>> items) async {
    _data['wardrobe'] = items;
    await save();
  }

  Map<String, dynamic> get skinProfile =>
      Map<String, dynamic>.from(_data['skinProfile'] as Map);

  Future<void> setSkinProfile(Map<String, dynamic> value) async {
    _data['skinProfile'] = value;
    await save();
  }

  Map<String, dynamic> get groomingLog =>
      Map<String, dynamic>.from(_data['groomingLog'] as Map);

  List<Map<String, dynamic>> get checks => (_data['outfitChecks'] as List)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();

  Future<void> addOutfitCheck(Map<String, dynamic> entry) async {
    final list = List<dynamic>.from(_data['outfitChecks'] as List);
    list.add(entry);
    while (list.length > 50) {
      list.removeAt(0);
    }
    _data['outfitChecks'] = list;
    await save();
  }

  Map<String, Map<String, dynamic>> get digitalLogs {
    final raw = _data['digitalLogs'] as Map;
    final out = <String, Map<String, dynamic>>{};
    for (final e in raw.entries) {
      if (e.value is Map) {
        out[e.key.toString()] = Map<String, dynamic>.from(e.value as Map);
      }
    }
    return out;
  }

  Map<String, dynamic> get digitalPlan =>
      Map<String, dynamic>.from(_data['digitalPlan'] as Map);

  Future<void> setDigitalPlan(Map p) async {
    _data['digitalPlan'] = p;
    await save();
  }

  Future<void> saveGrooming(Map<String, dynamic> value) async {
    _data['groomingLog'] = value;
    await save();
  }

  Map<String, dynamic> get styleProfile =>
      Map<String, dynamic>.from(_data['styleProfile'] as Map);

  Future<void> saveStyleProfile(Map<String, dynamic> value) async {
    _data['styleProfile'] = value;
    await save();
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static List<Map<String, dynamic>> buildTodayQuests({
    required List<Map<String, dynamic>> pendingTasks,
    required List<Map<String, dynamic>> dueHabits,
    required List<Map<String, dynamic>> activePrograms,
  }) {
    final quests = <Map<String, dynamic>>[];
    final overdue = pendingTasks.where((t) => t['overdue'] == true).take(1);
    for (final t in overdue) {
      quests.add(t);
    }
    var missionSlots = 3;
    for (final p in activePrograms) {
      if (missionSlots == 0) break;
      quests.add({
        'kind': 'mission',
        'id': p['id'],
        'title': p['_nextMissionTitle'] ?? 'Next mission',
        'xp': p['_nextMissionXp'] ?? 20,
        'attr': p['attr'],
        'programTitle': p['title'],
      });
      missionSlots--;
    }
    var taskSlots = 2;
    for (final t in pendingTasks) {
      if (taskSlots == 0) break;
      if (t['overdue'] == true) continue;
      if (quests.any((q) => q['id'] == t['id'])) continue;
      quests.add(t);
      taskSlots--;
    }
    if (dueHabits.isNotEmpty) {
      quests.add(dueHabits.first);
    }
    return quests.take(6).toList();
  }
}
