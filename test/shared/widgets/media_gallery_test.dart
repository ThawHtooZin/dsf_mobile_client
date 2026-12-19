import 'dart:convert';
import 'dart:typed_data';

import 'package:dhamma_school_foundation/shared/widgets/media_gallery.dart';
import 'package:dhamma_school_foundation/shared/widgets/svg_document_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the selected item and navigates between items', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaGallery(
            title: 'Gallery',
            itemCount: 2,
            thumbnailBuilder: (_, index) =>
                Center(child: Text('Thumbnail $index')),
            viewerBuilder: (_, index) => Center(child: Text('Document $index')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Thumbnail 1'));
    await tester.pumpAndSettle();
    expect(find.text('Document 1'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('Document 0'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Thumbnail 1'), findsOneWidget);
  });

  testWidgets('retries a failed SVG document load', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SvgDocumentView(
            uri: Uri.parse('https://example.test/certificate'),
            load: (_) async {
              attempts++;
              throw StateError('Unavailable');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(attempts, 1);
    await tester.tap(find.text('ထပ်ကြိုးစားရန်'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
  });

  test('embeds SVG bytes as an image in a restricted document', () {
    final bytes = Uint8List.fromList(
      utf8.encode(
        '<svg xmlns="http://www.w3.org/2000/svg"><text>Hello</text></svg>',
      ),
    );
    final html = svgDocumentHtml(bytes);
    expect(html, contains('data:image/svg+xml;base64,${base64Encode(bytes)}'));
    expect(html, contains("default-src 'none'"));
    expect(html, isNot(contains('<text>Hello</text>')));
  });
}
