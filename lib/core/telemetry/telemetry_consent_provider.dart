import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/app_storage.dart';
import 'app_telemetry.dart';

final telemetryConsentProvider =
    AsyncNotifierProvider<TelemetryConsentNotifier, bool>(
      TelemetryConsentNotifier.new,
    );

class TelemetryConsentNotifier extends AsyncNotifier<bool> {
  @override
  bool build() =>
      AppTelemetry.isConfigured &&
      AppStorage.mainBox.get(AppTelemetry.consentKey) == true;

  Future<void> setEnabled(bool value) async {
    if (state.isLoading || !AppTelemetry.isConfigured) {
      return;
    }

    final telemetry = AppTelemetry.instance;

    state = const AsyncLoading();
    try {
      if (value) {
        await AppStorage.mainBox.put(AppTelemetry.consentKey, true);

        if (!await telemetry.enable()) {
          await AppStorage.mainBox.put(AppTelemetry.consentKey, false);
          state = AsyncError(
            StateError('Could not enable diagnostics.'),
            StackTrace.current,
          );
          return;
        }
      } else {
        final closing = telemetry.disable();

        await AppStorage.mainBox.put(AppTelemetry.consentKey, false);
        await closing;
      }

      state = AsyncData(value);
    } catch (error, stack) {
      await telemetry.disable();
      state = AsyncError(error, stack);
    }
  }
}
