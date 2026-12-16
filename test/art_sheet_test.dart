import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visualschedule/app_config.dart';
import 'package:visualschedule/art.dart';
import 'package:visualschedule/ui_shared.dart';

/// A contact sheet of every picture the app can draw, with its name under it.
///
/// The pictures are code, so this is how they get looked at: one image, every
/// drawing at a size where a bad shape is obvious. Run with
/// `flutter test --update-goldens test/art_sheet_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every picture, on one sheet', (tester) async {
    final loader = FontLoader('Baloo');
    for (final file in [
      'BalooBhaijaan2-400.ttf',
      'BalooBhaijaan2-700.ttf',
    ]) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/$file').readAsBytesSync(),
          ),
        ),
      );
    }
    await loader.load();

    final kinds = artKinds;
    const columns = 7;
    const cell = 170.0;
    final rows = (kinds.length / columns).ceil();
    tester.view.physicalSize = Size(columns * cell, rows * cell);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        home: Container(
          color: AppConfig.surfaceLight,
          child: Wrap(
            children: [
              for (final kind in kinds)
                SizedBox(
                  width: cell,
                  height: cell,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PictureBadge(name: kind, size: 96),
                      const SizedBox(height: 6),
                      Text(
                        kind,
                        style: const TextStyle(fontSize: 13, fontFamily: 'Baloo'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(Wrap),
      matchesGoldenFile('goldens/art_sheet.png'),
    );
  });
}
