import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../constants/vndb_languages.dart';
import '../../../models/vndb_catalog.dart';
import '../../../widgets/spoiler_text.dart';

class CatalogProfileSummary extends StatelessWidget {
  const CatalogProfileSummary({super.key, required this.entry});

  final CatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    final language = entry.lang;
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: context.appTextSecondary,
      height: 1.5,
    );
    final metadata = [
      if (entry.original case final String original when original != entry.name)
        original,
      if (entry.groupName case final String group) group,
      if (language != null)
        vndbLanguageById(language)?.label ?? language.toUpperCase(),
      if (entry.type case 'co') 'Company',
      if (entry.type case 'in') 'Individual',
      if (entry.type case 'ng') 'Amateur group',
      if (entry.category case 'cont') 'Content tag',
      if (entry.category case 'tech') 'Technical tag',
      if (entry.category case 'ero') 'Sexual content tag',
      if (entry.vnCount case final int count) '$count visual novels',
      if (entry.characterCount case final int count) '$count characters',
    ];
    final aliases = entry.aliases
        .where((alias) => alias != entry.name && alias != entry.original)
        .toSet();

    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (metadata.isNotEmpty)
          Text(
            metadata.join(' \u2022 '),
            style: textStyle,
          ),
        if (entry.description case final String description
            when description.trim().isNotEmpty)
          SpoilerText(text: description, style: textStyle),
        if (aliases.isNotEmpty)
          Text('Also known as ${aliases.join(', ')}', style: textStyle),
      ],
    );
  }
}
