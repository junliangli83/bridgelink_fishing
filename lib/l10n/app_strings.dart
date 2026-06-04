import '../data/models.dart';

class AppStrings {
  const AppStrings(this.locale);

  final AppLocale locale;

  bool get isZh => locale == AppLocale.zh;

  String get appTitle => isZh ? '万桥钓鱼' : 'bridgelink fishing';
  String get mapHint =>
      isZh ? '点击钓点查看天气、风向和潮汐' : 'Tap a spot for weather, wind, and tide';
  String get language => isZh ? '语言' : 'Language';
  String get chinese => '中文';
  String get english => 'English';
  String get vip => isZh ? 'VIP' : 'VIP';
  String get trial => isZh ? '免费试用 7 天' : 'Start 7-day free trial';
  String get weather => isZh ? '天气' : 'Weather';
  String get loadingConditions => isZh ? '正在获取天气' : 'Loading conditions';
  String get loadingConditionsDetail =>
      isZh ? '正在根据钓点坐标更新实时天气。' : 'Updating live weather for this spot.';
  String get conditionsUnavailable =>
      isZh ? '天气暂不可用' : 'Conditions unavailable';
  String get conditionsUnavailableDetail => isZh
      ? '实时天气请求失败，请稍后重试。'
      : 'Live weather could not be loaded. Try again shortly.';
  String get retry => isZh ? '重试' : 'Retry';
  String get locateMe => isZh ? '定位到我' : 'Locate me';
  String get locating => isZh ? '定位中' : 'Locating';
  String get locationServicesDisabled =>
      isZh ? '请先开启系统定位服务。' : 'Turn on location services first.';
  String get locationPermissionDenied => isZh
      ? '需要定位权限才能显示当前位置。'
      : 'Location permission is needed to show your position.';
  String get locationPermissionDeniedForever => isZh
      ? '定位权限已关闭，请在系统设置中开启。'
      : 'Location permission is blocked. Enable it in system settings.';
  String get locationUnavailableDetail => isZh
      ? '暂时无法获取当前位置，请稍后重试。'
      : 'Your location could not be loaded. Try again shortly.';
  String get temperature => isZh ? '温度' : 'Temperature';
  String get windDirection => isZh ? '风向' : 'Wind';
  String get windLevel => isZh ? '风力' : 'Wind level';
  String get pressure => isZh ? '气压' : 'Pressure';
  String get rainChance => isZh ? '降雨概率' : 'Rain chance';
  String get tide => isZh ? '潮汐 / 水文' : 'Tide / hydrology';
  String get tideHeight => isZh ? '潮位 / 水位' : 'Tide / water level';
  String get nextChange => isZh ? '下一变化' : 'Next change';
  String get flow => isZh ? '水流' : 'Flow';
  String get fishForecast => isZh ? '鱼情预测' : 'Fish forecast';
  String get vipLocked =>
      isZh ? 'VIP 可调阅此钓点鱼情' : 'VIP unlocks this spot forecast';
  String get unlockForecast => isZh ? '调阅鱼情' : 'View forecast';
  String get forecastScore => isZh ? '鱼情指数' : 'Fish index';
  String get bestTime => isZh ? '最佳时间' : 'Best time';
  String get recommendedSpecies => isZh ? '推荐鱼种' : 'Species';
  String get reason => isZh ? '推断原因' : 'Reasoning';
  String get trend => isZh ? '逐时鱼情' : 'Hourly forecast';
  String get settings => isZh ? '设置' : 'Settings';
  String get login => isZh ? '登录' : 'Login';
  String get loginShell => isZh
      ? '登录入口预留：微信、Apple、Google、邮箱'
      : 'Login placeholder: WeChat, Apple, Google, email';
  String get premiumShell => isZh
      ? '开启 VIP 后可查看鱼情、最佳时间、推荐鱼种和推断原因。'
      : 'VIP unlocks fish condition, best windows, species, and reasoning.';
  String get markerOnly =>
      isZh ? '地图只显示钓点标记' : 'Map shows fishing spot markers only';
}
