import 'package:material_ui/material_ui.dart';

/// Preserves a visited section's state when a lazy list scrolls past it.
class VnRetainedSection extends StatefulWidget {
  const VnRetainedSection({super.key, required this.child});

  final Widget child;

  @override
  State<VnRetainedSection> createState() => VnRetainedSectionState();
}

class VnRetainedSectionState extends State<VnRetainedSection>
    with AutomaticKeepAliveClientMixin<VnRetainedSection> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return widget.child;
  }
}
