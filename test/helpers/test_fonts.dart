import 'dart:io';

import 'package:flutter/services.dart';

/// Tests use a placeholder font where every letter is a full square, which
/// makes text far wider than on a phone. Load the real Roboto font shipped
/// with the Flutter SDK so text is measured like on an Android device.
Future<void> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold']) {
    final file = File('$dir/Roboto-$w.ttf');
    if (file.existsSync()) {
      roboto.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await roboto.load();
  final iconsFile = File('$dir/MaterialIcons-Regular.otf');
  if (iconsFile.existsSync()) {
    final icons = FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.sublistView(iconsFile.readAsBytesSync())));
    await icons.load();
  }
}
