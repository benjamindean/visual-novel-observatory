import 'package:material_ui/material_ui.dart';

import '../../core/widgets/sliver_loading_indicator.dart';
import 'detail_section_status.dart';

class VnListLoadMore extends StatelessWidget {
  const VnListLoadMore({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final error = errorMessage;

    if (isLoading) {
      return const SliverLoadingIndicator();
    }

    return SliverToBoxAdapter(
      child: error == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.all(20),
              child: DetailSectionStatus.error(
                message: error,
                onRetry: onRetry,
              ),
            ),
    );
  }
}
