import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_paged_view.dart';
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
    final result = ref.watch(provider);

    return AppPagedView(
      page: _page,
      hasNextPage: result.asData?.value.hasMore ?? false,
      onPageChanged: (page) => setState(() => _page = page),
      builder: (context, bottomPadding) => result.when(
        skipLoadingOnRefresh: false,
        data: (data) => ListView(
          key: ValueKey(_page),
          primary: false,
          padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPadding),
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
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => DetailSectionStatus.error(
          message: 'Could not load quotes.',
          onRetry: () => ref.invalidate(provider),
        ),
      ),
    );
  }
}
