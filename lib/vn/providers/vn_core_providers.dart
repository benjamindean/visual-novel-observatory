import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/vndb_client.dart';
import '../../core/api/vndb_read_cache.dart';
import '../../core/api/network_notice_provider.dart';
import '../../core/storage/app_storage.dart';
import '../repository/vn_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../settings/providers/settings_provider.dart';
import '../models/visual_novel.dart';

/// Keep failures visible on the current page and retry on the next visit.
Future<T> retryOnRevisit<T>(Ref ref, Future<T> request) async {
  try {
    return await request;
  } catch (_) {
    if (!ref.mounted) {
      rethrow;
    }

    void clearIfUnused() {
      // Riverpod requires invalidation to run outside the lifecycle callback.
      scheduleMicrotask(() {
        if (ref.mounted && ref.isPaused) {
          ref.invalidateSelf(asReload: true);
        }
      });
    }

    ref.onCancel(clearIfUnused);

    if (ref.isPaused) {
      clearIfUnused();
    }

    rethrow;
  }
}

VndbClient _createVndbClient(
  Ref ref, {
  String? token,
  VndbReadCache? readCache,
}) {
  final client = VndbClient(
    token: token,
    readCache: readCache,
    onConnectionFailure: () {
      if (ref.mounted) {
        ref.read(networkNoticeProvider.notifier).reportFailure();
      }
    },
    onNetworkResponse: () {
      if (ref.mounted) {
        ref.read(networkNoticeProvider.notifier).reportResponse();
      }
    },
  );

  ref.onDispose(client.close);
  return client;
}

final publicVndbClientProvider = Provider<VndbClient>((ref) {
  return _createVndbClient(
    ref,
    readCache: VndbReadCache(AppStorage.publicReadCache),
  );
});

final publicVnRepositoryProvider = Provider<VnRepository>((ref) {
  final client = ref.watch(publicVndbClientProvider);

  return VnRepository(client);
});

final vndbClientProvider = Provider<VndbClient>((ref) {
  final token = ref.watch(authProvider.select((auth) => auth.value?.token));

  return _createVndbClient(ref, token: token);
});

final vnRepositoryProvider = Provider<VnRepository>((ref) {
  final client = ref.watch(vndbClientProvider);

  return VnRepository(client);
});

final vnDetailProvider = FutureProvider.autoDispose.family<VisualNovel, String>(
  (
    ref,
    vnId,
  ) async {
    final repository = ref.read(publicVnRepositoryProvider);
    final disableExplicitContent = ref.watch(
      settingsProvider.select((settings) => settings.disableExplicitContent),
    );

    return repository.getVisualNovelDetails(
      vnId,
      disableExplicitContentFilter: disableExplicitContent,
    );
  },
);
