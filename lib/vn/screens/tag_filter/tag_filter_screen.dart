import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_back_button.dart';
import '../../../settings/providers/settings_provider.dart';
import '../../../theme/app_theme.dart';
import '../../models/vn_tag.dart';
import '../../providers/vn_tags_providers.dart';
import '../../widgets/bottom_action_bar.dart';
import '../filter/filter_picker_body.dart';
import 'tag_filter_caching_placeholder.dart';
import 'tag_filter_error.dart';
import 'widgets/tag_filter_results.dart';

class TagFilterScreen extends ConsumerStatefulWidget {
  final List<VnTag> initialTags;

  const TagFilterScreen({super.key, required this.initialTags});

  @override
  ConsumerState<TagFilterScreen> createState() => _TagFilterScreenState();
}

class _TagFilterScreenState extends ConsumerState<TagFilterScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final _selected = {for (final tag in widget.initialTags) tag.id: tag};
  Timer? _searchDebounceTimer;
  String _query = '';

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _scheduleSearch(String query) {
    final trimmed = query.trim();

    _searchDebounceTimer?.cancel();

    if (trimmed.isEmpty) {
      setState(() => _query = '');

      return;
    }

    _searchDebounceTimer = Timer(
      const Duration(milliseconds: 200),
      () => setState(() => _query = trimmed),
    );
  }

  void _toggleTag(VnTag tag) {
    setState(() {
      if (_selected.remove(tag.id) == null) {
        _selected[tag.id] = tag;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hideSexualContent = ref.watch(
      settingsProvider.select((settings) => settings.blurSexualContent),
    );
    final tags = ref.watch(localTagsProvider);
    final unavailable =
        tags.tags.isEmpty && (tags.isLoading || tags.errorMessage != null);
    final visibleIds = {
      for (final tag in _selected.values)
        if (!hideSexualContent || tag.category != 'ero') tag.id,
    };

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text(
          'Filter by Tags',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: context.colorScheme.error,
            ),
            onPressed: unavailable || visibleIds.isEmpty
                ? null
                : () => setState(() => visibleIds.forEach(_selected.remove)),
            child: const Text('Clear'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: unavailable
          ? null
          : BottomActionBar(
              label: 'Save Tags',
              badgeCount: visibleIds.length,
              onPressed: () =>
                  Navigator.of(context).pop(_selected.values.toList()),
            ),
      body: unavailable
          ? tags.isLoading
                ? TagFilterCachingPlaceholder(progress: tags.progress)
                : TagFilterError(message: tags.errorMessage!)
          : FilterPickerBody(
              controller: _searchController,
              onChanged: _scheduleSearch,
              hintText: 'Search tags (e.g. Magic, Female Protagonist)...',
              child: TagFilterResults(
                query: _query,
                selectedIds: visibleIds,
                onToggle: _toggleTag,
              ),
            ),
    );
  }
}
