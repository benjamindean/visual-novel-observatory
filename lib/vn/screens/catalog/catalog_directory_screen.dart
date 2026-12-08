import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_back_button.dart';
import '../../../theme/app_theme.dart';
import '../../models/vndb_catalog.dart';
import '../../widgets/app_search_input.dart';
import '../../widgets/return_to_vn_button.dart';
import 'widgets/catalog_directory_results.dart';

typedef CatalogDirectoryTarget = ({
  String title,
  String? traitId,
  String? staffId,
});

class CatalogDirectoryScreen extends StatefulWidget {
  const CatalogDirectoryScreen({super.key, required this.target});

  final CatalogDirectoryTarget target;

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

    return Scaffold(
      backgroundColor: context.appBackground,
      floatingActionButton: const ReturnToVnButton(),
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          target.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: context.appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: AppSearchInput(
                controller: _controller,
                hintText: 'Search for characters',
                onChanged: _search,
              ),
            ),
            Expanded(
              child: CatalogDirectoryResults(
                key: ValueKey(_query),
                kind: CatalogKind.character,
                query: _query,
                traitId: target.traitId,
                staffId: target.staffId,
                floatingActionButtonHeight: ReturnToVnButton.bottomInsetOf(
                  context,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
