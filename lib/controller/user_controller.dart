import 'dart:developer';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:project_x/controller/system_controller.dart';
import 'package:project_x/model/user_controller_model.dart';
import 'package:project_x/services/database/model/address_model.dart';
import 'package:project_x/services/database/model/personal_model.dart';
import 'package:project_x/services/database/model/recover_model.dart';
import 'package:project_x/services/database/model/user_model.dart';
import 'package:project_x/services/database/database_files.dart';
import 'package:project_x/services/memory/memory_service.dart';
import 'package:project_x/utils/app_enum.dart';
import 'package:rxdart/rxdart.dart';

class UserController {
  static final UserController instance = UserController._(
    credentials: _MemoryCredentialStore(MemoryService.instance),
    userQueries: _LegacyUserQueries(DatabaseMethods.instance),
    systemEffects: _LegacyUserSystemEffects(),
  );

  UserController._({
    required UserCredentialStore credentials,
    required UserQueryStore userQueries,
    required UserSystemEffects systemEffects,
  }) : _credentials = credentials,
       _userQueries = userQueries,
       _systemEffects = systemEffects;

  @visibleForTesting
  factory UserController.withDependencies({
    required UserCredentialStore credentials,
    required UserQueryStore userQueries,
    required UserSystemEffects systemEffects,
  }) => UserController._(
    credentials: credentials,
    userQueries: userQueries,
    systemEffects: systemEffects,
  );

  final UserCredentialStore _credentials;
  final UserQueryStore _userQueries;
  final UserSystemEffects _systemEffects;
  int _sessionGeneration = 0;
  Future<void> _credentialWriteTail = Future<void>.value();

  //* SERVICE INSTANCES *//

  final methods = DatabaseMethods.instance;
  final consts = DatabaseConsts.instance;
  final storage = MemoryService.instance;

  //* STREAMS *//

  final stream = BehaviorSubject<UserStreamModel>();

  //* DISPOSE *//

  void dispose() {
    stream.close();
  }

  //* METHODS *//

  Future<int?> getUserId() async {
    int? id = stream.valueOrNull?.user?.model?.id;
    return id;
  }

  Future<bool> hasLogin() async {
    return readUser();
  }

  Future<bool> setLogin({
    required String login,
    required String password,
  }) async {
    final generation = ++_sessionGeneration;
    final credential = "$login,$password";
    var credentialWriteCompleted = false;
    try {
      stream.sink.add(UserStreamModel(status: EntityStatus.Loading));
      await _serializeCredentialWrite(() => _credentials.write(credential));
      credentialWriteCompleted = true;
      if (generation != _sessionGeneration) return false;
      if (!(await _readUser(generation, expectedCredential: credential))) {
        throw "Não há usuário logado";
      }
      return true;
    } catch (error) {
      log(error.toString());
      await _logoutIfCurrent(
        generation,
        credential,
        clearDifferentCredential: !credentialWriteCompleted,
      );
      if (generation == _sessionGeneration) {
        stream.sink.add(UserStreamModel(status: EntityStatus.Idle));
      }
      return false;
    }
  }

  Future<bool> setLogout() async {
    ++_sessionGeneration;
    try {
      stream.sink.add(UserStreamModel());
      await _serializeCredentialWrite(_credentials.delete);
      return true;
    } catch (error) {
      log(error.toString());
      return false;
    }
  }

