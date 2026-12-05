import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../utils/vndb_character_name.dart';
import '../../../widgets/detail_section_status.dart';
import '../../../widgets/spoiler_text.dart';

class VnQuoteList extends ConsumerStatefulWidget {
  const VnQuoteList({super.key, required this.vnId});

  final String vnId;

  @override
  ConsumerState<VnQuoteList> createState() => VnQuoteListState();
}

class VnQuoteListState extends ConsumerState<VnQuoteList> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final provider = novelQuotesProvider((widget.vnId, _page));
    final theme = Theme.of(context);

    return ref
        .watch(provider)
        .when(
          skipLoadingOnRefresh: false,
          data: (data) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              if (data.entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No quotes listed.'),
                ),
              for (final quote in data.entries) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SpoilerText(
                        key: ValueKey(quote.id),
                        text: quote.quote,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                      Text(
                        [
                          if (quote.character?.name case final String name
                              when hasNamedCharacter(name))
                            name,
                          'Score ${quote.score}',
                        ].join(' \u2022 '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: context.appTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_page > 1 || data.hasMore)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _page > 1
                          ? () => setState(() => _page--)
                          : null,
                      child: const Text('Previous'),
                    ),
                    TextButton(
                      onPressed: data.hasMore
                          ? () => setState(() => _page++)
                          : null,
                      child: const Text('Next'),
                    ),
                  ],
                ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => DetailSectionStatus(
            message: 'Could not load quotes.',
            onRetry: () => ref.invalidate(provider),
          ),
        );
  }
}
