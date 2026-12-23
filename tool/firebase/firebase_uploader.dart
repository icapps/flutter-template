// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:io';

import 'android_firebase_uploader.dart';
import 'ios_firebase_uploader.dart';

Future<void> main(List<String> args) async {
  try {
    final platform = args[0].toLowerCase();
    final packageNameOrFlavor = args[1];
    if (platform == 'android') {
      final symbolsDirectory = args[2];
      final package = args.length > 3 ? args[3] : null;
      await checkIfFirebaseCliIsInstalled();
      await uploadAndroidSymbols(packageNameOrFlavor, Directory(symbolsDirectory), package);
    } else if (platform == 'ios') {
      final package = args.length > 2 ? args[2] : null;
      await uploadIosSymbols(packageNameOrFlavor, package);
    } else {
      throw Exception('Platform `$platform` not supported, Supported platforms: `android, ios`');
    }
  } on Exception catch (error) {
    print('Failed to complete the firebase uploader:');
    print(error);
    exit(-1);
  }
}

Future<void> runProcess(String command, List<String> args) async {
  print('\n  $command ${args.join(' ')}\n');
  final process = await Process.start(command, args, mode: ProcessStartMode.inheritStdio);
  final exitCode = await process.exitCode;
  if (exitCode != 0) throw Exception('`$command` failed with exit code $exitCode');
}
