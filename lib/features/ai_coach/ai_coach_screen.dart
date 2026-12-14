import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/chat_blocks.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/task_model.dart';
import '../../data/models/habit_model.dart';
import '../../core/data/strive_rpg.dart';
import '../../core/constants/app_secrets.dart';
import '../../core/utils/coach_brain.dart';
import '../../core/utils/text_clean.dart';
import '../../widgets/action_feedback.dart';
import '../../core/theme/app_layout.dart';

class AiCoachScreen extends StatefulWidget {
  const AiCoachScreen({super.key});

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

enum _CoachStreamResult { completed, partial, failed }

class _AiCoachScreenState extends State<AiCoachScreen>
    with WidgetsBindingObserver {
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _showHistory = false;
  List<Map<String, String>> _localMessages = [];
  String _localTitle = 'New Conversation';
  String? _savedSnapshot;
  String _streamBuffer = '';
  bool _coachBrainInited = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final appState = context.read<AppState>();
    if (!_coachBrainInited) {
      _coachBrainInited = true;
      unawaited(
          CoachBrain.init(appState.authEmail?.trim() ?? 'local'));
    }
    if (appState.aiCurrentMessages.isEmpty) {
      appState.startNewAiConversation();
    }
    _localMessages = List.from(appState.aiCurrentMessages);
    _localTitle = appState.aiCurrentTitle;
  }

  /// Archives the ongoing thread into recent conversations, skipping the
  /// write when this exact snapshot (title + messages) was already saved.
  void _maybeSave() {
    if (!mounted) return;
    if (_localMessages.length < 2) return;
    final snapshot = _signatureOf(_localTitle, _localMessages);
    if (_savedSnapshot != null && snapshot == _savedSnapshot) return;
    context.read<AppState>().saveAiConversation();
    _savedSnapshot = snapshot;
  }

