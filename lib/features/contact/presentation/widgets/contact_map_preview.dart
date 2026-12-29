import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class ContactMapPreview extends StatefulWidget {
  const ContactMapPreview({
    required this.label,
    required this.markerColor,
    required this.onOpen,
    super.key,
  });

  final String label;
  final Color markerColor;
  final VoidCallback onOpen;

  @override
  State<ContactMapPreview> createState() => _ContactMapPreviewState();
}

class _ContactMapPreviewState extends State<ContactMapPreview> {
  static const _embedUrl =
      'https://www.google.com/maps?q=16.7898152%2C96.1456697&z=16&output=embed';
  // The web plugin creates an iframe. Native WebViews need an HTML container
  // so Google Maps also loads as a child frame on iOS and Android.
  static final _mapDocument = InAppWebViewInitialData(
    data:
        '''<!doctype html>
<html lang="en">
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta http-equiv="Content-Security-Policy"
        content="default-src 'none'; frame-src https://www.google.com; style-src 'unsafe-inline'">
  <style>
    html, body, iframe { width: 100%; height: 100%; margin: 0; border: 0; }
    iframe { display: block; }
  </style>
</head>
<body>
  <iframe title="Office map" referrerpolicy="strict-origin-when-cross-origin"
          src="${const HtmlEscape(HtmlEscapeMode.attribute).convert(_embedUrl)}"></iframe>
</body>
</html>''',
  );

  bool _loaded = false;
  bool _failed = false;

  bool _isMapUrl(Uri? url) =>
      url != null &&
      url.scheme == 'https' &&
      url.host == 'www.google.com' &&
      (url.path == '/maps' || url.path.startsWith('/maps/'));

  void _handleLoadError(WebResourceRequest request) {
    final url = request.url;
    final isEmbedDocument =
        _isMapUrl(url) &&
        (url.path == '/maps/embed' ||
            url.path.startsWith('/maps/embed/') ||
            url.queryParameters['output'] == 'embed');
    if (mounted && (request.isForMainFrame == true || isEmbedDocument)) {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    button: true,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Icon(
            Icons.location_on_outlined,
            color: widget.markerColor,
            size: 32,
          ),
        ),
        if (!_failed && InAppWebViewPlatform.instance != null)
          IgnorePointer(
            child: ExcludeSemantics(
              child: Opacity(
                opacity: _loaded ? 1 : 0,
                child: InAppWebView(
                  initialUrlRequest: kIsWeb
                      ? URLRequest(url: WebUri(_embedUrl))
                      : null,
                  initialData: kIsWeb ? null : _mapDocument,
                  initialSettings: InAppWebViewSettings(
                    transparentBackground: true,
                    useShouldOverrideUrlLoading: true,
                    javaScriptCanOpenWindowsAutomatically: false,
                    allowFileAccess: false,
                    allowContentAccess: false,
                  ),
                  shouldOverrideUrlLoading: (_, action) async {
                    final url = action.request.url;
                    return (url?.toString() == 'about:blank' || _isMapUrl(url))
                        ? NavigationActionPolicy.ALLOW
                        : NavigationActionPolicy.CANCEL;
                  },
                  onLoadStop: (_, _) {
                    if (mounted) setState(() => _loaded = true);
                  },
                  onReceivedError: (_, request, _) => _handleLoadError(request),
                  onReceivedHttpError: (_, request, _) =>
                      _handleLoadError(request),
                ),
              ),
            ),
          ),
        Material(
          color: Colors.transparent,
          child: InkWell(onTap: widget.onOpen),
        ),
      ],
    ),
  );
}
