import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

/// Разрешает прокрутку и свайп мышью (на Windows / в браузере),
/// чтобы пагинацию и свайп можно было проверять без телефона.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
