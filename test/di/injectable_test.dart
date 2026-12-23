import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/database/flutter_template_database.dart';
import 'package:flutter_template/di/environments.dart';
import 'package:flutter_template/di/injectable.dart';
import 'package:flutter_template/repository/secure_storage/secure_storage.dart';
import 'package:flutter_template/util/env/flavor_config.dart';
import 'package:flutter_template/viewmodel/global/global_viewmodel.dart';
import 'package:flutter_template/viewmodel/login/login_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icapps_architecture/icapps_architecture.dart';
import 'package:material_ui/material_ui.dart';

const _connectivityChannel = MethodChannel('dev.fluttercommunity.plus/connectivity');

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(_connectivityChannel, (_) async => ['wifi']);
    FlavorConfig(
      flavor: Flavor.test,
      name: 'injectable_test',
      color: Colors.amber,
      values: const FlavorValues(
        baseUrl: 'https://localhost/',
        logNetworkInfo: false,
        showFullErrorMessages: false,
        dsn: '',
      ),
    );
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(_connectivityChannel, null);
    await getIt.reset();
  });

  for (final environment in [Environments.dev, Environments.prod, Environments.dummy]) {
    test('resolves the dependencies of the $environment environment', () async {
      await configureDependencies(environment);
      addTearDown(getIt<FlutterTemplateDatabase>().close);

      expect(getIt<Dio>().options.baseUrl, 'https://localhost/');
      expect(getIt<Dio>().interceptors.whereType<CombiningSmartInterceptor>(), hasLength(1));
      expect(getIt<SimpleKeyValueStorage>(), isA<SecureStorage>());
      expect(getIt<GlobalViewModel>(), isNotNull);
      expect(getIt<LoginViewModel>(), isNotNull);
    });
  }

  test('parseJson decodes in the background', () async {
    expect(await parseJson('{"id": 1}'), {'id': 1});
  });
}
