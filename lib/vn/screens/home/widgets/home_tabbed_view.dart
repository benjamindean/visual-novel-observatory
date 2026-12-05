import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../providers/vn_providers.dart';
import 'home_bottom_tab_bar.dart';
import 'home_tab_change_listener.dart';
import 'home_vn_tab_view.dart';

class HomeTabbedView extends ConsumerStatefulWidget {
  const HomeTabbedView({super.key});

  @override
  ConsumerState<HomeTabbedView> createState() => HomeTabbedViewState();
}

class HomeTabbedViewState extends ConsumerState<HomeTabbedView> {
  final _showTabBar = ValueNotifier(true);

  @override
  void dispose() {
    _showTabBar.dispose();
    super.dispose();
  }

  bool _onUserScroll(UserScrollNotification notification) {
    final metrics = notification.metrics;

    if (notification.depth != 0 || metrics.axis != Axis.vertical) {
      return false;
    }

    if (metrics.maxScrollExtent <= metrics.minScrollExtent ||
        notification.direction == ScrollDirection.forward) {
      _showTabBar.value = true;
    } else if (notification.direction == ScrollDirection.reverse) {
      _showTabBar.value = false;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final homeTabsState = ref.watch(homeTabsProvider);
    final tabs = homeTabsState.tabs;
    final selectedIndex = tabs.indexWhere(
      (tab) => tab.id == homeTabsState.selectedTabId,
    );
    final initialIndex = selectedIndex == -1 ? 0 : selectedIndex;
    final tabKey = ValueKey(
      '${tabs.map((tab) => tab.id).join(',')}:$initialIndex',
    );

    ref.listen(
      homeTabsProvider.select((state) => state.selectedTabId),
      (_, _) => _showTabBar.value = true,
    );

    return DefaultTabController(
      key: tabKey,
      length: tabs.length,
      initialIndex: initialIndex,
      child: HomeTabChangeListener(
        tabs: tabs,
        child: Scaffold(
          backgroundColor: context.appBackground,
          body: Stack(
            fit: StackFit.expand,
            children: [
              TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final tab in tabs)
                    if (tab.id == HomeTabIds.createFilter)
                      const SizedBox.shrink()
                    else
                      NotificationListener<UserScrollNotification>(
                        onNotification: _onUserScroll,
                        child: HomeVnTabView(tab: tab),
                      ),
                ],
              ),
              // Slide the tabs over the list without changing its viewport.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _showTabBar,
                  child: HomeBottomTabBar(tabs: tabs),
                  builder: (context, visible, child) => AnimatedSlide(
                    offset: visible ? Offset.zero : const Offset(0, 1),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: ExcludeSemantics(
                      excluding: !visible,
                      child: ExcludeFocus(
                        excluding: !visible,
                        child: IgnorePointer(ignoring: !visible, child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
