import 'dart:async';

import 'package:flutter_template/repository/logging/logging_repository.dart';
import 'package:flutter_template/viewmodel/log_detail/log_detail_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:log_to_secure_file/log_to_secure_file.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../util/test_extensions.dart';
import 'log_detail_viewmodel_test.mocks.dart';

@GenerateMocks([
  LoggingRepository,
  SecureLogStorage,
])
void main() {
  final date = DateTime(2026, 1, 5);
  late MockLoggingRepository loggingRepository;
  late MockSecureLogStorage secureLogStorage;
  late LogDetailViewModel sut;

  setUp(() async {
    loggingRepository = MockLoggingRepository();
    secureLogStorage = MockSecureLogStorage();
    when(secureLogStorage.getLogFromDate(date)).thenAnswer((_) async => ['line 1', 'line 2']);
    sut = LogDetailViewModel(secureLogStorage, loggingRepository);
    await sut.init(date.toIso8601String());
  });

  test('shows the lines of the day', () {
    expect(sut.logs, ['line 1', 'line 2']);
    expect(sut.isLoading, false);
  });

  test('shows the loader while the log uploads', () async {
    final upload = Completer<void>();
    when(loggingRepository.uploadLog(date)).thenAnswer((_) => upload.future);

    final result = sut.uploadLog();
    expect(sut.isLoading, true);

    upload.complete();
    await result;
    expect(sut.isLoading, false);
    verify(loggingRepository.uploadLog(date)).calledOnce();
  });
}
