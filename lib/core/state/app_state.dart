import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/mock_data.dart';
import '../../data/models.dart';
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
final scoringEngineProvider = Provider<FishingScoringEngine>(
  (ref) => const FishingScoringEngine(),
);

final briefingProvider = Provider<SpotBriefing?>((ref) {
  final spot = ref.watch(selectedSpotProvider);
  if (spot == null) return null;
  final observation = observationFor(spot.id);
  final tide = tideFor(spot.id);
  final forecast = ref
      .watch(scoringEngineProvider)
      .buildForecast(spot, observation, tide);
  return SpotBriefing(
    spot: spot,
    observation: observation,
    tide: tide,
    forecast: forecast,
  );
});
