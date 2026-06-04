import 'models.dart';

const demoSpots = [
  Spot(
    id: 'xiamen-pier',
    nameZh: '五缘湾码头',
    nameEn: 'Wuyuan Bay Pier',
    latitude: 24.5362,
    longitude: 118.1829,
    source: 'public_marker',
  ),
  Spot(
    id: 'reservoir-bank',
    nameZh: '东岸水库钓点',
    nameEn: 'East Bank Reservoir',
    latitude: 24.5256,
    longitude: 118.1511,
    source: 'user_marker',
  ),
  Spot(
    id: 'river-bridge',
    nameZh: '万桥河口',
    nameEn: 'BridgeLink Estuary',
    latitude: 24.4928,
    longitude: 118.1695,
    source: 'public_marker',
  ),
  Spot(
    id: 'harbor-wall',
    nameZh: '外港防波堤',
    nameEn: 'Outer Harbor Breakwater',
    latitude: 24.4569,
    longitude: 118.1075,
    source: 'public_marker',
  ),
];

const demoObservations = [
  ObservationSnapshot(
    spotId: 'xiamen-pier',
    weatherZh: '多云',
    weatherEn: 'Cloudy',
    temperatureC: 26,
    windDirectionZh: '东北风',
    windDirectionEn: 'NE',
    windLevel: 3,
    windSpeedMs: 5.7,
    pressureHpa: 1018,
    rainChance: 18,
  ),
  ObservationSnapshot(
    spotId: 'reservoir-bank',
    weatherZh: '小雨',
    weatherEn: 'Light rain',
    temperatureC: 23,
    windDirectionZh: '东风',
    windDirectionEn: 'E',
    windLevel: 2,
    windSpeedMs: 3.8,
    pressureHpa: 1012,
    rainChance: 62,
  ),
  ObservationSnapshot(
    spotId: 'river-bridge',
    weatherZh: '阴',
    weatherEn: 'Overcast',
    temperatureC: 25,
    windDirectionZh: '东南风',
    windDirectionEn: 'SE',
    windLevel: 2,
    windSpeedMs: 4.2,
    pressureHpa: 1016,
    rainChance: 25,
  ),
  ObservationSnapshot(
    spotId: 'harbor-wall',
    weatherZh: '晴',
    weatherEn: 'Sunny',
    temperatureC: 28,
    windDirectionZh: '南风',
    windDirectionEn: 'S',
    windLevel: 5,
    windSpeedMs: 9.4,
    pressureHpa: 1009,
    rainChance: 8,
  ),
];

const demoTides = [
  TideSnapshot(
    spotId: 'xiamen-pier',
    stateZh: '涨潮中',
    stateEn: 'Rising tide',
    heightM: 1.8,
    nextChangeTime: '20:10',
    flowZh: '水流适中',
    flowEn: 'Moderate flow',
  ),
  TideSnapshot(
    spotId: 'reservoir-bank',
    stateZh: '水位正常',
    stateEn: 'Normal water level',
    heightM: 0.6,
    nextChangeTime: '18:30',
    flowZh: '缓流',
    flowEn: 'Slow current',
  ),
  TideSnapshot(
    spotId: 'river-bridge',
    stateZh: '落潮初段',
    stateEn: 'Early falling tide',
    heightM: 1.2,
    nextChangeTime: '19:40',
    flowZh: '水流增强',
    flowEn: 'Strengthening flow',
  ),
  TideSnapshot(
    spotId: 'harbor-wall',
    stateZh: '满潮前',
    stateEn: 'Before high tide',
    heightM: 2.4,
    nextChangeTime: '17:55',
    flowZh: '风浪偏大',
    flowEn: 'Wind waves elevated',
  ),
];

ObservationSnapshot observationFor(String spotId) {
  return demoObservations.firstWhere((item) => item.spotId == spotId);
}

TideSnapshot tideFor(String spotId) {
  return demoTides.firstWhere((item) => item.spotId == spotId);
}
