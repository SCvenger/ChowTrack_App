import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final directory = kIsWeb
      ? null
      : Platform.environment['CHOWTRACK_SCREENSHOTS'];
  if (directory != null && directory.isNotEmpty) {
    _ScreenshotBinding(Directory(directory));
    setUpAll(() async {
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    });
    if (Platform.isWindows) {
      // The default test font (Ahem) renders text as rectangles.
      setUpAll(() async {
        final windows = Platform.environment['WINDIR'];
        if (windows == null) return;
        final font = File('$windows/Fonts/segoeui.ttf');
        if (!await font.exists()) return;
        final bytes = ByteData.sublistView(await font.readAsBytes());
        for (final family in ['Segoe UI', 'Roboto', 'Ahem']) {
          await (FontLoader(family)..addFont(Future.value(bytes))).load();
        }
      });
    }
  }
  await testMain();
}

class _ScreenshotBinding extends AutomatedTestWidgetsFlutterBinding {
  _ScreenshotBinding(this.directory);

  final Directory directory;

  // These widget tests leave the relevant screen mounted after their assertions.
  static const screenshots = {
    'La pantalla de acceso muestra el formulario de inicio de sesión':
        'la-pantalla-de-acceso-muestra-el-formulario-de-inicio-de-sesion',
    'ProgressIndicatorr se anuncia como "Paso X de Y"':
        'progressindicatorr-se-anuncia-como-paso-x-de-y',
    'PetDetailView (home) pinta header, datos y acción':
        'petdetailview-home-pinta-header-datos-y-accion',
    'PetDetailView (lost) pinta header, datos y acción':
        'petdetailview-lost-pinta-header-datos-y-accion',
    'crear sin obligatorio: no envía y muestra el error':
        'healthformview-crear-sin-obligatorio-no-envia-y-muestra-el-error',
  };

  @override
  Future<void> runTest(
    Future<void> Function() testBody,
    ui.VoidCallback invariantTester, {
    String description = '',
  }) {
    final screenshot = screenshots[description];
    if (screenshot == null) {
      return super.runTest(testBody, invariantTester, description: description);
    }

    return super.runTest(
      () async {
        try {
          await testBody();
        } finally {
          await runAsync(() async {
            await GoogleFonts.pendingFonts();
          });
          await pump();
          await runAsync(() async {
            try {
              final view = renderViews.single;
              final layer = view.debugLayer! as OffsetLayer;
              final image = await layer.toImage(view.paintBounds);
              try {
                final png = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                if (png == null) {
                  throw StateError('Flutter did not encode the PNG');
                }
                await directory.create(recursive: true);
                await File('${directory.path}/$screenshot.png').writeAsBytes(
                  png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
                );
              } finally {
                image.dispose();
              }
            } catch (error) {
              stderr.writeln('No se pudo capturar $description: $error');
            }
          });
        }
      },
      invariantTester,
      description: description,
    );
  }
}
