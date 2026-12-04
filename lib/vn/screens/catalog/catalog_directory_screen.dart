import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../models/vndb_catalog.dart';
import '../../widgets/app_search_input.dart';
import 'widgets/catalog_directory_results.dart';
import 'widgets/catalog_tab_bar.dart';

typedef CatalogDirectoryTarget = ({
  String title,
  String? traitId,
  String? staffId,
});

class CatalogDirectoryScreen extends StatefulWidget {
  const CatalogDirectoryScreen({super.key, this.target});

  final CatalogDirectoryTarget? target;

  @override
  State<CatalogDirectoryScreen> createState() => CatalogDirectoryScreenState();
}

class CatalogDirectoryScreenState extends State<CatalogDirectoryScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _search(String text) {
    final query = text.trim();

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      setState(() => _query = query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.target;

    return DefaultTabController(
      length: CatalogKind.values.length,
      child: Scaffold(
        backgroundColor: context.appBackground,
        appBar: AppBar(
          title: Text(target?.title ?? 'VNDB Catalog'),
          backgroundColor: context.appBackground,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              if (target == null) const CatalogTabBar(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: AppSearchInput(
                  controller: _controller,
                  hintText: target == null
                      ? 'Search catalog...'
                      : 'Search characters...',
                  onChanged: _search,
                ),
              ),
              Expanded(
                child: target == null
                    ? TabBarView(
                        children: [
                          for (final kind in CatalogKind.values)
                            CatalogDirectoryResults(
                              key: ValueKey((kind, _query)),
                              kind: kind,
                              query: _query,
                            ),
                        ],
                      )
                    : CatalogDirectoryResults(
                        key: ValueKey(_query),
                        kind: CatalogKind.character,
                        query: _query,
                        traitId: target.traitId,
                        staffId: target.staffId,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
