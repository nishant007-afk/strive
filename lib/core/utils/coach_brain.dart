import 'package:hive/hive.dart';

import '../../data/providers/app_state.dart';
import '../data/strive_rpg.dart';
import 'leagues.dart';

class CoachBrain {
  static const int _maxMemoryFacts = 40;
  static const int _maxFactChars = 80;
  static Box? _memBox;
  static String _memUid = '';

  static final RegExp _splitRe = RegExp(r'[^a-z0-9]+');
  static final RegExp _wsRe = RegExp(r'\s+');
  static final RegExp _trailPunctRe = RegExp(r'''[.,;:!?"']+$''');
  static final RegExp _leadArtRe =
      RegExp(r'^(?:a|an|the|my|some|just|really)\s+', caseSensitive: false);

  static final RegExp _reHave =
      RegExp(r'\bi\s+have\s+([a-z0-9][^,.!?;\n]{2,59})', caseSensitive: false);
  static final RegExp _reIAm = RegExp(
      r'\bi\s+am\s+(?:an?\s+|the\s+)?([a-z][^,.!?;\n]{2,49})',
      caseSensitive: false);
  static final RegExp _reMine = RegExp(
      r'\bmy\s+([a-z][a-z ]{1,19}?)\s+is\s+([a-z0-9][^,.!?;\n]{1,59})',
      caseSensitive: false);
  static final RegExp _reExam = RegExp(
      r'\b(exams?|midterms?|finals?)\s+(?:is\s+)?on\s+([a-z0-9][^,.!?;\n]{1,38})',
      caseSensitive: false);
  static final RegExp _reWeight = RegExp(
      r'\bi\s+(?:weigh|weight\s+is)\s+(\d{2,3}(?:[.,]\d{1,2})?\s*(?:kg|kgs|kilos?|pounds?|lbs?|lb)?)',
      caseSensitive: false);
  static final RegExp _reCalled =
      RegExp(r'\b([a-z]{3,12})\s+called\s+([A-Z][a-z]{1,15})\b');

  static const Set<String> _transientStates = {
    'feeling',
    'feel',
    'feels',
    'felt',
    'tired',
    'sleepy',
    'hungry',
    'thirsty',
    'happy',
    'sad',
    'angry',
    'upset',
    'stressed',
    'anxious',
    'nervous',
    'scared',
    'afraid',
    'worried',
    'excited',
    'bored',
    'sorry',
    'sure',
    'fine',
    'okay',
    'ok',
    'good',
    'great',
    'awesome',
    'glad',
    'done',
    'back',
    'here',
    'not',
    'never',
    'just',
    'still',
    'also',
    'now',
    'going',
    'gonna',
    'trying',
    'looking',
    'thinking',
    'late',
    'early',
    'busy',
    'ready',
    'lost',
    'curious',
    'confused',
    'proud',
    'grateful',
    'alone',
    'down',
    'off',
  };

  static const Set<String> _stopwords = {
    'the',
    'and',
    'for',
    'are',
    'but',
    'not',
    'you',
    'your',
    'this',
    'that',
    'with',
    'have',
    'has',
    'had',
    'was',
    'were',
    'been',
    'being',
    'its',
    'his',
    'her',
    'him',
    'she',
    'they',
    'them',
    'their',
    'what',
    'when',
    'where',
    'why',
    'how',
    'who',
    'whom',
    'which',
    'will',
    'would',
    'shall',
    'should',
    'could',
    'can',
    'may',
    'might',
    'must',
    'does',
    'did',
    'doing',
    'dont',
    'cant',
    'wont',
    'didnt',
    'doesnt',
    'isnt',
    'arent',
    'aint',
    'ive',
    'im',
    'ill',
    'id',
    'youre',
    'youve',
    'all',
    'any',
    'some',
    'just',
    'very',
    'really',
    'about',
    'into',
    'over',
    'under',
    'again',
    'then',
    'than',
    'because',
    'while',
    'from',
    'out',
    'off',
    'only',
    'own',
    'same',
    'too',
    'also',
    'more',
    'most',
    'other',
    'such',
    'get',
    'got',
    'getting',
    'want',
    'wanted',
    'need',
    'needs',
    'like',
    'know',
    'think',
    'feel',
    'going',
    'gonna',
    'today',
    'hey',
    'please',
    'thanks',
    'thank',
    'coach',
    'help',
    'make',
    'made',
    'take',
    'took',
    'give',
    'gave',
    'tell',
    'say',
    'said',
    'much',
    'many',
    'lot',
    'bit',
    'way',
    'thing',
    'things',
    'stuff',
    'something',
    'anything',
    'everything',
    'nothing',
    'yeah',
    'yes',
    'okay',
    'new',
    'one',
    'two',
  };

