import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/telemetry/app_telemetry.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../theme/app_theme.dart';
import '../../models/vn_tag.dart';
import '../../providers/vn_providers.dart';
import '../filter/vn_filter_editor.dart';
import 'widgets/home_filter_name_field.dart';
import 'widgets/remove_home_filter_dialog.dart';

class HomeCreateFilterScreen extends ConsumerStatefulWidget {
  const HomeCreateFilterScreen({super.key, this.tabId, this.initialTag});

  final String? tabId;
  final VnTag? initialTag;

  @override
  ConsumerState<HomeCreateFilterScreen> createState() {
    return HomeCreateFilterScreenState();
  }
}

class HomeCreateFilterScreenState
    extends ConsumerState<HomeCreateFilterScreen> {
  final _nameController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _resetName();
  }

  @override
  void didUpdateWidget(covariant HomeCreateFilterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.tabId != oldWidget.tabId ||
        widget.initialTag != oldWidget.initialTag) {
      _resetName();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _resetName() {
    final id = widget.tabId;

    _nameController.text = id == null
        ? widget.initialTag?.name ?? ''
        : ref.read(homeTabDefinitionProvider(id))?.title ?? '';
  }

  Future<void> _submit(VnFilterSelection selection) async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      showAppToast(context, 'Enter a tab name.', isError: true);
      return;
    }

    final tabs = ref.read(homeTabsProvider.notifier);
    final tabId = widget.tabId;

    await _save(
      tabId == null
          ? AppInteraction.filterTabAdded
          : AppInteraction.filterTabEdited,
      () => tabId == null
          ? tabs.addCustomTab(
              name: name,
              filters: selection.filters,
              sort: selection.sort,
            )
          : tabs.updateCustomTab(
              tabId: tabId,
              name: name,
              filters: selection.filters,
              sort: selection.sort,
            ),
    );
  }

  Future<void> _removeTab(HomeTabDefinition tab) async {
    final shouldRemove = await showRemoveHomeFilterDialog(context, tab.title);

    if (!shouldRemove || !mounted) {
      return;
    }

    await _save(
      AppInteraction.filterTabRemoved,
      () => ref.read(homeTabsProvider.notifier).removeCustomTab(tab.id),
    );
  }

  Future<void> _save(
    AppInteraction interaction,
    Future<void> Function() write,
  ) async {
    if (_saving) {
      return;
    }

    setState(() => _saving = true);

    try {
      await write();
      AppTelemetry.instance.record(interaction);

      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      } else if (mounted) {
        setState(() => _saving = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showAppToast(
          context,
          'Could not save tab changes. Please try again.',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabId = widget.tabId;
    final tab = tabId == null
        ? null
        : ref.watch(homeTabDefinitionProvider(tabId));
    final isEditing = tabId != null;

    if (isEditing && tab == null) {
      return Scaffold(
        backgroundColor: context.appBackground,
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('Edit Tab'),
          backgroundColor: context.appBackground,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: const Center(child: Text('Tab not found.')),
      );
    }

    final tag = widget.initialTag;
    final filters =
        tab?.filters ??
        (tag == null
            ? const VnFilterState()
            : VnFilterState(tags: [tag], minRating: 0, minVotes: 0));

    return VnFilterEditor(
      key: ValueKey((tabId, tag)),
      title: isEditing ? 'Edit Tab' : 'New Tab',
      initial: (
        filters: filters,
        sort: tab?.sort ?? const VnSortState(field: 'rating'),
      ),
      header: HomeFilterNameField(
        controller: _nameController,
        maxLength: math.max(
          HomeFilterNameField.defaultMaxLength,
          tag?.name.characters.length ?? 0,
        ),
      ),
      actions: [
        if (tab != null)
          IconButton(
            tooltip: 'Remove',
            onPressed: _saving ? null : () => _removeTab(tab),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: context.colorScheme.error,
            ),
          ),
      ],
      actionLabel: isEditing ? 'Save Changes' : 'Create Tab',
      actionIcon: isEditing ? Icons.check_rounded : Icons.add_rounded,
      onReset: _resetName,
      onSubmit: _saving ? null : _submit,
    );
  }
}
