import 'dart:io';

import 'setup_util.dart';

/// The todo example, the published Widgetbook of the template, and their tests.
const _boilerplate = [
  'lib/database/todo',
  'lib/model/database/todo',
  'lib/model/webservice/todo',
  'lib/repository/todo',
  'lib/screen/todo',
  'lib/viewmodel/todo',
  'lib/webservice/todo',
  'lib/widget/todo',
  'maestro/flows/todo',
  'test/database/todo',
  'test/model/database/todo',
  'test/model/webservice/todo',
  'test/repository/todo',
  'test/screen/todo',
  'test/viewmodel/todo',
  'test/webservice/todo',
  'test/widget/todo',
  'widgetbook',
];

/// Removes the example code. The structure around it stays, so it shows where new code goes.
///
/// Answers the question about the tests with an argument when there is one: `yes` or `no`.
Future<void> main(List<String> args) async {
  final keepTests = args.isEmpty ? askYesNo('Do you want to keep the tests?') : args.first == 'yes';

  log('\nRemoving the example code...');
  for (final path in [..._boilerplate, if (!keepTests) 'test']) {
    final directory = Directory(path);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  }

  final package = RegExp(r'^name: (\w+)$', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;
  _stripModelGenerator();
  _stripDatabase(package);
  _stripBottomNavigation(package);
  if (keepTests) _stripTests(package);
  _checkReferences(package);

  await run('fvm', ['dart', 'run', 'build_runner', 'build']);
  if (keepTests) await _updateTestFiles(package);
  log('\nThe example code is removed');
}

void _stripModelGenerator() => _replace('model_generator/config.yaml', {
  RegExp(r'#+\n#+ +TODO +#+\n#+\nTodo:\n(  .*\n)+\n'): '',
});

void _stripDatabase(String package) => _replace('lib/database/${package}_database.dart', {
  "import 'package:$package/model/database/todo/db_todo_table.dart';\n": '',
  '''
  tables: [
    DbTodoTable,
  ],
''': '''
  tables: [],
''',
});

void _stripBottomNavigation(String package) => _replace('lib/model/bottom_navigation/bottom_navigation_tab.dart', {
  "import 'package:$package/screen/todo/todo_list/todo_list_screen.dart';\n": '',
  'const TodoListScreen()': 'const SizedBox.shrink()',
});

void _stripTests(String package) {
  _replace('test/database/${package}_database_test.dart', {
    RegExp(r"\n  test\('\w+ should delete all tables', \(\) async \{\n.*?\n  \}\);\n", dotAll: true): '',
  });
  _replace('test/screen/seed.dart', {
    RegExp("import 'package:$package/(model/webservice|viewmodel)/todo/.*';\n"): '',
    RegExp(r'void seedTodo\w+\(\) \{\n(  .*\n)+\}\n\n'): '',
  });
  _replace('test/screen/home/home_screen_test.dart', {
    "import 'package:$package/viewmodel/todo/todo_list/todo_list_viewmodel.dart';\n": '',
    "import '../todo/todo_list/todo_list_screen_test.dart';\n": '',
    '  TodoListViewModel,\n': '',
    '    getIt.registerLazySingleton<TodoListViewModel>(() => MockTodoListViewModel());\n': '',
    '    seedTodoListViewModel();\n': '',
    '    verifyTodoListViewModel();\n': '',
  });
}

/// The schema of the database and the goldens of the home screen still show the todos.
Future<void> _updateTestFiles(String package) async {
  const schemas = 'test/database/drift_schemas';
  await run('fvm', ['dart', 'run', 'drift_dev', 'schema', 'dump', 'lib/database/${package}_database.dart', '$schemas/drift_schema_v1.json']);
  await run('fvm', ['dart', 'run', 'drift_dev', 'schema', 'generate', '$schemas/', 'test/database/schema_versions']);

  const updateGoldens = ['flutter', 'test', '--update-goldens', 'test/screen/home/home_screen_test.dart'];
  if (Platform.isMacOS) {
    await run('fvm', updateGoldens);
  } else {
    log('⚠️  Run `fvm ${updateGoldens.join(' ')}` on macOS');
  }
}

/// Stops when an original is not found, so a change in the template never leaves example code behind unnoticed.
void _replace(String path, Map<Pattern, String> replacements) {
  final file = File(path);
  var content = file.readAsStringSync();
  for (final MapEntry(key: original, value: replacement) in replacements.entries) {
    if (!content.contains(original)) fail('$path does not contain:\n${original is RegExp ? original.pattern : original}\nUpdate tool/setup/dart/strip_boilerplate_project.dart');
    content = content.replaceAll(original, replacement);
  }
  file.writeAsStringSync(content);
}

void _checkReferences(String package) {
  final reference = RegExp("(package:$package|\\.\\.)/.*todo.*\\.dart'");
  final files = [
    for (final folder in ['lib', 'test'])
      if (Directory(folder).existsSync())
        for (final file in projectFiles(Directory(folder)))
          if (!RegExp(r'\.(config|navigator|mocks)\.dart$').hasMatch(file.path) && (readText(file)?.contains(reference) ?? false)) file.path,
  ];
  if (files.isNotEmpty) fail('These files still use the example code:\n${files.join('\n')}');
}
