import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/app_theme.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../models/visual_novel.dart';
import '../../../providers/vn_providers.dart';

const Map<int, String> ratingDescriptions = {
  10: 'Masterpiece',
  9: 'Excellent',
  8: 'Very good',
  7: 'Good',
  6: 'Decent',
  5: 'Average',
  4: 'Bad',
  3: 'Very bad',
  2: 'Horrible',
  1: 'Worst ever',
};

Future<void> showVnVoteSheet(
  BuildContext context,
  VisualNovel vn,
) {
  return showAppBottomSheet<void>(
    context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return VnDetailVoteSheet(vn: vn);
    },
  );
}

class VnDetailVoteSheet extends ConsumerStatefulWidget {
  const VnDetailVoteSheet({
    super.key,
    required this.vn,
  });

  final VisualNovel vn;

  @override
  ConsumerState<VnDetailVoteSheet> createState() {
    return VnDetailVoteSheetState();
  }
}

class VnDetailVoteSheetState extends ConsumerState<VnDetailVoteSheet> {
  int? tempVote;

  void _saveVote(int? vote, int? originalVote) {
    if (vote != originalVote) {
      HapticFeedback.lightImpact();
      ref.read(userUlistProvider.notifier).updateVote(widget.vn, vote);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ulistState = ref.watch(vnUlistProvider(widget.vn.id));
    final originalVote = ulistState.entry?.vote;
    final selectedVote = tempVote ?? originalVote ?? 80;
    final voteLabel = (selectedVote / 10).toStringAsFixed(1);
    final description = ratingDescriptions[(selectedVote / 10).round()] ?? '';
    final theme = Theme.of(context);

    return Material(
      color: context.appBackground,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(24.0),
        topRight: Radius.circular(24.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: 16,
          bottom: contentBottomPadding(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.0,
                height: 4.0,
                decoration: BoxDecoration(
                  color: context.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Rate Visual Novel',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (originalVote != null)
                    Flexible(
                      child: Text(
                        'Current: ${(originalVote / 10).toStringAsFixed(1)}',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: context.appAccentTeal,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24.0),
            Center(
              child: Column(
                children: [
                  Text(
                    '$voteLabel / 10',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: context.appAccentTeal,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    description,
                    style: TextStyle(
                      color: context.appTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Slider(
                value: selectedVote / 10,
                min: 1.0,
                max: 10.0,
                divisions: 90,
                activeColor: context.appAccentTeal,
                inactiveColor: context.appSurface,
                onChanged: (val) {
                  HapticFeedback.selectionClick();

                  setState(() {
                    tempVote = (val * 10).round();
                  });
                },
              ),
            ),
            const SizedBox(height: 24.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appAccentTeal,
                  foregroundColor: context.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.0),
                  ),
                  elevation: 0,
                ),
                onPressed: ulistState.isLoading
                    ? null
                    : () => _saveVote(selectedVote, originalVote),
                child: ulistState.isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.colorScheme.onPrimary,
                        ),
                      )
                    : const Text(
                        'Save Vote',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.0,
                        ),
                      ),
              ),
            ),
            if (originalVote != null) ...[
              const SizedBox(height: 12.0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colorScheme.error,
                    side: BorderSide(color: context.colorScheme.error),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.0),
                    ),
                  ),
                  onPressed: ulistState.isLoading
                      ? null
                      : () => _saveVote(null, originalVote),
                  child: const Text(
                    'Clear Vote',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.0,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
