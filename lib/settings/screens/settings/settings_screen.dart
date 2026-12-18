import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/content_bottom_padding.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visual_novel_observatory/vn/widgets/vndb_source_note.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../vn/services/vn_release_notifications.dart';
import '../../../core/updates/app_update_provider.dart';
import 'widgets/check_app_updates_tile.dart';
import 'widgets/telemetry_consent_tile.dart';
import 'layout_settings_card.dart';
import 'release_notifications_tile.dart';
import 'reminder_timing_tiles.dart';
import 'settings_section_header.dart';
import 'vndb_profile_card.dart';
import 'vndb_connect_card.dart';
import 'settings_card.dart';
import 'theme_mode_tile.dart';
import 'title_settings_card.dart';
import 'true_black_tile.dart';
import 'theme_tile.dart';
import 'cover_color_scheme_tile.dart';
import 'spoiler_tile.dart';
import 'disable_explicit_content_tile.dart';
import 'blur_sexual_content_tile.dart';
import 'blur_violent_content_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(
      authProvider.select((state) => state.value?.isAuthenticated ?? false),
    );
    final theme = Theme.of(context);
    final isDarkActive = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Settings'),
        backgroundColor: context.appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: 20.0,
          vertical: 16.0,
        ),
        children: [
          const SettingsSectionHeader(title: 'VNDB Profile'),
          const SizedBox(height: 12),
          if (isAuthenticated)
            const VndbProfileCard()
          else
            const VndbConnectCard(),
          const SizedBox(height: 32),
          const SettingsSectionHeader(title: 'Appearance'),
          const SizedBox(height: 12),
          SettingsCard(
            children: [
              const ThemeModeTile(),
              if (isDarkActive) ...[
                const Divider(height: 1),
                const TrueBlackTile(),
              ],
              const Divider(height: 1),
              const ThemeTile(),
              const Divider(height: 1),
              const CoverColorSchemeTile(),
            ],
          ),
          const SizedBox(height: 32),
          const SettingsSectionHeader(title: 'Visual Novel Titles'),
          const SizedBox(height: 12),
          const TitleSettingsCard(),
          const SizedBox(height: 32),
          const SettingsSectionHeader(title: 'Layout'),
          const SizedBox(height: 12),
          const LayoutSettingsCard(),
          const SizedBox(height: 32),
          const SettingsSectionHeader(title: 'Notifications'),
          const SizedBox(height: 12),
          SettingsCard(
            children: [
              const ReleaseNotificationsTile(),
              if (VnReleaseNotifications.isSupported) ...[
                const Divider(height: 1),
                const ReminderTimingTiles(),
              ],
            ],
          ),
          const SizedBox(height: 32),
          const SettingsSectionHeader(title: 'Search Defaults'),
          const SizedBox(height: 12),
          const SettingsCard(
            children: [
              SpoilerTile(),
              Divider(height: 1),
              DisableExplicitContentTile(),
              Divider(height: 1),
              BlurSexualContentTile(),
              Divider(height: 1),
              BlurViolentContentTile(),
            ],
          ),
          const SizedBox(height: 32),
          const SettingsSectionHeader(title: 'Privacy'),
          const SizedBox(height: 12),
          const SettingsCard(children: [TelemetryConsentTile()]),
          if (AndroidUpdatesNotifier.isSupported) ...[
            const SizedBox(height: 32),
            const SettingsSectionHeader(title: 'App Updates'),
            const SizedBox(height: 12),
            const SettingsCard(children: [CheckAppUpdatesTile()]),
          ],
          const SizedBox(height: 32),
          const Center(child: VndbSourceNote()),
          SizedBox(height: contentBottomPadding(context)),
        ],
      ),
    );
  }
}
