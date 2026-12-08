import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/vn_providers.dart';

import '../../widgets/app_search_input.dart';
import '../../../core/navigation/app_navigation_scope.dart';
import '../../../theme/app_theme.dart';
import 'widgets/search_body.dart';
import '../../providers/search_category_providers.dart';
import 'widgets/search_category_button.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    final query = ref.read(searchScreenQueryProvider);

    ref.read(vnSearchProvider.notifier);

    _searchController.text = query;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool _handleScrollNotification(ScrollUpdateNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical ||
        (notification.scrollDelta ?? 0) <= 0 ||
        ref.read(searchCategoryProvider) != SearchCategory.novels) {
      return false;
    }

    if (notification.metrics.pixels >=
        notification.metrics.maxScrollExtent - 200) {
      ref.read(vnSearchProvider.notifier).fetchVns();
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(searchDoubleTapProvider, (previous, next) {
      if (next > 0) {
        _searchFocusNode.requestFocus();
      }
    });

    ref.listen<String>(searchScreenQueryProvider, (previous, next) {
      if (_searchController.text != next) {
        _searchController.text = next;
      }
    });

    return Scaffold(
      bottomNavigationBar: AppNavigationScope.barOf(context),
      backgroundColor: context.appBackground,
      body: Stack(
        children: [
          NotificationListener<ScrollUpdateNotification>(
            onNotification: _handleScrollNotification,
            child: const SearchBody(),
          ),

          // Floating organic bottom search bar (thumb-stretch aware)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
              child: AppSearchInput(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (val) {
                  ref.read(searchScreenQueryProvider.notifier).update(val);
                },
                hintText: ref.watch(searchCategoryProvider).placeholder,
                trailing: const SearchCategoryButton(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
