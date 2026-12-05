import 'package:flutter_riverpod/flutter_riverpod.dart';

class NetworkNoticeNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void report() {
    final now = DateTime.now();
    final lastNotice = state;

    if (lastNotice == null ||
        now.difference(lastNotice) >= const Duration(seconds: 4)) {
      state = now;
    }
  }
}

final networkNoticeProvider =
    NotifierProvider<NetworkNoticeNotifier, DateTime?>(
      NetworkNoticeNotifier.new,
    );
