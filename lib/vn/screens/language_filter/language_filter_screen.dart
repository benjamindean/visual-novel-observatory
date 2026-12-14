import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../theme/app_theme.dart';
import '../../constants/vndb_languages.dart';
import '../../widgets/bottom_action_bar.dart';
import '../filter/filter_picker_body.dart';
import 'widgets/language_filter_list_tile.dart';

class LanguageFilterScreen extends StatefulWidget {
  const LanguageFilterScreen({
    super.key,
    required this.initialLanguageIds,
  });

  final List<String> initialLanguageIds;

  @override
  State<LanguageFilterScreen> createState() => LanguageFilterScreenState();
}

class LanguageFilterScreenState extends State<LanguageFilterScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedLanguageIds = {};

  String _query = '';

  @override
  void initState() {
    super.initState();

    _selectedLanguageIds.addAll(widget.initialLanguageIds);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setQuery(String query) {
    setState(() {
      _query = query.trim().toLowerCase();
    });
  }

  void _toggleLanguage(VndbLanguage language) {
    setState(() {
      if (!_selectedLanguageIds.remove(language.id)) {
        _selectedLanguageIds.add(language.id);
      }
    });
  }

  List<String> _orderedSelection() {
    return vndbLanguages
        .where((language) => _selectedLanguageIds.contains(language.id))
        .map((language) => language.id)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayLanguages = _query.isEmpty
        ? vndbLanguages
        : vndbLanguages.where((language) {
            return language.id.toLowerCase().contains(_query) ||
                language.label.toLowerCase().contains(_query);
          }).toList();
    final orderedLanguages = [
      ...displayLanguages.where(
        (language) => _selectedLanguageIds.contains(language.id),
      ),
      ...displayLanguages.where(
        (language) => !_selectedLanguageIds.contains(language.id),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text(
          'Filter by Languages',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: context.colorScheme.error,
            ),
            onPressed: _selectedLanguageIds.isEmpty
                ? null
                : () => setState(_selectedLanguageIds.clear),
            child: const Text('Clear'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        label: 'Save Languages',
        badgeCount: _selectedLanguageIds.length,
        onPressed: () {
          Navigator.of(context).pop(_orderedSelection());
        },
      ),
      body: FilterPickerBody(
        controller: _searchController,
        onChanged: _setQuery,
        hintText: 'Search languages...',
        child: displayLanguages.isEmpty
            ? AppEmptyState(
                icon: Icons.translate_rounded,
                message:
                    'No languages found matching "${_searchController.text.trim()}"',
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: orderedLanguages.length,
                itemBuilder: (context, index) {
                  final language = orderedLanguages[index];

                  return LanguageFilterListTile(
                    language: language,
                    isSelected: _selectedLanguageIds.contains(language.id),
                    onTap: () => _toggleLanguage(language),
                  );
                },
              ),
      ),
    );
  }
}
