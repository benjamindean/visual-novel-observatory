import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../models/vn_character.dart';
import '../../models/vn_voice_actor.dart';
import '../../models/vndb_catalog.dart';
import '../../providers/vndb_discovery_providers.dart';
import 'widgets/catalog_page_view.dart';

typedef CatalogDirectoryTarget = ({
  String title,
  String? traitId,
  String? staffId,
});

class CatalogDirectoryScreen extends ConsumerStatefulWidget {
  const CatalogDirectoryScreen({super.key, this.target});

  final CatalogDirectoryTarget? target;

  @override
  ConsumerState<CatalogDirectoryScreen> createState() =>
      CatalogDirectoryScreenState();
}

class CatalogDirectoryScreenState
    extends ConsumerState<CatalogDirectoryScreen> {
  CatalogKind _kind = CatalogKind.character;
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  int _page = 1;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      setState(() {
        _query = text.trim();
        _page = 1;
      });
    });
  }

  void _open(CatalogEntry entry) {
    switch (_kind) {
      case CatalogKind.character:
        context.push(
          '/character',
          extra: VnVoiceActorAssociation(
            character: VnCharacter(
              id: entry.id,
              name: entry.name,
              original: entry.original,
            ),
          ),
        );
      case CatalogKind.tag:
        context.push(
          '/tag-list',
          extra: {'tagId': entry.id, 'tagName': entry.name},
        );
      case CatalogKind.trait || CatalogKind.staff || CatalogKind.producer:
        context.push(
          '/catalog-profile',
          extra: (kind: _kind, id: entry.id),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.target;
    final provider = catalogDirectoryProvider((
      kind: _kind,
      query: _query,
      traitId: target?.traitId,
      staffId: target?.staffId,
      page: _page,
    ));
    final result = ref.watch(provider);

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: AppBar(title: Text(target?.title ?? 'VNDB Catalog')),
      body: Column(
        children: [
          if (target == null)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 8,
                children: [
                  for (final kind in CatalogKind.values)
                    ChoiceChip(
                      label: Text(kind.label),
                      selected: kind == _kind,
                      onSelected: (_) {
                        _debounce?.cancel();
                        setState(() {
                          _kind = kind;
                          _query = _controller.text.trim();
                          _page = 1;
                        });
                      },
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search ${_kind.label.toLowerCase()}',
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: _search,
            ),
          ),
          Expanded(
            child: CatalogPageView<CatalogEntry>(
              result: result,
              page: _page,
              onPageChanged: (page) => setState(() => _page = page),
              onRetry: () => ref.invalidate(provider),
              itemBuilder: (context, entry) {
                final subtitle = entry.groupName ?? entry.original;

                return ListTile(
                  title: Text(entry.name),
                  subtitle: subtitle == null ? null : Text(subtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(entry),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
