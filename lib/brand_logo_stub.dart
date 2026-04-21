import 'package:flutter/widgets.dart';

const _logoAsset = 'assets/images/loading/logo.avif';

Widget buildBrandLogo({
  required double size,
  BoxFit fit = BoxFit.contain,
  bool invert = false,
  Widget? fallback,
}) {
  final image = Image.asset(
    _logoAsset,
    width: size,
    height: size,
    fit: fit,
    errorBuilder: (_, _, _) => fallback ?? const SizedBox.shrink(),
  );

  if (!invert) return image;

  return ColorFiltered(
    colorFilter: const ColorFilter.matrix([
      -1, 0, 0, 0, 255,
      0, -1, 0, 0, 255,
      0, 0, -1, 0, 255,
      0, 0, 0, 1, 0,
    ]),
    child: image,
  );
}
