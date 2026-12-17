import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_theme.dart';
import '../../../models/vn_release.dart';
import '../../../utils/vndb_date_display.dart';

class VnGalleryCounter extends StatefulWidget {
  const VnGalleryCounter({
    super.key,
    required this.label,
    required this.release,
    required this.background,
  });

  final String label;
  final VnRelease? release;
  final Color background;

  @override
  State<VnGalleryCounter> createState() => _VnGalleryCounterState();
}

class _VnGalleryCounterState extends State<VnGalleryCounter> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final release = widget.release;

    return Semantics(
      button: release != null,
      expanded: release == null ? null : _expanded,
      hint: release == null ? null : 'Release details',
      child: Material(
        color: widget.background,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          onTap: release == null
              ? null
              : () => setState(() => _expanded = !_expanded),
          child: AnimatedSize(
            alignment: Alignment.bottomCenter,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_expanded && release != null) ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.35,
                      ),
                      child: SingleChildScrollView(
                        key: ValueKey(release.id),
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          release.title,
                          textAlign: TextAlign.center,
                          style: context.theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    Text(
                      formatVndbDate(release.released?.split('-').first),
                      style: context.appTileSubtitle,
                    ),
                  ],
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.appTextPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (release != null) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: context.appTextPrimary,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
