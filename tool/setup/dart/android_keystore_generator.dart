import 'dart:io';

/// Fills the alias and password of the generated keystore into the signing config in android/app/build.gradle.
void main(List<String> args) {
  final type = args[0];
  final alias = args[1];
  final password = args[2];

  final file = File('android/app/build.gradle');
  final original = file.readAsStringSync();
  final signingConfig = RegExp('    $type \\{\\s+storeFile[^}]*\\}').stringMatch(original);
  if (signingConfig == null || !signingConfig.contains('your-key-alias')) {
    stderr.writeln('❌❌❌ ${file.path} does not contain a $type signing config with the template values');
    exit(1);
  }

  final newSigningConfig = signingConfig.replaceAll('your-store-alias', password).replaceAll('your-key-alias', alias).replaceAll('your-key-password', password);
  file.writeAsStringSync(original.replaceAll(signingConfig, newSigningConfig));
}
