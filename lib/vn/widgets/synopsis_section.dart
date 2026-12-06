import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'expand_toggle_button.dart';
import 'spoiler_text.dart';

class SynopsisSection extends StatefulWidget {
  const SynopsisSection({super.key, required this.description});

  final String description;

  @override
  State<SynopsisSection> createState() => _SynopsisSectionState();
}

class _SynopsisSectionState extends State<SynopsisSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLong = widget.description.length > 220;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Story Line',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          alignment: Alignment.topLeft,
          child: SpoilerText(
            text: widget.description,
            maxLines: isLong && !_isExpanded ? 4 : null,
            overflow: isLong && !_isExpanded
                ? TextOverflow.ellipsis
                : TextOverflow.clip,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.appTextSecondary,
              height: 1.5,
            ),
          ),
        ),
        if (isLong)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: ExpandToggleButton(
              isExpanded: _isExpanded,
              onPressed: () => setState(() => _isExpanded = !_isExpanded),
            ),
          ),
      ],
    );
  }
}
