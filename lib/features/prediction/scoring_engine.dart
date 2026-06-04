import '../../data/models.dart';

class FishingScoringEngine {
  const FishingScoringEngine();

  FishForecast buildForecast(
    Spot spot,
    ObservationSnapshot observation,
    TideSnapshot tide,
  ) {
    final windScore = (30 - observation.windLevel * 4).clamp(6, 24);
    final pressureScore =
        observation.pressureHpa >= 1014 && observation.pressureHpa <= 1022
        ? 22
        : 12;
    final tideScore = _tideScore(tide);
    final rainScore = observation.rainChance < 30
        ? 16
        : observation.rainChance < 55
        ? 10
        : 5;
    final temperatureScore =
        observation.temperatureC >= 18 && observation.temperatureC <= 28
        ? 16
        : 9;
    final score =
        (windScore + pressureScore + tideScore + rainScore + temperatureScore)
            .clamp(0, 100)
            .toInt();

    final trend = _trend(score);

    return FishForecast(
      score: score,
      statusZh: _statusZh(score),
      statusEn: _statusEn(score),
      bestWindows: _bestWindows(tide),
      speciesZh: _speciesZh(spot.id),
      speciesEn: _speciesEn(spot.id),
      reasonZh: _reasonZh(score, observation, tide),
      reasonEn: _reasonEn(score, observation, tide),
      trend: trend,
      timeline: _timeline(trend, observation, tide),
    );
  }

  int _tideScore(TideSnapshot tide) {
    final text = '${tide.stateZh}${tide.flowZh}';
    if (text.contains('涨潮') || text.contains('增强') || text.contains('适中')) {
      return 22;
    }
    if (text.contains('正常') || text.contains('缓流')) return 16;
    if (text.contains('风浪')) return 8;
    return 13;
  }

  String _statusZh(int score) {
    if (score >= 80) return '非常适合';
    if (score >= 65) return '较好';
    if (score >= 50) return '一般';
    return '不建议';
  }

  String _statusEn(int score) {
    if (score >= 80) return 'Excellent';
    if (score >= 65) return 'Good';
    if (score >= 50) return 'Fair';
    return 'Poor';
  }

  List<String> _bestWindows(TideSnapshot tide) {
    if (tide.stateZh.contains('涨潮')) {
      return const ['17:30 - 20:00', '05:40 - 08:10'];
    }
    if (tide.stateZh.contains('落潮')) {
      return const ['06:10 - 08:40', '18:20 - 19:40'];
    }
    return const ['06:00 - 09:00', '16:30 - 18:30'];
  }

  List<String> _speciesZh(String spotId) {
    if (spotId.contains('pier') || spotId.contains('harbor')) {
      return const ['海鲈', '黑鲷', '黄鳍鲷'];
    }
    if (spotId.contains('reservoir')) return const ['鲫鱼', '鲤鱼', '草鱼'];
    return const ['翘嘴', '鲈鱼', '鲤鱼'];
  }

  List<String> _speciesEn(String spotId) {
    if (spotId.contains('pier') || spotId.contains('harbor')) {
      return const ['Sea bass', 'Black porgy', 'Seabream'];
    }
    if (spotId.contains('reservoir')) {
      return const ['Crucian carp', 'Common carp', 'Grass carp'];
    }
    return const ['Culter', 'Bass', 'Common carp'];
  }

  String _reasonZh(
    int score,
    ObservationSnapshot observation,
    TideSnapshot tide,
  ) {
    if (score >= 65) {
      return '${tide.stateZh}，${tide.flowZh}，${observation.windDirectionZh}${observation.windLevel}级，气压${observation.pressureHpa}hPa，适合调阅该钓点的出钓窗口。';
    }
    return '当前${observation.windDirectionZh}${observation.windLevel}级，${tide.flowZh}，气压${observation.pressureHpa}hPa，鱼口可能不稳定，建议谨慎安排。';
  }

  String _reasonEn(
    int score,
    ObservationSnapshot observation,
    TideSnapshot tide,
  ) {
    if (score >= 65) {
      return '${tide.stateEn}, ${tide.flowEn}, ${observation.windDirectionEn} level ${observation.windLevel}, and ${observation.pressureHpa} hPa pressure support a usable fishing window.';
    }
    return '${observation.windDirectionEn} level ${observation.windLevel}, ${tide.flowEn}, and ${observation.pressureHpa} hPa pressure may make the bite unstable.';
  }

  List<int> _trend(int score) {
    final first = (score - 10).clamp(0, 100).toInt();
    final second = (score - 4).clamp(0, 100).toInt();
    final fourth = (score + 7).clamp(0, 100).toInt();
    final fifth = (score + 2).clamp(0, 100).toInt();
    return [first, second, score, fourth, fifth];
  }

  List<ForecastTimeNode> _timeline(
    List<int> scores,
    ObservationSnapshot observation,
    TideSnapshot tide,
  ) {
    final times = _timelineTimes(tide);
    final tideZh = _timelineTideZh(tide);
    final tideEn = _timelineTideEn(tide);
    const windAdjustments = [1, 0, 0, -1, 1];
    const rainAdjustments = [-6, -2, 0, 4, 8];

    return [
      for (var i = 0; i < scores.length; i++)
        ForecastTimeNode(
          time: times[i],
          windDirectionZh: observation.windDirectionZh,
          windDirectionEn: observation.windDirectionEn,
          windLevel: (observation.windLevel + windAdjustments[i])
              .clamp(1, 8)
              .toInt(),
          tideZh: tideZh[i],
          tideEn: tideEn[i],
          rainChance: (observation.rainChance + rainAdjustments[i])
              .clamp(0, 99)
              .toInt(),
          fishScore: scores[i],
        ),
    ];
  }

  List<String> _timelineTimes(TideSnapshot tide) {
    if (tide.stateZh.contains('涨潮')) {
      return const ['05:00', '08:00', '11:00', '17:00', '20:00'];
    }
    if (tide.stateZh.contains('落潮')) {
      return const ['06:00', '09:00', '12:00', '18:00', '21:00'];
    }
    return const ['06:00', '09:00', '12:00', '16:00', '19:00'];
  }

  List<String> _timelineTideZh(TideSnapshot tide) {
    if (tide.stateZh.contains('涨潮')) {
      return const ['低位转涨', '涨潮', '涨潮', '高位缓涨', '满潮前'];
    }
    if (tide.stateZh.contains('落潮')) {
      return const ['高位转落', '落潮', '落潮', '低位缓落', '干潮前'];
    }
    return [tide.stateZh, tide.flowZh, tide.stateZh, tide.flowZh, tide.stateZh];
  }

  List<String> _timelineTideEn(TideSnapshot tide) {
    if (tide.stateZh.contains('涨潮')) {
      return const [
        'Low rising',
        'Rising tide',
        'Rising tide',
        'High rising',
        'Before high',
      ];
    }
    if (tide.stateZh.contains('落潮')) {
      return const [
        'High falling',
        'Falling tide',
        'Falling tide',
        'Low falling',
        'Before low',
      ];
    }
    return [tide.stateEn, tide.flowEn, tide.stateEn, tide.flowEn, tide.stateEn];
  }
}
