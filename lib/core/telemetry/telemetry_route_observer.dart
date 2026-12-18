import 'package:material_ui/material_ui.dart';

import 'app_telemetry.dart';

class TelemetryRouteObserver extends NavigatorObserver {
  TelemetryRouteObserver({required this.novelRouteName});

  final String novelRouteName;

  void _recordRoute(Route<dynamic>? route) {
    final name = route?.settings.name;
    final interaction = switch (name) {
      '/detail' => AppInteraction.novelOpened,
      '/character' => AppInteraction.characterOpened,
      '/gallery' => AppInteraction.galleryOpened,
      '/settings' => AppInteraction.settingsOpened,
      '/catalog' ||
      '/catalog-profile' ||
      '/catalog-works' => AppInteraction.catalogOpened,
      _ when name == novelRouteName => AppInteraction.novelOpened,
      _ => null,
    };

    if (interaction != null) {
      AppTelemetry.instance.record(interaction);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _recordRoute(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _recordRoute(newRoute);
  }
}
