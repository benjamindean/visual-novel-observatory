import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../theme/app_theme.dart';
import '../../../providers/search_category_providers.dart';

class SearchCategoryButton extends ConsumerWidget {
  const SearchCategoryButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Search settings',
      icon: const Icon(Icons.settings_outlined),
      color: context.colorScheme.primary,
      onPressed: () async {
        final current = ref.read(searchCategoryProvider);

        FocusManager.instance.primaryFocus?.unfocus();

        final selected = await showAppBottomSheet<SearchCategory>(
          context,
          builder: (context) => AppListSheet(
            title: 'Search for',
            child: ListView(
              padding: EdgeInsets.only(
                bottom: contentBottomPadding(context),
              ),
              children: [
                for (final category in SearchCategory.values)
                  ListTile(
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 20,
                      end: 12,
                    ),
                    title: Text(
                      category.label[0].toUpperCase() +
                          category.label.substring(1),
                    ),
                    selected: category == current,
                    trailing: category == current
                        ? const SizedBox(
                            width: kMinInteractiveDimension,
                            child: Icon(Icons.check_rounded),
                          )
                        : null,
                    onTap: () => Navigator.pop(context, category),
                  ),
              ],
            ),
          ),
        );

        if (context.mounted && selected != null) {
          ref.read(searchCategoryProvider.notifier).select(selected);
        }
      },
    );
  }
}
