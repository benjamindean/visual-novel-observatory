import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_paged_view.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../providers/vndb_discovery_providers.dart';
import '../../../widgets/detail_section_status.dart';
import 'vn_quote_tile.dart';

class VnQuoteList extends ConsumerStatefulWidget {
  const VnQuoteList({super.key, required this.vnId});

  final String vnId;

  @override
  ConsumerState<VnQuoteList> createState() => VnQuoteListState();
}

class VnQuoteListState extends ConsumerState<VnQuoteList> {
  int _page = 1;

  @override
  void didUpdateWidget(VnQuoteList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.vnId != widget.vnId) {
      _page = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = novelQuotesProvider((widget.vnId, _page));
    final result = ref.watch(provider);

    return AppPagedView(
      page: _page,
      hasNextPage: result.asData?.value.hasMore ?? false,
      onPageChanged: (page) => setState(() => _page = page),
      builder: (context, bottomPadding) => result.when(
        skipLoadingOnRefresh: false,
        data: (data) => data.entries.isEmpty
            ? Padding(
                padding: EdgeInsets.only(bottom: bottomPadding),
                child: const AppEmptyState(
                  icon: Icons.format_quote_rounded,
                  message: 'No quotes listed.',
                ),
              )
            : ListView.builder(
                key: ValueKey(_page),
                primary: false,
                padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPadding),
                itemCount: data.entries.length,
                itemBuilder: (context, index) => VnQuoteTile(
                  key: ValueKey(data.entries[index].id),
                  quote: data.entries[index],
                ),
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
