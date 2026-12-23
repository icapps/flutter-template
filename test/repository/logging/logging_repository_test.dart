import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_template/repository/logging/base_logging_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icapps_architecture/icapps_architecture.dart';
import 'package:log_to_secure_file/log_to_secure_file.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import 'logging_repository_test.mocks.dart';

const _pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

class _LoggingRepository extends BaseLoggingRepository {
  final uploads = <DateTime, String>{};

  _LoggingRepository(super.secureLogStorage);

  @override
  Future<void> uploadFile(File file, DateTime date) async => uploads[date] = file.readAsStringSync();
}

@GenerateMocks([
  SecureLogStorage,
])
void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late MockSecureLogStorage storage;
  late Directory cacheDirectory;
  late _LoggingRepository sut;

  setUp(() {
    storage = MockSecureLogStorage();
    cacheDirectory = Directory.systemTemp.createTempSync('logging_repository_test');
    messenger.setMockMethodCallHandler(_pathProviderChannel, (_) async => cacheDirectory.path);
    sut = _LoggingRepository(storage);
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(_pathProviderChannel, null);
    cacheDirectory.deleteSync(recursive: true);
    LoggingFactory.configure(LoggingConfiguration());
  });

  test('stores what is logged after startLogging', () async {
    sut.startLogging();
    verify(storage.init()).calledOnce();

    staticLogger.info('Order saved');
    await pumpEventQueue();

    final lines = verify(storage.storeLogLine(captureAny)).captured.join('\n');
    expect(lines, contains('Order saved'));
  });

  test('uploads the log of the day and removes the temporary file', () async {
    final date = DateTime(2026, 1, 5);
    when(storage.getLogFromDate(date)).thenAnswer((_) async => ['line 1', 'line 2']);

    await sut.uploadLog(date);

    expect(sut.uploads, {date: 'line 1\nline 2'});
    expect(cacheDirectory.listSync(), isEmpty);
  });

  test('replaces a temporary file that was left behind', () async {
    final date = DateTime(2026, 1, 5);
    File('${cacheDirectory.path}${sut.tempLogPath}').writeAsStringSync('an older and much longer log');
    when(storage.getLogFromDate(date)).thenAnswer((_) async => ['new']);

    await sut.uploadLog(date);

    expect(sut.uploads, {date: 'new'});
  });
}
