import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/widgets/adaptive_row.dart';
import '../models/visual_novel.dart';
import '../utils/vndb_date_display.dart';
import '../../theme/app_theme.dart';
import 'metadata_item.dart';

class MetadataRow extends StatelessWidget {
  final VisualNovel vn;

  const MetadataRow({super.key, required this.vn});

  @override
  Widget build(BuildContext context) {
    String playtime = 'Unknown';
    String? playtimeTooltip;

    if (vn.lengthMinutes case final minutes? when minutes > 0) {
      final hours = minutes ~/ 60;
      final remainder = minutes % 60;

      playtime = switch ((hours, remainder)) {
        (0, _) => '$minutes min',
        (1, 0) => '1 hr',
        (_, 0) => '$hours hrs',
        _ => '${hours}h ${remainder}m',
      };
      playtimeTooltip = vn.lengthVotes != null && vn.lengthVotes! > 0
          ? 'Average playtime from ${vn.lengthVotes} submitted playtime votes.'
          : 'Average user-submitted playtime.';
    } else if (vn.length != null) {
      switch (vn.length) {
        case 1:
          playtime = '< 2 hrs';
          break;
        case 2:
          playtime = '2-10 hrs';
          break;
        case 3:
          playtime = '10-30 hrs';
          break;
        case 4:
          playtime = '30-50 hrs';
          break;
        case 5:
          playtime = '> 50 hrs';
          break;
        default:
          playtime = 'Unknown';
      }

      playtimeTooltip = 'Estimated length category: ${vn.playLengthLabel}.';
    }

    final formattedRelease = formatVndbDate(vn.released);
    final rating = vn.rating?.toStringAsFixed(1) ?? 'N/A';
    final ratingTooltip = vn.average == null && vn.votecount == null
        ? null
        : 'Weighted rating: $rating\n'
              'Average rating: ${vn.average?.toStringAsFixed(1) ?? 'N/A'}\n'
              'Votes: ${vn.votecount ?? 0}';
    final valueColor = context.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.theme.dividerColor, width: 1),
          bottom: BorderSide(color: context.theme.dividerColor, width: 1),
        ),
      ),
      child: AdaptiveRow(
        spacing: 8,
        minItemWidth: 6.5 * MediaQuery.textScalerOf(context).scale(14),
        children: [
          MetadataItem(
            icon: FontAwesomeIcons.star,
            label: 'RATING',
            value: rating,
            iconColor: context.colorScheme.tertiary,
            valueColor: valueColor,
            tooltipMessage: ratingTooltip,
          ),
          MetadataItem(
            icon: FontAwesomeIcons.calendar,
            label: 'RELEASE DATE',
            value: formattedRelease,
            iconColor: context.colorScheme.tertiary,
            valueColor: valueColor,
          ),
          MetadataItem(
            icon: FontAwesomeIcons.clock,
            label: 'PLAYTIME',
            value: playtime,
            iconColor: context.colorScheme.tertiary,
            valueColor: valueColor,
            tooltipMessage: playtimeTooltip,
          ),
        ],
      ),
    );
  }
}
