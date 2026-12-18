typedef AppVersion = ({int major, int minor, int patch});

typedef AppUpdateRelease = ({
  String tag,
  String version,
  Uri url,
});

final _versionPattern = RegExp(
  r'^v?(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:\+\d+)?$',
);

AppVersion? parseAppVersion(String value) {
  final match = _versionPattern.firstMatch(value.trim());

  if (match == null) {
    return null;
  }

  final major = int.tryParse(match.group(1)!);
  final minor = int.tryParse(match.group(2)!);
  final patch = int.tryParse(match.group(3)!);

  if (major == null || minor == null || patch == null) {
    return null;
  }

  return (major: major, minor: minor, patch: patch);
}

int compareAppVersions(AppVersion a, AppVersion b) {
  final major = a.major.compareTo(b.major);
  final minor = a.minor.compareTo(b.minor);

  return major != 0
      ? major
      : minor != 0
      ? minor
      : a.patch.compareTo(b.patch);
}

String formatAppVersion(AppVersion version) =>
    '${version.major}.${version.minor}.${version.patch}';

Uri? appUpdateReleaseUri(String tag) => parseAppVersion(tag) == null
    ? null
    : Uri.https(
        'github.com',
        '/benjamindean/visual-novel-observatory/releases/tag/${tag.trim()}',
      );

const appUpdatePayloadPrefix = 'app_update:';

Uri? appUpdateUriFromPayload(String payload) {
  if (!payload.startsWith(appUpdatePayloadPrefix)) {
    return null;
  }

  return appUpdateReleaseUri(payload.substring(appUpdatePayloadPrefix.length));
}

/// A GitHub +N tag is a republished build, not a new marketing version.
/// Only stable releases with an uploaded APK can offer an Android update.
AppUpdateRelease? latestAndroidUpdate(
  Iterable<Object?> releases,
  AppVersion installed,
) {
  AppUpdateRelease? latest;
  var version = installed;

  for (final release in releases) {
    if (release is! Map ||
        release['draft'] != false ||
        release['prerelease'] != false ||
        release['tag_name'] is! String) {
      continue;
    }

    final tag = release['tag_name'] as String;
    final candidate = parseAppVersion(tag);
    final assets = release['assets'];

    if (candidate == null ||
        compareAppVersions(candidate, version) <= 0 ||
        assets is! List ||
        !assets.any(
          (asset) =>
              asset is Map &&
              asset['state'] == 'uploaded' &&
              asset['name'] is String &&
              (asset['name'] as String).toLowerCase().endsWith('.apk'),
        )) {
      continue;
    }

    version = candidate;
    latest = (
      tag: tag,
      version: formatAppVersion(candidate),
      url: appUpdateReleaseUri(tag)!,
    );
  }

  return latest;
}
