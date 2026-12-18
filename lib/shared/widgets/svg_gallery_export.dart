import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/network/loading_deadline.dart';
import 'svg_document_view.dart';

const _galleryChannel = MethodChannel('com.dsf.mobile/gallery');

Future<void> saveJpegToGallery(Uint8List bytes, String filename) =>
    _galleryChannel.invokeMethod<void>('saveJpeg', {
      'bytes': bytes,
      'filename': filename,
    });

enum GalleryExportResult { saved, denied, failed }

Future<GalleryExportResult?> saveSvgToGallery(
  BuildContext context, {
  required Uri uri,
  required SvgDocumentLoader load,
  required String filename,
}) => showDialog<GalleryExportResult>(
  context: context,
  barrierDismissible: false,
  builder: (_) =>
      _SvgGalleryExportDialog(uri: uri, load: load, filename: filename),
);

class _SvgGalleryExportDialog extends StatefulWidget {
  const _SvgGalleryExportDialog({
    required this.uri,
    required this.load,
    required this.filename,
  });
  final Uri uri;
  final SvgDocumentLoader load;
  final String filename;

  @override
  State<_SvgGalleryExportDialog> createState() =>
      _SvgGalleryExportDialogState();
}

class _SvgGalleryExportDialogState extends State<_SvgGalleryExportDialog> {
  late final Future<Uint8List> document;
  late final Timer timeout;
  bool saving = false;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    document = withLoadingDeadline(() => widget.load(widget.uri));
    timeout = Timer(loadingDeadline, () => finish(GalleryExportResult.failed));
  }

  @override
  void dispose() {
    timeout.cancel();
    super.dispose();
  }

  void finish(GalleryExportResult result) {
    if (!mounted || finished) return;
    finished = true;
    timeout.cancel();
    Navigator.of(context).pop(result);
  }

  Future<void> save(String data) async {
    if (saving || finished) return;
    saving = true;
    timeout.cancel();
    try {
      const prefix = 'data:image/jpeg;base64,';
      if (!data.startsWith(prefix)) {
        throw const FormatException('Expected JPEG');
      }
      final bytes = base64Decode(data.substring(prefix.length));
      if (bytes.length < 3 || bytes[0] != 255 || bytes[1] != 216) {
        throw const FormatException('Invalid JPEG');
      }
      await saveJpegToGallery(bytes, widget.filename);
      finish(GalleryExportResult.saved);
    } on PlatformException catch (error) {
      finish(
        error.code == 'permission_denied'
            ? GalleryExportResult.denied
            : GalleryExportResult.failed,
      );
    } catch (_) {
      finish(GalleryExportResult.failed);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: AlertDialog(
      content: SizedBox(
        width: 240,
        height: 140,
        child: FutureBuilder<Uint8List>(
          future: document,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => finish(GalleryExportResult.failed),
              );
              return const SizedBox.shrink();
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return Stack(
              children: [
                InAppWebView(
                  initialData: InAppWebViewInitialData(
                    data: svgDocumentHtml(snapshot.data!).replaceFirst(
                      "default-src 'none';",
                      "default-src 'none'; script-src 'unsafe-inline';",
                    ),
                    mimeType: 'text/html',
                    encoding: 'utf-8',
                  ),
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    allowFileAccessFromFileURLs: false,
                    allowUniversalAccessFromFileURLs: false,
                    useShouldOverrideUrlLoading: true,
                  ),
                  onWebViewCreated: (controller) {
                    controller.addJavaScriptHandler(
                      handlerName: 'certificateJpeg',
                      callback: (args) {
                        if (args.isNotEmpty && args.first is String) {
                          unawaited(save(args.first as String));
                        } else {
                          finish(GalleryExportResult.failed);
                        }
                        return null;
                      },
                    );
                  },
                  onLoadStop: (controller, _) async {
                    try {
                      await controller.evaluateJavascript(source: _renderJpeg);
                    } catch (_) {
                      finish(GalleryExportResult.failed);
                    }
                  },
                  shouldOverrideUrlLoading: (controller, action) async =>
                      action.request.url?.toString() == 'about:blank'
                      ? NavigationActionPolicy.ALLOW
                      : NavigationActionPolicy.CANCEL,
                ),
                const IgnorePointer(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

const _renderJpeg = r'''
(async function () {
  try {
    const image = document.querySelector('img');
    await image.decode();
    const width = image.naturalWidth;
    const height = image.naturalHeight;
    const scale = Math.min(3, 8192 / Math.max(width, height), Math.sqrt(16000000 / (width * height)));
    const canvas = document.createElement('canvas');
    canvas.width = Math.round(image.naturalWidth * scale);
    canvas.height = Math.round(image.naturalHeight * scale);
    if (!canvas.width || !canvas.height) throw new Error('Invalid dimensions');
    const context = canvas.getContext('2d');
    context.fillStyle = '#fffdf8';
    context.fillRect(0, 0, canvas.width, canvas.height);
    context.drawImage(image, 0, 0, canvas.width, canvas.height);
    await window.flutter_inappwebview.callHandler('certificateJpeg', canvas.toDataURL('image/jpeg', 0.95));
  } catch (_) {
    await window.flutter_inappwebview.callHandler('certificateJpeg', '');
  }
})();
''';
