import 'package:flutter/material.dart';

import 'info_screen_body_mobile.dart'
    if (dart.library.html) 'info_screen_body_web.dart'
    as impl;

Widget buildInfoScreenBody({
  required BuildContext context,
  required ColorScheme colorScheme,
  required String infoUrl,
}) {
  return impl.buildInfoScreenBody(
    context: context,
    colorScheme: colorScheme,
    infoUrl: infoUrl,
  );
}
