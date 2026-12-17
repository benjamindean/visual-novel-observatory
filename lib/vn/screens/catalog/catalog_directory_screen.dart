import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../models/vndb_catalog.dart';
import '../../widgets/detail_app_bar.dart';
import '../../widgets/floating_search_body.dart';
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
    final searchInset = FloatingSearchBody.bottomInsetOf(context);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).top -
        keyboardHeight;
    // Keep a character row accessible above the keyboard in landscape.
    final compact = keyboardHeight > 0 && availableHeight < 240;
    final returnButtonHeight = compact
        ? 0.0
        : ReturnToVnButton.bottomInsetOf(context);

    return Scaffold(
      backgroundColor: context.appBackground,
      floatingActionButton: returnButtonHeight == 0
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: searchInset),
              child: const ReturnToVnButton(),
            ),
      appBar: compact
          ? null
          : DetailAppBar(
              title: target.title,
              subtitle: target.staffId == null
                  ? 'Characters'
                  : 'Voiced characters',
            ),
      body: FloatingSearchBody(
        controller: _controller,
        hintText: 'Search for characters',
        onChanged: _search,
        child: CatalogDirectoryResults(
          key: ValueKey(_query),
          kind: CatalogKind.character,
          query: _query,
          traitId: target.traitId,
          staffId: target.staffId,
          bottomInset: searchInset,
          floatingActionButtonHeight: returnButtonHeight,
        ),
      ),
    );
  }
}
