import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class WeatherRepository {
  const WeatherRepository();

  Future<ObservationSnapshot> observationFor(Spot spot) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': spot.latitude.toStringAsFixed(4),
      'longitude': spot.longitude.toStringAsFixed(4),
      'current': [
        'temperature_2m',
        'weather_code',
        'surface_pressure',
        'wind_speed_10m',
        'wind_direction_10m',
      ].join(','),
      'hourly': 'precipitation_probability',
      'wind_speed_unit': 'ms',
      'forecast_days': '1',
      'timezone': 'auto',
    });

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Weather request failed: ${response.statusCode}');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final current = (payload['current'] as Map<String, dynamic>?) ?? {};
    final hourly = (payload['hourly'] as Map<String, dynamic>?) ?? {};
    final weather = _weatherText(_intValue(current['weather_code']));
    final windSpeedMs = _doubleValue(current['wind_speed_10m']);
    final windDirection = _windDirection(
      _doubleValue(current['wind_direction_10m']),
    );

    return ObservationSnapshot(
      spotId: spot.id,
      weatherZh: weather.zh,
      weatherEn: weather.en,
      temperatureC: _doubleValue(current['temperature_2m']).round(),
      windDirectionZh: windDirection.zh,
      windDirectionEn: windDirection.en,
      windLevel: _beaufortLevel(windSpeedMs),
      windSpeedMs: windSpeedMs,
      pressureHpa: _doubleValue(current['surface_pressure']).round(),
      rainChance: _nearestRainChance(current['time'], hourly),
    );
  }
}

({String zh, String en}) _weatherText(int code) {
  if (code == 0) return (zh: '晴', en: 'Clear');
  if (code == 1 || code == 2) return (zh: '少云', en: 'Partly cloudy');
  if (code == 3) return (zh: '阴', en: 'Overcast');
  if (code == 45 || code == 48) return (zh: '有雾', en: 'Fog');
  if (code >= 51 && code <= 57) return (zh: '毛毛雨', en: 'Drizzle');
  if (code >= 61 && code <= 67) return (zh: '降雨', en: 'Rain');
  if (code >= 71 && code <= 77) return (zh: '降雪', en: 'Snow');
  if (code >= 80 && code <= 82) return (zh: '阵雨', en: 'Rain showers');
  if (code >= 95) return (zh: '雷阵雨', en: 'Thunderstorm');
  return (zh: '多云', en: 'Cloudy');
}

({String zh, String en}) _windDirection(double degrees) {
  const zh = ['北风', '东北风', '东风', '东南风', '南风', '西南风', '西风', '西北风'];
  const en = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  final index = (((degrees + 22.5) % 360) / 45).floor();
  return (zh: zh[index], en: en[index]);
}

int _beaufortLevel(double speedMs) {
  const thresholds = [0.3, 1.6, 3.4, 5.5, 8.0, 10.8, 13.9, 17.2];
  for (var i = 0; i < thresholds.length; i++) {
    if (speedMs < thresholds[i]) return i;
  }
  return 8;
}

int _nearestRainChance(Object? currentTimeValue, Map<String, dynamic> hourly) {
  final times = hourly['time'];
  final chances = hourly['precipitation_probability'];
  if (times is! List || chances is! List || times.isEmpty || chances.isEmpty) {
    return 0;
  }

  final currentTime = currentTimeValue is String
      ? DateTime.tryParse(currentTimeValue)
      : null;
  if (currentTime == null) {
    return _intValue(chances.first).clamp(0, 100).toInt();
  }

  var nearestIndex = 0;
  var nearestDelta = Duration(days: 999);
  final sampleCount = times.length < chances.length
      ? times.length
      : chances.length;
  for (var i = 0; i < sampleCount; i++) {
    final timeValue = times[i];
    if (timeValue is! String) continue;
    final time = DateTime.tryParse(timeValue);
    if (time == null) continue;
    final delta = currentTime.difference(time).abs();
    if (delta < nearestDelta) {
      nearestDelta = delta;
      nearestIndex = i;
    }
  }

  return _intValue(chances[nearestIndex]).clamp(0, 100).toInt();
}

int _intValue(Object? value) {
  if (value is int) return value;
  if (value is double) return value.round();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double _doubleValue(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
