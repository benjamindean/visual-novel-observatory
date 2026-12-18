import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/updates/app_update_release.dart';

import '../models/visual_novel.dart';
import '../services/vn_release_notifications.dart';

class ReleaseNotificationRouteListener extends ConsumerStatefulWidget {
  const ReleaseNotificationRouteListener({
    super.key,
    required this.onOpen,
    required this.child,
  });

  final ValueChanged<VisualNovel> onOpen;
  final Widget child;

  @override
  ConsumerState<ReleaseNotificationRouteListener> createState() =>
      ReleaseNotificationRouteListenerState();
}

class ReleaseNotificationRouteListenerState
    extends ConsumerState<ReleaseNotificationRouteListener> {
  StreamSubscription<String>? _subscription;
  String? _lastPayload;

  @override
  void initState() {
    super.initState();
    if (VnReleaseNotifications.isSupported) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_listen());
        }
      });
    }
  }

  Future<void> _listen() async {
    final notifications = ref.read(releaseNotificationsProvider);

    _subscription = notifications.opened.listen(_open);
    try {
      final payload = await notifications.initialPayload();

      if (payload != null) {
        _open(payload);
      }
    } catch (error, stackTrace) {
      developer.log(
        'Could not load the release notification that opened Observatory.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _open(String payload) {
    if (!mounted || _lastPayload == payload) {
      return;
    }

    final updateUri = appUpdateUriFromPayload(payload);

    if (updateUri != null) {
      _lastPayload = payload;
      unawaited(_openUpdate(updateUri));
      return;
    }

    final vn = VnReleaseNotifications.novelFromPayload(payload);
    if (vn != null) {
      _lastPayload = payload;
      widget.onOpen(vn);
    }
  }

  Future<void> _openUpdate(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // The update remains accessible through the Settings screen.
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
