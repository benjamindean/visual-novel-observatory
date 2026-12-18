import 'package:flutter_test/flutter_test.dart';
import 'package:visual_novel_observatory/core/updates/app_update_release.dart';

Map<String, dynamic> release(
  String tag, {
  bool draft = false,
  bool prerelease = false,
  bool apk = true,
}) => {
  'draft': draft,
  'prerelease': prerelease,
  'tag_name': tag,
  'assets': [
    if (apk) {'name': 'observatory.apk', 'state': 'uploaded'},
  ],
};

void main() {
  test('compares numeric versions instead of strings', () {
    expect(
      compareAppVersions(parseAppVersion('1.10.0')!, parseAppVersion('1.9.9')!),
      greaterThan(0),
    );
    expect(
      compareAppVersions(
        parseAppVersion('v1.1.0+2')!,
        parseAppVersion('1.1.0')!,
      ),
      0,
    );
  });

  test('selects the highest stable version offering an uploaded APK', () {
    final update = latestAndroidUpdate([
      release('v1.2.0'),
      release('v1.10.0'),
      release('v2.0.0', prerelease: true),
      release('v3.0.0', draft: true),
      release('v4.0.0', apk: false),
      release('invalid'),
    ], parseAppVersion('1.1.0')!);

    expect(update?.version, '1.10.0');
    expect(
      update?.url.toString(),
      'https://github.com/benjamindean/visual-novel-observatory/releases/tag/v1.10.0',
    );
  });

  test(
    'ignores installed versions, duplicate build tags, and old releases',
    () {
      expect(
        latestAndroidUpdate([
          release('v1.1.0+2'),
          release('v1.0.9'),
        ], parseAppVersion('1.1.0')!),
        isNull,
      );
    },
  );

  test('rejects hostile notification payloads and non-release tags', () {
    expect(appUpdateUriFromPayload('app_update:https://example.com'), isNull);
    expect(
      appUpdateUriFromPayload('app_update:v1.2.0/../../elsewhere'),
      isNull,
    );
    expect(appUpdateUriFromPayload('app_update:v1.2.0-beta.1'), isNull);
    expect(appUpdateUriFromPayload('app_update:v1.2.0+1')?.host, 'github.com');
  });
}
