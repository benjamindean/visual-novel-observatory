import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/telemetry/app_telemetry.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_sheet_header.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../core/widgets/sheet_save_button.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/visual_novel.dart';
import '../../../providers/vn_providers.dart';
import '../../../utils/library_label_utils.dart';

Future<void> showVnLabelsSheet(
  BuildContext context,
  VisualNovel vn,
) {
  return showAppBottomSheet<void>(
    context,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return VnDetailLabelsSheet(vn: vn);
    },
  );
}

class VnDetailLabelsSheet extends ConsumerStatefulWidget {
  const VnDetailLabelsSheet({
    super.key,
    required this.vn,
  });

  final VisualNovel vn;

  @override
  ConsumerState<VnDetailLabelsSheet> createState() {
    return VnDetailLabelsSheetState();
  }
}

class VnDetailLabelsSheetState extends ConsumerState<VnDetailLabelsSheet> {
  final _edits = <int, bool>{};
  bool _saving = false;

  void _toggleLabel(int id, bool selected) {
    HapticFeedback.lightImpact();
    setState(() {
      if (selected && readingStatusIds.contains(id)) {
        for (final status in readingStatusIds) {
          _edits[status] = false;
        }
      }

      _edits[id] = selected;
    });
  }

  Future<void> _save(List<int> labels) async {
    setState(() => _saving = true);

    final saved = await ref
        .read(userUlistProvider.notifier)
        .updateLabels(widget.vn.id, labels, vn: widget.vn);

    if (saved) {
      AppTelemetry.instance.record(AppInteraction.labelsSaved);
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
            'Could not save labels.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredLabels = filterVisibleLibraryLabels(
      ref.watch(ulistLabelsProvider),
    );
    final ulistState = ref.watch(vnUlistProvider(widget.vn.id));
    final isBusy = _saving || ulistState.isLoading;
    final originalLabels = ulistState.entry?.labels ?? const <int>[];
    // Apply just the user's edits if a background sync finishes mid-edit.
    final currentSelected = {
      for (final id in originalLabels)
        if (_edits[id] != false) id,
      for (final edit in _edits.entries)
        if (edit.value) edit.key,
    };
    final conflicting =
        currentSelected.where(readingStatusIds.contains).length > 1;
    final hasChanges =
        currentSelected.length != originalLabels.length ||
        !originalLabels.every(currentSelected.contains);

    return Material(
      color: context.appBackground,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(24.0),
        topRight: Radius.circular(24.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: contentBottomPadding(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(
              title: 'My Labels',
              subtitle: conflicting
                  ? 'Choose one reading status to keep.'
                  : null,
            ),
            Flexible(
              child: filteredLabels.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.label_outline_rounded,
                      message: 'No labels found.',
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredLabels.length,
                      itemBuilder: (context, index) {
                        final label = filteredLabels[index];
                        final isSelected =
                            currentSelected.contains(label.id) &&
                            !(conflicting &&
                                readingStatusIds.contains(label.id));

                        return CheckboxListTile(
                          activeColor: context.appAccentTeal,
                          checkColor: context.colorScheme.onPrimary,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20.0,
                          ),
                          title: Text(
                            label.label ?? '',
                            style: TextStyle(
                              color: context.appTextPrimary,
                              fontSize: 15,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          value: isSelected,
                          onChanged: isBusy
                              ? null
                              : (value) =>
                                    _toggleLabel(label.id, value == true),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: SheetSaveButton(
                isLoading: isBusy,
                onPressed: hasChanges && !conflicting
                    ? () => _save(currentSelected.toList())
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
