import 'package:flutter/widgets.dart';

import 'brand_logo_stub.dart'
    if (dart.library.js_interop) 'brand_logo_web.dart' as impl;

Widget buildBrandLogo({
  required double size,
  BoxFit fit = BoxFit.contain,
  bool invert = false,
  Widget? fallback,
}) {
  return impl.buildBrandLogo(
    size: size,
    fit: fit,
    invert: invert,
    fallback: fallback,
  );
}
