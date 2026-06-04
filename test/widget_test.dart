import 'package:bridgelink_fishing/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows map-first fishing shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BridgelinkFishingApp()));
    await tester.pumpAndSettle();

    expect(find.text('万桥钓鱼'), findsOneWidget);
    expect(find.text('五缘湾码头'), findsWidgets);
    expect(find.text('天气'), findsWidgets);
  });
}
