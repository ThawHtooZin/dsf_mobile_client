import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/media_models.dart';

class MediaCollectionView<T> extends StatefulWidget {
  const MediaCollectionView({
    required this.loadPage,
    required this.buildItems,
    required this.emptyMessage,
    this.embedded = false,
    super.key,
  });

  final Future<MediaPage<T>> Function(int page) loadPage;
  final List<Widget> Function(BuildContext context, List<T> items) buildItems;
  final String emptyMessage;
  final bool embedded;

  @override
  State<MediaCollectionView<T>> createState() => _MediaCollectionViewState<T>();
}

class _MediaCollectionViewState<T> extends State<MediaCollectionView<T>> {
  final _items = <T>[];
  int _nextPage = 1;
  bool _hasNext = true;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final page = await withLoadingDeadline(() => widget.loadPage(_nextPage));
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _nextPage = page.currentPage + 1;
        _hasNext = page.hasNext;
        _loading = false;
        _failed = false;
      });
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Media collection page $_nextPage failed: $error');
      }
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _retry() {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final children = <Widget>[
      if (_items.isNotEmpty) ...widget.buildItems(context, _items),
      if (_loading)
        const Padding(
          padding: EdgeInsets.all(DsfSpacing.lg),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (_failed)
        Padding(
          padding: const EdgeInsets.all(DsfSpacing.lg),
          child: Column(
            children: [
              Text(tr("Unable to load media. Please try again.")),
              TextButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.refresh),
                label: Text(tr("Retry")),
              ),
            ],
          ),
        )
      else if (_items.isEmpty && !_hasNext)
        Padding(
          padding: const EdgeInsets.all(DsfSpacing.xl),
          child: Center(child: Text(tr(widget.emptyMessage))),
        )
      else if (_hasNext)
        Padding(
          padding: const EdgeInsets.all(DsfSpacing.md),
          child: Center(
            child: OutlinedButton(
              onPressed: _retry,
              child: Text(tr("Load more")),
            ),
          ),
        ),
    ];
    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(DsfSpacing.md),
      children: children,
    );
  }
}
