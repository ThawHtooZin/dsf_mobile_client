import 'dart:io';

import 'package:dhamma_school_foundation/core/startup/landing_launch.dart';
import 'package:flutter_test/flutter_test.dart';

class _LaunchInfo implements AppLaunchInfoSource {
  _LaunchInfo(this.info);

  AppLaunchInfo info;

  @override
  Future<AppLaunchInfo> read() async => info;
}

class _VersionStore implements LandingVersionStore {
  String? version;

  @override
  Future<String?> read() async => version;

  @override
  Future<void> write(String version) async => this.version = version;
}

void main() {
  late _LaunchInfo source;
  late _VersionStore store;
  late LandingLaunch launch;

  setUp(() {
    source = _LaunchInfo(const AppLaunchInfo(version: '1.0.0+1'));
    store = _VersionStore();
    launch = LandingLaunch(infoSource: source, store: store);
  });

  test('shows once on install and goes home on later launches', () async {
    expect(await launch.initialLocation(), '/');
    expect(store.version, '1.0.0+1');
    expect(await launch.initialLocation(), '/home');
  });

  test('shows once when the version or build changes', () async {
    await launch.initialLocation();
    source.info = const AppLaunchInfo(version: '1.0.0+2');
    expect(await launch.initialLocation(), '/');
    expect(await launch.initialLocation(), '/home');
    source.info = const AppLaunchInfo(version: '1.1.0+2');
    expect(await launch.initialLocation(), '/');
    expect(await launch.initialLocation(), '/home');
  });

  test(
    'debug restart shows the page without affecting a later cold start',
    () async {
      await launch.initialLocation();
      source.info = const AppLaunchInfo(version: '1.0.0+1', debugRestart: true);
      expect(await launch.initialLocation(), '/');
      source.info = const AppLaunchInfo(version: '1.0.0+1');
      expect(await launch.initialLocation(), '/home');
    },
  );

  test('persists the seen version across store instances', () async {
    final directory = await Directory.systemTemp.createTemp(
      'dsf-landing-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final first = FileLandingVersionStore(
      supportDirectory: () async => directory,
    );
    final next = FileLandingVersionStore(
      supportDirectory: () async => directory,
    );

    expect(await first.read(), isNull);
    await first.write('1.0.0+1');
    expect(await next.read(), '1.0.0+1');
  });
}
