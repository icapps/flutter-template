import 'dart:io';

import 'setup_util.dart';

const _originalDescription = 'A Flutter Template to get started quickly';
const _originalAppName = 'Flutter Template';
const _originalPackage = 'flutter_template';
const _originalClassPrefix = 'FlutterTemplate';
const _originalAppId = 'com.icapps.fluttertemplate';
const _kotlinFolder = 'android/app/src/main/kotlin';

const _gitRepositoryPlaceholder = '{gitRepository}';
const _credentialsPlaceholder = '{jenkinsCredentialsId}';
const _maestroToolsPlaceholder = '{maestroToolsRepository}';

/// Gives the template the name, the ids and the CI configuration of the new project.
Future<void> main() async {
  final appName = ask('Enter the application name (eg: My Cool App):', validate: _notEmpty);
  final description = ask('Enter the description for the pubspec.yaml:', validate: _notEmpty);
  final package = ask(
    'Enter the Dart package name (eg: my_cool_app):',
    validate: _matches(r'^[a-z][a-z0-9_]*$', 'Use lowercase letters, numbers and underscores'),
  );
  final classPrefix = ask(
    'Enter the Dart class name prefix (eg: MCA):',
    validate: _matches(r'^[A-Z][A-Za-z0-9]*$', 'Start with a capital, and use letters and numbers only'),
  );
  final appId = ask(
    'Enter the Android package name / iOS bundle identifier (eg: com.icapps.mycoolapp):',
    validate: _matches(r'^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$', 'Use lowercase letters, numbers and dots, no underscores'),
  );
  final gitRepository = ask('Enter the SSH url of the git repository for Jenkins (leave empty to fill it in later):');
  final credentialsId = ask('Enter the id of the Jenkins credentials that can read this repository (leave empty to fill it in later):');
  final replaceReadme = askYesNo('Do you want to replace the README.md with one for your project?');

  if (replaceReadme) File('tool/setup/project_readme.md').copySync('README.md');

  final replacements = {
    _originalDescription: description,
    _originalAppName: appName,
    _originalAppId: appId,
    _originalPackage: package,
    _originalClassPrefix: classPrefix,
    if (gitRepository.isNotEmpty) ...{
      _gitRepositoryPlaceholder: gitRepository,
      _maestroToolsPlaceholder: _siblingRepository(gitRepository, 'maestro_tools'),
      // The url of the published Widgetbook
      '/flutter-template/widgetbook/': '/${_repositoryName(gitRepository)}/widgetbook/',
    },
    if (credentialsId.isNotEmpty) _credentialsPlaceholder: credentialsId,
  };

  log('\nReplacing the names in the files...');
  final files = projectFiles().toList();
  for (final file in files) {
    final original = readText(file);
    if (original == null) continue;
    final content = replacements.entries.fold(original, (content, entry) => content.replaceAll(entry.key, entry.value));
    if (content != original) file.writeAsStringSync(content);
  }

  log('Renaming the files...');
  _moveKotlinFiles(appId);
  for (final file in projectFiles().toList()) {
    if (file.path.contains(_originalPackage)) file.renameSync(file.path.replaceAll(_originalPackage, package));
  }

  await run('fvm', ['flutter', 'pub', 'get']);
  _checkReferences(appName: appName, package: package, classPrefix: classPrefix, appId: appId);
  _logPlaceholders();
  log('\nThe project is renamed');
}

String? _notEmpty(String answer) => answer.isEmpty ? 'Enter a value' : null;

String? Function(String answer) _matches(String pattern, String error) =>
    (answer) => RegExp(pattern).hasMatch(answer) ? null : error;

String _repositoryName(String repository) => repository.split('/').last.replaceFirst(RegExp(r'\.git$'), '');

/// The url of another repository in the same workspace
String _siblingRepository(String repository, String name) => repository.replaceFirst(RegExp(r'[^/:]+$'), '$name.git');

void _moveKotlinFiles(String appId) {
  final oldFolder = Directory('$_kotlinFolder/${_originalAppId.replaceAll('.', '/')}');
  final newFolder = Directory('$_kotlinFolder/${appId.replaceAll('.', '/')}');
  if (oldFolder.path == newFolder.path) return;
  final files = oldFolder.listSync().whereType<File>().toList();
  newFolder.createSync(recursive: true);
  for (final file in files) {
    file.renameSync('${newFolder.path}/${file.uri.pathSegments.last}');
  }
  for (var folder = oldFolder; folder.path != _kotlinFolder && folder.listSync().isEmpty; folder = folder.parent) {
    folder.deleteSync();
  }
}

/// Stops the setup when a name of the template is left, unless the new name contains it.
void _checkReferences({required String appName, required String package, required String classPrefix, required String appId}) {
  final originals = {
    _originalAppName: appName,
    _originalPackage: package,
    _originalClassPrefix: classPrefix,
    _originalAppId: appId,
  }..removeWhere((original, replacement) => replacement.contains(original));
  final references = [
    for (final file in projectFiles())
      for (final original in originals.keys)
        if (file.path.contains(original) || (readText(file)?.contains(original) ?? false)) '${file.path}: $original',
  ];
  if (references.isNotEmpty) fail('These files still have a name of the template:\n${references.join('\n')}');
}

void _logPlaceholders() {
  const placeholders = [_gitRepositoryPlaceholder, _credentialsPlaceholder, _maestroToolsPlaceholder];
  for (final file in projectFiles(Directory('jenkins'))) {
    for (final placeholder in placeholders) {
      if (readText(file)!.contains(placeholder)) log('⚠️  Replace $placeholder in ${file.path}');
    }
  }
}
