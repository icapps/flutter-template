import 'package:flutter_template/util/logging/log_types.dart';
import 'package:flutter_template/util/logging/sentry_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart' hide SentryLogger;

void main() {
  late List<SentryLog> logs;
  late List<SentryEvent> events;

  setUp(() async {
    logs = [];
    events = [];
    // Everything is captured and dropped here, so nothing is sent.
    await Sentry.init(
      (options) => options
        ..dsn = 'https://key@localhost/1'
        ..beforeSendLog = (log, hint) {
          logs.add(log);
          return null;
        }
        ..beforeSend = (event, hint) {
          events.add(event);
          return null;
        },
    );
  });

  tearDown(Sentry.close);

  final loggers = <SentryLogLevel, void Function(String message, {LogType? type})>{
    SentryLogLevel.debug: SentryLogger.logDebug,
    SentryLogLevel.info: SentryLogger.logInfo,
    SentryLogLevel.warn: SentryLogger.logWarning,
    SentryLogLevel.error: SentryLogger.logError,
    SentryLogLevel.fatal: SentryLogger.logFatal,
  };

  for (final MapEntry(key: level, value: logger) in loggers.entries) {
    test('logs a ${level.value} message with its type', () async {
      logger('message', type: LogType.login);
      await pumpEventQueue();

      expect(logs.single.level, level);
      expect(logs.single.body, 'message');
      expect(logs.single.attributes['subtype']?.value, 'LOGIN');
    });

    test('logs a ${level.value} message without a type', () async {
      logger('message');
      await pumpEventQueue();

      expect(logs.single.attributes.containsKey('subtype'), false);
    });
  }

  test('captures an exception with its message', () async {
    SentryLogger.captureException(Exception('failed'), stackTrace: StackTrace.current, message: 'Saving the todo');
    await pumpEventQueue();

    expect(events.single.throwable.toString(), contains('failed'));
    expect(events.single.message?.formatted, 'Saving the todo');
  });
}
