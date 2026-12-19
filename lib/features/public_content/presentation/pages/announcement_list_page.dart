import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/public_content_models.dart';
import '../../public_content_dependencies.dart';
import '../widgets/announcement_card.dart';
import '../widgets/public_content_state_widgets.dart';

class AnnouncementListPage extends ConsumerStatefulWidget {
  const AnnouncementListPage({super.key});

  @override
  ConsumerState<AnnouncementListPage> createState() =>
      _AnnouncementListPageState();
}

class _AnnouncementListPageState extends ConsumerState<AnnouncementListPage> {
  final _items = <Announcement>[];
  int _page = 1;
  int _lastPage = 1;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _error = null;
      });
    }
    try {
      final page = await ref
          .read(publicContentRepositoryProvider)
          .getAnnouncements(page: 1, perPage: 15);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _page = page.currentPage;
        _lastPage = page.lastPage;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _lastPage) return;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(publicContentRepositoryProvider)
          .getAnnouncements(page: _page + 1, perPage: 15);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _page = page.currentPage;
        _lastPage = page.lastPage;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return PublicContentScaffold(
      title: tr("Announcements"),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _load(refresh: true),
          child: _loading
              ? const PublicContentLoading()
              : _error != null && _items.isEmpty
              ? PublicContentError(error: _error!, onRetry: _load)
              : _items.isEmpty
              ? PublicContentEmpty(
                  title: tr("No announcements"),
                  message: tr("Published announcements will appear here."),
                )
              : ListView.builder(
                  key: const ValueKey('announcement-list'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(DsfSpacing.sm),
                  itemCount: _items.length + (_loadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _items.length) {
                      return const Padding(
                        padding: EdgeInsets.all(DsfSpacing.lg),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (index == _items.length - 2) {
                      Future.microtask(_loadMore);
                    }
                    final item = _items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: DsfSpacing.sm),
                      child: AnnouncementCard(item: item),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
