import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_sheet_header.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../providers/library_sort_provider.dart';
import '../../../providers/vn_filter_providers.dart';

class LibrarySortButton extends ConsumerWidget {
  const LibrarySortButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Sort Library',
      icon: const Icon(Icons.sort_rounded),
      onPressed: () async {
        final sort = ref.read(librarySortProvider);
        final selection = await showAppBottomSheet<VnSortState>(
          context,
          builder: (context) => SingleChildScrollView(
            padding: EdgeInsets.only(bottom: contentBottomPadding(context)),
            child: Column(
              children: [
                const AppSheetHeader(title: 'Sort Library'),
                for (final field in librarySortFields.entries)
                  ListTile(
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 20,
                      end: 12,
                    ),
                    title: Text(field.value),
                    selected: sort.field == field.key,
                    trailing: sort.field != field.key
                        ? null
                        : SizedBox(
                            width: kMinInteractiveDimension,
                            child: Icon(
                              sort.descending
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              semanticLabel: sort.descending
                                  ? 'Descending'
                                  : 'Ascending',
                            ),
                          ),
                    onTap: () => Navigator.pop(
                      context,
                      VnSortState(
                        field: field.key,
                        descending: sort.field == field.key
                            ? !sort.descending
                            : field.key != 'title',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );

        if (context.mounted && selection != null) {
          await ref.read(librarySortProvider.notifier).select(selection);
        }
      },
    );
  }
}
