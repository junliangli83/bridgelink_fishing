import 'mock_data.dart';
import 'models.dart';

class TideRepository {
  const TideRepository();

  Future<TideSnapshot> snapshotFor(Spot spot) async {
    final match = demoTides.where((item) => item.spotId == spot.id);
    if (match.isNotEmpty) return match.first;

    final hour = DateTime.now().hour;
    final rising = hour < 12 || hour >= 18;
    return TideSnapshot(
      spotId: spot.id,
      stateZh: rising ? '附近水位上行' : '附近水位回落',
      stateEn: rising ? 'Nearby water rising' : 'Nearby water easing',
      heightM: rising ? 1.4 : 0.9,
      nextChangeTime: '${((hour + 4) % 24).toString().padLeft(2, '0')}:00',
      flowZh: rising ? '水流适中' : '缓流',
      flowEn: rising ? 'Moderate flow' : 'Slow current',
    );
  }
}
