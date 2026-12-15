import 'dart:convert';

import 'package:intl/intl.dart';

import '../../core/utils/coach_brain.dart';
import '../../data/providers/app_state.dart';

/// Builds the AI coach's system prompt and message list from live app
/// state. Extracted from AiCoachScreen so prompt/context assembly can
/// evolve (and be tested) independently of streaming/UI.
class CoachContextBuilder {
  CoachContextBuilder._();

  /// System prompt with today's date and the user's live facts JSON.
  static String buildSystemPrompt(AppState appState, String input) {
    final now = DateTime.now();
    return 'Today is ${DateFormat('MMMM d, yyyy').format(now)}. '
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
  }

  /// Assembles [system, ...recent prior turns, current user input].
  /// [prior] is the full local message list including the in-flight user
  /// turn at the end; the last 6 completed turns are kept as context.
  static List<Map<String, dynamic>> buildMessages({
    required String systemPrompt,
    required List<Map<String, String>> prior,
    required String input,
  }) {
    final history = prior.length > 1
        ? prior.sublist(0, prior.length - 1)
        : <Map<String, String>>[];
    final tail = history.length > 6
        ? history.sublist(history.length - 6)
        : history;
    return <Map<String, dynamic>>[
      {'role': 'system', 'content': systemPrompt},
      for (final m in tail)
        {
          'role': m['role'] == 'ai' ? 'assistant' : 'user',
          'content': m['message'] ?? '',
        },
      {'role': 'user', 'content': input},
    ];
  }
}
