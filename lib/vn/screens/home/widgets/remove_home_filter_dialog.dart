import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_confirmation_dialog.dart';

Future<bool> showRemoveHomeFilterDialog(BuildContext context, String title) {
  return showAppConfirmationDialog(
    context: context,
    title: 'Remove filter tab?',
    message: 'Remove "$title" from Home?',
    confirmLabel: 'Remove',
  );
}