  static Future<void> init(String uid) async {
    if (_memBox != null && _memBox!.isOpen && _memUid == uid) return;
    _memUid = uid;
    final name = uid.isEmpty ? 'coach_memory' : 'coach_memory_$uid';
    try {
      final box = await Hive.openBox(name);
      _memBox = box;
    } catch (_) {
      _memBox = null;
    }
  }

  static Box? get _box => (_memBox != null && _memBox!.isOpen) ? _memBox : null;

  static Future<Box?> _reopen() async {
    final b = _box;
    if (b != null) return b;
    await init(_memUid);
    return _box;
  }

  static Future<List<String>> extractFacts(String userMsg) async {
    final msg = userMsg.trim();
    if (msg.isEmpty || msg.length > 2000) return const [];
    final box = await _reopen();
    if (box == null) return const [];
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final facts = _load(box);
    final idxByNorm = <String, int>{};
    for (var i = 0; i < facts.length; i++) {
      idxByNorm[_norm(facts[i]['t'] as String)] = i;
    }
    final added = <String>[];
    var dirty = false;
    for (final cand in _candidates(msg)) {
      final text = _clip(cand);
      final norm = _norm(text);
      if (norm.length < 4) continue;
      final existing = idxByNorm[norm];
      if (existing != null) {
        if (facts[existing]['ts'] != nowMs) {
          facts[existing]['ts'] = nowMs;
          dirty = true;
        }
        continue;
      }
      idxByNorm[norm] = facts.length;
      facts.add({'t': text, 'ts': nowMs});
      added.add(text);
      dirty = true;
    }
    if (facts.length > _maxMemoryFacts) {
      facts.sort((a, b) => (b['ts'] as int).compareTo(a['ts'] as int));
      facts.removeRange(_maxMemoryFacts, facts.length);
      dirty = true;
    }
    if (dirty) await box.put('facts', facts);
    return added;
  }

