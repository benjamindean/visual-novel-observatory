import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
        child: ExpansionTile(
          shape: const Border(),
          leading: Icon(
            Icons.format_quote_rounded,
            color: context.appAccentTeal,
          ),
          title: const Text('Quotes'),
          subtitle: Text(
            'May contain spoilers',
            style: TextStyle(color: context.appTextSecondary),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [VnQuoteList(vnId: vnId)],
        ),
      ),
    );
  }
}
