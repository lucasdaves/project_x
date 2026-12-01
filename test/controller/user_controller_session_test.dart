import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/controller/user_controller.dart';
import 'package:project_x/services/database/model/user_model.dart';

void main() {
  late _FakeCredentials credentials;
  late _FakeQueries queries;
  late _FakeSystemEffects effects;
  late UserController controller;

  setUp(() {
    credentials = _FakeCredentials();
    queries = _FakeQueries();
    effects = _FakeSystemEffects();
    controller = UserController.withDependencies(
      credentials: credentials,
      userQueries: queries,
      systemEffects: effects,
    );
  });

  tearDown(() async => controller.dispose());

  test(
    'a pending database result cannot restore a session after logout',
    () async {
      credentials.value = 'alice,secret';
      final read = controller.readUser();
      await _until(() => queries.pending.containsKey('alice'));

      await controller.setLogout();
      queries.pending['alice']!.complete([_userRow(1, 'alice')]);

      expect(await read, isFalse);
      expect(controller.stream.valueOrNull?.user, isNull);
      expect(credentials.value, isNull);
      expect(effects.readCalls, 0);
    },
  );

  test('a late result from account A cannot replace account B', () async {
    credentials.value = 'alice,old';
    final readA = controller.readUser();
    await _until(() => queries.pending.containsKey('alice'));

    queries.immediate = true;
    final loginB = controller.setLogin(login: 'bob', password: 'new');
    expect(await loginB, isTrue);
    queries.pending['alice']!.complete([_userRow(1, 'alice')]);

    expect(await readA, isFalse);
    expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
    expect(credentials.value, 'bob,new');
  });

  test('a late error from A cannot clear credentials for account B', () async {
    credentials.value = 'alice,old';
    final readA = controller.readUser();
    await _until(() => queries.pending.containsKey('alice'));

    queries.immediate = true;
    expect(await controller.setLogin(login: 'bob', password: 'new'), isTrue);
    queries.pending['alice']!.completeError(
      StateError('fictional query error'),
    );

    expect(await readA, isFalse);
    expect(credentials.value, 'bob,new');
    expect(credentials.deleteCalls, 0);
    expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
  });

  test('credential writes serialize login and logout in call order', () async {
    credentials.blockWrites = true;
    queries.immediate = true;
    final login = controller.setLogin(login: 'alice', password: 'secret');
    await _until(() => credentials.pendingWrites.containsKey('alice,secret'));
    final logout = controller.setLogout();

    expect(credentials.writeCalls, ['alice,secret']);
    expect(credentials.deleteCalls, 0);
    credentials.pendingWrites['alice,secret']!.complete();
    await Future.wait([login, logout]);

    expect(credentials.value, isNull);
    expect(credentials.deleteCalls, 1);
    expect(controller.stream.valueOrNull?.user, isNull);
    expect(queries.calls, isEmpty);
  });

  test(
    'concurrent login writes preserve the newest requested account',
    () async {
      credentials.blockWrites = true;
      queries.immediate = true;
      final loginA = controller.setLogin(login: 'alice', password: 'old');
      await _until(() => credentials.pendingWrites.containsKey('alice,old'));
      final loginB = controller.setLogin(login: 'bob', password: 'new');

      expect(credentials.writeCalls, ['alice,old']);
      credentials.pendingWrites['alice,old']!.complete();
      await _until(() => credentials.pendingWrites.containsKey('bob,new'));
      expect(credentials.writeCalls, ['alice,old', 'bob,new']);
      credentials.pendingWrites['bob,new']!.complete();

      expect(await loginA, isFalse);
      expect(await loginB, isTrue);
      expect(credentials.value, 'bob,new');
      expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
      expect(queries.calls.where((entry) => entry.contains('tb_user:')), [
        'tb_user:bob',
      ]);
    },
  );

  test('an ordinary read waits for an in-flight login write', () async {
    credentials.value = 'alice,old';
    credentials.blockWrites = true;
    queries.immediate = true;
    final login = controller.setLogin(login: 'bob', password: 'new');
    await _until(() => credentials.pendingWrites.containsKey('bob,new'));
    final read = controller.readUser();

    expect(queries.calls, isEmpty);
    credentials.pendingWrites['bob,new']!.complete();

    expect(await login, isTrue);
    expect(await read, isTrue);
    expect(credentials.value, 'bob,new');
    expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
    expect(queries.calls, isNot(contains('tb_user:alice')));
  });

  test('a failed login write clears the previous credential safely', () async {
    credentials.value = 'alice,old';
    credentials.failNextWrite = true;

    expect(await controller.setLogin(login: 'bob', password: 'new'), isFalse);

    expect(credentials.value, isNull);
    expect(credentials.deleteCalls, 1);
    expect(controller.stream.valueOrNull?.user, isNull);
  });

  test(
    'a credential read error attempts logout without a second read',
    () async {
      credentials.value = 'alice,old';
      credentials.failNextRead = true;

      expect(await controller.readUser(), isFalse);

      expect(credentials.readCalls, 1);
      expect(credentials.deleteCalls, 1);
      expect(credentials.value, isNull);
      expect(controller.stream.valueOrNull?.user, isNull);
    },
  );

  test(
    'a failed credential delete reports failure and keeps state cleared',
    () async {
      credentials.value = 'alice,secret';
      credentials.failDelete = true;

      expect(await controller.setLogout(), isFalse);

      expect(credentials.value, 'alice,secret');
      expect(controller.stream.valueOrNull?.user, isNull);
    },
  );

  test(
    'late deleteUser finalization cannot log out a newly logged-in account',
    () async {
      credentials.value = 'alice,old';
      queries.immediate = true;
      expect(await controller.readUser(), isTrue);
      queries.deleteGate = Completer<int?>();
      final delete = controller.deleteUser(
        model: UserLogicalModel(
          model: UserDatabaseModel(
            id: 2,
            type: 1,
            login: 'alice',
            password: 'old',
          ),
        ),
      );
      await _until(() => queries.deleteStarted);

      expect(await controller.setLogin(login: 'bob', password: 'new'), isTrue);
      queries.deleteGate!.complete(1);

      expect(await delete, isTrue);
      expect(credentials.value, 'bob,new');
      expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
      expect(credentials.deleteCalls, 0);
    },
  );

  test('late createUser cannot replace a newer session', () async {
    queries.immediate = true;
    queries.returnNoUserOnce = true;
    queries.createGate = Completer<int?>();
    final create = controller.createUser(
      model: UserLogicalModel(
        model: UserDatabaseModel(type: 1, login: 'alice', password: 'old'),
      ),
    );
    await _until(() => queries.createStarted);

    expect(await controller.setLogin(login: 'bob', password: 'new'), isTrue);
    queries.createGate!.complete(3);

    expect(await create, isTrue);
    expect(credentials.value, 'bob,new');
    expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
    expect(effects.mockGuardValues, [false]);
  });

  test(
    'late updateUser cannot log into an account from the old session',
    () async {
      credentials.value = 'alice,old';
      queries.immediate = true;
      expect(await controller.readUser(), isTrue);
      queries.updateGate = Completer<int?>();
      final update = controller.updateUser(
        model: UserLogicalModel(
          model: UserDatabaseModel(
            id: 2,
            type: 1,
            login: 'alice-updated',
            password: 'changed',
          ),
        ),
      );
      await _until(() => queries.updateStarted);

      expect(await controller.setLogin(login: 'bob', password: 'new'), isTrue);
      queries.updateGate!.complete(1);

      expect(await update, isTrue);
      expect(credentials.value, 'bob,new');
      expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
    },
  );

  test(
    'late recovery validation cannot update credentials after account switch',
    () async {
      queries.immediate = true;
      queries.recoverGate = Completer<List<Map<String, Object?>>?>();
      final recovery = controller.recoverUser(
        login: 'alice',
        recover: 'Question',
        recoverResp: 'fictional response',
      );
      await _until(() => queries.recoverStarted);

      expect(await controller.setLogin(login: 'bob', password: 'new'), isTrue);
      queries.recoverGate!.complete([
        {'atr_id': 4, 'atr_question': 0, 'atr_response': 'fictional response'},
      ]);

      expect(await recovery, isFalse);
      expect(queries.updateCalls, 0);
      expect(credentials.value, 'bob,new');
      expect(controller.stream.valueOrNull?.user?.model?.login, 'bob');
    },
  );

  test('system effect receives a live generation guard', () async {
    credentials.value = 'alice,secret';
    queries.immediate = true;
    effects.blockRead = true;
    final readA = controller.readUser();
    await _until(() => effects.pendingRead != null);

    await controller.setLogout();
    effects.pendingRead!.complete();

    expect(await readA, isFalse);
    expect(effects.guardValues, [false]);
    expect(controller.stream.valueOrNull?.user, isNull);
  });
}

