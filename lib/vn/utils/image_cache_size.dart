const int coverImageMaxWidthDiskCache = 720;
const int coverImageMaxHeightDiskCache = 1080;

int thumbnailCacheWidth(double width, double devicePixelRatio) {
  return (width * devicePixelRatio).ceil().clamp(
    1,
    coverImageMaxWidthDiskCache,
  );
}
