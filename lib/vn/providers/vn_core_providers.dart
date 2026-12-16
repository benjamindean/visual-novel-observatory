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

/// Retain parsed data for repeat visits only after a successful load.
void retainVnResult(Ref ref) {
  if (!ref.mounted) {
    return;
  }

  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 15), link.close);

  ref.onDispose(timer.cancel);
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
