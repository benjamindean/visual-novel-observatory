import '../../../core/widgets/app_back_button.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/vn_providers.dart';
import 'widgets/tag_profile_header.dart';
import 'widgets/tag_home_filter_button.dart';
import '../../models/vn_tag.dart';
import '../../widgets/vn_card.dart';
import '../../../theme/app_theme.dart';
import '../../../core/widgets/content_bottom_padding.dart';
import '../../../core/widgets/sliver_bottom_padding.dart';
import '../../widgets/vn_list_load_more.dart';

class VnByTagScreen extends ConsumerStatefulWidget {
  final String tagId;
  final String tagName;
  final String? tagCategory;

  const VnByTagScreen({
    super.key,
    required this.tagId,
    required this.tagName,
    this.tagCategory,
  });

  @override
  ConsumerState<VnByTagScreen> createState() => _VnByTagScreenState();
}

class _VnByTagScreenState extends ConsumerState<VnByTagScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(vnListByTagProvider(widget.tagId).notifier).fetchVns();
    }
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(vnListByTagProvider(widget.tagId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tagName),
        backgroundColor: context.appBackground,
        elevation: 0,
        leading: const AppBackButton(),
      ),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: TagProfileHeader(tagId: widget.tagId)),
            SliverToBoxAdapter(
              child: TagHomeFilterButton(
                tag: VnTag(
                  id: widget.tagId,
                  name: widget.tagName,
                  category: widget.tagCategory,
                ),
              ),
            ),
            if (listState.isLoading)
              SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: context.appAccentTeal,
                  ),
                ),
              )
            else if (listState.errorMessage != null && listState.vns.isEmpty)
              SliverFillRemaining(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: context.colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${listState.errorMessage}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref
                              .read(vnListByTagProvider(widget.tagId).notifier)
                              .resetAndFetch(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (listState.vns.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open_rounded,
                          size: 64,
                          color: context.appTextMuted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Visual Novels',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.appTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No visual novels found for this tag.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: context.appTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2 / 3,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final vn = listState.vns[index];

                    return VnCard(
                      vn: vn,
                      onTap: () {
                        context.push('/detail', extra: vn);
                      },
                    );
                  }, childCount: listState.vns.length),
                ),
              ),
              VnListLoadMore(
                isLoading: listState.isLoadMore,
                errorMessage: listState.errorMessage,
                onRetry: () => ref
                    .read(vnListByTagProvider(widget.tagId).notifier)
                    .retry(),
              ),
              SliverBottomPadding(height: contentBottomPadding(context)),
            ],
          ],
        ),
      ),
    );
  }
}