  Future<bool> createUser({required UserLogicalModel model}) async {
    final generation = _sessionGeneration;
    try {
      if (model.model == null) throw "O modelo do usuário é nulo";

      //* VERIFY USER *//
      Map<String, dynamic> argsA = {};
      argsA['atr_login'] = model.model!.login;

      List<Map<String, Object?>>? mapA = await _userQueries.read(
        consts.user,
        args: argsA,
      );

      if (mapA != null && mapA.isNotEmpty) {
        throw "Usuário já cadastrado";
      }

      //* ADDRESS *//
      int? addressId;
      if (model.personal?.address != null) {
        AddressDatabaseModel addressModel = model.personal!.address!.model!;
        addressId = await _userQueries.create(
          consts.address,
          map: addressModel.toMap(),
        );
      }

      //* PERSONAL *//
      int? personalId;
      if (model.personal != null) {
        PersonalDatabaseModel personalModel = model.personal!.model!;
        if (addressId != null) {
          personalModel.addressId = addressId;
        }
        personalId = await _userQueries.create(
          consts.personal,
          map: personalModel.toMap(),
        );
      }

      //* RECOVER *//
      int? recoverId;
      if (model.recover != null) {
        RecoverDatabaseModel recoverModel = model.recover!.model!;
        recoverModel.code =
            model.personal?.model?.document.substring(0, 5) ?? "";
        recoverId = await _userQueries.create(
          consts.recover,
          map: recoverModel.toMap(),
        );
      }

      //* USER *//
      int? userId;
      var systemEffectGeneration = generation;
      if (model.model != null) {
        UserDatabaseModel userModel = model.model!;
        if (personalId != null) {
          userModel.personalId = personalId;
        }
        if (recoverId != null) {
          userModel.recoverId = recoverId;
        }
        userId = await _userQueries.create(consts.user, map: userModel.toMap());

        if (generation == _sessionGeneration) {
          final loggedIn = await setLogin(
            login: model.model!.login,
            password: model.model!.password,
          );
          if (loggedIn) systemEffectGeneration = _sessionGeneration;
        }
      }

      if (userId == null) throw "Erro ao criar usuário";

      //* SYSTEM *//
      unawaited(
        _systemEffects.mockSystem(
          userId: userId,
          isSessionCurrent: () => systemEffectGeneration == _sessionGeneration,
        ),
      );

      return true;
    } catch (error) {
      log(error.toString());
      return false;
    } finally {
      await readUser();
    }
  }

  Future<bool> readUser() async {
    final generation = _sessionGeneration;
    return _readUser(generation);
  }

  Future<bool> _readUser(int generation, {String? expectedCredential}) async {
    String? credential;
    try {
      await _credentialWriteTail;
      if (generation != _sessionGeneration) return false;
      UserStreamModel model = UserStreamModel();

      credential = await _credentials.read();
      if (generation != _sessionGeneration) return false;
      if (expectedCredential != null && credential != expectedCredential) {
        return false;
      }

      if (credential == null || credential.isEmpty) {
        throw "Não há credenciais";
      }

      //* USER *//
      Map<String, dynamic> argsA = {};
      final parts = credential.split(",");
      argsA['atr_login'] = parts.first;
      argsA['atr_password'] = parts.last;

      List<Map<String, Object?>>? mapA = await _userQueries.read(
        consts.user,
        args: argsA,
      );
      if (generation != _sessionGeneration) return false;

      if (mapA == null || mapA.isEmpty) {
        throw "Usuário não encontrado";
      }

      model.user = UserLogicalModel(
        model: UserDatabaseModel.fromMap(mapA.first),
      );

      //* PERSONAL *//
      if (model.user?.model?.personalId != null) {
        Map<String, dynamic> argsB = {};
        argsB['atr_id'] = model.user!.model!.personalId;

        List<Map<String, Object?>>? mapB = await _userQueries.read(
          consts.personal,
          args: argsB,
        );
        if (generation != _sessionGeneration) return false;

        if (mapB != null && mapB.isNotEmpty) {
          model.user!.personal = PersonalLogicalModel(
            model: PersonalDatabaseModel.fromMap(mapB.first),
          );
        }
      }

      //* ADDRESS *//
      if (model.user?.personal?.model?.addressId != null) {
        Map<String, dynamic> argsC = {};
        argsC['atr_id'] = model.user!.personal!.model!.addressId;

        List<Map<String, Object?>>? mapC = await _userQueries.read(
          consts.address,
          args: argsC,
        );
        if (generation != _sessionGeneration) return false;

        if (mapC != null && mapC.isNotEmpty) {
          model.user!.personal!.address = AddressLogicalModel(
            model: AddressDatabaseModel.fromMap(mapC.first),
          );
        }
      }

      //* RECOVER *//
      if (model.user?.model?.recoverId != null) {
        Map<String, dynamic> argsD = {};
        argsD['atr_id'] = model.user?.model?.recoverId;

        List<Map<String, Object?>>? mapD = await _userQueries.read(
          consts.recover,
          args: argsD,
        );
        if (generation != _sessionGeneration) return false;

        if (mapD != null && mapD.isNotEmpty) {
          model.user?.recover = RecoverLogicalModel(
            model: RecoverDatabaseModel.fromMap(mapD.first),
          );
        }
      }

      model.status = EntityStatus.Completed;
      final currentCredential = await _credentials.read();
      if (generation != _sessionGeneration || currentCredential != credential) {
        return false;
      }

      stream.sink.add(model);

      await _systemEffects.readSystem(
        isSessionCurrent: () => generation == _sessionGeneration,
      );
      if (generation != _sessionGeneration) return false;

      return true;
    } catch (error) {
      log(error.toString());
      await _logoutIfCurrent(
        generation,
        credential,
        clearDifferentCredential: credential == null,
      );
      return false;
    }
  }

