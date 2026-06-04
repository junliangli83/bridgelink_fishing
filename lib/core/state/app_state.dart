import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../data/tide_repository.dart';
import '../../data/weather_repository.dart';
import '../../features/map/location_service.dart';
import '../../features/prediction/scoring_engine.dart';

class SpotBriefing {
  const SpotBriefing({
    required this.spot,
    required this.observation,
    required this.tide,
    required this.forecast,
  });

  final Spot spot;
  final ObservationSnapshot observation;
  final TideSnapshot tide;
  final FishForecast forecast;
}

final localeProvider = StateProvider<AppLocale>((ref) => AppLocale.zh);
final selectedSpotProvider = StateProvider<Spot?>((ref) => demoSpots.first);
final vipProvider = StateProvider<bool>((ref) => false);
final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationService(),
);
final locationEnabledProvider = StateProvider<bool>((ref) => false);
final locationFocusRequestProvider = StateProvider<int>((ref) => 0);
final deviceLocationProvider = FutureProvider.autoDispose<DeviceLocation>((
  ref,
) {
  ref.watch(locationFocusRequestProvider);
  return ref.watch(locationServiceProvider).currentLocation();
});
final scoringEngineProvider = Provider<FishingScoringEngine>(
  (ref) => const FishingScoringEngine(),
);
final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => const WeatherRepository(),
);
final tideRepositoryProvider = Provider<TideRepository>(
  (ref) => const TideRepository(),
);

final briefingProvider = FutureProvider.autoDispose<SpotBriefing?>((ref) async {
  final spot = ref.watch(selectedSpotProvider);
  if (spot == null) return null;

  final weatherRepository = ref.watch(weatherRepositoryProvider);
  final tideRepository = ref.watch(tideRepositoryProvider);
  final scoringEngine = ref.watch(scoringEngineProvider);

  final observation = await weatherRepository.observationFor(spot);
  final tide = await tideRepository.snapshotFor(spot);
  final forecast = scoringEngine.buildForecast(spot, observation, tide);

  return SpotBriefing(
    spot: spot,
    observation: observation,
    tide: tide,
    forecast: forecast,
  );
});
