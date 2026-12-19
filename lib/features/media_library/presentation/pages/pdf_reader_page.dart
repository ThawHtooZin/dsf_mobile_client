import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../public_content/presentation/widgets/public_content_state_widgets.dart';
import '../../domain/entities/media_models.dart';
import '../widgets/pdf_download.dart';

class PdfReaderPage extends StatefulWidget {
  const PdfReaderPage({required this.publication, super.key});

  final Publication? publication;

  @override
  State<PdfReaderPage> createState() => _PdfReaderPageState();
}

class _PdfReaderPageState extends State<PdfReaderPage> {
  final _client = Dio(
    BaseOptions(
      connectTimeout: loadingDeadline,
      receiveTimeout: loadingDeadline,
    ),
  );
  CancelToken? _cancel;
  Directory? _directory;
  PdfDocument? _document;
  PdfControllerPinch? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final url = widget.publication?.previewUrl;
    if (url == null) return;
    final cancel = CancelToken();
    _cancel = cancel;
    Directory? directory;
    PdfDocument? document;
    try {
      final root = await getTemporaryDirectory();
      directory = await Directory(root.path).createTemp('dsf-reader-');
      final file = File('${directory.path}${Platform.pathSeparator}issue.pdf');
      await _client
          .download(url, file.path, cancelToken: cancel)
          .timeout(
            loadingDeadline,
            onTimeout: () {
              cancel.cancel('Loading deadline exceeded');
              throw TimeoutException('PDF loading deadline exceeded');
            },
          );
      if (!mounted) return;
      document = await PdfDocument.openFile(file.path);
      if (!mounted) return;
      setState(() {
        _directory = directory;
        _document = document;
        _controller = PdfControllerPinch(document: Future.value(document!));
        _failed = false;
      });
      directory = null;
      document = null;
    } catch (error) {
      debugPrint('PDF reader failed: $error');
      if (mounted) setState(() => _failed = true);
    } finally {
      await document?.close();
      await _removeDirectory(directory);
    }
  }

  Future<void> _removeDirectory(Directory? directory) async {
    if (directory == null) return;
    try {
      await directory.delete(recursive: true);
    } on FileSystemException {
      // Temporary files can be removed by the operating system later.
    }
  }

  @override
  void dispose() {
    _cancel?.cancel();
    _client.close(force: true);
    _controller?.dispose();
    final document = _document;
    final directory = _directory;
    unawaited(
      Future<void>(() async {
        await document?.close();
        await _removeDirectory(directory);
      }),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final publication = widget.publication;
    return PublicContentScaffold(
      title: publication?.title ?? tr("PDF reader"),
      body: publication?.previewUrl == null
          ? Center(child: Text(tr("This PDF is unavailable.")))
          : Column(
              children: [
                Expanded(
                  child: _failed
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(tr("Unable to open this PDF.")),
                              TextButton(
                                onPressed: () {
                                  setState(() => _failed = false);
                                  _load();
                                },
                                child: Text(tr("Retry")),
                              ),
                            ],
                          ),
                        )
                      : _controller == null
                      ? const Center(child: CircularProgressIndicator())
                      : PdfViewPinch(
                          controller: _controller!,
                          onDocumentError: (error) {
                            debugPrint('PDF viewer failed: $error');
                            if (mounted) setState(() => _failed = true);
                          },
                        ),
                ),
                if (publication?.downloadUrl != null)
                  TextButton.icon(
                    onPressed: () => sharePublication(context, publication!),
                    icon: const Icon(Icons.download_outlined),
                    label: Text(tr("Download PDF")),
                  ),
              ],
            ),
    );
  }
}
