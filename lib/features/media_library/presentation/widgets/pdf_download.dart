import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../domain/entities/media_models.dart';

Future<void> sharePublication(
  BuildContext context,
  Publication publication,
) async {
  final url = publication.downloadUrl;
  if (url == null) return;
  final renderObject = context.findRenderObject();
  final box = renderObject is RenderBox ? renderObject : null;
  final origin = box != null && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  Directory? temporary;
  var shared = false;
  var downloaded = false;
  final client = Dio(
    BaseOptions(
      connectTimeout: loadingDeadline,
      receiveTimeout: loadingDeadline,
    ),
  );
  try {
    final root = await getTemporaryDirectory();
    for (final entry in root.listSync()) {
      if (entry is Directory &&
          entry.path
              .split(Platform.pathSeparator)
              .last
              .startsWith('dsf-publication-')) {
        try {
          final age = DateTime.now().difference((await entry.stat()).modified);
          if (age > const Duration(days: 1)) {
            await entry.delete(recursive: true);
          }
        } on FileSystemException {
          continue;
        }
      }
    }
    temporary = await Directory(root.path).createTemp('dsf-publication-');
    final filename = 'publication-${publication.id}.pdf';
    final file = File(temporary.path + Platform.pathSeparator + filename);
    final cancel = CancelToken();
    await client
        .download(url, file.path, cancelToken: cancel)
        .timeout(
          loadingDeadline,
          onTimeout: () {
            cancel.cancel('Download deadline exceeded');
            throw TimeoutException('PDF download deadline exceeded');
          },
        );
    downloaded = true;
    if (!context.mounted) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        sharePositionOrigin: origin,
      ),
    );
    shared = true;
  } catch (error) {
    debugPrint('PDF save failed: $error');
    if (context.mounted) {
      final message = downloaded
          ? 'The PDF downloaded, but sharing could not be opened.'
          : error is DioException && error.response?.statusCode == 404
          ? 'This PDF is no longer available.'
          : 'Unable to download the PDF. Check your connection and try again.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(message))));
    }
  } finally {
    client.close(force: true);
    if (temporary != null && !shared) {
      try {
        await temporary.delete(recursive: true);
      } on FileSystemException {
        // The operating system can remove the temporary directory later.
      }
    }
  }
}
