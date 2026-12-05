import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/home_preview_content.dart';

final homePreviewContentProvider = Provider<HomePreviewContent>((ref) {
  return HomePreviewContent.preview;
});
