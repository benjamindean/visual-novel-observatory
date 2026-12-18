import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/telemetry/app_telemetry.dart';
import '../../../../core/telemetry/telemetry_consent_provider.dart';

class TelemetryConsentTile extends ConsumerWidget {
  const TelemetryConsentTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!AppTelemetry.isConfigured) {
      return const ListTile(
        leading: Icon(Icons.privacy_tip_outlined),
        title: Text('Share diagnostics'),
        subtitle: Text('Not available in this build.'),
      );
    }

    final consent = ref.watch(telemetryConsentProvider);

    return SwitchListTile(
      secondary: const Icon(Icons.privacy_tip_outlined),
      title: const Text('Share diagnostics'),
      subtitle: Text(
        consent.hasError ? 'Could not change diagnostics. Please try again.' : 'Send anonymous interaction counts and crash reports to Sentry. No searches, VN titles or account identifiers.',
      ),
      value: consent.value ?? false,
      onChanged: consent.isLoading
          ? null
          : ref.read(telemetryConsentProvider.notifier).setEnabled,
    );
  }
}
