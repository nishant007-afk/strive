import 'package:flutter_test/flutter_test.dart';
import 'package:strive/core/services/sync_coordinator.dart';

void main() {
  group('SyncCoordinator.decidePull', () {
    test('no remote payload keeps local state', () {
      expect(
        SyncCoordinator.decidePull(hasRemotePayload: false, localIsBlank: true),
        PullDecision.nothing,
      );
      expect(
        SyncCoordinator.decidePull(hasRemotePayload: false, localIsBlank: false),
        PullDecision.nothing,
      );
    });

    test('blank local state restores the remote snapshot', () {
      expect(
        SyncCoordinator.decidePull(hasRemotePayload: true, localIsBlank: true),
        PullDecision.restoreRemote,
      );
    });

    test('existing local data defers to the user (conflict)', () {
      expect(
        SyncCoordinator.decidePull(
            hasRemotePayload: true,
            localIsBlank: false,
            serverRev: 5,
            localRev: 3),
        PullDecision.conflict,
      );
    });

    test('equal revisions are in sync (no banner)', () {
      expect(
        SyncCoordinator.decidePull(
            hasRemotePayload: true,
            localIsBlank: false,
            serverRev: 4,
            localRev: 4),
        PullDecision.nothing,
      );
    });

    test('local revision ahead keeps local state (no banner)', () {
      expect(
        SyncCoordinator.decidePull(
            hasRemotePayload: true,
            localIsBlank: false,
            serverRev: 2,
            localRev: 7),
        PullDecision.nothing,
      );
    });
  });

  test('pushNow is a no-op without a token', () async {
    var pushed = false;
    final coordinator = SyncCoordinator(
      tokenProvider: () async => null,
      snapshotBuilder: () {
        pushed = true;
        return '{}';
      },
      currentRev: () => 0,
      onRevChanged: (_) {},
      shouldPush: () => true,
    );
    await coordinator.pushNow();
    expect(pushed, isFalse);
    expect(coordinator.isPushing, isFalse);
  });

  test('schedulePush does nothing when shouldPush is false', () async {
    final coordinator = SyncCoordinator(
      tokenProvider: () async => 'tok',
      snapshotBuilder: () => '{}',
      currentRev: () => 0,
      onRevChanged: (_) {},
      shouldPush: () => false,
    );
    coordinator.schedulePush();
    coordinator.cancelPending();
    expect(coordinator.isPushing, isFalse);
  });
}
