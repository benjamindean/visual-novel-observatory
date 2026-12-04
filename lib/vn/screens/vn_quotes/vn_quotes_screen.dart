import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../settings/providers/settings_provider.dart';
import '../../../theme/app_theme.dart';
import '../../models/vndb_catalog.dart';
import '../../providers/vndb_discovery_providers.dart';
import '../../widgets/spoiler_text.dart';
import '../catalog/widgets/catalog_page_view.dart';

class VnQuotesScreen extends ConsumerStatefulWidget {
  const VnQuotesScreen({super.key, required this.vnId});

  final String vnId;

  @override
  ConsumerState<VnQuotesScreen> createState() => VnQuotesScreenState();
}

class VnQuotesScreenState extends ConsumerState<VnQuotesScreen> {
  bool _isRevealed = false;
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final hideExplicit = ref.watch(
      settingsProvider.select((settings) => settings.disableExplicitContent),
    );
    final provider = novelQuotesProvider((widget.vnId, _page));

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: AppBar(title: const Text('Quotes')),
      body: hideExplicit
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Quotes are hidden while Disable Explicit Content is on.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : !_isRevealed
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  const Text('Quotes may contain spoilers.'),
                  FilledButton(
                    onPressed: () => setState(() => _isRevealed = true),
                    child: const Text('Reveal Quotes'),
                  ),
                ],
              ),
            )
          : CatalogPageView<VnQuote>(
              result: ref.watch(provider),
              page: _page,
              onPageChanged: (page) => setState(() => _page = page),
              onRetry: () => ref.invalidate(provider),
              emptyMessage: 'No quotes listed.',
              itemBuilder: (context, quote) => ListTile(
                title: SpoilerText(text: quote.quote),
                subtitle: Text(
                  [
                    if (quote.character case final CatalogEntry character)
                      character.name,
                    'Score ${quote.score}',
                  ].join(' • '),
                ),
              ),
            ),
    );
  }
}
