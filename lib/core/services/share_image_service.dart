import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Renders a widget to a PNG image off-screen and shares it
/// via the system share sheet.
class ShareImageService {
  ShareImageService._();

  /// Render [widget] to a PNG at the given [logicalSize] and share it.
  ///
  /// This works without the widget being in the tree — it creates its own
  /// render pipeline. Returns `true` on success, `false` on failure
  /// (caller should fall back to text sharing).
  static Future<bool> shareWidget(
    Widget widget, {
    Size logicalSize = const Size(1080, 1080),
    double pixelRatio = 2.0,
    String subject = 'Mine Crawler',
    String? text,
  }) async {
    try {
      final image = await _renderWidgetToImage(
        widget,
        logicalSize: logicalSize,
        pixelRatio: pixelRatio,
      );
      if (image == null) return false;

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return false;

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/mine_crawler_share.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: subject,
        text: text,
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  /// Render a widget to a [ui.Image] without it being in the widget tree.
  static Future<ui.Image?> _renderWidgetToImage(
    Widget widget, {
    required Size logicalSize,
    required double pixelRatio,
  }) async {
    final repaintBoundary = RenderRepaintBoundary();

    final renderView = RenderView(
      view: ui.PlatformDispatcher.instance.implicitView!,
      child: RenderPositionedBox(
        alignment: Alignment.center,
        child: repaintBoundary,
      ),
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(logicalSize),
        devicePixelRatio: pixelRatio,
      ),
    );

    final pipelineOwner = PipelineOwner();
    pipelineOwner.rootNode = renderView;
    renderView.prepareInitialFrame();

    final buildOwner = BuildOwner(focusManager: FocusManager());
    final rootElement = RenderObjectToWidgetAdapter<RenderBox>(
      container: repaintBoundary,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(
            size: logicalSize,
            devicePixelRatio: pixelRatio,
          ),
          child: widget,
        ),
      ),
    ).attachToRenderTree(buildOwner);

    buildOwner.buildScope(rootElement);
    pipelineOwner.flushLayout();
    pipelineOwner.flushCompositingBits();
    pipelineOwner.flushPaint();

    final image = await repaintBoundary.toImage(pixelRatio: pixelRatio);

    buildOwner.finalizeTree();

    return image;
  }
}
