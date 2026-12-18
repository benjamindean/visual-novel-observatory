import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_update_provider.dart';

class AppUpdateLifecycle extends ConsumerStatefulWidget {
  const AppUpdateLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppUpdateLifecycle> createState() => AppUpdateLifecycleState();
}

class AppUpdateLifecycleState extends ConsumerState<AppUpdateLifecycle> {
  AppLifecycleListener? _listener;

  @override
  void initState() {
    super.initState();

    if (AndroidUpdatesNotifier.isSupported) {
      _listener = AppLifecycleListener(onResume: _check);
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  void _check() {
    if (mounted) {
      unawaited(ref.read(androidUpdatesProvider.notifier).check());
    }
  }

  @override
  void dispose() {
    _listener?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
