import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_back_button.dart';
import '../../../theme/app_theme.dart';
import '../../providers/vn_filter_providers.dart';
import '../../widgets/bottom_action_bar.dart';
import 'filter_discovery_options.dart';
import 'filter_form_section.dart';
import 'filter_main_details.dart';
import 'filter_slider_field.dart';
import 'filter_sort_row.dart';

class VnFilterEditor extends StatefulWidget {
  const VnFilterEditor({
    super.key,
    required this.title,
    required this.initial,
    required this.actionLabel,
    required this.actionIcon,
    required this.onSubmit,
    this.resetValue,
    this.onReset,
    this.header,
    this.actions = const [],
    this.allowRelevance = false,
  });

  final String title;
  final VnFilterSelection initial;
  final String actionLabel;
  final IconData actionIcon;
  final ValueChanged<VnFilterSelection>? onSubmit;
  final VnFilterSelection? resetValue;
  final VoidCallback? onReset;
  final Widget? header;
  final List<Widget> actions;
  final bool allowRelevance;

  @override
  State<VnFilterEditor> createState() => _VnFilterEditorState();
}

class _VnFilterEditorState extends State<VnFilterEditor> {
  // Reserve one step before VNDB's 10–100 scale for removing the minimum.
  static const _anyRating = 9.0;

  late VnFilterState _filters = widget.initial.filters;
  late VnSortState _sort = widget.initial.sort;

  void _update(VnFilterState filters) => setState(() => _filters = filters);

  void _reset() {
    final defaults = widget.resetValue ?? widget.initial;

    widget.onReset?.call();
    setState(() {
      _filters = defaults.filters;
      _sort = defaults.sort;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(widget.title),
        backgroundColor: context.appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          if (widget.resetValue == null)
            IconButton(
              tooltip: 'Reset',
              onPressed: _reset,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ...widget.actions,
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?widget.header,
              FilterFormSection(
                title: 'Sort Order',
                icon: Icons.sort_rounded,
                subtitle: widget.allowRelevance
                    ? 'Auto sorts by relevance with a search term and by rating without one.'
                    : null,
                child: FilterSortRow(
                  sort: _sort,
                  allowRelevance: widget.allowRelevance,
                  onChanged: (sort) => setState(() => _sort = sort),
                ),
              ),
              FilterFormSection(
                title: 'Availability',
                icon: Icons.public_rounded,
                child: FilterDiscoveryOptions(
                  filters: _filters,
                  onChanged: _update,
                ),
              ),
              FilterFormSection(
                title: 'Main Details',
                icon: Icons.tune_rounded,
                child: FilterMainDetails(filters: _filters, onChanged: _update),
              ),
              FilterFormSection(
                title: 'Score & Popularity',
                icon: Icons.insights_rounded,
                child: Column(
                  spacing: 12,
                  children: [
                    FilterSliderField(
                      title: 'Minimum Rating',
                      formatValue: (score) => score == _anyRating
                          ? 'Any rating'
                          : '${(score / 10).toStringAsFixed(1)} / 10.0',
                      value:
                          _filters.minimumRatingScore?.toDouble() ?? _anyRating,
                      min: _anyRating,
                      max: 100,
                      divisions: 91,
                      onChanged: (score) => _update(
                        _filters.copyWith(
                          minRating: score == _anyRating
                              ? 0
                              : score.round() / 10,
                        ),
                      ),
                    ),
                    FilterSliderField(
                      title: 'Minimum Votes',
                      formatValue: (votes) => '${votes.round()} votes',
                      value: _filters.minVotes.toDouble(),
                      min: 0,
                      max: 500,
                      divisions: 50,
                      onChanged: (value) =>
                          _update(_filters.copyWith(minVotes: value.round())),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        secondaryAction: widget.resetValue == null
            ? null
            : OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 8,
                  ),
                  shape: const StadiumBorder(),
                ),
                onPressed: (filters: _filters, sort: _sort) == widget.resetValue
                    ? null
                    : _reset,
                child: const Text('Clear filters', textAlign: TextAlign.center),
              ),
        label: widget.actionLabel,
        icon: widget.actionIcon,
        onPressed: widget.onSubmit == null
            ? null
            : () => widget.onSubmit?.call((filters: _filters, sort: _sort)),
      ),
    );
  }
}