  static List<String> relevantFacts(String query, {int limit = 8}) {
    final box = _box;
    if (box == null || limit <= 0) return const [];
    final facts = _load(box);
    if (facts.isEmpty) return const [];
    final qTokens = _tokens(query);
    if (qTokens.isEmpty) {
      facts.sort((a, b) => (b['ts'] as int).compareTo(a['ts'] as int));
      return facts.take(limit).map((f) => f['t'] as String).toList();
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final scored = <MapEntry<double, Map<String, dynamic>>>[];
    for (final f in facts) {
      scored.add(MapEntry(_score(f, qTokens, nowMs), f));
    }
    scored.sort((a, b) {
      final c = b.key.compareTo(a.key);
      if (c != 0) return c;
      return (b.value['ts'] as int).compareTo(a.value['ts'] as int);
    });
    return [
      for (final e in scored.take(limit))
        if (e.key > 0) e.value['t'] as String,
    ];
  }

  static double _score(
      Map<String, dynamic> fact, Set<String> qTokens, int nowMs) {
    final fTokens = _tokens(fact['t'] as String);
    if (fTokens.isEmpty || qTokens.isEmpty) return 0;
    var overlap = 0;
    for (final q in qTokens) {
      if (_matchesToken(fTokens, q)) overlap++;
    }
    if (overlap == 0) return 0;
    final ageDays =
        (((nowMs - (fact['ts'] as int)) / 86400000).clamp(0.0, 36500.0))
            .toDouble();
    final decay = 1.0 / (1.0 + ageDays / 21.0);
    return overlap * decay * (4 / (3 + fTokens.length));
  }

  static bool _matchesToken(Set<String> tokens, String word) {
    if (tokens.contains(word)) return true;
    if (word.length > 3 && word.endsWith('s')) {
      return tokens.contains(word.substring(0, word.length - 1));
    }
    return false;
  }

  static Set<String> _tokens(String text) {
    final out = <String>{};
    for (final w in text.toLowerCase().split(_splitRe)) {
      if (w.length < 3 || _stopwords.contains(w)) continue;
      out.add(w);
    }
    return out;
  }

  static Iterable<String> _candidates(String msg) sync* {
    for (final m in _reHave.allMatches(msg)) {
      final v = _clean(m.group(1)!);
      if (v.isNotEmpty) yield 'I have ${_stripLead(v)}';
    }
    for (final m in _reIAm.allMatches(msg)) {
      final v = m.group(1)!;
      final firstWord = v.split(' ').first.toLowerCase();
      if (_transientStates.contains(firstWord)) continue;
      yield 'I am ${_stripLead(v)}';
    }
    for (final m in _reMine.allMatches(msg)) {
      yield 'My ${m.group(1)!.trim()} is ${_stripLead(m.group(2)!)}';
    }
    for (final m in _reExam.allMatches(msg)) {
      final kind = m.group(1)!.toLowerCase();
      final label = kind.startsWith('midterm')
          ? 'Midterm'
          : kind.startsWith('final')
              ? 'Final'
              : 'Exam';
      yield '$label on ${m.group(2)!.trim()}';
    }
    for (final m in _reWeight.allMatches(msg)) {
      yield 'I weigh ${m.group(1)!.trim()}';
    }
    for (final m in _reCalled.allMatches(msg)) {
      yield '${m.group(1)!} called ${m.group(2)!}';
    }
  }

  static String _stripLead(String v) => v.replaceFirst(_leadArtRe, '').trim();

  static String _clean(String v) {
    var t = v.replaceAll(_wsRe, ' ').trim();
    t = t.replaceFirst(_trailPunctRe, '');
    return t.trim();
  }

  static String _clip(String v) {
    var t = _clean(v);
    if (t.length > _maxFactChars) t = t.substring(0, _maxFactChars).trim();
    return t;
  }

  static String _norm(String v) => _clean(v).toLowerCase();

  static List<Map<String, dynamic>> _load(Box box) {
    final raw = box.get('facts');
    final out = <Map<String, dynamic>>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        final t = (e['t'] ?? '').toString();
        if (t.isEmpty) continue;
        out.add({
          't': t,
          'ts': (e['ts'] as num?)?.toInt() ?? 0,
        });
      }
    }
    return out;
  }

  static Map<String, dynamic> build(AppState s, {String? query}) {
    final rpg = s.rpg;
    final now = DateTime.now();
    final user = s.currentUser;

    final focusAreas = List<String>.from(rpg.focusAreas);

    final activePrograms = <Map<String, dynamic>>[];
    for (final p in rpg.activePrograms) {
      final mi = rpg.currentMissionIndex(p);
      var mission = 'Program complete';
      if (mi >= 0) {
        final missions = StriveRpg.missionsOf(p['id'] as String);
        if (mi < missions.length) {
          mission = missions[mi]['title'] as String;
        }
      }
      activePrograms.add({
        'title': p['title'] as String,
        'area': p['area'] as String,
        'progress': rpg.programProgress(p),
        'nextMission': mission,
      });
    }

    var completedProgramsCount = 0;
    for (final p in rpg.programs) {
      if (p['status'] == 'completed') completedProgramsCount++;
    }

    final weekXp = rpg.weekXp();
    final prevWeekXp = rpg.prevWeekXp();
    final xpDeltaPct = prevWeekXp > 0
        ? (((weekXp - prevWeekXp) / prevWeekXp) * 100).round()
        : (weekXp > 0 ? 100 : 0);

    final summaries = rpg.attributeSummaries();
    Map<String, dynamic>? topSummary;
    Map<String, dynamic>? weakestSummary;
    for (final a in summaries) {
      final lvl = (a['level'] as num).toInt();
      final delta = (a['delta'] as num).toInt();
      if (topSummary == null ||
          lvl > (topSummary['level'] as num).toInt() ||
          (lvl == (topSummary['level'] as num).toInt() &&
              delta > (topSummary['delta'] as num).toInt())) {
        topSummary = a;
      }
      if (weakestSummary == null ||
          (a['xp'] as num).toInt() < (weakestSummary['xp'] as num).toInt()) {
        weakestSummary = a;
      }
    }
    final attrTop = topSummary == null
        ? <String, dynamic>{'label': '', 'level': 0, 'delta': 0}
        : {
            'label': topSummary['label'],
            'level': (topSummary['level'] as num).toInt(),
            'delta': (topSummary['delta'] as num).toInt(),
          };
    final attrWeakest = weakestSummary == null
        ? <String, dynamic>{'label': '', 'level': 0, 'xp': 0}
        : {
            'label': weakestSummary['label'],
            'level': (weakestSummary['level'] as num).toInt(),
            'xp': (weakestSummary['xp'] as num).toInt(),
          };

    final questsDone7d = s.tasks.where((t) {
      final c = t.completedAt;
      return t.isCompleted && c != null && now.difference(c).inDays < 7;
    }).length;

    final overdueCount = s.pendingTasks.where((t) => t.isOverdue).length;

    final habitCount = s.habits.where((h) => h.isActive).length;
    final habitsDoneToday = s.activeHabitsCompletedToday;
    final habitRate = habitCount > 0 ? habitsDoneToday / habitCount : 0.0;

    Map<String, dynamic>? examsSoon;
    var nearestDays = 1 << 30;
    String? nearestName;
    final acad = rpg.academics;
    for (final e in ((acad['exams'] as List?) ?? [])) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      final d = DateTime.tryParse((m['dateIso'] ?? '').toString());
      if (d == null) continue;
      final days = DateTime(d.year, d.month, d.day)
          .difference(DateTime(now.year, now.month, now.day))
          .inDays;
      if (days >= 0 && days <= 14 && days < nearestDays) {
        nearestDays = days;
        nearestName = (m['name'] ?? 'Exam').toString();
      }
    }
    if (nearestName != null) {
      examsSoon = {'name': nearestName, 'daysLeft': nearestDays};
    }

    var daysLogged = 0;
    var sumSocial = 0;
    var sumFocus = 0;
    rpg.digitalLogs.forEach((_, log) {
      final soc = (log['social'] as num?)?.toInt() ?? 0;
      final foc = (log['focus'] as num?)?.toInt() ?? 0;
      if (soc <= 0 && foc <= 0) return;
      daysLogged++;
      sumSocial += soc;
      sumFocus += foc;
    });
    final screenTime = <String, dynamic>{
      'avgSocial': daysLogged > 0 ? (sumSocial / daysLogged).round() : 0,
      'avgFocus': daysLogged > 0 ? (sumFocus / daysLogged).round() : 0,
      'daysLogged': daysLogged,
    };

    final level = user?.level ?? 1;
    final league = getCurrentLeague(level);
    final nextLeague = getNextLeague(level);
    final rankLabel = league.name;
    final nextRankName = nextLeague?.name ?? '';
    final levelsToNext = nextLeague == null ? 0 : nextLeague.startLevel - level;

    final streak = user?.currentStreak ?? 0;

    final memoryFacts = query == null || query.trim().isEmpty
        ? const <String>[]
        : relevantFacts(query, limit: 5);

    return {
      'focusAreas': focusAreas,
      'activePrograms': activePrograms,
      'completedProgramsCount': completedProgramsCount,
      'weekXp': weekXp,
      'prevWeekXp': prevWeekXp,
      'xpDeltaPct': xpDeltaPct,
      'attrTop': attrTop,
      'attrWeakest': attrWeakest,
      'questsDone7d': questsDone7d,
      'overdueCount': overdueCount,
      'habitRate': habitRate,
      'habitCount': habitCount,
      'examsSoon': examsSoon,
      'screenTime': screenTime,
      'rankLabel': rankLabel,
      'nextRankName': nextRankName,
      'levelsToNext': levelsToNext,
      'streak': streak,
      if (memoryFacts.isNotEmpty) 'memoryFacts': memoryFacts,
    };
  }

  /// Lean facts for chat requests where token budget matters more than depth.
  /// Keeps only: program titles + progress ints + next mission, interest
  /// titles, top/weakest attribute labels + levels, weekXp, overdueCount,
  /// habitRate, rankLabel, examsSoon and the screen time averages. Planner and
  /// outfit flows keep using build().
  static Map<String, dynamic> lean(AppState s, {String? query}) {
    final f = build(s, query: query);
    final progs = (f['activePrograms'] as List<Map<String, dynamic>>)
        .map((p) => {
              'title': p['title'],
              'progress': p['progress'],
              'nextMissionTitle': p['nextMission'],
            })
        .toList();
    final attrTop = f['attrTop'] as Map<String, dynamic>;
    final attrWeakest = f['attrWeakest'] as Map<String, dynamic>;
    final st = f['screenTime'] as Map<String, dynamic>;
    final exam = f['examsSoon'] as Map<String, dynamic>?;
    final memoryFacts = f['memoryFacts'];
    return {
      'activePrograms': progs,
      'interests': [
        for (final e in s.rpg.interests)
          if (e['title'] is String) e['title'] as String,
      ],
      'instruction': progs.isNotEmpty
          ? 'User is following these programs; coach missions accordingly.'
          : '',
      'attrTop': {'label': attrTop['label'], 'level': attrTop['level']},
      'attrWeakest': {
        'label': attrWeakest['label'],
        'level': attrWeakest['level'],
      },
      'weekXp': f['weekXp'],
      'overdueCount': f['overdueCount'],
      'habitRate': f['habitRate'],
      'rankLabel': f['rankLabel'],
      'examsSoon': exam == null
          ? null
          : {'name': exam['name'], 'daysLeft': exam['daysLeft']},
      'screenTime': {
        'avgSocial': st['avgSocial'],
        'avgFocus': st['avgFocus'],
      },
      if (memoryFacts is List && memoryFacts.isNotEmpty)
        'memoryFacts': List<String>.from(memoryFacts),
    };
  }

  static String topRecommendation(Map<String, dynamic> f) {
    final overdue = (f['overdueCount'] as num).toInt();
    if (overdue > 0) {
      return 'Clear your oldest overdue quest first.';
    }
    final exam = f['examsSoon'] as Map<String, dynamic>?;
    final progs = f['activePrograms'] as List<Map<String, dynamic>>;
    final academicsActive = progs.any((p) => p['area'] == 'Academics');
    if (exam != null && !academicsActive) {
      return 'Exam ${exam['name']} is in ${(exam['daysLeft'] as num).toInt()} days. Start the Exam Preparation program.';
    }
    final habitCount = (f['habitCount'] as num).toInt();
    final habitRate = (f['habitRate'] as num).toDouble();
    if (habitCount > 0 && habitRate < 0.5) {
      return 'Finish your remaining routines for today before anything else.';
    }
    final st = f['screenTime'] as Map<String, dynamic>;
    final daysLogged = (st['daysLogged'] as num).toInt();
    if (daysLogged >= 3 &&
        (st['avgSocial'] as num).toInt() > (st['avgFocus'] as num).toInt()) {
      return 'Social time is beating focus time in your logs. Run one focus session today.';
    }
    if (progs.isEmpty) {
      return 'Pick a program in Explore to put momentum behind your goals.';
    }
    final p0 = progs.first;
    return '${p0['nextMission']} (${p0['title']})';
  }
}
