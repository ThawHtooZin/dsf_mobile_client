import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dhamma_school_foundation/core/network/api_client.dart';
import 'package:dhamma_school_foundation/shared/widgets/media_gallery.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/notifications/presentation/widgets/certificate_actions.dart';
import 'package:dhamma_school_foundation/features/notifications/domain/entities/notification_models.dart';

void main() {
  testWidgets('shows both certificate languages without a translation switch', (
    tester,
  ) async {
    final notice = DonationNotice(
      id: '1',
      createdAt: DateTime(2026),
      type: 'donation_status',
      status: 'approved',
      previewUrls: const {
        'my': 'https://example.test/my',
        'en': 'https://example.test/en',
      },
      downloadUrls: const {
        'my': 'https://example.test/my/download',
        'en': 'https://example.test/en/download',
      },
    );
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(DioException(requestOptions: options));
          },
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiClientProvider.overrideWithValue(dio)],
        child: MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                CertificateActions(
                  notice: notice,
                  origin: 'https://example.test',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MediaGallery), findsOneWidget);
    expect(find.text('မြန်မာ · ဒေါင်းလုဒ်ရန်'), findsOneWidget);
    expect(find.text('အင်္ဂလိပ် · ဒေါင်းလုဒ်ရန်'), findsOneWidget);
    expect(find.text('မြန်မာ'), findsOneWidget);
    expect(find.text('အင်္ဂလိပ်'), findsOneWidget);
  });

  testWidgets('offers to copy a trusted link when the browser cannot open it', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => openNoticeLink(
                context,
                'https://example.test/slip?signature=abc',
                'https://example.test',
                launch: (_) async => false,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('လင့်ခ်ကူးရန်'));
    await tester.pumpAndSettle();
    expect(copied, 'https://example.test/slip?signature=abc');
  });

  testWidgets('opens only trusted signed links without changing the query', (
    tester,
  ) async {
    Uri? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => openNoticeLink(
                context,
                'https://example.test/cert?signature=abc%2Fdef',
                'https://example.test',
                launch: (uri) async {
                  opened = uri;
                  return true;
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(opened.toString(), 'https://example.test/cert?signature=abc%2Fdef');
    opened = null;
    final context = tester.element(find.byType(TextButton));
    await openNoticeLink(
      context,
      'https://evil.test/cert',
      'https://example.test',
      launch: (uri) async {
        opened = uri;
        return true;
      },
    );
    expect(opened, isNull);
  });
}