  Future<void> _logoutIfCurrent(
    int generation,
    String? expectedCredential, {
    bool clearDifferentCredential = false,
  }) async {
    if (generation != _sessionGeneration) return;
    if (!clearDifferentCredential) {
      String? currentCredential;
      try {
        currentCredential = await _credentials.read();
      } catch (error) {
        log(error.toString());
        return;
      }
      if (generation != _sessionGeneration ||
          currentCredential != expectedCredential) {
        return;
      }
    }
    await setLogout();
  }

  Future<void> _serializeCredentialWrite(Future<void> Function() write) {
    final operation = _credentialWriteTail.then((_) => write());
    _credentialWriteTail = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return operation;
  }

  Future<void> _logoutIfGenerationCurrent(int generation) async {
    if (generation == _sessionGeneration) await setLogout();
  }

  Future<bool> updateUser({required UserLogicalModel model}) async {
    final generation = _sessionGeneration;
    try {
      int? userId = model.model?.id;
      if (userId == null) throw "O id do usuário é nulo";
      if (model.model == null) throw "O modelo do usuário é nulo";

      //* ADDRESS *//
      if (model.personal?.address?.model != null) {
        if (model.personal?.address?.model?.id != null) {
          Map<String, dynamic> argsA = {};
          argsA['atr_id'] = model.personal!.address!.model!.id;

          await _userQueries.update(
            consts.address,
            map: model.personal!.address!.model!.toMap(),
            args: argsA,
          );
        } else {
          int? addressId = await _userQueries.create(
            consts.address,
            map: model.personal!.address!.model!.toMap(),
          );

          model.personal?.address?.model?.id = addressId;
        }
      }

      //* PERSONAL *//
      if (model.personal?.model != null) {
        if (model.personal?.model?.id != null) {
          Map<String, dynamic> argsB = {};
          argsB['atr_id'] = model.personal!.model!.id;

          await _userQueries.update(
            consts.personal,
            map: model.personal!.model!.toMap(),
            args: argsB,
          );
        } else {
          int? personalId = await _userQueries.create(
            consts.personal,
            map: model.personal!.model!.toMap(),
          );

          model.model?.personalId = personalId;
        }
      }

      //* RECOVER *//
      if (model.recover?.model != null) {
        if (model.recover?.model?.id != null) {
          Map<String, dynamic> argsC = {};
          argsC['atr_id'] = model.recover!.model!.id;

          await _userQueries.update(
            consts.recover,
            map: model.recover!.model!.toMap(),
            args: argsC,
          );
        } else {
          int? recoverId = await _userQueries.create(
            consts.recover,
            map: model.recover!.model!.toMap(),
          );

          model.model?.recoverId = recoverId;
        }
      }

      //* USER *//
      if (model.model != null) {
        Map<String, dynamic> argsD = {};
        argsD['atr_id'] = model.model!.id;

        await _userQueries.update(
          consts.user,
          map: model.model!.toMap(),
          args: argsD,
        );

        if (generation == _sessionGeneration) {
          await setLogin(
            login: model.model!.login,
            password: model.model!.password,
          );
        }
      }

      return true;
    } catch (error) {
      log(error.toString());
      return false;
    } finally {
      await readUser();
    }
  }

  Future<bool> deleteUser({required UserLogicalModel model}) async {
    final generation = _sessionGeneration;
    try {
      int? userId = await getUserId();
      if (generation != _sessionGeneration) return false;
      if (userId == null) throw "Usuário ainda não logado";
      if (model.model == null) throw "O modelo do usuário é nulo";

      //* USER *//
      if (model.model != null) {
        Map<String, dynamic> argsA = {};
        argsA['atr_id'] = model.model!.id;

        await _userQueries.delete(consts.user, args: argsA);
      }

      if (generation == _sessionGeneration) {
        stream.sink.add(UserStreamModel());
      }

      return true;
    } catch (error) {
      log(error.toString());
      return false;
    } finally {
      await _logoutIfGenerationCurrent(generation);
    }
  }

