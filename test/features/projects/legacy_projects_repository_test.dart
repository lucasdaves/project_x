import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/features/projects/data/legacy_projects_repository.dart';
import 'package:project_x/features/projects/domain/projects_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database database;

  setUp(() async {
    sqfliteFfiInit();
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await _createFictionalProjectSchema(database);
  });

  tearDown(() => database.close());

  LegacyProjectsRepository repository() =>
      LegacyProjectsRepository(databaseProvider: () async => database);

  test(
    'reads only the current owner projects and their linked names/stages',
    () async {
      await _insertProject(
        database,
        id: 1,
        ownerId: 7,
        name: 'Projeto Fictício',
        status: 1,
        workflowId: 30,
      );
      await _insertProject(
        database,
        id: 2,
        ownerId: 8,
        name: 'Outro proprietário',
        status: 0,
      );
      await database.insert('tb_workflow', {'atr_id': 30, 'tb_user_atr_id': 7});
      await database.insert('tb_step', {
        'atr_id': 40,
        'tb_workflow_atr_id': 30,
        'atr_name': 'Etapa agrupadora',
      });
      await database.insert('tb_substep', {
        'atr_id': 50,
        'tb_step_atr_id': 40,
        'atr_name': 'Etapa concluída',
        'atr_status': 2,
      });
      await database.insert('tb_client', {
        'atr_id': 60,
        'tb_user_atr_id': 7,
        'tb_personal_atr_id': 70,
      });
      await database.insert('tb_personal', {
        'atr_id': 70,
        'atr_name': 'Pessoa Fictícia',
        'atr_document': 'não consultado',
      });
      await database.insert('tb_project_finance_client', {
        'atr_id': 80,
        'tb_user_atr_id': 7,
        'tb_project_atr_id': 1,
        'tb_client_atr_id': 60,
      });

      final projects = await repository().readProjects(userId: 7);

      expect(projects, hasLength(1));
      expect(projects.single.id, '1');
      expect(projects.single.name, 'Projeto Fictício');
      expect(projects.single.clientNames, ['Pessoa Fictícia']);
      expect(projects.single.status.name, 'completed');
      expect(projects.single.stages, hasLength(1));
      expect(projects.single.stages.single.name, 'Etapa concluída');
      expect(projects.single.stages.single.status.name, 'completed');
    },
  );

  test('returns an empty list when the owner has no projects', () async {
    expect(await repository().readProjects(userId: 7), isEmpty);
  });

  test('preserves unknown statuses and nullable descriptions', () async {
    await _insertProject(
      database,
      id: 3,
      ownerId: 7,
      name: 'Projeto com estado futuro',
      status: 99,
      description: null,
    );

    final project = (await repository().readProjects(userId: 7)).single;

    expect(project.status.name, 'unknown');
    expect(project.description, isNull);
    expect(project.clientNames, isEmpty);
  });

  test('does not expose a client name from a different owner', () async {
    await _insertProject(
      database,
      id: 5,
      ownerId: 7,
      name: 'Projeto fictício compartilhado',
      status: 0,
    );
    await database.insert('tb_personal', {
      'atr_id': 90,
      'atr_name': 'Nome privado de outro usuário',
      'atr_document': 'não consultado',
    });
    await database.insert('tb_client', {
      'atr_id': 91,
      'tb_user_atr_id': 8,
      'tb_personal_atr_id': 90,
    });
    await database.insert('tb_project_finance_client', {
      'atr_id': 92,
      'tb_user_atr_id': 7,
      'tb_project_atr_id': 5,
      'tb_client_atr_id': 91,
    });

    final project = (await repository().readProjects(userId: 7)).single;

    expect(project.clientNames, [null]);
  });

  test('does not calculate progress from an unknown substep status', () async {
    await _insertProject(
      database,
      id: 6,
      ownerId: 7,
      name: 'Projeto com status não reconhecido',
      status: 0,
      workflowId: 31,
    );
    await database.insert('tb_workflow', {'atr_id': 31, 'tb_user_atr_id': 7});
    await database.insert('tb_step', {
      'atr_id': 41,
      'tb_workflow_atr_id': 31,
      'atr_name': 'Etapa agrupadora',
    });
    await database.insert('tb_substep', {
      'atr_id': 51,
      'tb_step_atr_id': 41,
      'atr_name': 'Etapa com status futuro',
      'atr_status': 99,
    });

    final project = (await repository().readProjects(userId: 7)).single;

    expect(project.stages.single.status.name, 'unknown');
    expect(project.progress, isNull);
  });

  test(
    'reports a broken workflow relation instead of showing no stages',
    () async {
      await _insertProject(
        database,
        id: 4,
        ownerId: 7,
        name: 'Projeto com referência inconsistente',
        status: 0,
        workflowId: 404,
      );

      await expectLater(
        repository().readProjects(userId: 7),
        throwsA(isA<ProjectsDataIntegrityFailure>()),
      );
    },
  );

  test(
    'propagates storage failures rather than converting them to empty data',
    () async {
      await database.execute('DROP TABLE tb_project');

      await expectLater(
        repository().readProjects(userId: 7),
        throwsA(isA<DatabaseException>()),
      );
    },
  );
}

/// Minimal fictional fixture derived from the table declarations in
/// `lib/services/database/utils/database_scripts.dart`. It includes only the
/// columns read by this adapter and never opens the application's database.
Future<void> _createFictionalProjectSchema(DatabaseExecutor db) async {
  await db.execute('''
    CREATE TABLE tb_project (
      atr_id INTEGER PRIMARY KEY,
      atr_name TEXT NOT NULL,
      atr_description TEXT,
      atr_status INTEGER NOT NULL,
      tb_user_atr_id INTEGER NOT NULL,
      tb_workflow_atr_id INTEGER
    )
  ''');
  await db.execute('''
    CREATE TABLE tb_project_finance_client (
      atr_id INTEGER PRIMARY KEY,
      tb_user_atr_id INTEGER NOT NULL,
      tb_client_atr_id INTEGER,
      tb_project_atr_id INTEGER
    )
  ''');
  await db.execute('''
    CREATE TABLE tb_client (
      atr_id INTEGER PRIMARY KEY,
      tb_personal_atr_id INTEGER,
      tb_user_atr_id INTEGER NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE tb_personal (
      atr_id INTEGER PRIMARY KEY,
      atr_name TEXT NOT NULL,
      atr_document TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE tb_workflow (
      atr_id INTEGER PRIMARY KEY,
      tb_user_atr_id INTEGER NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE tb_step (
      atr_id INTEGER PRIMARY KEY,
      tb_workflow_atr_id INTEGER NOT NULL,
      atr_name TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE tb_substep (
      atr_id INTEGER PRIMARY KEY,
      tb_step_atr_id INTEGER NOT NULL,
      atr_name TEXT NOT NULL,
      atr_status INTEGER NOT NULL
    )
  ''');
}

Future<void> _insertProject(
  DatabaseExecutor db, {
  required int id,
  required int ownerId,
  required String name,
  required int status,
  int? workflowId,
  String? description = 'Descrição fictícia',
}) async {
  await db.insert('tb_project', {
    'atr_id': id,
    'atr_name': name,
    'atr_description': description,
    'atr_status': status,
    'tb_user_atr_id': ownerId,
    'tb_workflow_atr_id': workflowId,
  });
}
