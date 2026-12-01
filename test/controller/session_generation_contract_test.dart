import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

// Executable contract fixture only. It does not instantiate UserController,
// access FlutterSecureStorage, or prove that the legacy controller implements
// these rules.
void main() {
  test('a read that finishes after logout cannot restore its user', () async {
    final credentials = _FakeCredentialStore(initialValue: 'account-a');
    final users = _FakeUserLookup();
    final session = _GenerationSafeSessionContract(credentials, users);
    final oldRead = session.readUser();

    await _until(() => users.pending.containsKey('account-a'));
    await session.logout();
    users.pending['account-a']!.complete('Account A');
    await oldRead;

    expect(session.currentUser, isNull);
    expect(credentials.value, isNull);
  });

  test(
    'a delayed credential snapshot after logout cannot restore a user',
    () async {
      final credentials = _FakeCredentialStore(initialValue: 'account-a');
      final users = _FakeUserLookup();
      final session = _GenerationSafeSessionContract(credentials, users);
      final oldRead = session.readUser();

      await _until(() => users.pending.containsKey('account-a'));
      final staleCredentialSnapshot = credentials.deferNextRead();
      users.pending['account-a']!.complete('Account A');
      await _until(() => credentials.deferredReadCount == 1);
      await session.logout();
      staleCredentialSnapshot.complete('account-a');
      await oldRead;

      expect(session.currentUser, isNull);
      expect(credentials.value, isNull);
    },
  );

  test('a read from account A cannot replace a later account B', () async {
    final credentials = _FakeCredentialStore(initialValue: 'account-a');
    final users = _FakeUserLookup();
    final session = _GenerationSafeSessionContract(credentials, users);
    final oldRead = session.readUser();

    await _until(() => users.pending.containsKey('account-a'));
    final loginB = session.login('account-b');
    await _until(() => users.pending.containsKey('account-b'));
    users.pending['account-b']!.complete('Account B');
    await loginB;

    users.pending['account-a']!.complete('Account A');
    await oldRead;

    expect(session.currentUser, 'Account B');
    expect(credentials.value, 'account-b');
  });

  test('an old read error cannot log out or erase account B', () async {
    final credentials = _FakeCredentialStore(initialValue: 'account-a');
    final users = _FakeUserLookup();
    final session = _GenerationSafeSessionContract(credentials, users);
    final oldRead = session.readUser();

    await _until(() => users.pending.containsKey('account-a'));
    final loginB = session.login('account-b');
    await _until(() => users.pending.containsKey('account-b'));
    users.pending['account-b']!.complete('Account B');
    await loginB;

    users.pending['account-a']!.completeError(
      StateError('fictional read error'),
    );
    await oldRead;

    expect(session.currentUser, 'Account B');
    expect(credentials.value, 'account-b');
    expect(credentials.deleteCount, 0);
  });

  test('a delayed credential recheck cannot log out a new account', () async {
    final credentials = _FakeCredentialStore(initialValue: 'account-a');
    final users = _FakeUserLookup();
    final session = _GenerationSafeSessionContract(credentials, users);
    final oldRead = session.readUser();

    await _until(() => users.pending.containsKey('account-a'));
    final staleCredentialSnapshot = credentials.deferNextRead();
    users.pending['account-a']!.completeError(
      StateError('fictional read error'),
    );
    await _until(() => credentials.deferredReadCount == 1);

    final loginB = session.login('account-b');
    await _until(() => users.pending.containsKey('account-b'));
    users.pending['account-b']!.complete('Account B');
    await loginB;

    staleCredentialSnapshot.complete('account-a');
    await oldRead;

    expect(session.currentUser, 'Account B');
    expect(credentials.value, 'account-b');
    expect(credentials.deleteCount, 0);
  });

  test('credential writes serialize and the newest login wins', () async {
    final credentials = _FakeCredentialStore(controlWrites: true);
    final users = _FakeUserLookup()..resolveImmediately = true;
    final session = _GenerationSafeSessionContract(credentials, users);

    final loginA = session.login('account-a');
    await _until(() => credentials.pendingWrites.containsKey('account-a'));
    final loginB = session.login('account-b');

    expect(credentials.writeCalls, ['account-a']);
    credentials.pendingWrites['account-a']!.complete();
    await _until(() => credentials.pendingWrites.containsKey('account-b'));
    expect(credentials.writeCalls, ['account-a', 'account-b']);

    credentials.pendingWrites['account-b']!.complete();
    await Future.wait([loginA, loginB]);

    expect(credentials.value, 'account-b');
    expect(session.currentUser, 'Account B');
    expect(users.calls, ['account-b']);
  });

  test('logout is ordered after an in-flight credential write', () async {
    final credentials = _FakeCredentialStore(controlWrites: true);
    final users = _FakeUserLookup()..resolveImmediately = true;
    final session = _GenerationSafeSessionContract(credentials, users);

    final loginA = session.login('account-a');
    await _until(() => credentials.pendingWrites.containsKey('account-a'));
    final logout = session.logout();

    expect(credentials.deleteCount, 0);
    credentials.pendingWrites['account-a']!.complete();
    await Future.wait([loginA, logout]);

    expect(credentials.value, isNull);
    expect(credentials.deleteCount, 1);
    expect(users.calls, isEmpty);
    expect(session.currentUser, isNull);
  });
}

