import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/telemetry/app_telemetry.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_sheet_header.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../core/widgets/sheet_save_button.dart';
import '../../../../theme/app_theme.dart';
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
  int? _selectedVote;

  bool _saving = false;

  void _selectVote(double value) {
    final vote = (value * 10).round();

    if (_selectedVote == vote) {
      return;
    }

    HapticFeedback.selectionClick();
    setState(() => _selectedVote = vote);
  }

  Future<void> _saveVote(int? vote) async {
    HapticFeedback.lightImpact();
    setState(() => _saving = true);

    final saved = await ref
        .read(userUlistProvider.notifier)
        .updateVote(widget.vn, vote);

    if (saved) {
      AppTelemetry.instance.record(AppInteraction.voteSaved);
    }

    if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      showAppToast(
        context,
        ref.read(vnUlistProvider(widget.vn.id)).errorMessage ??
            'Could not save vote.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ulistState = ref.watch(vnUlistProvider(widget.vn.id));
    final isBusy = _saving || ulistState.isLoading;
    final originalVote = ulistState.entry?.vote;
    final selectedVote = _selectedVote ?? originalVote ?? 80;
    final hasChanges = _selectedVote != null && selectedVote != originalVote;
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
          bottom: contentBottomPadding(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSheetHeader(title: 'My Vote'),
            const SizedBox(height: 12),
            Center(
              child: Column(
                children: [
                  if (originalVote != null)
                    Text(
                      'Current: ${(originalVote / 10).toStringAsFixed(1)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appAccentTeal,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  Text(
                    '$voteLabel / 10',
                    textAlign: TextAlign.center,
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
                onChanged: isBusy ? null : _selectVote,
                // Tapping the initial score without moving skips onChanged.
                onChangeEnd: isBusy || originalVote != null
                    ? null
                    : _selectVote,
              ),
            ),
            const SizedBox(height: 24.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: SheetSaveButton(
                label: 'Save Vote',
                isLoading: isBusy,
                onPressed: hasChanges ? () => _saveVote(selectedVote) : null,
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
                  onPressed: isBusy ? null : () => _saveVote(null),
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
