import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../theme/app_theme.dart';
import '../../../providers/vn_providers.dart';
import '../../../widgets/app_settings_button.dart';
import '../../../widgets/app_icon_button.dart';

class SearchSliverAppBar extends ConsumerWidget {
  const SearchSliverAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return SliverAppBar(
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
      actions: [
        AppIconButton(
          tooltip: 'Browse VNDB catalog',
          icon: Icons.category_outlined,
          onPressed: () => context.push('/catalog'),
        ),
        const SizedBox(width: 8),
        const AppSettingsButton(),
        const SizedBox(width: 20),
      ],
    );
  }
}
