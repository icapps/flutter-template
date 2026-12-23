import 'package:flutter_template/util/logging/app_transactions.dart';
import 'package:flutter_template/util/logging/sentry_performance_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  late List<String?> transactions;
  late SentryPerformanceLogger sut;

  setUp(() async {
    transactions = [];
    // Everything is captured and dropped here, so nothing is sent.
    await Sentry.init(
      (options) => options
        ..dsn = 'https://key@localhost/1'
        ..traceLifecycle = SentryTraceLifecycle.static
        ..tracesSampleRate = 1
        ..beforeSendTransaction = (transaction, hint) {
          transactions.add(transaction.transaction);
          return null;
        },
    );
    sut = SentryPerformanceLogger();
  });

  tearDown(Sentry.close);

  test('measures the app start once', () async {
    await sut.startAppLoadTransaction();
    await sut.finishAppLoadTransaction();
    await sut.finishAppLoadTransaction();

    expect(transactions, [AppTransactions.appLoad.name]);
  });

  test('ignores a second start and a second finish', () async {
    await sut.startTransaction(AppTransactions.appLoad);
    await sut.startTransaction(AppTransactions.appLoad);
    await sut.finishTransaction(AppTransactions.appLoad);
    await sut.finishTransaction(AppTransactions.appLoad);

    expect(transactions, [AppTransactions.appLoad.name]);
  });
}
