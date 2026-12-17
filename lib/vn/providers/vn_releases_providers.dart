import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vn_release.dart';
import '../utils/vn_release_reminder_date.dart';
import 'vn_core_providers.dart';

final vnReleasesProvider = FutureProvider.autoDispose
    .family<List<VnRelease>, String>((
      ref,
      vnId,
    ) async {
      final repository = ref.read(publicVnRepositoryProvider);

      return repository.getReleases(vnId);
    });

final vnUpcomingReleasesProvider = FutureProvider.autoDispose
    .family<List<VnRelease>, String>((ref, vnId) async {
      final now = DateTime.now();
      final today = now.toIso8601String().split('T').first;
      final releases = await ref
          .read(publicVnRepositoryProvider)
          .getReleases(
            vnId,
            releasedAfter: today,
          );

      return releases
          .where(
            (release) =>
                upcomingReleaseReminderDate(release.released, now: now) != null,
          )
          .toList();
    });
