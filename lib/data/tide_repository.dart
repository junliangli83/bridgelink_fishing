import 'mock_data.dart';
import 'models.dart';

class TideRepository {
  const TideRepository();

  Future<TideSnapshot> snapshotFor(Spot spot) async => tideFor(spot.id);
}
