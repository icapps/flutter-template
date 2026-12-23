import 'package:flutter_template/util/env/flavor_config.dart';
import 'package:flutter_template/util/env/sentry_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  void seedFlavor(Flavor flavor) => FlavorConfig(
    flavor: flavor,
    name: flavor.name,
    color: Colors.amber,
    values: const FlavorValues(
      baseUrl: 'https://localhost/',
      logNetworkInfo: false,
      showFullErrorMessages: false,
      dsn: 'https://key@localhost/1',
    ),
  );

  Future<bool> isSent(SentryFlutterOptions options, SentryLogLevel level) async {
    final log = SentryLog(timestamp: DateTime(2026), traceId: SentryId.newId(), level: level, body: 'message', attributes: {});
    return await options.beforeSendLog!(log, Hint()) != null;
  }

  test('development sends everything', () {
    seedFlavor(Flavor.dev);
    final options = SentryConfig.development(SentryFlutterOptions());

    expect(options.dsn, 'https://key@localhost/1');
    expect(options.environment, 'development');
    expect(options.debug, true);
    expect(options.beforeSendLog, isNull);
  });

  final configs = <Flavor, SentryFlutterOptions Function(SentryFlutterOptions options)>{
    Flavor.alpha: SentryConfig.alpha,
    Flavor.beta: SentryConfig.beta,
    Flavor.prod: SentryConfig.prod,
  };

  for (final MapEntry(key: flavor, value: config) in configs.entries) {
    test('${flavor.name} leaves out the debug and info logs', () async {
      seedFlavor(flavor);
      final options = config(SentryFlutterOptions());

      expect(options.dsn, 'https://key@localhost/1');
      expect(options.environment, flavor.name);
      expect(options.debug, false);
      expect(await isSent(options, SentryLogLevel.debug), false);
      expect(await isSent(options, SentryLogLevel.info), false);
      expect(await isSent(options, SentryLogLevel.warn), true);
      expect(await isSent(options, SentryLogLevel.error), true);
    });
  }
}
