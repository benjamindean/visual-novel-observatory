import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class AppSearchInput extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final FocusNode? focusNode;
  final Widget? trailing;

  const AppSearchInput({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
    this.focusNode,
    this.trailing,
  });

  @override
  State<AppSearchInput> createState() => _AppSearchInputState();
}

class _AppSearchInputState extends State<AppSearchInput> {
  late bool _hasText;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_onControllerChange);
  }

  @override
  void didUpdateWidget(covariant AppSearchInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller == widget.controller) {
      return;
    }

    oldWidget.controller.removeListener(_onControllerChange);
    _hasText = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_onControllerChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChange);
    super.dispose();
  }

  void _onControllerChange() {
    final hasText = widget.controller.text.isNotEmpty;

    if (_hasText != hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28.0),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.15),
            blurRadius: 16.0,
            offset: const Offset(0.0, 6.0),
          ),
        ],
      ),
      child: TextField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        focusNode: widget.focusNode,
        onTapOutside: widget.focusNode == null
            ? null
            : (_) => widget.focusNode?.unfocus(),
        textInputAction: TextInputAction.search,
        style: TextStyle(color: colorScheme.onSurface),
        cursorColor: colorScheme.primary,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          prefixIcon: Icon(Icons.search_rounded, color: colorScheme.primary),
          suffixIcon: _hasText || widget.trailing != null
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_hasText)
                      IconButton(
                        tooltip: 'Clear search',
                        icon: Icon(
                          Icons.clear_rounded,
                          color: colorScheme.primary,
                        ),
                        onPressed: () {
                          widget.controller.clear();
                          widget.onChanged('');
                        },
                      ),
                    if (widget.trailing case final Widget trailing) trailing,
                  ],
                )
              : null,
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28.0),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28.0),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28.0),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.0),
          ),
        ),
      ),
    );
  }
}
