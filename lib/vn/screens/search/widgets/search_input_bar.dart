import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/search_category_providers.dart';
import '../../../providers/vn_search_providers.dart';
import '../../../widgets/app_search_input.dart';
import 'search_category_button.dart';
import 'search_filter_button.dart';

class SearchInputBar extends ConsumerWidget {
  const SearchInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(searchCategoryProvider);

    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: AppSearchInput(
                controller: controller,
                focusNode: focusNode,
                onChanged: ref.read(searchScreenQueryProvider.notifier).update,
                hintText: category.placeholder,
                trailing: const SearchCategoryButton(),
              ),
            ),
            if (category == SearchCategory.novels)
              ListenableBuilder(
                listenable: focusNode,
                child: const Padding(
                  padding: EdgeInsetsDirectional.only(start: 10),
                  child: SearchFilterButton(),
                ),
                builder: (context, button) => TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: focusNode.hasFocus ? 0 : 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  child: button,
                  builder: (context, factor, child) {
                    if (factor == 0) {
                      return const SizedBox(height: 56);
                    }

                    return Align(
                      widthFactor: factor,
                      heightFactor: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Transform.scale(
                        scale: factor,
                        alignment: AlignmentDirectional.centerEnd,
                        child: child,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
