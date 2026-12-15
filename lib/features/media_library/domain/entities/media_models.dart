class MediaPage<T> {
  const MediaPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasNext => currentPage < lastPage;
}

class Publication {
  const Publication({
    required this.id,
    required this.title,
    required this.summary,
    required this.publicationDate,
    required this.sortOrder,
    required this.isJournal,
    required this.coverUrl,
    required this.previewUrl,
    required this.downloadUrl,
  });

  final int id;
  final String title;
  final String? summary;
  final String? publicationDate;
  final int sortOrder;
  final bool isJournal;
  final String? coverUrl;
  final String? previewUrl;
  final String? downloadUrl;
}

class MediaGrade {
  const MediaGrade({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.songCount,
  });

  final int id;
  final String name;
  final int sortOrder;
  final int songCount;

  String get band {
    final normalized = name.trim().toLowerCase();
    if (normalized == 'kindergarten') return 'Primary';
    final grade = RegExp(r'^grade\s*(\d+)$').firstMatch(normalized);
    final number = int.tryParse(grade?.group(1) ?? '');
    if (number == null) return 'Other';
    if (number >= 1 && number <= 5) return 'Primary';
    if (number >= 6 && number <= 9) return 'Middle';
    if (number >= 10 && number <= 12) return 'High';
    return 'Other';
  }
}

class GradeSong {
  const GradeSong({
    required this.id,
    required this.title,
    required this.description,
    required this.audioUrl,
  });

  final int id;
  final String title;
  final String? description;
  final String? audioUrl;
}

class DhammaSong {
  const DhammaSong({
    required this.id,
    required this.title,
    required this.description,
    required this.youtubeUrl,
  });

  final int id;
  final String title;
  final String? description;
  final String? youtubeUrl;
}
