import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io' as io;

/// Result status for saving or sharing a card.
enum ShareExportStatus {
  success,
  permissionDenied,
  failure,
  unsupported,
}

/// Abstract contract for exporting, sharing, and saving the progress card.
/// Injected into providers/presenters to enable seamless testing without platform channels.
abstract class ShareCardExporter {
  Future<Uint8List?> captureBoundary(GlobalKey boundaryKey);
  Future<ShareExportStatus> shareImage(Uint8List imageBytes, {String? text, String? subject});
  Future<ShareExportStatus> saveImageToGallery(Uint8List imageBytes, {String? fileName});
}

/// Default production implementation using [RenderRepaintBoundary], [SharePlus], and [Gal].
class DefaultShareCardExporter implements ShareCardExporter {
  const DefaultShareCardExporter();

  @override
  Future<Uint8List?> captureBoundary(GlobalKey boundaryKey) async {
    try {
      final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      // Target ~1080px wide image output regardless of device logical resolution
      final logicalWidth = boundary.size.width;
      final pixelRatio = logicalWidth > 0 ? (1080.0 / logicalWidth).clamp(2.0, 4.0) : 3.0;

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('DefaultShareCardExporter.captureBoundary error: $e');
      return null;
    }
  }

  @override
  Future<ShareExportStatus> shareImage(
    Uint8List imageBytes, {
    String? text,
    String? subject,
  }) async {
    try {
      if (kIsWeb) {
        final xFile = XFile.fromData(
          imageBytes,
          mimeType: 'image/png',
          name: 'amaal_progress.png',
        );
        // ignore: deprecated_member_use
        final result = await Share.shareXFiles([xFile], text: text, subject: subject);
        return result.status == ShareResultStatus.success || result.status == ShareResultStatus.dismissed
            ? ShareExportStatus.success
            : ShareExportStatus.failure;
      }

      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/amaal_progress_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = io.File(filePath);
      await file.writeAsBytes(imageBytes);

      final xFile = XFile(filePath, mimeType: 'image/png');
      // ignore: deprecated_member_use
      await Share.shareXFiles([xFile], text: text, subject: subject);
      return ShareExportStatus.success;
    } catch (e) {
      debugPrint('DefaultShareCardExporter.shareImage error: $e');
      return ShareExportStatus.failure;
    }
  }

  @override
  Future<ShareExportStatus> saveImageToGallery(
    Uint8List imageBytes, {
    String? fileName,
  }) async {
    try {
      if (kIsWeb) {
        return ShareExportStatus.unsupported;
      }

      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: false);
        if (!granted) {
          return ShareExportStatus.permissionDenied;
        }
      }

      final name = fileName ?? 'amaal_progress_${DateTime.now().millisecondsSinceEpoch}';
      await Gal.putImageBytes(imageBytes, name: name);
      return ShareExportStatus.success;
    } on GalException catch (e) {
      debugPrint('DefaultShareCardExporter.saveImageToGallery GalException: ${e.type}');
      if (e.type == GalExceptionType.accessDenied) {
        return ShareExportStatus.permissionDenied;
      }
      return ShareExportStatus.failure;
    } catch (e) {
      debugPrint('DefaultShareCardExporter.saveImageToGallery error: $e');
      return ShareExportStatus.failure;
    }
  }
}
