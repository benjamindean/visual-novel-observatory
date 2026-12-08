import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../settings/providers/settings_provider.dart';
import 'vn_quote_list.dart';
import 'vn_sheet_link.dart';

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

    return VnSheetLink(
      icon: Icons.format_quote_rounded,
      title: 'Quotes',
      subtitle: 'May contain spoilers',
      onTap: () => showAppBottomSheet<void>(
        context,
        builder: (context) => AppListSheet(
          title: 'Quotes',
          child: VnQuoteList(vnId: vnId),
        ),
      ),
    );
  }
}
