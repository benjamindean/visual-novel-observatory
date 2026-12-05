import 'package:material_ui/material_ui.dart';

double contentBottomPadding(BuildContext context, {double spacing = 24}) {
  return MediaQuery.paddingOf(context).bottom + spacing;
}
