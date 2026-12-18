import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../navigation/main_tab_shell.dart';

/// The router starts here after the startup decision has been loaded.
final initialLocationProvider = Provider<String>((ref) => '/');
const _launchChannel = MethodChannel('com.dsf.mobile/launch');

class AppLaunchInfo {
  const AppLaunchInfo({required this.version, this.debugRestart = false});

  final String version;
  final bool debugRestart;
}

abstract interface class AppLaunchInfoSource {
  Future<AppLaunchInfo> read();
}

class NativeAppLaunchInfoSource implements AppLaunchInfoSource {
  const NativeAppLaunchInfoSource();

  @override
  Future<AppLaunchInfo> read() async {
    final info = await _launchChannel.invokeMapMethod<String, dynamic>(
      'getLaunchInfo',
    );
    final version = info?['version'] as String?;
    final build = info?['build'] as String?;
    if (version == null || version.isEmpty || build == null || build.isEmpty) {
      throw const FormatException('Missing app version or build number');
    }
    return AppLaunchInfo(
      version: '$version+$build',
      debugRestart: kDebugMode && info?['debugRestart'] == true,
    );
  }
}

abstract interface class LandingVersionStore {
  Future<String?> read();
  Future<void> write(String version);
}

/// Stored in the app sandbox so it survives restarts and is removed on uninstall.
class FileLandingVersionStore implements LandingVersionStore {
  const FileLandingVersionStore({
    this.supportDirectory = getApplicationSupportDirectory,
  });

  final Future<Directory> Function() supportDirectory;

  Future<File> _file() async {
    final directory = await supportDirectory();
    return File('${directory.path}/landing_version.txt');
  }

  @override
  Future<String?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    return (await file.readAsString()).trim();
  }

  @override
  Future<void> write(String version) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(version, flush: true);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      await _launchChannel.invokeMethod<void>('excludeLandingFromBackup');
    }
  }
}

class LandingLaunch {
  const LandingLaunch({
    this.infoSource = const NativeAppLaunchInfoSource(),
    this.store = const FileLandingVersionStore(),
  });

  final AppLaunchInfoSource infoSource;
  final LandingVersionStore store;

  Future<String> initialLocation() async {
    try {
      final info = await infoSource.read().timeout(const Duration(seconds: 2));
      String? lastVersion;
      try {
        lastVersion = await store.read().timeout(const Duration(seconds: 2));
      } catch (_) {
        // If storage is unavailable, show the landing page for this launch.
      }
      if (lastVersion == info.version && !info.debugRestart) {
        return MainTabs.homePath;
      }
      try {
        // Remember the version before displaying the page, even if the app closes.
        await store.write(info.version).timeout(const Duration(seconds: 2));
      } catch (_) {
        // The app can still start if the device cannot write to storage.
      }
    } catch (_) {
      // A missing platform implementation should never prevent startup.
    }
    return '/';
  }
}
