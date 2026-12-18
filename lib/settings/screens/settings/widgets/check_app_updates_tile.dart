import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/telemetry/app_telemetry.dart';
import '../../../../core/updates/app_update_provider.dart';
import '../../../../core/widgets/app_toast.dart';

class CheckAppUpdatesTile extends ConsumerWidget {
  const CheckAppUpdatesTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(androidUpdatesProvider);
    final result = status.value;
    final update = result?.update;
    final subtitle = status.isLoading
        ? 'Checking GitHub releases…'
        : status.hasError
        ? 'Could not check for updates. Tap to retry.'
        : update != null
        ? 'Version ${update.version} is available.'
        : result != null
        ? 'You’re up to date (v${result.installedVersion}).'
        : 'Find the latest Android version on GitHub.';

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.system_update_alt),
          title: const Text('Check for updates'),
          subtitle: Text(subtitle),
          trailing: status.isLoading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          onTap: status.isLoading
              ? null
              : () {
                  AppTelemetry.instance.record(AppInteraction.updateChecked);
                  ref.read(androidUpdatesProvider.notifier).check(manual: true);
                },
        ),
        if (update != null && !status.isLoading && !status.hasError) ...[
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text('Download v${update.version}'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () async {
              var opened = false;

              try {
                opened = await launchUrl(
                  update.url,
                  mode: LaunchMode.externalApplication,
                );
              } catch (_) {
                // Show visible feedback if no browser can open the link.
              }

              if (!opened && context.mounted) {
                showAppToast(context, 'Could not open GitHub.', isError: true);
              }
            },
          ),
        ],
      ],
    );
  }
}
