import 'package:bridgelink_fishing/core/state/app_state.dart';
import 'package:bridgelink_fishing/data/mock_data.dart' as mock_data;
import 'package:bridgelink_fishing/data/models.dart';
import 'package:bridgelink_fishing/data/weather_repository.dart';
import 'package:bridgelink_fishing/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows map-first fishing shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherRepositoryProvider.overrideWith(
            (ref) => const _FakeWeatherRepository(),
          ),
        ],
        child: const BridgelinkFishingApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('万桥钓鱼'), findsOneWidget);
    expect(find.text('五缘湾码头'), findsWidgets);
    expect(find.text('点击钓点查看天气、风向和潮汐'), findsOneWidget);
    expect(find.text('定位到我'), findsOneWidget);
  });
}

class _FakeWeatherRepository extends WeatherRepository {
  const _FakeWeatherRepository();

  @override
  Future<ObservationSnapshot> observationFor(Spot spot) async {
    return mock_data.observationFor(spot.id);
  }
}
