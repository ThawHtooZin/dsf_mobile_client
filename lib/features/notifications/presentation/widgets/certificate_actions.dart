import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/navigation/external_links.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/media_gallery.dart';
import '../../../../shared/widgets/svg_document_view.dart';
import '../../../../shared/widgets/svg_gallery_export.dart';
import '../../domain/entities/notification_models.dart';

Future<void> openNoticeLink(
  BuildContext context,
  String? raw,
  String origin, {
  Future<bool> Function(Uri)? launch,
}) async {
  final uri = trustedNoticeUrl(raw, origin);
  if (uri == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr("လင့်ခ်မမှန်ပါ။ အသိပေးချက်ကို ပြန်လည်ရယူပါ။")),
        ),
      );
    }
    return;
  }
  try {
    if (await (launch ?? launchExternalWebLink)(uri)) return;
  } catch (_) {
    // The platform launcher may be unavailable on this device.
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(tr("လင့်ခ်ဖွင့်၍ မရပါ။")),
      action: SnackBarAction(
        label: tr("လင့်ခ်ကူးရန်"),
        onPressed: () async {
          try {
            await Clipboard.setData(ClipboardData(text: uri.toString()));
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(tr("လင့်ခ်ကူးယူ၍ မရပါ။"))));
            }
          }
        },
      ),
    ),
  );
}

class CertificateActions extends ConsumerWidget {
  const CertificateActions({
    super.key,
    required this.notice,
    required this.origin,
  });
  final DonationNotice notice;
  final String origin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    if (!notice.isApproved) return const SizedBox.shrink();
    final languages = [
      for (final code in ['my', 'en'])
        if (notice.previewUrls[code] != null ||
            notice.downloadUrls[code] != null)
          code,
    ];
    final previews = [
      for (final code in languages)
        if (trustedNoticeUrl(notice.previewUrls[code], origin) case final uri?)
          (code, uri),
    ];

    Future<Uint8List> load(Uri uri) async {
      if (trustedNoticeUrl(uri.toString(), origin) == null) {
        throw const FormatException('Untrusted document URL');
      }
      final response = await ref
          .read(apiClientProvider)
          .get<List<int>>(
            uri.toString(),
            options: Options(
              responseType: ResponseType.bytes,
              followRedirects: false,
              validateStatus: (status) => status == 200,
            ),
          );
      final contentType = response.headers.value('content-type') ?? '';
      if (!contentType.toLowerCase().contains('image/svg+xml') ||
          response.data == null) {
        throw const FormatException('Expected an SVG document');
      }
      return Uint8List.fromList(response.data!);
    }

    Future<void> saveCertificate(String code) async {
      final uri = trustedNoticeUrl(notice.previewUrls[code], origin);
      if (uri == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr("ဂုဏ်ပြုလွှာလင့်ခ် ပြန်လည်ရယူပါ။"))),
        );
        return;
      }
      final result = await saveSvgToGallery(
        context,
        uri: uri,
        load: load,
        filename: 'dsf-certificate-$code.jpg',
      );
      if (!context.mounted || result == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(switch (result) {
              GalleryExportResult.saved =>
                'ဂုဏ်ပြုလွှာကို ဓာတ်ပုံများထဲ သိမ်းပြီးပါပြီ။',
              GalleryExportResult.denied =>
                'ဓာတ်ပုံသိမ်းရန် ခွင့်ပြုချက် လိုအပ်ပါသည်။',
              GalleryExportResult.failed =>
                'ဂုဏ်ပြုလွှာ သိမ်း၍မရပါ။ ထပ်ကြိုးစားပါ။',
            }),
          ),
        ),
      );
    }

    String label(String code) => tr(code == 'my' ? 'မြန်မာ' : 'အင်္ဂလိပ်');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr("လှူဒါန်းမှု ဂုဏ်ပြုလွှာ"),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (previews.isNotEmpty) ...[
          const SizedBox(height: 12),
          MediaGallery(
            title: tr("လှူဒါန်းမှု ဂုဏ်ပြုလွှာ"),
            itemCount: previews.length,
            aspectRatio: previews.length == 1 ? 794 / 1123 : 2 * 794 / 1123,
            thumbnailBuilder: (context, index) => Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: SvgDocumentView(
                    uri: previews[index].$2,
                    load: load,
                    interactive: false,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ColoredBox(
                    color: Colors.black54,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        label(previews[index].$1),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            viewerBuilder: (context, index) => Padding(
              padding: const EdgeInsets.all(12),
              child: SvgDocumentView(uri: previews[index].$2, load: load),
            ),
          ),
        ],
        for (final code in languages)
          if (notice.downloadUrls[code] != null) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => saveCertificate(code),
              child: Text(trFormat("{p0} · ဒေါင်းလုဒ်ရန်", [label(code)])),
            ),
          ],
        if (languages.isEmpty)
          Text(tr("ဂုဏ်ပြုလွှာလင့်ခ် မရှိပါ။ ပြန်လည်ရယူပါ။")),
      ],
    );
  }
}
