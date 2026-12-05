import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

List<Size> responsivePhoneViewports() {
  const widths = [320.0, 360.0, 375.0, 390.0, 412.0];
  return [
    for (final width in widths) ...[
      Size(width, (width * 16 / 9).roundToDouble()),
      Size(width, (width * 19.5 / 9).roundToDouble()),
    ],
  ];
}

MediaQueryData responsiveMediaQueryData(
  Size size, {
  double textScaleFactor = 1.5,
}) {
  const safeAreaInsets = EdgeInsets.only(top: 24, bottom: 24);
  return MediaQueryData(
    size: size,
    textScaler: TextScaler.linear(textScaleFactor),
    padding: safeAreaInsets,
    viewPadding: safeAreaInsets,
  );
}

void setResponsiveTestViewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

void resetResponsiveTestViewport(WidgetTester tester) {
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
}
