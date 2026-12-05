import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../settings/providers/settings_provider.dart';
import '../../../../theme/app_theme.dart';
import 'vn_quote_list.dart';

class VnQuotesSection extends ConsumerWidget {
  const VnQuotesSection({super.key, required this.vnId});

  final String vnId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hideQuotes = ref.watch(
      settingsProvider.select((settings) => settings.disableExplicitContent),
    );

    if (hideQuotes) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(
            Icons.format_quote_rounded,
            color: context.appAccentTeal,
          ),
          title: const Text('Quotes'),
          subtitle: const Text('May contain spoilers'),
          trailing: const Icon(Icons.keyboard_arrow_up_rounded),
          onTap: () => showAppBottomSheet<void>(
            context,
            builder: (context) => AppListSheet(
              title: 'Quotes',
              child: VnQuoteList(vnId: vnId),
            ),
          ),
        ),
      ),
    );
  }
}
