import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/network/loading_deadline.dart';

typedef SvgDocumentLoader = Future<Uint8List> Function(Uri uri);

/// Displays an SVG document, including its text and embedded images, in a
/// sandboxed WebView. The caller controls which URLs may be loaded.
class SvgDocumentView extends StatefulWidget {
  const SvgDocumentView({
    super.key,
    required this.uri,
    required this.load,
    this.interactive = true,
  });

  final Uri uri;
  final SvgDocumentLoader load;
  final bool interactive;

  @override
  State<SvgDocumentView> createState() => _SvgDocumentViewState();
}

class _SvgDocumentViewState extends State<SvgDocumentView> {
  late Future<Uint8List> document = loadDocument();

  Future<Uint8List> loadDocument() {
    final future = withLoadingDeadline(() => widget.load(widget.uri));
    // FutureBuilder may subscribe on the next frame after a retry.
    future.ignore();
    return future;
  }

  @override
  void didUpdateWidget(SvgDocumentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uri != widget.uri) document = loadDocument();
  }

  void retry() {
    setState(() {
      document = loadDocument();
    });
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return FutureBuilder<Uint8List>(
      future: document,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: widget.interactive
                ? TextButton.icon(
                    onPressed: retry,
                    icon: const Icon(Icons.refresh),
                    label: Text(tr("ထပ်ကြိုးစားရန်")),
                  )
                : const Icon(Icons.broken_image_outlined),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final html = svgDocumentHtml(snapshot.data!);
        return InAppWebView(
          key: ValueKey(widget.uri),
          initialData: InAppWebViewInitialData(
            data: html,
            mimeType: 'text/html',
            encoding: 'utf-8',
          ),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: false,
            allowFileAccessFromFileURLs: false,
            allowUniversalAccessFromFileURLs: false,
            useShouldOverrideUrlLoading: true,
            supportZoom: widget.interactive,
            builtInZoomControls: widget.interactive,
            displayZoomControls: false,
            transparentBackground: true,
          ),
          shouldOverrideUrlLoading: (controller, action) async =>
              action.request.url?.toString() == 'about:blank'
              ? NavigationActionPolicy.ALLOW
              : NavigationActionPolicy.CANCEL,
        );
      },
    );
  }
}

String svgDocumentHtml(Uint8List bytes) {
  final encoded = base64Encode(bytes);
  return '''<!doctype html><html><head>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=5">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; style-src 'unsafe-inline'">
<style>html,body{margin:0;width:100%;height:100%;background:transparent}body{display:flex;align-items:center;justify-content:center}img{width:100%;height:100%;object-fit:contain}</style>
</head><body><img alt="" src="data:image/svg+xml;base64,$encoded"></body></html>''';
}
