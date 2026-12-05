import 'package:dsf_mobile_client/features/more/presentation/models/more_menu_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('More preview groups retain approved ordering and row counts', () {
    final groups = MoreMenuContent.preview.groups;

    expect(
      groups.map((group) => group.id),
      orderedEquals(['learn', 'account', 'aboutDsf']),
    );
    expect(
      groups.map((group) => group.heading),
      orderedEquals(['LEARN', 'ACCOUNT', 'ABOUT DSF']),
    );
    expect(groups.map((group) => group.items.length), orderedEquals([3, 4, 4]));
    expect(
      groups
          .expand((group) => group.items)
          .every((item) => item.label.isNotEmpty),
      isTrue,
    );
  });

  test('one preview item carries the approved badge count', () {
    final content = MoreMenuContent.preview;
    final badgeItems = content.groups
        .expand((group) => group.items)
        .where((item) => item.badgeCount != null)
        .toList();

    expect(badgeItems, hasLength(1));
    expect(badgeItems.single.badgeCount, 5);
  });
}
