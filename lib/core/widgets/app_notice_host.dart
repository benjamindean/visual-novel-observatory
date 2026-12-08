import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../api/network_notice_provider.dart';
import '../utils/error_utils.dart';
import 'app_toast.dart';

class AppNoticeHost extends ConsumerStatefulWidget {
  const AppNoticeHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppNoticeHost> createState() => _AppNoticeHostState();
}

class _AppNoticeHostState extends ConsumerState<AppNoticeHost> {
  @override
  Widget build(BuildContext context) {
    ref.listen(networkNoticeProvider, (wasUnavailable, isUnavailable) {
      if (isUnavailable && wasUnavailable != true) {
        showAppToast(context, vndbConnectionMessage, isError: true);
      }
    });

    return ToastificationWrapper(child: widget.child);
  }

  @override
  void dispose() {
    toastification.dismissAll(delayForAnimation: false);
    super.dispose();
  }
}
