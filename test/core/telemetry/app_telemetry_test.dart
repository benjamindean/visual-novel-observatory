import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:visual_novel_observatory/core/telemetry/app_telemetry.dart';

void main() {
  test(
    'only allowlisted interaction counters are sent, with no dimensions',
    () {
      final id = SentryId.newId();
      final metric = SentryCounterMetric(
        timestamp: DateTime.utc(2026),
        name: AppInteraction.novelOpened.metric,
        value: 1,
        traceId: id,
        attributes: {'user.id': SentryAttribute.string('private')},
      );

      expect(sanitizeInteractionMetric(metric), same(metric));
      expect(metric.attributes, isEmpty);
      expect(metric.traceId, isNot(id));
      metric.name = 'arbitrary.private.data';
      expect(sanitizeInteractionMetric(metric), isNull);
    },
  );

  test('crash sanitization strips sensitive messages and HTTP metadata', () {
    final event = SentryEvent(
      user: SentryUser(id: 'private'),
      request: SentryRequest(url: 'https://example.test/private'),
      message: SentryMessage('private query'),
      exceptions: [
        SentryException(type: 'StateError', value: 'secret token'),
      ],
      tags: {'title': 'private'},
    );

    expect(sanitizeCrashEvent(event), same(event));
    expect(event.user, isNull);
    expect(event.request, isNull);
    expect(event.message, isNull);
    expect(event.tags, isEmpty);
    expect(event.exceptions!.single.value, '[redacted]');
    expect(event.exceptions!.single.type, 'StateError');
  });
}
