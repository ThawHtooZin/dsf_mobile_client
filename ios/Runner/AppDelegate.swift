import Flutter
import Photos
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var galleryChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "com.dsf.mobile/gallery", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "saveJpeg" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let arguments = call.arguments as? [String: Any],
              let typedData = arguments["bytes"] as? FlutterStandardTypedData,
              let filename = arguments["filename"] as? String,
              typedData.data.count >= 3,
              typedData.data[0] == 0xff, typedData.data[1] == 0xd8 else {
          result(FlutterError(code: "invalid_image", message: "Invalid JPEG", details: nil))
          return
        }
        self?.saveJpeg(typedData.data, filename: filename, result: result)
      }
      galleryChannel = channel
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func saveJpeg(_ data: Data, filename: String, result: @escaping FlutterResult) {
    let write = {
      PHPhotoLibrary.shared().performChanges({
        let options = PHAssetResourceCreationOptions()
        options.originalFilename = (filename as NSString).lastPathComponent
        PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: options)
      }) { success, error in
        DispatchQueue.main.async {
          if success {
            result(nil)
          } else {
            result(FlutterError(code: "save_failed", message: error?.localizedDescription, details: nil))
          }
        }
      }
    }
    let authorize: (PHAuthorizationStatus) -> Void = { status in
      let isAllowed: Bool
      if #available(iOS 14, *) {
        isAllowed = status == .authorized || status == .limited
      } else {
        isAllowed = status == .authorized
      }
      if isAllowed {
        write()
      } else {
        DispatchQueue.main.async {
          result(FlutterError(code: "permission_denied", message: "Photos permission denied", details: nil))
        }
      }
    }
    if #available(iOS 14, *) {
      PHPhotoLibrary.requestAuthorization(for: .addOnly, handler: authorize)
    } else {
      PHPhotoLibrary.requestAuthorization(authorize)
    }
  }
}
