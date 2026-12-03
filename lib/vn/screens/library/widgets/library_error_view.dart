import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../providers/vn_ulist_providers.dart';
import 'library_status_scroll_view.dart';

class LibraryErrorView extends ConsumerWidget {
  const LibraryErrorView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: LibraryStatusScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SelectableText(
              'Unable to sync library. $message',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => ref.invalidate(userUlistProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
