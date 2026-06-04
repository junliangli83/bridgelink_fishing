enum AppLocale { zh, en }

class Spot {
  const Spot({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.latitude,
    required this.longitude,
    required this.source,
  });

  final String id;
  final String nameZh;
  final String nameEn;
  final double latitude;
  final double longitude;
  final String source;

  String name(AppLocale locale) => locale == AppLocale.zh ? nameZh : nameEn;
}

class ObservationSnapshot {
  const ObservationSnapshot({
    required this.spotId,
    required this.weatherZh,
    required this.weatherEn,
    required this.temperatureC,
    required this.windDirectionZh,
    required this.windDirectionEn,
    required this.windLevel,
    required this.windSpeedMs,
    required this.pressureHpa,
    required this.rainChance,
  });

  final String spotId;
  final String weatherZh;
  final String weatherEn;
  final int temperatureC;
  final String windDirectionZh;
  final String windDirectionEn;
  final int windLevel;
  final double windSpeedMs;
  final int pressureHpa;
  final int rainChance;

  String weather(AppLocale locale) =>
      locale == AppLocale.zh ? weatherZh : weatherEn;
  String windDirection(AppLocale locale) =>
      locale == AppLocale.zh ? windDirectionZh : windDirectionEn;
}

class TideSnapshot {
  const TideSnapshot({
    required this.spotId,
    required this.stateZh,
    required this.stateEn,
    required this.heightM,
    required this.nextChangeTime,
    required this.flowZh,
    required this.flowEn,
  });

  final String spotId;
  final String stateZh;
  final String stateEn;
  final double heightM;
  final String nextChangeTime;
  final String flowZh;
  final String flowEn;

  String state(AppLocale locale) => locale == AppLocale.zh ? stateZh : stateEn;
  String flow(AppLocale locale) => locale == AppLocale.zh ? flowZh : flowEn;
}

class FishForecast {
  const FishForecast({
    required this.score,
    required this.statusZh,
    required this.statusEn,
    required this.bestWindows,
    required this.speciesZh,
    required this.speciesEn,
    required this.reasonZh,
    required this.reasonEn,
    required this.trend,
    required this.timeline,
  });

  final int score;
  final String statusZh;
  final String statusEn;
  final List<String> bestWindows;
  final List<String> speciesZh;
  final List<String> speciesEn;
  final String reasonZh;
  final String reasonEn;
  final List<int> trend;
  final List<ForecastTimeNode> timeline;

  String status(AppLocale locale) =>
      locale == AppLocale.zh ? statusZh : statusEn;
  List<String> species(AppLocale locale) =>
      locale == AppLocale.zh ? speciesZh : speciesEn;
  String reason(AppLocale locale) =>
      locale == AppLocale.zh ? reasonZh : reasonEn;
}

class ForecastTimeNode {
  const ForecastTimeNode({
    required this.time,
    required this.windDirectionZh,
    required this.windDirectionEn,
    required this.windLevel,
    required this.tideZh,
    required this.tideEn,
    required this.rainChance,
    required this.fishScore,
  });

  final String time;
  final String windDirectionZh;
  final String windDirectionEn;
  final int windLevel;
  final String tideZh;
  final String tideEn;
  final int rainChance;
  final int fishScore;

  String windDirection(AppLocale locale) =>
      locale == AppLocale.zh ? windDirectionZh : windDirectionEn;
  String tide(AppLocale locale) => locale == AppLocale.zh ? tideZh : tideEn;
}
