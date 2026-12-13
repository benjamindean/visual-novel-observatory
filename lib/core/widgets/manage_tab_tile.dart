import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class ManageTabTile extends StatelessWidget {
  const ManageTabTile({
    super.key,
    required this.title,
    required this.grip,
    this.onEdit,
    this.onRemove,
  });

  final String title;
  final Widget grip;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onEdit != null)
                IconButton(
                  tooltip: 'Edit filter',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
              if (onRemove != null)
                IconButton(
                  tooltip: 'Remove filter',
                  color: context.colorScheme.error,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              grip,
            ],
          ),
        ),
      ),
    );
  }
}
