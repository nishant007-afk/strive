import 'dart:async';
import 'dart:convert';
import 'dart:ui' show VoidCallback;

import 'sync_service.dart';

/// What an initial cloud pull should do with a remote payload.
enum PullDecision {
  /// No remote payload: keep local state untouched.
  nothing,

  /// Local data is blank/fresh: restore the remote snapshot.
  restoreRemote,

  /// Both sides have data: surface the conflict and let the user decide.
  conflict,
}

/// Owns cloud-sync scheduling and the initial-pull conflict policy for
/// AppState. Extracted from AppState so the debounce/push/pull logic can
/// be tested without the full state object; AppState delegates to it and
/// keeps its public API unchanged.
class SyncCoordinator {
  SyncCoordinator({
    required Future<String?> Function() tokenProvider,
    required String Function() snapshotBuilder,
    required int Function() currentRev,
    required void Function(int rev) onRevChanged,
    required bool Function() shouldPush,
  })  : _tokenProvider = tokenProvider,
        _snapshotBuilder = snapshotBuilder,
        _currentRev = currentRev,
        _onRevChanged = onRevChanged,
        _shouldPush = shouldPush;

  final Future<String?> Function() _tokenProvider;
  final String Function() _snapshotBuilder;
  final int Function() _currentRev;
  final void Function(int rev) _onRevChanged;
  final bool Function() _shouldPush;

  Timer? _timer;
  bool _pushing = false;

  bool get isPushing => _pushing;

  /// Debounces repeated state changes into a single push after 8s.
  void schedulePush() {
    if (!_shouldPush()) return;
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 8), pushNow);
  }

  void cancelPending() {
    _timer?.cancel();
  }

  Future<void> pushNow() async {
    if (_pushing) return;
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) return;
    _pushing = true;
    try {
      final newRev =
          await SyncService.push(token, _snapshotBuilder(), _currentRev() + 1);
      if (newRev > 0) _onRevChanged(newRev);
    } catch (_) {
      // Network failures are non-fatal; next change re-schedules a push.
    } finally {
      _pushing = false;
    }
  }

  /// Conflict policy for the initial pull (pure, unit-testable):
  /// server wins only when local data is fresh/absent. When both sides
  /// have data, revisions decide: equal revs are in sync, a higher local
  /// rev is ahead (push will follow), and only a higher server rev with
  /// divergent local data surfaces the conflict banner. Previously any
  /// launch with both sides populated showed the banner, even in sync.
  static PullDecision decidePull({
    required bool hasRemotePayload,
    required bool localIsBlank,
    int serverRev = 0,
    int localRev = 0,
  }) {
    if (!hasRemotePayload) return PullDecision.nothing;
    if (localIsBlank) return PullDecision.restoreRemote;
    if (serverRev <= localRev) return PullDecision.nothing;
    return PullDecision.conflict;
  }

  /// Pulls the remote snapshot once at session start.
  ///
  /// - [PullDecision.restoreRemote]: adopts the server revision, then
  ///   calls [restore].
  /// - [PullDecision.conflict]: calls [onConflict] and returns without
  ///   calling [onDone] (no auto-push while a conflict is pending).
  /// - Otherwise (including failures) calls [onDone].
  Future<void> initialPull(
    String token, {
    required bool localIsBlank,
    required Future<void> Function(Map<String, dynamic> snap) restore,
    required void Function(Map<String, dynamic> remote, int serverRev) onConflict,
    required VoidCallback onDone,
  }) async {
    try {
      final remote = await SyncService.pull(token);
      if (remote != null && remote['empty'] != true) {
        final serverRev =
            remote['rev'] is num ? (remote['rev'] as num).toInt() : 0;
        var payload = remote['data'];
        if (payload is String && payload.isNotEmpty) {
          try {
            final decoded = jsonDecode(payload);
            if (decoded is Map) payload = decoded;
          } catch (_) {}
        }
        final hasPayload = payload is Map && payload.isNotEmpty;
        switch (decidePull(
          hasRemotePayload: hasPayload,
          localIsBlank: localIsBlank,
          serverRev: serverRev,
          localRev: _currentRev(),
        )) {
          case PullDecision.conflict:
            // Same content with rev drift (duplicate pushes) is not a
            // real conflict: silently adopt the server revision.
            final remoteStr =
                payload is String ? payload : jsonEncode(payload);
            if (remoteStr == _snapshotBuilder()) {
              _onRevChanged(serverRev);
              break;
            }
            onConflict(remote, serverRev);
            return;
          case PullDecision.restoreRemote:
            _onRevChanged(serverRev);
            await restore(Map<String, dynamic>.from(payload as Map));
            break;
          case PullDecision.nothing:
            break;
        }
      }
    } catch (_) {}
    onDone();
  }
}
