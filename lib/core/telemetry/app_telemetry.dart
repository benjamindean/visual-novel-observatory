import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

enum AppInteraction {
  appOpened('app.opened'),
  homeOpened('app.home_opened'),
  searchOpened('app.search_opened'),
  libraryOpened('app.library_opened'),
  settingsOpened('app.settings_opened'),
  novelOpened('app.novel_opened'),
  characterOpened('app.character_opened'),
  galleryOpened('app.gallery_opened'),
  catalogOpened('app.catalog_opened'),
  filterTabAdded('app.filter_tab_added'),
  filterTabEdited('app.filter_tab_edited'),
  filterTabRemoved('app.filter_tab_removed'),
  voteSaved('app.vote_saved'),
  labelsSaved('app.labels_saved'),
  updateChecked('app.update_checked');

  const AppInteraction(this.metric);

  final String metric;
}

/// The SDK is never initialized without saved, explicit consent.
/// Metrics have no user-supplied values, content identifiers or dimensions.
class AppTelemetry {
  AppTelemetry._();

  static final instance = AppTelemetry._();
  static const consentKey = 'settings_anonymous_diagnostics';
  static const _dsn = String.fromEnvironment('SENTRY_DSN');

  static bool get isConfigured {
    final uri = Uri.tryParse(_dsn);

    return kReleaseMode &&
        uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isNotEmpty;
  }

  bool _enabled = false;

  Future<bool> enable() async {
    if (!isConfigured) {
      return false;
    }

    if (_enabled && Sentry.isEnabled) {
      return true;
    }

    _enabled = true;

    try {
      await SentryFlutter.init((options) {
        options.dsn = _dsn;
        options.environment = 'production';
        options.sendDefaultPii = false;
        options.enableAutoSessionTracking = false;
        options.enableAutoNativeBreadcrumbs = false;
        options.enableUserInteractionBreadcrumbs = false;
        options.enableUserInteractionTracing = false;
        options.enablePrintBreadcrumbs = false;
        options.maxBreadcrumbs = 0;
        options.captureFailedRequests = false;
        options.captureNativeFailedRequests = false;
        options.sendClientReports = false;
        options.recordHttpBreadcrumbs = false;
        options.enableAutoPerformanceTracing = false;
        options.tracesSampleRate = null;
        options.attachScreenshot = false;
        options.attachViewHierarchy = false;
        options.replay.sessionSampleRate = 0;
        options.replay.onErrorSampleRate = 0;
        options.beforeSendTransaction = (_, _) => null;
        options.beforeSendLog = (_, _) => null;
        options.beforeSendMetric = (metric, _) =>
            _enabled ? sanitizeInteractionMetric(metric) : null;
        options.beforeSend = (event, _) =>
            _enabled ? sanitizeCrashEvent(event) : null;
      });

      if (!Sentry.isEnabled) {
        _enabled = false;
      }

      return _enabled;
    } catch (_) {
      await disable();
      return false;
    }
  }

  Future<void> disable() async {
    // Drop new captures immediately, including while the SDK closes.
    _enabled = false;
    try {
      await Sentry.close();
    } catch (_) {
      // Diagnostics must never prevent access to the app.
    }
  }

  void record(AppInteraction interaction) {
    if (!_enabled || !Sentry.isEnabled) {
      return;
    }

    try {
      Sentry.metrics.count(interaction.metric, 1);
    } catch (_) {
      // Metrics must not affect navigation or successful user actions.
    }
  }
}

SentryMetric? sanitizeInteractionMetric(SentryMetric metric) {
  if (metric.type != 'counter' ||
      !AppInteraction.values.any((event) => event.metric == metric.name)) {
    return null;
  }

  // Remove SDK-enriched identifiers and avoid a shared trace correlation ID.
  metric.attributes = {};
  metric.value = 1;
  metric.traceId = SentryId.newId();
  metric.spanId = null;

  return metric;
}

SentryEvent sanitizeCrashEvent(SentryEvent event) {
  // Exception messages, HTTP metadata, and UI breadcrumbs can contain tokens,
  // searches, titles or private VNDB activity. Preserve diagnostic stack frames.
  event
    ..user = null
    ..request = null
    ..message = null
    ..serverName = null
    ..transaction = null
    ..culprit = null
    ..breadcrumbs = []
    ..tags = {}
    // ignore: deprecated_member_use
    ..extra = {}
    ..contexts = Contexts()
    ..threads = null;

  for (final exception in event.exceptions ?? <SentryException>[]) {
    exception.value = '[redacted]';
    exception.mechanism?.data = null;

    for (final frame in exception.stackTrace?.frames ?? <SentryStackFrame>[]) {
      frame.absPath = null;
      frame.contextLine = null;
    }
  }

  return event;
}