  Future<bool> recoverUser({
    required String login,
    required String recover,
    required String recoverResp,
  }) async {
    final generation = _sessionGeneration;
    try {
      //* USER *//
      Map<String, dynamic> argsA = {};
      argsA['atr_login'] = login;

      List<Map<String, Object?>>? mapA = await _userQueries.read(
        consts.user,
        args: argsA,
      );

      if (mapA == null || mapA.isEmpty) {
        throw "Usuário não encontrado";
      }

      UserLogicalModel model = UserLogicalModel(
        model: UserDatabaseModel.fromMap(mapA.first),
      );

      //* RECOVER *//
      Map<String, dynamic> argsB = {};
      argsB['atr_id'] = model.model?.recoverId;
      argsB['atr_question'] = RecoverDatabaseModel.questionMap.values
          .toList()
          .indexWhere((e) => e == recover);
      argsB['atr_response'] = recoverResp;

      List<Map<String, Object?>>? mapB = await _userQueries.read(
        consts.recover,
        args: argsB,
      );

      if (mapB == null || mapB.isEmpty) {
        throw "Recuperação está incorreta";
      }

      if (generation != _sessionGeneration) return false;

      model.model?.password = "1234";
      await updateUser(model: model);

      return true;
    } catch (error) {
      log(error.toString());
      return false;
    }
  }

  //* MOCK *//
  Future<void> mockUser() async {
    UserLogicalModel model = UserLogicalModel(
      model: UserDatabaseModel(login: "admin", password: "admin", type: 1),
      personal: PersonalLogicalModel(
        model: PersonalDatabaseModel(
          name: "Usuario Teste",
          document: "12312312399",
        ),
      ),
      recover: RecoverLogicalModel(
        model: RecoverDatabaseModel(
          question: RecoverDatabaseModel.questionMap[0],
          response: "Negão",
        ),
      ),
    );
    await UserController.instance.createUser(model: model);
  }
}

abstract interface class UserCredentialStore {
  Future<String?> read();
  Future<void> write(String credentials);
  Future<void> delete();
}

abstract interface class UserQueryStore {
  Future<List<Map<String, Object?>>?> read(
    String table, {
    required Map<String, dynamic>? args,
  });
  Future<int?> create(String table, {required Map<String, dynamic> map});
  Future<int?> update(
    String table, {
    required Map<String, dynamic> map,
    required Map<String, dynamic>? args,
  });
  Future<int?> delete(String table, {required Map<String, dynamic>? args});
}

abstract interface class UserSystemEffects {
  Future<void> readSystem({required bool Function() isSessionCurrent});
  Future<void> mockSystem({
    required int userId,
    required bool Function() isSessionCurrent,
  });
}

class _MemoryCredentialStore implements UserCredentialStore {
  _MemoryCredentialStore(this._service);
  final MemoryService _service;

  @override
  Future<String?> read() => _service.getLogin();
  @override
  Future<void> write(String credentials) => _service.setLogin(credentials);
  @override
  Future<void> delete() => _service.setLogout();
}

class _LegacyUserQueries implements UserQueryStore {
  _LegacyUserQueries(this._methods);
  final DatabaseMethods _methods;

  @override
  Future<List<Map<String, Object?>>?> read(
    String table, {
    required Map<String, dynamic>? args,
  }) => _methods.read(table, args: args);

  @override
  Future<int?> create(String table, {required Map<String, dynamic> map}) =>
      _methods.create(table, map: map);

  @override
  Future<int?> update(
    String table, {
    required Map<String, dynamic> map,
    required Map<String, dynamic>? args,
  }) => _methods.update(table, map: map, args: args);

  @override
  Future<int?> delete(String table, {required Map<String, dynamic>? args}) =>
      _methods.delete(table, args: args);
}

class _LegacyUserSystemEffects implements UserSystemEffects {
  @override
  Future<void> readSystem({required bool Function() isSessionCurrent}) async {
    await SystemController.instance.readSystem(
      isSessionCurrent: isSessionCurrent,
    );
  }

  @override
  Future<void> mockSystem({
    required int userId,
    required bool Function() isSessionCurrent,
  }) async {
    await SystemController.instance.mockSystem(
      userId: userId,
      isSessionCurrent: isSessionCurrent,
    );
  }
}
