import 'package:flutter_template/util/sentry/sentry_drop_rule.dart';
import 'package:flutter_template/util/sentry/sentry_event_filter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

final class GeneralSentryEventFilter extends SentryEventFilter {
  GeneralSentryEventFilter({
    super.minimumLevelToKeep,
  }) : super.shared(
         defaultRules: rules,
       );

  static const _testExceptionMessage = 'This is a test exception';

  static final List<SentryDropRule> rules = [
    const SentryDropRule(
      id: 'debug_test_exception',
      matcher: _dropDebugTestException,
    ),
  ];

  @override
  bool get shouldApplyRules => true;

  @override
  SentryEvent? beforeSend(SentryEvent event, Hint hint) {
    return applyRules(event, hint);
  }

  static bool _dropDebugTestException(
    SentryEvent event,
    Hint hint,
  ) {
    if (_isDebugTestException(event.throwable)) {
      return true;
    }

    final exceptions = event.exceptions;
    if (exceptions == null) {
      return false;
    }

    return exceptions.any(
      (exception) =>
          _isDebugTestException(exception.throwable) ||
          (exception.type == 'StateError' &&
              (exception.value == 'Bad state: $_testExceptionMessage' ||
                  exception.value == _testExceptionMessage)),
    );
  }

  static bool _isDebugTestException(Object? throwable) {
    return throwable is StateError &&
        throwable.message == _testExceptionMessage;
  }
}
