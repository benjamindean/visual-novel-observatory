import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/app_theme.dart';
import '../../../providers/vn_providers.dart';
import '../../../widgets/app_settings_button.dart';

class SearchSliverAppBar extends ConsumerWidget {
  const SearchSliverAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final header = SliverAppBar(
      floating: true,
      snap: false,
      pinned: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: context.appBackground,
      titleSpacing: 20,
      centerTitle: false,
      title: GestureDetector(
        onDoubleTap: () {
          ref.read(searchDoubleTapProvider.notifier).increment();
        },
        child: Text(
          'Search',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      actions: const [
        AppSettingsButton(),
        SizedBox(width: 20),
      ],
    );

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        if (constraints.viewportMainAxisExtent < 240 &&
            View.of(context).viewInsets.bottom > 0) {
          return SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).top),
          );
        }

        return header;
      },
    );
  }
}
