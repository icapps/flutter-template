import 'dart:io';

/// The folders that hold no source code of the project.
const _ignoredFolders = {
  '.dart_tool',
  '.fvm',
  '.git',
  '.github',
  '.gradle',
  '.idea',
  'build',
  'ephemeral',
};

void log(Object message) => stdout.writeln(message);

Never fail(String message) {
  stderr.writeln('\n❌ $message');
  exit(1);
}

/// Asks until the answer is valid, and stops when there is no input left.
String ask(String question, {String? Function(String answer)? validate}) {
  while (true) {
    log('\n$question');
    final answer = stdin.readLineSync()?.trim();
    if (answer == null) fail('No answer for: $question');
    final error = validate?.call(answer);
    if (error == null) return answer;
    log(error);
  }
}

bool askYesNo(String question) {
  const answers = {'y': true, 'yes': true, 'n': false, 'no': false};
  final answer = ask('$question (yes/no)', validate: (answer) => answers.containsKey(answer) ? null : 'Answer with yes or no');
  return answers[answer]!;
}

/// All files of the project, without this setup folder and what is generated or downloaded.
Iterable<File> projectFiles([Directory? directory]) sync* {
  for (final entity in (directory ?? Directory('.')).listSync(followLinks: false)) {
    final path = entity.path.replaceFirst('./', '');
    if (entity is File) {
      yield File(path);
    } else if (entity is Directory && !_isIgnored(path)) {
      yield* projectFiles(Directory(path));
    }
  }
}

bool _isIgnored(String path) {
  if (path == 'jenkins/build') return false;
  return path == 'widgetbook' || path == 'tool/setup' || _ignoredFolders.contains(path.split('/').last);
}

/// The content of a text file, or null for an image or a font.
String? readText(File file) {
  try {
    return file.readAsStringSync();
  } on FileSystemException {
    return null;
  }
}

Future<void> run(String command, List<String> arguments) async {
  log('\n> $command ${arguments.join(' ')}');
  final process = await Process.start(command, arguments, mode: ProcessStartMode.inheritStdio);
  final exitCode = await process.exitCode;
  if (exitCode != 0) fail('`$command ${arguments.join(' ')}` failed with exit code $exitCode');
}
