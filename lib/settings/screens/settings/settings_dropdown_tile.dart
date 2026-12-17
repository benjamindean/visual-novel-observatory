import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

class SettingsDropdownTile<T extends Object> extends StatelessWidget {
  const SettingsDropdownTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: context.appTextPrimary,
          ),
        ),
        Text(subtitle, style: context.appTileSubtitle),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth <
              21 * MediaQuery.textScalerOf(context).scale(14);
          final dropdown = DropdownButton<T>(
            value: value,
            items: items,
            itemHeight: null,
            isExpanded: stacked,
            dropdownColor: context.appSurface,
            underline: const SizedBox.shrink(),
            alignment: stacked
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            onChanged: (choice) {
              if (choice != null && choice != value) {
                onChanged(choice);
              }
            },
          );

          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [heading, dropdown],
            );
          }

          return Row(
            spacing: 8,
            children: [
              Expanded(child: heading),
              dropdown,
            ],
          );
        },
      ),
    );
  }
}