Map<String, Object?> _userRow(int id, String login) => {
  'atr_id': id,
  'atr_type': 1,
  'atr_login': login,
  'atr_password': 'fictional',
  'tb_personal_atr_id': null,
  'tb_recover_atr_id': null,
};

Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(condition(), isTrue, reason: 'fake operation did not start');
}

class _FakeCredentials implements UserCredentialStore {
  String? value;
  bool blockWrites = false;
  bool failNextWrite = false;
  bool failNextRead = false;
  bool failDelete = false;
  int deleteCalls = 0;
  int readCalls = 0;
  final List<String> writeCalls = [];
  final Map<String, Completer<void>> pendingWrites = {};

  @override
  Future<String?> read() async {
    readCalls++;
    if (failNextRead) {
      failNextRead = false;
      throw StateError('fictional credential read error');
    }
    return value;
  }

  @override
  Future<void> write(String credentials) {
    writeCalls.add(credentials);
    if (failNextWrite) {
      failNextWrite = false;
      return Future<void>.error(StateError('fictional credential write error'));
    }
    if (!blockWrites) {
      value = credentials;
      return Future<void>.value();
    }
    final pending = Completer<void>();
    pendingWrites[credentials] = pending;
    return pending.future.then((_) => value = credentials);
  }

  @override
  Future<void> delete() async {
    deleteCalls++;
    if (failDelete) throw StateError('fictional credential delete error');
    value = null;
  }
}

