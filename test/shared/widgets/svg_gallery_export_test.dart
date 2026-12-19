
import 'package:dhamma_school_foundation/shared/widgets/svg_gallery_export.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('passes JPEG bytes and filename to the native gallery', () async {
    const channel = MethodChannel('com.dsf.mobile/gallery');
    MethodCall? received;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received = call;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final bytes = Uint8List.fromList([255, 216, 255, 217]);
    await saveJpegToGallery(bytes, 'certificate-my.jpg');

    expect(received?.method, 'saveJpeg');
    expect(received?.arguments['bytes'], bytes);
    expect(received?.arguments['filename'], 'certificate-my.jpg');
  });
}
