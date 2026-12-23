// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todo_dao_storage.dart';

// ignore_for_file: type=lint
mixin _$_TodoDaoStorageMixin on DatabaseAccessor<FlutterTemplateDatabase> {
  $DbTodoTableTable get dbTodoTable => attachedDatabase.dbTodoTable;
  TodoDaoStorageManager get managers => TodoDaoStorageManager(this);
}

class TodoDaoStorageManager {
  final _$_TodoDaoStorageMixin _db;
  TodoDaoStorageManager(this._db);
  $$DbTodoTableTableTableManager get dbTodoTable =>
      $$DbTodoTableTableTableManager(_db.attachedDatabase, _db.dbTodoTable);
}