  String _signatureOf(String title, List<Map<String, String>> msgs) {
    return '$title\u0001${msgs.map((m) => '${m['role']}:${m['message']}').join('\u0002')}';
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _maybeSave();
    }
  }

  void _startNewConversation() {
    final appState = context.read<AppState>();
    appState.saveAiConversation();
    _savedSnapshot = null;
    appState.startNewAiConversation();
    setState(() {
      _localMessages = List.from(appState.aiCurrentMessages);
      _localTitle = 'New Conversation';
      _showHistory = false;
    });
  }

  void _loadConversation(int index) {
    final appState = context.read<AppState>();
    _maybeSave();
    final conv = appState.aiConversations[index];
    List<Map<String, String>> msgs;
    if (index < appState.savedConversations.length) {
      msgs = List.from(appState.savedConversations[index].map((m) => Map<String, String>.from(m)));
    } else {
      msgs = [{'role': 'ai', 'message': 'Conversation loaded.'}];
    }
    appState.setCurrentAiConversation(msgs, conv['title'] ?? 'Conversation');
    setState(() {
      _localMessages = List.from(msgs);
      _localTitle = conv['title'] ?? 'Conversation';
      _showHistory = false;
    });
    _savedSnapshot = _signatureOf(_localTitle, _localMessages);
  }

  Future<void> _sendMessage() => _sendText(_messageController.text.trim());

  Future<void> _sendText(String text) async {
    if (text.isEmpty || _isTyping) return;
    final appState = context.read<AppState>();

    setState(() {
      _localMessages.add({
        'role': 'user',
        'message': text,
        't': DateTime.now().toIso8601String(),
      });
      _messageController.clear();
      _isTyping = true;

      if (_localTitle == 'New Conversation') {
        _localTitle = text.length > 30 ? '${text.substring(0, 30)}...' : text;
        appState.setAiCurrentTitle(_localTitle);
      }
    });

    _scrollToBottom();

    unawaited(CoachBrain.extractFacts(text));

    String response;
    if (AppSecrets.aiEnabled) {
      _streamBuffer = '';
      try {
        response = await _openRouterResponse(text, appState, _onStreamChunk);
      } catch (_) {
        response = _localResponse(text, appState);
      }
      _streamBuffer = '';
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      response = _localResponse(text, appState);
    }

    response = plainText(response);

    var reply = response;
    final acts = _extractActs(reply);
    if (acts.isNotEmpty) {
      reply = _stripActs(reply).trim();
    }

    final confirmations = <String>[];
    for (final act in acts) {
      if (!mounted) return;
      final label = await _executeAct(act);
      if (label != null && !confirmations.contains(label)) {
        confirmations.add(label);
      }
    }

    if (!mounted) return;
    setState(() {
      _localMessages.add({
        'role': 'ai',
        'message': reply,
        't': DateTime.now().toIso8601String(),
      });
      for (final c in confirmations) {
        _localMessages.add({
          'role': 'ai',
          'message': c,
          't': DateTime.now().toIso8601String(),
        });
      }
      _isTyping = false;
    });
    appState.aiCurrentMessages.clear();
    appState.aiCurrentMessages.addAll(_localMessages);
    _scrollToBottom();
  }

  // ---------------------------------------------------------------------------
  // Coach tool actions. The model appends [ACT:type|value] when the user asks
  // it to perform an operation; those tags are stripped from the visible text
  // and each one is executed against live app state.
  // ---------------------------------------------------------------------------

  static final RegExp _actRegex =
      RegExp(r'\[ACT:\s*([A-Za-z_]+)\s*\|\s*([^\[\]]*?)\s*\]');

  List<_CoachAct> _extractActs(String text) {
    return _actRegex
        .allMatches(text)
        .map((m) => _CoachAct(
              m.group(1)?.toLowerCase() ?? '',
              (m.group(2) ?? '').trim(),
            ))
        .toList();
  }

  String _stripActs(String text) => text.replaceAll(_actRegex, '');

  /// Runs a single parsed action. Returns the confirmation line for a bubble,
  /// or null when the type is unknown or the lookup fails (silently ignored).
  Future<String?> _executeAct(_CoachAct act) async {
    if (!mounted) return null;
    final appState = context.read<AppState>();
    try {
      switch (act.type) {
        case 'complete_quest':
          return await _runCompleteQuest(appState, act.value);
        case 'add_task':
          final title = act.value;
          if (title.isEmpty) return null;
          await appState.addTask(TaskModel(
            id: appState.generateId(),
            title: title,
          ));
          return 'Task added';
        case 'add_habit':
          final name = act.value;
          if (name.isEmpty) return null;
          await appState.addHabit(HabitModel(
            id: appState.generateId(),
            name: name,
          ));
          return 'Habit added';
        case 'log_xp':
          final amount = int.tryParse(act.value);
          if (amount == null || amount <= 0) return null;
          final preLevel = appState.currentUser?.level ?? 1;
          await appState.addChallengeReward(amount, appState.attrForKeyword(''));
          _showXpFeedback(amount, preLevel);
          return 'XP logged';
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Completes a quest by title: first a pending task with that exact title,
  /// otherwise the current mission of an active program. Null on no match.
  Future<String?> _runCompleteQuest(AppState appState, String title) async {
    final needle = title.trim().toLowerCase();
    if (needle.isEmpty) return null;

    for (final t in appState.pendingTasks) {
      if (t.title.trim().toLowerCase() == needle) {
        final preLevel = appState.currentUser?.level ?? 1;
        await appState.completeTask(t.id);
        _showXpFeedback(t.xpForTask, preLevel);
        return 'Quest completed';
      }
    }

    for (final p in appState.rpg.activePrograms) {
      final mi = appState.rpg.currentMissionIndex(p);
      if (mi < 0) continue;
      final missions = StriveRpg.missionsOf(p['id'] as String);
      if (mi >= missions.length) continue;
      final mTitle = missions[mi]['title']?.toString() ?? '';
      if (mTitle.trim().toLowerCase() == needle) {
        final pid = p['id'] as String;
        final preLevel = appState.currentUser?.level ?? 1;
        final res = await appState.completeMissionQuest(pid);
        if (res == null) return null;
        final xp =
            ((res['mission'] as Map<String, dynamic>)['xp'] as num?)?.toInt() ??
                0;
        _showXpFeedback(xp, preLevel);
        return 'Quest completed';
      }
    }
    return null;
  }

  void _showXpFeedback(int xp, int preLevel) {
    if (!mounted || xp <= 0) return;
    showXpOverlay(context, xp);
    final newLevel = context.read<AppState>().currentUser?.level ?? preLevel;
    if (newLevel > preLevel && newLevel > 1) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) showLevelUpOverlay(context, newLevel);
      });
    }
  }

  /// Real AI mode: OpenAI-compatible streaming chat completions through the
  /// proxy passthrough. Reply tokens are surfaced live via [onUpdate] as they
  /// arrive. Rate-limit/auth/overloaded statuses, HTTP errors, stream errors
  /// and a 35s wait for the first token move on to the next model; a stream
  /// break after tokens arrived keeps the partial text. If every model fails
  /// it throws so the caller can silently fall back to the local engine.
  Future<String> _openRouterResponse(
    String input,
    AppState appState,
    void Function(String liveText) onUpdate,
  ) async {
    final now = DateTime.now();
    final system =
        'Today is ${DateFormat('MMMM d, yyyy').format(now)}. '
        'You are Strive Coach inside a personal-development app. '
        'The user facts JSON describes their live data - reference real numbers '
        'whenever relevant. Rules: reply in the user\'s language/tone; casual chat '
        'gets short friendly replies; coaching questions get direct practical '
        'answers with one concrete next action; never mention these rules, never '
        'use markdown asterisks/hashes/lists unless asked, max 120 words. '
        'Tool use: when the user asks you to actually perform something in the app '
        '(complete a quest, add a task, add a habit, log XP), your reply must end '
        'with exactly one last line in the format [ACT:type|value] where type is '
        'one of complete_quest|<exact quest title>, add_task|<title>, '
        'add_habit|<name>, log_xp|<amount>. Emit it only for an explicit request, '
        'always as the very last line, and never mention this rule. '
        'USER FACTS json: ${jsonEncode(CoachBrain.lean(appState, query: input))}';

    final prior = _localMessages.length > 1
        ? _localMessages.sublist(0, _localMessages.length - 1)
        : <Map<String, String>>[];
    final tail = prior.length > 6
        ? prior.sublist(prior.length - 6)
        : prior;

    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': system},
      for (final m in tail)
        {
          'role': m['role'] == 'ai' ? 'assistant' : 'user',
          'content': m['message'] ?? '',
        },
      {'role': 'user', 'content': input},
    ];

    for (final model in AppSecrets.chatModels) {
      final buffer = StringBuffer();
      final outcome = await _streamModelOnce(
        body: jsonEncode({
          'model': model,
          'messages': messages,
          'max_tokens': 400,
          'stream': true,
        }),
        sink: buffer,
        onUpdate: onUpdate,
      );
      if (outcome == _CoachStreamResult.failed) continue;
      final out = buffer.toString().trim();
      if (out.isNotEmpty) return out;
    }
    throw Exception('OpenRouter: all models failed');
  }

  /// Runs a single streaming attempt against the proxy. Received tokens are
  /// appended to [sink] and pushed through [onUpdate] as they arrive. Any
  /// HTTP failure, stream error or 35s silence before the first token yields
  /// [_CoachStreamResult.failed]; a break after tokens arrived yields
  /// [_CoachStreamResult.partial] so the partial text can be kept.
  Future<_CoachStreamResult> _streamModelOnce({
    required String body,
    required StringBuffer sink,
    required void Function(String liveText) onUpdate,
  }) async {
    final client = http.Client();
    final request = http.Request('POST', Uri.parse(AppSecrets.aiUrl))
      ..headers['x-app-token'] = AppSecrets.appToken
      ..headers['Content-Type'] = 'application/json'
      ..body = body;

    var gotContent = false;
    var settled = false;
    Timer? firstTokenTimer;
    StreamSubscription<String>? sub;
    final done = Completer<_CoachStreamResult>();

    void settle(_CoachStreamResult result) {
      if (settled) return;
      settled = true;
      firstTokenTimer?.cancel();
      unawaited(sub?.cancel());
      client.close();
      if (!done.isCompleted) done.complete(result);
    }

    firstTokenTimer = Timer(const Duration(seconds: 35), () {
      if (!gotContent) settle(_CoachStreamResult.failed);
    });

    http.StreamedResponse res;
    try {
      res = await client.send(request).timeout(const Duration(seconds: 35));
    } catch (_) {
      client.close();
      return _CoachStreamResult.failed;
    }

    if (res.statusCode != 200) {
      client.close();
      return _CoachStreamResult.failed;
    }

    void handleLine(String rawLine) {
      final line = rawLine.trim();
      if (!line.startsWith('data:')) return;
      final payload = line.substring(5).trim();
      if (payload.isEmpty) return;
      if (payload == '[DONE]') {
        settle(gotContent ? _CoachStreamResult.completed : _CoachStreamResult.failed);
        return;
      }
      Object? decoded;
      try {
        decoded = jsonDecode(payload);
      } catch (_) {
        return;
      }
      if (decoded is! Map<String, dynamic>) return;
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty) return;
      final delta = (choices.first as Map)['delta'];
      if (delta is! Map) return;
      final piece = (delta['content'] ?? '').toString();
      if (piece.isEmpty) return;
      gotContent = true;
      firstTokenTimer?.cancel();
      sink.write(piece);
      onUpdate(sink.toString());
    }

    sub = res.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          handleLine,
          onError: (Object _) => settle(
              gotContent ? _CoachStreamResult.partial : _CoachStreamResult.failed),
          onDone: () => settle(
              gotContent ? _CoachStreamResult.partial : _CoachStreamResult.failed),
          cancelOnError: true,
        );

    return done.future;
  }

  void _onStreamChunk(String liveText) {
    if (!mounted) return;
    setState(() => _streamBuffer = liveText);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.maxScrollExtent - position.pixels <= 160) {
        position.jumpTo(position.maxScrollExtent);
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Data helpers
  // ---------------------------------------------------------------------------

  /// Highest-priority, most-urgent pending task (High > Medium > Low, then soonest deadline).
  TaskModel? _topPriorityPendingTask(AppState appState) {
    final pending = appState.pendingTasks;
    if (pending.isEmpty) return null;
    const order = {'High': 0, 'Medium': 1, 'Low': 2};
    pending.sort((a, b) {
      final pa = order[a.priority] ?? 1;
      final pb = order[b.priority] ?? 1;
      if (pa != pb) return pa.compareTo(pb);
      final da = a.deadline ?? DateTime(9999);
      final db = b.deadline ?? DateTime(9999);
      return da.compareTo(db);
    });
    return pending.first;
  }

  /// Active habit with the weakest streak (best candidate to call out).
  HabitModel? _weakestHabit(AppState appState) {
    final active = appState.habits.where((h) => h.isActive).toList();
    if (active.isEmpty) return null;
    active.sort((a, b) => a.currentStreak.compareTo(b.currentStreak));
    return active.first;
  }

  /// The life area that most needs attention, as a descriptive sentence.
  String _weakestArea(AppState appState) {
    final user = appState.currentUser;
    final activeHabits = appState.habits.where((h) => h.isActive).length;
    if (activeHabits > 0 && appState.habitCompletionRate < 0.5) {
      return "Your habit consistency is the weakest link at ${(appState.habitCompletionRate * 100).toStringAsFixed(0)}% done today";
    }
    if (appState.pendingTasks.length > 8) {
      return "Your task backlog is large with ${appState.pendingTasks.length} pending items";
    }
    if (appState.pendingTasks.isEmpty && appState.todayTasks.isEmpty) {
      return "You haven't queued up any tasks yet, so nothing is pulling you forward";
    }
    if ((user?.currentStreak ?? 0) == 0) {
      return "You don't have an active daily streak yet";
    }
    return "You're fairly balanced across your tracked areas";
  }

  /// Pick a varied phrasing deterministically from available data.
  String _v(List<String> options, int seed) => options[seed.abs() % options.length];

  String _firstName(AppState appState) {
    final n = appState.currentUser?.name ?? '';
    if (n.trim().isEmpty) return 'there';
    return n.trim().split(RegExp(r'\s+')).first;
  }

  // ---------------------------------------------------------------------------
  // Response generation. Every branch is built from the user's real data.
  // ---------------------------------------------------------------------------

  String _localResponse(String input, AppState appState) {
    final lower = input.toLowerCase().trim();
    final name = _firstName(appState);
    final user = appState.currentUser;

    final pendingTasks = appState.pendingTasks;
    final todayTasks = appState.todayTasks;
    final todayCompleted = appState.todayCompletedCount;
    final activeHabits = appState.habits.where((h) => h.isActive).toList();
    final habitsDone = appState.activeHabitsCompletedToday;
    final habitRate = (appState.habitCompletionRate * 100).toStringAsFixed(0);
    final streak = user?.currentStreak ?? 0;
    final level = user?.level ?? 1;
    final dailyScore = appState.dailyScore;

    final topTask = _topPriorityPendingTask(appState);
    final weakHabit = _weakestHabit(appState);
    final weakest = _weakestArea(appState);
    final seed = (pendingTasks.length + habitsDone + streak + todayCompleted) + input.hashCode;

    // MAKE ME A PLAN
    if (lower.contains('make me a plan') || lower == 'plan') {
      final facts = CoachBrain.build(appState);
      final highTask = appState.pendingTasks.where((t) => t.priority == 'High').toList();
      final line1 = highTask.isNotEmpty
          ? highTask.first.title
          : 'Add one quest in Journey';

      String line2 = 'Start a program in Journey';
      final progs = facts['activePrograms'] as List<Map<String, dynamic>>;
      if (progs.isNotEmpty) {
        final p = progs.first;
        line2 = '${p['nextMission']} (${p['title']})';
      }

      final openHabits =
          appState.habits.where((h) => h.isActive && !h.isCompletedToday).toList();
      final line3 = openHabits.isNotEmpty
          ? openHabits.first.name
          : 'Create one habit in Journey';

      return 'Plan for today:\n'
          '1. $line1\n'
          '2. $line2\n'
          '3. $line3';
    }

    // ANALYZE MY WEEK / ANALYZE MY PROGRESS
    if (lower.contains('analyze my week') || lower.contains('analyze my progress')) {
      final facts = CoachBrain.build(appState);
      final cur = (facts['weekXp'] as num).toInt();
      final prev = (facts['prevWeekXp'] as num).toInt();
      final delta = (facts['xpDeltaPct'] as num).toInt();
      final questsDone = (facts['questsDone7d'] as num).toInt();
      final overdue = (facts['overdueCount'] as num).toInt();
      final streakF = (facts['streak'] as num).toInt();
      final st = facts['screenTime'] as Map<String, dynamic>;
      final daysLogged = (st['daysLogged'] as num).toInt();

      if (cur == 0 && prev == 0 && questsDone == 0 && streakF == 0) {
        return 'Not enough data yet. Complete a few quests this week.';
      }

      final xpLine = prev > 0
          ? 'XP this week: $cur (${delta >= 0 ? '+' : ''}$delta% vs last week)'
          : 'XP this week: $cur';
      final lines = <String>[
        xpLine,
        'Quests completed in 7 days: $questsDone',
      ];
      if ((facts['habitCount'] as num).toInt() > 0) {
        lines.add(
            'Habit completion today: ${((facts['habitRate'] as num).toDouble() * 100).toStringAsFixed(0)}%');
      }
      if (overdue > 0) lines.add('Overdue quests: $overdue');
      if (daysLogged >= 3) {
        lines.add(
            'Avg screen time: social ${(st['avgSocial'] as num).toInt()} min vs focus ${(st['avgFocus'] as num).toInt()} min per day');
      }
      lines.add('Next move: ${CoachBrain.topRecommendation(facts)}');
      return lines.join('\n');
    }

    // HELP ME IMPROVE
    if (lower.contains('help me improve')) {
      const areaPrograms = <String, String>{
        'Academics': 'Academic Comeback',
        'Digital Control': 'Digital Reset',
        'Sleep': 'Fix Your Sleep',
        'Confidence': 'Confidence Builder',
        'Fitness': 'Beginner Fitness',
        'Style': 'Personal Style',
        'Social Skills': 'Social Confidence',
        'Discipline': 'Discipline Core',
        'Productivity': 'Productivity System',
        'Money': 'Money Basics',
        'Knowledge': 'Read More',
        'Personal Growth': 'Know Yourself',
        'Grooming': 'Better Grooming',
        'Skincare': 'Skincare Basics',
      };
      final facts = CoachBrain.build(appState);
      final weakAttr = facts['attrWeakest'] as Map<String, dynamic>;
      final weakLabel = weakAttr['label'] as String;
      final area = weakLabel.isNotEmpty ? weakLabel : kFocusAreas.first;
      final title = areaPrograms[area] ?? 'Know Yourself';
      return 'Recommended\n$title\nReason: $area has the least activity.';
    }

    // REALITY CHECK
    if (lower.contains('reality check') || lower.contains('reality')) {
      final facts = CoachBrain.build(appState);
      final streakF = (facts['streak'] as num).toInt();
      final habitCountF = (facts['habitCount'] as num).toInt();
      final habitRateF = (facts['habitRate'] as num).toDouble();
      final habitPctF = (habitRateF * 100).toStringAsFixed(0);
      final overdueF = (facts['overdueCount'] as num).toInt();
      final weekXpF = (facts['weekXp'] as num).toInt();

      final wellDone = <String>[];
      final notWorking = <String>[];

      if (streakF > 0) wellDone.add('Holding a $streakF-day streak');
      if (habitCountF > 0 && habitRateF >= 0.8) {
        wellDone.add('Habits at $habitPctF% done today');
      }
      if (weekXpF > 0) wellDone.add('$weekXpF XP earned in the last 7 days');

      if (overdueF > 0) {
        notWorking.add('$overdueF quest${overdueF == 1 ? '' : 's'} overdue');
      }
      if (habitCountF > 0 && habitRateF < 0.5) {
        notWorking.add('Only $habitPctF% of habits done today');
      }

      final buf = StringBuffer();
      buf.writeln(_v([
        'Here is the honest picture:',
        'What your data shows:',
        'The current state:',
      ], seed));
      if (wellDone.isNotEmpty) {
        buf.writeln('Working: ${wellDone.join(', and ')}.');
      }
      if (notWorking.isNotEmpty) {
        buf.writeln('Slipping: ${notWorking.join(', and ')}.');
      }
      buf.writeln('Biggest bottleneck: ${CoachBrain.topRecommendation(facts)}');
      buf.write(
          'Next step: start with that first move within the hour, before motivation fades.');
      return buf.toString().trim();
    }

    // WHY AM I FAILING
    if (lower.contains('why am i failing') || lower.contains('why failing') || lower.contains('failing')) {
      final lowHabitRate = appState.habitCompletionRate < 0.5;
      final highPostponed = appState.tasks.where((t) => t.state == 'Postponed').length > 3;
      final noPlan = todayTasks.isEmpty;

      String problem;
      String cause;
      String fix;

      if (lowHabitRate) {
        problem = 'Your habits just aren\'t landing consistently right now.';
        cause = 'Only ${(appState.habitCompletionRate * 100).toStringAsFixed(0)}% of your ${activeHabits.length} active habits are done today.';
        fix = 'Cut back to your 3 most important habits and do them at the same time each day. Master those before adding anything else.';
      } else if (highPostponed) {
        final count = appState.tasks.where((t) => t.state == 'Postponed').length;
        problem = 'You keep deferring the harder tasks.';
        cause = 'You have $count postponed tasks, and they are usually the bigger, vaguer ones.';
        fix = 'Split the first postponed task into three tiny steps and ship the smallest one today.';
      } else if (noPlan) {
        problem = 'You are moving without a clear plan.';
        cause = 'No tasks are scheduled for today, so your effort has no direction to follow.';
        fix = 'Spend two minutes tonight picking your top three outcomes for tomorrow and add them as tasks.';
      } else {
        problem = 'You are consistent, but you have stopped growing.';
        cause = 'Your numbers are steady, yet there is little new challenge in your routine.';
        fix = 'Raise the difficulty on one habit, or add a stretch task this week.';
      }

      String likelyCause = 'Overcommitment or poor scheduling';
      if (highPostponed) likelyCause = 'Avoiding tasks that feel unclear or too big';
      else if (!lowHabitRate && !highPostponed) likelyCause = 'Not reflecting and not adding new challenge';

      return '${_v(['Straight talk,', 'Honestly,', 'Let\'s figure this out:'], seed)} $problem\n\n'
          'Here is the evidence: $cause\n\n'
          'The likely cause is $likelyCause.\n\n'
          'So the change I\'d make is this: $fix';
    }

    // GREETING / WHAT SHOULD I DO / MOTIVATION / LOST, prioritized and specific
    final wantsDirection = lower == 'hi' || lower == 'hello' || lower == 'hey' || lower == 'yo' || lower == 'sup' ||
        lower.contains('what should i do') || lower.contains('what to do') || lower.contains('help me') ||
        lower.contains('bored') || lower.contains('lost') || lower.contains('suggest') ||
        lower.contains('motivat') || lower.contains('inspire') || lower.contains('struggling') ||
        lower.contains('hard') || lower.contains('giving up');

    if (wantsDirection) {
      // Build a concrete, prioritized plan from real data.
      final steps = <String>[];
      if (topTask != null) {
        steps.add('Start with "${topTask.title}", since it is your ${topTask.priority.toLowerCase()} priority task'
            '${topTask.isOverdue ? ' and it is overdue' : (topTask.deadline != null ? ' (due ${_shortDate(topTask.deadline!)})' : '')}');
      }
      if (weakHabit != null && habitsDone < activeHabits.length) {
        steps.add('Then do "${weakHabit.name}", your weakest habit with a ${weakHabit.currentStreak}-day streak, so you protect that consistency');
      } else if (habitsDone < activeHabits.length && activeHabits.isNotEmpty) {
        steps.add('Get your habits back on track by finishing $habitsDone of your ${activeHabits.length} today ($habitRate% done)');
      }
      steps.add('Finally, review tomorrow\'s top task tonight so you start the day with direction');

      final opener = _v([
        '$name, here is where I would focus:',
        'Based on your data, start here:',
        '$name, this is what I would do next:',
      ], seed);

      if (steps.isEmpty) {
        return '$opener\n\n'
            'You are clear on tasks and habits right now, with a score of ${dailyScore.toStringAsFixed(0)}%, '
            'level $level, and a ${streak}-day streak. To keep that going, plan your top three tasks for tomorrow, '
            'check off any habit you have not done yet, and run a Focus session for some deep work.';
      }

      final body = steps.map((s) => '${s[0].toUpperCase()}${s.substring(1)}.').join(' ');
      final weakLine = '\n\nYour soft spot right now is $weakest.';
      final close = _v([
        '\n\nDo the first one within the hour.',
        '\n\nSmall, specific actions beat big intentions. Start with the first.',
        '\n\nFinish the first item, then move down the list.',
      ], seed + 1);
      return '$opener\n\n$body$weakLine$close';
    }

    // TASK-RELATED
    if (lower.contains('task') || lower.contains('priorit')) {
      if (topTask != null) {
        final due = topTask.deadline != null ? ' (due ${_shortDate(topTask.deadline!)})' : '';
        final overdue = topTask.isOverdue ? ' It is already overdue, so this is your number one right now.' : '';
        return 'Of your ${pendingTasks.length} pending tasks, the one that matters most is '
            '"${topTask.title}", a ${topTask.priority} priority task$due.$overdue\n\n'
            'You have finished $todayCompleted of the ${todayTasks.length} tasks dated for today '
            '(${((appState.dailyProgress) * 100).toStringAsFixed(0)}% of today\'s load). '
            'Clear the top task first, then move to the next highest priority.';
      }
      if (todayCompleted == todayTasks.length && todayTasks.isNotEmpty) {
        return 'Every one of your ${todayTasks.length} tasks for today is done. '
            'You have ${pendingTasks.length} tasks lined up for other days. '
            'You can rest, or pull one forward to get ahead.';
      }
      if (todayTasks.isEmpty) {
        return 'No tasks are dated for today. Add 2 or 3 small ones for tomorrow so you wake up with a plan. '
            'Right now you have ${pendingTasks.length} open tasks in total.';
      }
      return 'You have done $todayCompleted of the ${todayTasks.length} tasks scheduled today. '
          '${todayCompleted < todayTasks.length ? '${todayTasks.length - todayCompleted} still to go, so start with the highest priority.' : 'All clear for today.'}';
    }

    // HABIT-RELATED
    if (lower.contains('habit') || lower.contains('streak') || lower.contains('routine')) {
      if (activeHabits.isEmpty) {
        return 'You don\'t have any active habits yet. A few that tend to stick are '
            'a five minute morning routine like hydrating and stretching, '
            'twenty minutes of reading, or a three times a week workout. '
            'Start with just one of those, because mastering one habit beats spreading yourself thin.';
      }
      if (weakHabit != null && weakHabit.currentStreak == 0) {
        return 'Your habit completion today is $habitRate% ($habitsDone of ${activeHabits.length}). '
            'The habit most at risk is "${weakHabit.name}", and it has a 0-day streak right now. '
            'Do it today so it doesn\'t slip any further. ${streak > 0 ? 'Your $streak-day overall streak is worth protecting too.' : ''}';
      }
      if (streak >= 7) {
        return 'Your streak is $streak days, $name. '
            'Today you have done $habitsDone of your ${activeHabits.length} habits ($habitRate%). '
            '${habitsDone == activeHabits.length ? 'All habits are checked off.' : '"${weakHabit?.name ?? 'a habit'}" is the only one left. Close it out today to keep the streak.'}';
      }
      return 'You are on a $streak-day streak. Habit completion today is $habitRate% '
          '($habitsDone of ${activeHabits.length}). '
          '${weakHabit != null ? 'Your weakest is "${weakHabit.name}" with a ${weakHabit.currentStreak}-day streak, so give it some attention.' : 'Keep the chain alive by never skipping twice in a row.'}';
    }

    // PRODUCTIVITY / FOCUS
    if (lower.contains('productiv') || lower.contains('focus') || lower.contains('energy') || lower.contains('work')) {
      final wake = user?.wakeUpTime ?? '07:00';
      final sleep = user?.sleepTime ?? '23:00';
      return 'Your usual rhythm is waking at $wake and sleeping at $sleep. '
          'Right now your daily score is ${dailyScore.toStringAsFixed(0)}%, '
          'you have done $todayCompleted of your ${todayTasks.length} tasks today, '
          'and your habits are at $habitRate%.\n\n'
          'Here is a simple focus plan: do your hardest task in the first two hours after you wake up ($wake), '
          'then run a Focus session. Try to reset every 90 minutes so you don\'t burn out.';
    }

    // SLEEP
    if (lower.contains('sleep') || lower.contains('tired') || lower.contains('rest')) {
      final wake = user?.wakeUpTime ?? '07:00';
      final sleep = user?.sleepTime ?? '23:00';
      return 'Your schedule: sleep $sleep, wake $wake. '
            'Adults need 7 to 9 consistent hours. '
            'Keep the same $sleep/$wake window daily and drop screens 30 minutes before $sleep.';
    }

    // EXERCISE
    if (lower.contains('exercise') || lower.contains('workout') || lower.contains('fitness') || lower.contains('gym')) {
      final workoutHabits = appState.habits.where((h) => h.isActive &&
          (h.name.toLowerCase().contains('workout') || h.name.toLowerCase().contains('exercise') ||
              h.name.toLowerCase().contains('gym') || h.category.toLowerCase().contains('fitness'))).toList();
      if (workoutHabits.isNotEmpty) {
        final wh = workoutHabits.first;
        return 'Your fitness habit "${wh.name}" has a ${wh.currentStreak}-day streak and '
            '${wh.totalCompletions} total completions. '
            '${wh.currentStreak >= 3 ? 'That is consistent. Keep the schedule.' : 'It needs steadier repetition, so anchor it to a routine you already have.'}';
      }
      return 'No workout habit yet. '
          'Add a three times a week, twenty minute session to get started.';
    }

    // REFLECTION / REVIEW
    if (lower.contains('reflect') || lower.contains('review') || lower.contains('gratitude') || lower.contains('write')) {
      final habitsLeft = activeHabits.length - habitsDone;
      if (habitsLeft > 0) {
        return 'You still have $habitsLeft ${habitsLeft == 1 ? 'habit' : 'habits'} to check off today. '
            'Finish ${habitsLeft == 1 ? 'it' : 'one'} now, then take two minutes to note what went well, '
            'what you learned, and one thing to change.';
      }
      return 'All $habitsDone habits are done today, $name. '
            'Close the day by reviewing tomorrow\'s top task and noting one thing you learned. '
            'Regular review shows patterns earlier.';
    }

    // STATUS / PROGRESS / LEVEL
    if (lower.contains('score') || lower.contains('progress') || lower.contains('how am i') || lower.contains('status') || lower.contains('level')) {
      final facts = CoachBrain.build(appState);
      final streakF = (facts['streak'] as num).toInt();
      final weekXpF = (facts['weekXp'] as num).toInt();
      final prevF = (facts['prevWeekXp'] as num).toInt();
      final deltaF = (facts['xpDeltaPct'] as num).toInt();
      final rank = facts['rankLabel'] as String;
      final nextRank = facts['nextRankName'] as String;
      final toNext = (facts['levelsToNext'] as num).toInt();
      final habitRateF = (facts['habitRate'] as num).toDouble();
      final habitPctF = (habitRateF * 100).toStringAsFixed(0);
      final quests7 = (facts['questsDone7d'] as num).toInt();
      final overdueF = (facts['overdueCount'] as num).toInt();
      final doneProgs = (facts['completedProgramsCount'] as num).toInt();

      final mood = weekXpF > 0 && habitRateF >= 0.5
          ? 'Strong pace. Protect the routine.'
          : 'Pick the single highest impact item and do it now.';
      final rankLine = nextRank.isNotEmpty
          ? 'You are ranked $rank, $toNext levels from $nextRank'
          : 'You are ranked $rank, the top league';
      final xpPart = prevF > 0 ? ' (${deltaF >= 0 ? '+' : ''}$deltaF% vs last week)' : '';
      return 'Here is where you stand, $name. '
          '$rankLine. '
          'This week you earned $weekXpF XP$xpPart. '
          'Streak: $streakF days. '
          'Quests done in 7 days: $quests7. '
          'Habits today: $habitPctF%. '
          'Programs completed: $doneProgs.'
          '${overdueF > 0 ? ' Overdue quests: $overdueF.' : ''}\n\n$mood';
    }

    // ADVICE / TIPS
    if (lower.contains('advice') || lower.contains('tip') || lower.contains('recommend')) {
      if (appState.habitCompletionRate < 0.5 && activeHabits.isNotEmpty) {
        return 'Your habit rate is $habitRate% today, so fix that first. '
            'Do your easiest habit first thing in the morning, set a reminder for each one, '
            'and watch the streak counter. When habits hold, the rest follows.';
      }
      final scoreLine = dailyScore >= 70 ? 'hold that line' : 'push toward 70%';
      final streakLine = streak > 0 ? 'guard your $streak-day streak' : 'start a streak with one habit today';
      final reviewLine = habitsDone < activeHabits.length
          ? 'finish the ${activeHabits.length - habitsDone} habits you have left today'
          : 'review tomorrow\'s top task tonight';
      return 'The best moves for you right now: bring your daily score (currently ${dailyScore.toStringAsFixed(0)}%) up by choosing to $scoreLine, '
          'then $streakLine, and finally $reviewLine. '
          'Small steady steps add up.';
    }

    // WHO
    if (lower.contains('who') || lower.contains('what are you')) {
      return 'I am your Coach, built right into the app. I read your real tasks, habits, and streaks '
          'so the advice I give fits you instead of being generic tips.\n\n'
          'You can ask me about what to do next, your habit streaks, sleep, focus, or your progress.';
    }

    // DEFAULT, still data-driven, never a canned static line
    final factsDefault = CoachBrain.build(appState);
    final weakAttrD = factsDefault['attrWeakest'] as Map<String, dynamic>;
    final weakLabelD = weakAttrD['label'] as String;
    final streakD = (factsDefault['streak'] as num).toInt();
    final weekXpD = (factsDefault['weekXp'] as num).toInt();
    final rankD = factsDefault['rankLabel'] as String;
    final hint = _v([
      'Ask me about tasks, habits, focus, sleep, or your progress.',
      'Try "what should I do" or "reality check" for something specific.',
      'Tell me about a habit or task and I\'ll get precise.',
    ], seed);
    return 'Looking at your data, $name: ranked $rankD, $weekXpD XP this week, $streakD-day streak.'
        '${weakLabelD.isNotEmpty ? '\n\nLeast active tracked attribute right now: $weakLabelD.' : ''}\n\n'
        '${CoachBrain.topRecommendation(factsDefault)}\n\n$hint';
  }

  String _shortDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[d.month - 1]} ${d.day}';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showHistory,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _maybeSave();
          return;
        }
        setState(() => _showHistory = false);
      },
      child: Scaffold(
      backgroundColor: AppThemeColors.background(context),
      appBar: AppBar(
        backgroundColor: AppThemeColors.background(context),
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            if (_showHistory) {
              setState(() => _showHistory = false);
              return;
            }
            _maybeSave();
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppThemeColors.text(context)),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.support_agent_rounded, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_showHistory ? 'History' : 'Coach',
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),
                  if (!_showHistory)
                    Text(_localTitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 13, color: AppThemeColors.textTertiary(context))),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!_showHistory) ...[
            IconButton(
              tooltip: 'New chat',
              onPressed: _startNewConversation,
              icon: Icon(Icons.add_comment_rounded, color: AppThemeColors.textSecondary(context)),
            ),
            IconButton(
              onPressed: () => setState(() => _showHistory = true),
              icon: Icon(Icons.history_rounded, color: AppThemeColors.textSecondary(context)),
            ),
          ],
          if (_showHistory)
            IconButton(
              onPressed: _startNewConversation,
              icon: Icon(Icons.add_comment_rounded, color: AppThemeColors.textSecondary(context)),
            ),
        ],
      ),
      body: _showHistory ? _buildHistoryView() : _buildChatView(),
      ),
    );
  }

  Widget _buildHistoryView() {
    final appState = context.read<AppState>();
    final conversations = appState.aiConversations;
    final savedData = appState.savedConversations;
    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 60, color: AppColors.primary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('No conversations yet', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),
            const SizedBox(height: 8),
            Text('Start a chat and it will appear here', style: GoogleFonts.poppins(fontSize: 14, color: AppThemeColors.textSecondary(context))),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppLayout.pagePadding,
      itemCount: conversations.length,
      itemBuilder: (context, index) {
        final conv = conversations[index];
        final messages = index < savedData.length ? savedData[index] : [];
        final lastMsg = messages.isNotEmpty ? messages.last : {'message': ''};

        return Column(
          key: Key('conv_row_$index'),
          children: [
            Dismissible(
          key: Key('conv_$index'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          onDismissed: (_) => appState.deleteAiConversation(index),
          child: GestureDetector(
            onTap: () => _loadConversation(index),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.support_agent_rounded, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(conv['title'] ?? 'Conversation',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),
                        const SizedBox(height: 4),
                        Text(lastMsg['message'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(fontSize: 12, color: AppThemeColors.textSecondary(context))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),
          const AppDivider(),
        ],
      );
      },
    );
  }

  Widget _buildChatView() {
    final appState = context.read<AppState>();
    final showChips = !_isTyping && _localMessages.length <= 1;
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(
                horizontal: AppLayout.pageHorizontal, vertical: 16),
            itemCount: _localMessages.length + (_isTyping ? 1 : 0),
            separatorBuilder: (context, index) =>
                _daySeparatorAfter(index) ?? const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == _localMessages.length) {
                if (_streamBuffer.isEmpty) return _buildTypingIndicator();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: AssistantBlock(text: _streamBuffer, showAvatar: true),
                );
              }
              final msg = _localMessages[index];
              final isAssistant = msg['role'] == 'ai';
              final afterAssistant =
                  index > 0 && _localMessages[index - 1]['role'] == 'ai';
              return isAssistant
                  ? AssistantBlock(
                      text: msg['message'] ?? '',
                      showAvatar: !afterAssistant,
                    )
                  : UserBubble(text: msg['message'] ?? '');
            },
          ),
        ),
        if (showChips) _buildQuickChips(appState),
        _buildInputBar(),
      ],
    );
  }

  Widget? _daySeparatorAfter(int index) {
    final next = index + 1;
    if (index < 0 || next >= _localMessages.length) return null;
    final prev = DateTime.tryParse(_localMessages[index]['t'] ?? '');
    final curr = DateTime.tryParse(_localMessages[next]['t'] ?? '');
    if (prev == null || curr == null || _sameDay(prev, curr)) return null;
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppThemeColors.surface(context),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          _dayLabel(curr),
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
            color: AppThemeColors.textTertiary(context),
          ),
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(d.year, d.month, d.day))
        .inDays;
    if (diff <= 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return DateFormat('MMM d').format(d).toUpperCase();
  }

  Widget _buildQuickChips(AppState appState) {
    final facts = CoachBrain.build(appState);
    final chips = <String>[
      if (facts['examsSoon'] != null) 'Plan my revision',
      if ((facts['overdueCount'] as num).toInt() > 0) 'Clear my backlog',
      if ((facts['habitRate'] as num).toDouble() < 0.5) 'Fix my routines',
      'How am I doing?',
      'Make me a plan',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppLayout.pageHorizontal, 4, AppLayout.pageHorizontal, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final chip in chips)
            InkWell(
              onTap: () => _sendText(chip),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                      color: AppThemeColors.border(context), width: 1),
                ),
                child: Text(
                  chip,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primary.withValues(alpha: .15),
            child: const Icon(
              Icons.shield_rounded,
              size: 15,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          const _ThinkingDots(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppLayout.pageHorizontal, vertical: 10),
        padding: const EdgeInsets.all(6),
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          color: AppThemeColors.surface(context),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(alpha: AppThemeColors.isDark(context) ? 0.3 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 5,
                style: GoogleFonts.poppins(color: AppThemeColors.text(context), fontSize: 14),
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Ask your coach',
                  hintStyle: GoogleFonts.poppins(color: AppThemeColors.textTertiary(context)),
                  filled: false,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                ),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 44,
              height: 44,
              child: FilledButton(
                onPressed: _isTyping ? null : _sendMessage,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                ),
                child: const Icon(Icons.arrow_upward_rounded, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoachAct {
  const _CoachAct(this.type, this.value);
  final String type;
  final String value;
}

class _ThinkingDots extends StatefulWidget {
  const _ThinkingDots();

  @override
  State<_ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<_ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final phase = _controller.value * 2 * math.pi - i * 0.9;
            final opacity = (0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase)))
                .clamp(0.0, 1.0);
            return Padding(
              padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}


