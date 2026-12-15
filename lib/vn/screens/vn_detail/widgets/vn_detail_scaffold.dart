import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/content_bottom_padding.dart';
import '../../../../theme/app_theme.dart';
import '../../../models/visual_novel.dart';
import '../../../widgets/developers_section.dart';
import '../../../widgets/languages_section.dart';
import '../../../widgets/links_section.dart';
import '../../../widgets/metadata_row.dart';
import '../../../widgets/platforms_section.dart';
import '../../../widgets/screenshots_section.dart';
import '../../../widgets/synopsis_section.dart';
import '../../../widgets/tags_section.dart';
import '../../../widgets/vndb_source_note.dart';
import 'vn_cast_section.dart';
import 'vn_detail_actions.dart';
import 'vn_detail_cover_sliver.dart';
import 'vn_detail_status_notice.dart';
import 'vn_quotes_section.dart';
import 'vn_relations_section.dart';
import 'vn_releases_section.dart';
import 'vn_retained_section.dart';
import 'vn_staff_credits_link.dart';

class VnDetailScaffold extends StatelessWidget {
  const VnDetailScaffold({super.key, required this.vn});

  final VisualNovel vn;

  @override
  Widget build(BuildContext context) {
    final background = context.appBackground;

    return Scaffold(
      backgroundColor: background,
      // Keep the full-bleed cover, then shield the status bar from scrolling text.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 0,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.scrolledUnder)
              ? background
              : Colors.transparent,
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          VnDetailCoverSliver(vn: vn),
          SliverList.list(
            children: [
              VnRetainedSection(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      VnDetailActions(vn: vn),
                      const SizedBox(height: 24),

                      if (vn.devStatus == 2) ...[
                        VnDetailStatusNotice(vn: vn),
                        const SizedBox(height: 20),
                      ],

                      // Metadata Row (Release, Playtime)
                      MetadataRow(vn: vn),
                      const SizedBox(height: 20),

                      // Synopsis Section (Expandable description)
                      if (vn.description != null &&
                          vn.description!.isNotEmpty) ...[
                        SynopsisSection(description: vn.description!),
                        const SizedBox(height: 24),
                      ],

                      DevelopersSection(developers: vn.developers),
                      if (vn.developers.isNotEmpty) const SizedBox(height: 24),

                      // Tags List
                      TagsSection(tags: vn.tags, initialLimit: 6),
                      if (vn.tags.isNotEmpty) const SizedBox(height: 24),

                      // Platforms Section
                      PlatformsSection(platforms: vn.platforms),
                      if (vn.platforms.isNotEmpty) const SizedBox(height: 24),

                      if (vn.originalLanguage != null ||
                          vn.languages.isNotEmpty)
                        LanguagesSection(
                          originalLanguage: vn.originalLanguage,
                          languages: vn.languages,
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              if (vn.screenshots.isNotEmpty) ...[
                VnRetainedSection(
                  child: ScreenshotsSection(screenshots: vn.screenshots),
                ),
                const SizedBox(height: 24),
              ],
              VnRetainedSection(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: LinksSection(vnId: vn.id, extLinks: vn.extLinks),
                ),
              ),
              VnRetainedSection(child: VnCastSection(vnId: vn.id)),
              VnRetainedSection(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: VnReleasesSection(vnId: vn.id),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    VnStaffCreditsLink(vnId: vn.id),
                    VnQuotesSection(vnId: vn.id),
                  ],
                ),
              ),
              if (vn.relations.isNotEmpty)
                VnRetainedSection(
                  child: VnRelationsSection(relations: vn.relations),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  contentBottomPadding(context),
                ),
                child: const Center(child: VndbSourceNote()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
