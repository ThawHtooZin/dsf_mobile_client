import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Stores public Home previews in the app's private directory.
class HomeContentCache {
  const HomeContentCache({required this.origin});

  final String origin;

  Future<File> _file(String section) async {
    final directory = await getApplicationSupportDirectory();
    return File('${directory.path}/home_previews/$section.json');
  }

  Future<List<T>> read<T>(
    String section,
    T Function(Map<String, dynamic>) decode,
  ) async {
    try {
      final file = await _file(section);
      if (!await file.exists()) return <T>[];
      final data = jsonDecode(await file.readAsString());
      if (data is! Map ||
          data['version'] != 1 ||
          data['origin'] != origin ||
          data['items'] is! List) {
        return <T>[];
      }
      return (data['items'] as List)
          .take(3)
          .map((item) => decode(Map<String, dynamic>.from(item as Map)))
          .toList(growable: false);
    } catch (_) {
      // A missing or damaged cache must not prevent a network request.
      return <T>[];
    }
  }

  Future<void> write<T>(
    String section,
    List<T> items,
    Map<String, dynamic> Function(T) encode,
  ) async {
    try {
      final file = await _file(section);
      await file.parent.create(recursive: true);
      final temporary = File(
        '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
      );
      await temporary.writeAsString(
        jsonEncode({
          'version': 1,
          'origin': origin,
          'items': items.map(encode).toList(),
        }),
        flush: true,
      );
      await temporary.rename(file.path);
    } catch (_) {
      // The fresh response remains usable if local storage is unavailable.
    }
  }
}