class _FakeQueries implements UserQueryStore {
  bool immediate = false;
  final List<String> calls = [];
  final Map<String, Completer<List<Map<String, Object?>>?>> pending = {};
  Completer<int?>? deleteGate;
  Completer<int?>? createGate;
  Completer<int?>? updateGate;
  Completer<List<Map<String, Object?>>?>? recoverGate;
  bool deleteStarted = false;
  bool createStarted = false;
  bool updateStarted = false;
  bool recoverStarted = false;
  bool returnNoUserOnce = false;
  int updateCalls = 0;

  @override
  Future<List<Map<String, Object?>>?> read(
    String table, {
    required Map<String, dynamic>? args,
  }) {
    final login = args?['atr_login'];
    calls.add('$table:$login');
    if (table == 'tb_recover' && recoverGate != null) {
      recoverStarted = true;
      return recoverGate!.future;
    }
    if (table != 'tb_user') return Future.value([]);
    if (returnNoUserOnce) {
      returnNoUserOnce = false;
      return Future.value([]);
    }
    if (immediate) return Future.value([_userRow(2, '$login')]);
    final completer = Completer<List<Map<String, Object?>>?>();
    pending['$login'] = completer;
    return completer.future;
  }

  @override
  Future<int?> create(String table, {required Map<String, dynamic> map}) {
    if (table == 'tb_user' && createGate != null) {
      createStarted = true;
      return createGate!.future;
    }
    return Future<int?>.value(1);
  }

  @override
  Future<int?> update(
    String table, {
    required Map<String, dynamic> map,
    required Map<String, dynamic>? args,
  }) {
    updateCalls++;
    if (table == 'tb_user' && updateGate != null) {
      updateStarted = true;
      return updateGate!.future;
    }
    return Future<int?>.value(1);
  }

  @override
  Future<int?> delete(String table, {required Map<String, dynamic>? args}) {
    deleteStarted = true;
    return deleteGate?.future ?? Future<int?>.value(1);
  }
}

class _FakeSystemEffects implements UserSystemEffects {
  bool blockRead = false;
  Completer<void>? pendingRead;
  final List<bool> guardValues = [];
  final List<bool> mockGuardValues = [];
  int readCalls = 0;

  @override
  Future<void> readSystem({required bool Function() isSessionCurrent}) async {
    readCalls++;
    if (blockRead) {
      pendingRead = Completer<void>();
      await pendingRead!.future;
    }
    guardValues.add(isSessionCurrent());
  }

  @override
  Future<void> mockSystem({
    required int userId,
    required bool Function() isSessionCurrent,
  }) async {
    mockGuardValues.add(isSessionCurrent());
  }
}
