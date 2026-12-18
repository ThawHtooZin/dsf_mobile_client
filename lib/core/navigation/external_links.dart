import 'package:url_launcher/url_launcher.dart';

/// Opens web links in the platform browser. Feature code can apply stricter
/// origin checks before calling this function.
Future<bool> launchExternalWebLink(Uri uri) {
  if (!uri.hasAuthority ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      !{'http', 'https'}.contains(uri.scheme)) {
    return Future.value(false);
  }
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
