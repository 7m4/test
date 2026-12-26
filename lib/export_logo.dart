import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import 'package:fix_my_city_ui/core/theme/app_colors.dart';
import 'package:fix_my_city_ui/core/theme/app_radius.dart';
import 'package:fix_my_city_ui/core/theme/app_sizes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: LogoExporter()),
  );
}

class LogoExporter extends StatefulWidget {
  const LogoExporter({super.key});

  @override
  State<LogoExporter> createState() => _LogoExporterState();
}

class _LogoExporterState extends State<LogoExporter> {
  final GlobalKey _logoKey = GlobalKey();

  Future<void> _exportLogo() async {
    try {
      final boundary =
          _logoKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final image = await boundary.toImage(pixelRatio: 3);

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      image.dispose();

      if (byteData == null) {
        throw Exception('Could not generate PNG.');
      }

      final bytes = byteData.buffer.asUint8List();

      await Share.shareXFiles([
        XFile.fromData(bytes, mimeType: 'image/png', name: 'logo.png'),
      ]);
    } catch (e) {
      debugPrint('Export error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RepaintBoundary(
              key: _logoKey,
              child: Container(
                width: AppSizes.departmentCardHeight,
                height: AppSizes.departmentCardHeight,
                decoration: BoxDecoration(
                  color: AppColors.legacyHeaderAccent,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: const Icon(
                  Icons.location_city_outlined,
                  color: AppColors.white,
                  size: AppSizes.size42,
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _exportLogo,
              child: const Text('Export Logo'),
            ),
          ],
        ),
      ),
    );
  }
}
