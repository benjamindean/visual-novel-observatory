import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

Future<ShareResult> shareText(BuildContext context, String text) {
  final box = context.findRenderObject() as RenderBox;

  HapticFeedback.lightImpact();

  return SharePlus.instance.share(
    ShareParams(
      text: text,
      sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}
