import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/vndb_client.dart';
import '../../settings/providers/settings_provider.dart';
import '../models/visual_novel.dart';
import '../models/vn_character.dart';
import '../models/vndb_catalog.dart';
import 'vn_core_providers.dart';
import 'vn_character_providers.dart';

typedef CatalogBrowseQuery = ({
  CatalogKind kind,
  String query,
  String? traitId,
  String? staffId,
  int page,
});

typedef CatalogProfileId = ({CatalogKind kind, String id});
typedef CatalogBrowsePage = ({List<CatalogEntry> entries, int? nextPage});

final catalogDirectoryProvider = FutureProvider.autoDispose
    .family<CatalogBrowsePage, CatalogBrowseQuery>((
      ref,
      request,
    ) async {
      final client = ref.watch(publicVndbClientProvider);

      if (request.kind == CatalogKind.character) {
        final settings = ref.watch(
          discoverySettingsProvider.select(
            (settings) => (
              spoilerLevel: settings.spoilerLevel,
              disableExplicitContent: settings.disableExplicitContent,
            ),
          ),
        );

        // Skip empty pages after filtering placeholders or hidden characters.
        var sourcePage = request.page;

        while (true) {
          final page = await client.getCharacters(
            query: request.query,
            traitId: request.traitId,
            staffId: request.staffId,
            spoilerLevel: settings.spoilerLevel,
            disableExplicitContent: settings.disableExplicitContent,
            page: sourcePage,
          );

          if (page.entries.isNotEmpty ||
              !page.hasMore ||
              sourcePage >= request.page + 3 ||
              !ref.mounted) {
            return (
              entries: [
                for (final character in page.entries)
                  CatalogEntry(
                    id: character.id,
                    name: character.name,
                    original: character.original,
                    imageUrl: character.imageUrl,
                    imageSexual: character.imageSexual,
                    imageViolence: character.imageViolence,
                  ),
              ],
              nextPage: page.hasMore ? sourcePage + 1 : null,
            );
          }

          sourcePage++;
        }
      }

      final hideSexualContent = ref.watch(
        settingsProvider.select(
          (settings) =>
              (request.kind == CatalogKind.tag ||
                  request.kind == CatalogKind.trait) &&
              settings.blurSexualContent,
        ),
      );
      final page = await client.getCatalogEntries(
        request.kind,
        query: request.query,
        page: request.page,
        hideSexualContent: hideSexualContent,
      );

      return (
        entries: page.entries,
        nextPage: page.hasMore ? request.page + 1 : null,
      );
    });

final catalogProfileProvider =
    FutureProvider.family<CatalogEntry?, CatalogProfileId>((ref, target) async {
      final client = ref.watch(publicVndbClientProvider);
      final hideSexualContent = ref.watch(
        settingsProvider.select(
          (settings) =>
              (target.kind == CatalogKind.tag ||
                  target.kind == CatalogKind.trait) &&
              settings.blurSexualContent,
        ),
      );
      final result = await retryOnRevisit(
        ref,
        client.getCatalogEntries(
          target.kind,
          id: target.id,
          hideSexualContent: hideSexualContent,
        ),
      );

      return result.entries.firstOrNull;
    });

final novelCastProvider = FutureProvider.autoDispose
    .family<List<VnCharacter>, String>((ref, vnId) async {
      final client = ref.watch(publicVndbClientProvider);
      final settings = ref.watch(
        discoverySettingsProvider.select(
          (settings) => (
            spoilerLevel: settings.spoilerLevel,
            disableExplicitContent: settings.disableExplicitContent,
          ),
        ),
      );
      final characters = <VnCharacter>[];
      var page = 1;
      var hasMore = true;

      while (hasMore && ref.mounted) {
        final result = await client.getCharacters(
          vnId: vnId,
          spoilerLevel: settings.spoilerLevel,
          disableExplicitContent: settings.disableExplicitContent,
          page: page,
        );

        characters.addAll(result.entries);
        hasMore = result.hasMore;
        page++;
      }

      characters.sort((a, b) {
        final roleA = VnCharacterVn.roleSortRank(a.roleForVn(vnId));
        final roleB = VnCharacterVn.roleSortRank(b.roleForVn(vnId));
        final comparison = roleA.compareTo(roleB);

        return comparison == 0 ? a.name.compareTo(b.name) : comparison;
      });

      return characters;
    });

final visibleCharacterAppearancesProvider =
    FutureProvider.family<List<VnCharacterVn>, (String, String?)>((
      ref,
      request,
    ) async {
      final (characterId, currentVnId) = request;
      final client = ref.watch(publicVndbClientProvider);
      final settings = ref.watch(
        discoverySettingsProvider.select(
          (settings) => (
            spoilerLevel: settings.spoilerLevel,
            disableExplicitContent: settings.disableExplicitContent,
          ),
        ),
      );
      final character = await ref.watch(
        vnCharacterProvider(characterId).future,
      );
      final appearances = <String, VnCharacterVn>{};

      for (final appearance in character.vns) {
        if (appearance.id != currentVnId &&
            (appearance.spoiler ?? 0) <= settings.spoilerLevel &&
            appearance.title != null) {
          appearances.putIfAbsent(appearance.id, () => appearance);
        }
      }

      final visibleIds = settings.disableExplicitContent && ref.mounted
          ? await retryOnRevisit(
              ref,
              client.getSafeNovelIds(appearances.keys.toList()),
            )
          : null;

      return [
        for (final appearance in appearances.values)
          if (visibleIds == null || visibleIds.contains(appearance.id))
            appearance,
      ];
    });

final novelCreditsProvider = FutureProvider.family<VnCredits, String>((
  ref,
  vnId,
) {
  final client = ref.watch(publicVndbClientProvider);

  return retryOnRevisit(ref, client.getCredits(vnId));
});

final novelQuotesProvider = FutureProvider.autoDispose
    .family<CatalogPage<VnQuote>, (String, int)>((ref, request) async {
      final result = await ref
          .watch(publicVndbClientProvider)
          .getQuotes(
            request.$1,
            request.$2,
          );

      if (ref.mounted) {
        final link = ref.keepAlive();
        final timer = Timer(const Duration(minutes: 15), link.close);

        ref.onDispose(timer.cancel);
      }

      return result;
    });

final catalogWorksProvider = FutureProvider.autoDispose
    .family<CatalogPage<VisualNovel>, (CatalogProfileId, int)>(
      (ref, request) async {
        final (target, page) = request;
        final repository = ref.watch(publicVnRepositoryProvider);
        final hideExplicit = ref.watch(
          settingsProvider.select(
            (settings) => settings.disableExplicitContent,
          ),
        );
        final idFilter = ['id', '=', target.id];
        final result = await repository.getVisualNovels(
          filters: target.kind == CatalogKind.staff
              ? ['staff', '=', idFilter]
              : [
                  'release',
                  '=',
                  ['producer', '=', idFilter],
                ],
          page: page,
          sort: 'rating',
          disableExplicitContentFilter: hideExplicit,
        );

        return (
          entries: result['vns'] as List<VisualNovel>,
          hasMore: result['hasMore'] as bool,
        );
      },
    );

final discoverySettingsProvider = Provider((ref) {
  return ref.watch(
    settingsProvider.select(
      (settings) => (
        spoilerLevel: settings.spoilerLevel,
        blurSexualContent: settings.blurSexualContent,
        disableExplicitContent: settings.disableExplicitContent,
      ),
    ),
  );
});
