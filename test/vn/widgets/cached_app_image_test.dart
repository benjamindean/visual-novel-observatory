import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/vn/widgets/cached_app_image.dart';

import '../../helpers/test_harness.dart';

void main() {
  testWidgets('blur shares the thumbnail decode used by the image loader', (
    tester,
  ) async {
    await tester.pumpWidget(testMaterialApp(const SizedBox.shrink()));

    final context = tester.element(find.byType(Scaffold));
    const url = 'https://example.test/portrait.png';
    const width = 336;
    final cached = const CachedAppImage(
      imageUrl: url,
      shouldBlur: true,
      memCacheWidth: width,
    ).build(context) as CachedNetworkImage;
    const provider = CachedNetworkImageProvider(url);
    final clip = cached.imageBuilder!(context, provider) as ClipRect;
    final filter = clip.child! as ImageFiltered;
    final portrait = filter.child! as Image;

    expect(cached.memCacheWidth, width);
    expect(
      await portrait.image.obtainKey(ImageConfiguration.empty),
      await const ResizeImage(provider, width: width).obtainKey(
        ImageConfiguration.empty,
      ),
    );
  });
}