Future<void> _until(bool Function() condition) async {
  for (var attempt = 0; attempt < 100 && !condition(); attempt++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(condition(), isTrue, reason: 'expected fake operation to start');
}

class _FakeCredentialStore {
  _FakeCredentialStore({String? initialValue, this.controlWrites = false})
    : value = initialValue;

  final bool controlWrites;
  final List<String> writeCalls = [];
  final Map<String, Completer<void>> pendingWrites = {};
  String? value;
  int deleteCount = 0;
  Completer<String?>? _nextRead;
  int deferredReadCount = 0;

  Completer<String?> deferNextRead() {
    final result = Completer<String?>();
    _nextRead = result;
    return result;
  }

  Future<void> write(String credentials) {
    writeCalls.add(credentials);
    if (!controlWrites) {
      value = credentials;
      return Future<void>.value();
    }
    final completion = Completer<void>();
    pendingWrites[credentials] = completion;
    return completion.future.then((_) => value = credentials);
  }

  Future<void> delete() async {
    deleteCount++;
    value = null;
  }

  Future<String?> read() {
    final deferred = _nextRead;
    if (deferred != null) {
      _nextRead = null;
      deferredReadCount++;
      return deferred.future;
    }
    return Future<String?>.value(value);
  }
}

class _FakeUserLookup {
  final Map<String, Completer<String>> pending = {};
  final List<String> calls = [];
  bool resolveImmediately = false;

  Future<String> resolve(String credentials) {
    calls.add(credentials);
    if (resolveImmediately) return Future.value(_displayName(credentials));
    final completion = Completer<String>();
    pending[credentials] = completion;
    return completion.future;
  }

  String _displayName(String credentials) => switch (credentials) {
    'account-a' => 'Account A',
    'account-b' => 'Account B',
    _ => 'Unknown account',
  };
}

/// Test-only reference protocol; production code does not use this class.
class _GenerationSafeSessionContract {
  _GenerationSafeSessionContract(this.credentials, this.users);

  final _FakeCredentialStore credentials;
  final _FakeUserLookup users;
  String? currentUser;
  int _generation = 0;
  Future<void> _writeTail = Future<void>.value();

  Future<void> login(String credential) async {
    final generation = ++_generation;
    await _serializeCredentialWrite(() => credentials.write(credential));
    if (generation != _generation) return;
    await _readUser(generation);
  }

  Future<void> logout() async {
    ++_generation;
    currentUser = null;
    await _serializeCredentialWrite(credentials.delete);
  }

  Future<void> readUser() => _readUser(_generation);

  Future<void> _readUser(int generation) async {
    final credential = await credentials.read();
    if (generation != _generation) return;
    if (credential == null) return;

    late final String resolvedUser;
    try {
      resolvedUser = await users.resolve(credential);
    } catch (_) {
      if (generation != _generation) return;
      final currentCredential = await credentials.read();
      if (generation != _generation || currentCredential != credential) return;
      await logout();
      return;
    }

    if (generation != _generation) return;
    final currentCredential = await credentials.read();
    if (generation != _generation || currentCredential != credential) return;
    currentUser = resolvedUser;
  }

  Future<void> _serializeCredentialWrite(Future<void> Function() write) {
    final operation = _writeTail.then((_) => write());
    _writeTail = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return operation;
  }
}
