import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/core/startup/landing_launch.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/contact/presentation/pages/contact_page.dart';
import 'package:dhamma_school_foundation/features/more/presentation/pages/more_page.dart';
import 'package:dhamma_school_foundation/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/responsive_test_helpers.dart';
import '../ecommerce/ecommerce_test_support.dart';

void main() {
  testWidgets('a guest can open Contact Us below Donate and return to More', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialLocationProvider.overrideWithValue('/more'),
          initialLanguageProvider.overrideWithValue(const Locale('en')),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const DsfApp(),
      ),
    );
    await tester.pumpAndSettle();

    final donate = find.byKey(const ValueKey('more-item-donations-donate'));
    final contact = find.byKey(
      const ValueKey('more-item-donations-contact-us'),
    );
    await tester.ensureVisible(contact);
    expect(
      tester.getTopLeft(contact).dy,
      greaterThan(tester.getTopLeft(donate).dy),
    );
    await tester.tap(contact);
    await tester.pumpAndSettle();
    expect(find.byType(ContactPage), findsOneWidget);
    expect(find.text('Contact Us'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(MorePage), findsOneWidget);
    expect(contact.hitTestable(), findsOneWidget);
  });

  testWidgets(
    'Burmese contact actions work on a narrow screen with large text',
    (tester) async {
      const size = Size(320, 568);
      setResponsiveTestViewport(tester, size);
      addTearDown(() => resetResponsiveTestViewport(tester));

      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      final launched = <String>[];
      final copied = <String>[];
      var canOpen = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        launched.add((call.arguments as Map)['url'] as String);
        return canOpen;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('my'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: responsiveMediaQueryData(size, textScaleFactor: 2),
            child: child!,
          ),
          home: const ContactPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ဆက်သွယ်ရန်'), findsOneWidget);

      for (final action in [
        (find.text('+95 9 755 944 247'), 'tel:+959755944247'),
        (
          find.text('contact@\u200Bdhammaschoolfoundation.org'),
          'mailto:contact@dhammaschoolfoundation.org',
        ),
        (
          find.text('လမ်းညွှန်ရယူရန်'),
          'https://maps.app.goo.gl/xZLu1PWfqHL7Hyzs9',
        ),
        (
          find.bySemanticsLabel('ရုံးတည်နေရာ'),
          'https://maps.app.goo.gl/xZLu1PWfqHL7Hyzs9',
        ),
        (
          find.text('Facebook'),
          'https://www.facebook.com/DhammaSchoolFoundation',
        ),
        (
          find.text('YouTube'),
          'https://www.youtube.com/@DhammaSchoolFoundation',
        ),
      ]) {
        await tester.ensureVisible(action.$1);
        await tester.pumpAndSettle();
        await tester.tap(action.$1);
        await tester.pumpAndSettle();
        expect(launched.last, action.$2);
        expect(tester.takeException(), isNull);
      }
      expect(launched, hasLength(6));

      for (final button in [
        find.byTooltip('ဖုန်းနံပါတ် ကူးယူရန်'),
        find.byTooltip('အီးမေးလ်လိပ်စာ ကူးယူရန်'),
        find.text('လိပ်စာ ကူးယူရန်'),
      ]) {
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.text('ကူးယူပြီးပါပြီ'), findsOneWidget);
      }
      expect(copied, [
        '+95 9 755 944 247',
        'contact@dhammaschoolfoundation.org',
        'သာသနာမာရ်အောင်ကျောင်းတိုက်\nအိမ်တော်ရာဘုရားဝင်း\n'
            'မြို့မကျောင်းလမ်း၊ ဒဂုံမြို့နယ်\nရန်ကုန်၊ မြန်မာ',
      ]);

      canOpen = false;
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('YouTube'));
      await tester.tap(find.text('YouTube'));
      await tester.pumpAndSettle();
      expect(find.text('လင့်ခ်ဖွင့်၍ မရပါ။'), findsOneWidget);
    },
  );
}
