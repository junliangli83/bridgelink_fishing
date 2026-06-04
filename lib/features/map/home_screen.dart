import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../core/state/app_state.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../features/map/location_service.dart';
import '../../l10n/app_strings.dart';
import 'metric_tile.dart';

const _domesticTileUrlTemplate =
    'https://webrd0{s}.is.autonavi.com/appmaptile?lang=zh_cn&size=1&scale=1&style=8&x={x}&y={y}&z={z}';
const _domesticTileSubdomains = ['1', '2', '3', '4'];
const _domesticMapA = 6378245.0;
const _domesticMapEe = 0.00669342162296594323;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final strings = AppStrings(locale);
    final selectedSpot = ref.watch(selectedSpotProvider);
    final briefing = ref.watch(briefingProvider);
    final isVip = ref.watch(vipProvider);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _FishingMap(selectedSpot: selectedSpot, locale: locale),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _TopBar(strings: strings, locale: locale),
            ),
          ),
          briefing.when(
            data: (briefing) => briefing == null
                ? const SizedBox.shrink()
                : Align(
                    alignment: Alignment.bottomCenter,
                    child: _SpotSheet(
                      briefing: briefing,
                      strings: strings,
                      locale: locale,
                      isVip: isVip,
                    ),
                  ),
            loading: () => Align(
              alignment: Alignment.bottomCenter,
              child: _BriefingStatusSheet(
                icon: Icons.sync,
                title: strings.loadingConditions,
                message: strings.loadingConditionsDetail,
              ),
            ),
            error: (error, stackTrace) => Align(
              alignment: Alignment.bottomCenter,
              child: _BriefingStatusSheet(
                icon: Icons.cloud_off,
                title: strings.conditionsUnavailable,
                message: strings.conditionsUnavailableDetail,
                actionLabel: strings.retry,
                onAction: () => ref.invalidate(briefingProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FishingMap extends ConsumerStatefulWidget {
  const _FishingMap({required this.selectedSpot, required this.locale});

  final Spot? selectedSpot;
  final AppLocale locale;

  @override
  ConsumerState<_FishingMap> createState() => _FishingMapState();
}

class _FishingMapState extends ConsumerState<_FishingMap> {
  final _mapController = MapController();
  bool _mapReady = false;
  LatLng? _pendingCenter;
  double? _pendingZoom;

  Future<void> _focusDeviceLocation() async {
    ref.read(locationEnabledProvider.notifier).state = true;
    final request = ref.read(locationFocusRequestProvider.notifier);
    request.state = request.state + 1;

    try {
      final location = await ref.read(deviceLocationProvider.future);
      if (!mounted) return;

      ref.read(selectedSpotProvider.notifier).state = _spotFromDeviceLocation(
        location,
      );
      _moveTo(
        _toDomesticMapLatLng(location.latitude, location.longitude),
        14.2,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _locationErrorMessage(AppStrings(widget.locale), error),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _moveTo(LatLng center, double zoom) {
    if (!_mapReady) {
      _pendingCenter = center;
      _pendingZoom = zoom;
      return;
    }

    _mapController.move(center, zoom);
  }

  void _onMapReady() {
    _mapReady = true;
    final pendingCenter = _pendingCenter;
    final pendingZoom = _pendingZoom;
    if (pendingCenter == null || pendingZoom == null) return;

    _pendingCenter = null;
    _pendingZoom = null;
    _mapController.move(pendingCenter, pendingZoom);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.locale);
    final locationEnabled = ref.watch(locationEnabledProvider);
    final locationAsync = locationEnabled
        ? ref.watch(deviceLocationProvider)
        : null;
    final deviceLocation = locationAsync?.when<DeviceLocation?>(
      data: (location) => location,
      loading: () => null,
      error: (error, stackTrace) => null,
    );
    final isLocating =
        locationAsync?.when<bool>(
          data: (location) => false,
          loading: () => true,
          error: (error, stackTrace) => false,
        ) ??
        false;
    final center = _toDomesticMapLatLng(
      widget.selectedSpot?.latitude ?? 24.50,
      widget.selectedSpot?.longitude ?? 118.15,
    );

    return Stack(
      children: [
        const Positioned.fill(child: _LocalWaterMap()),
        Positioned.fill(
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 11.8,
              minZoom: 8,
              maxZoom: 16,
              onMapReady: _onMapReady,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              Opacity(
                opacity: 0.72,
                child: TileLayer(
                  urlTemplate: _domesticTileUrlTemplate,
                  subdomains: _domesticTileSubdomains,
                  userAgentPackageName: 'com.example.bridgelink_fishing',
                  tileBuilder: (context, tileWidget, tile) =>
                      tile.loadError ? const SizedBox.shrink() : tileWidget,
                ),
              ),
              MarkerLayer(
                markers: [
                  for (final spot in demoSpots)
                    Marker(
                      point: _toDomesticMapLatLng(
                        spot.latitude,
                        spot.longitude,
                      ),
                      width: 92,
                      height: 92,
                      child: _SpotMarker(
                        spot: spot,
                        locale: widget.locale,
                        selected: spot.id == widget.selectedSpot?.id,
                        onTap: () =>
                            ref.read(selectedSpotProvider.notifier).state =
                                spot,
                      ),
                    ),
                  if (deviceLocation != null)
                    Marker(
                      point: _toDomesticMapLatLng(
                        deviceLocation.latitude,
                        deviceLocation.longitude,
                      ),
                      width: 58,
                      height: 58,
                      child: const _DeviceLocationMarker(),
                    ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 122,
          right: 16,
          child: _LocateButton(
            strings: strings,
            loading: isLocating,
            hasFix: deviceLocation != null,
            onPressed: _focusDeviceLocation,
          ),
        ),
      ],
    );
  }
}

String _locationErrorMessage(AppStrings strings, Object error) {
  if (error is LocationUnavailableException) {
    return switch (error.message) {
      'location-services-disabled' => strings.locationServicesDisabled,
      'location-permission-denied' => strings.locationPermissionDenied,
      'location-permission-denied-forever' =>
        strings.locationPermissionDeniedForever,
      _ => strings.locationUnavailableDetail,
    };
  }

  return strings.locationUnavailableDetail;
}

Spot _spotFromDeviceLocation(DeviceLocation location) {
  final lat = location.latitude.toStringAsFixed(5);
  final lng = location.longitude.toStringAsFixed(5);
  return Spot(
    id: 'device-location-$lat-$lng',
    nameZh: '当前位置',
    nameEn: 'Current location',
    latitude: location.latitude,
    longitude: location.longitude,
    source: 'device_location',
  );
}

LatLng _toDomesticMapLatLng(double latitude, double longitude) {
  if (!_isInChina(latitude, longitude)) return LatLng(latitude, longitude);

  final dLat = _transformLatitude(longitude - 105.0, latitude - 35.0);
  final dLng = _transformLongitude(longitude - 105.0, latitude - 35.0);
  final radLat = latitude / 180.0 * math.pi;
  final sinLat = math.sin(radLat);
  final magic = 1 - _domesticMapEe * sinLat * sinLat;
  final sqrtMagic = math.sqrt(magic);
  final convertedLat =
      latitude +
      (dLat * 180.0) /
          (((_domesticMapA * (1 - _domesticMapEe)) / (magic * sqrtMagic)) *
              math.pi);
  final convertedLng =
      longitude +
      (dLng * 180.0) /
          ((_domesticMapA / sqrtMagic * math.cos(radLat)) * math.pi);

  return LatLng(convertedLat, convertedLng);
}

bool _isInChina(double latitude, double longitude) {
  return longitude >= 72.004 &&
      longitude <= 137.8347 &&
      latitude >= 0.8293 &&
      latitude <= 55.8271;
}

double _transformLatitude(double x, double y) {
  return -100.0 +
      2.0 * x +
      3.0 * y +
      0.2 * y * y +
      0.1 * x * y +
      0.2 * math.sqrt(x.abs()) +
      (20.0 * math.sin(6.0 * x * math.pi) +
              20.0 * math.sin(2.0 * x * math.pi)) *
          2.0 /
          3.0 +
      (20.0 * math.sin(y * math.pi) + 40.0 * math.sin(y / 3.0 * math.pi)) *
          2.0 /
          3.0 +
      (160.0 * math.sin(y / 12.0 * math.pi) +
              320.0 * math.sin(y * math.pi / 30.0)) *
          2.0 /
          3.0;
}

double _transformLongitude(double x, double y) {
  return 300.0 +
      x +
      2.0 * y +
      0.1 * x * x +
      0.1 * x * y +
      0.1 * math.sqrt(x.abs()) +
      (20.0 * math.sin(6.0 * x * math.pi) +
              20.0 * math.sin(2.0 * x * math.pi)) *
          2.0 /
          3.0 +
      (20.0 * math.sin(x * math.pi) + 40.0 * math.sin(x / 3.0 * math.pi)) *
          2.0 /
          3.0 +
      (150.0 * math.sin(x / 12.0 * math.pi) +
              300.0 * math.sin(x / 30.0 * math.pi)) *
          2.0 /
          3.0;
}

class _LocalWaterMap extends StatelessWidget {
  const _LocalWaterMap();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _LocalWaterMapPainter());
  }
}

class _LocalWaterMapPainter extends CustomPainter {
  const _LocalWaterMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final water = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFCBE7E1), Color(0xFF89C7C5), Color(0xFF4E9EA6)],
      ).createShader(rect);
    canvas.drawRect(rect, water);

    final gridPaint = Paint()
      ..color = Colors.white.withAlpha(54)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 64) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += 64) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    _drawLand(
      canvas,
      Path()
        ..moveTo(0, size.height * 0.10)
        ..cubicTo(
          size.width * 0.20,
          size.height * 0.02,
          size.width * 0.35,
          size.height * 0.16,
          size.width * 0.48,
          size.height * 0.09,
        )
        ..cubicTo(
          size.width * 0.62,
          size.height * 0.02,
          size.width * 0.74,
          size.height * 0.12,
          size.width,
          size.height * 0.05,
        )
        ..lineTo(size.width, 0)
        ..lineTo(0, 0)
        ..close(),
    );

    _drawLand(
      canvas,
      Path()
        ..moveTo(0, size.height * 0.72)
        ..cubicTo(
          size.width * 0.14,
          size.height * 0.65,
          size.width * 0.27,
          size.height * 0.83,
          size.width * 0.44,
          size.height * 0.75,
        )
        ..cubicTo(
          size.width * 0.58,
          size.height * 0.68,
          size.width * 0.75,
          size.height * 0.82,
          size.width,
          size.height * 0.73,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
    );

    final channelPaint = Paint()
      ..color = Colors.white.withAlpha(112)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    final channel = Path()
      ..moveTo(size.width * 0.08, size.height * 0.42)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.30,
        size.width * 0.55,
        size.height * 0.56,
        size.width * 0.88,
        size.height * 0.36,
      );
    canvas.drawPath(channel, channelPaint);

    final bridgePaint = Paint()
      ..color = const Color(0xFFE85D3F).withAlpha(130)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.33 + i * 0.10);
      canvas.drawLine(
        Offset(size.width * 0.18, y),
        Offset(size.width * 0.78, y + size.height * 0.05),
        bridgePaint,
      );
    }

    final ripplePaint = Paint()
      ..color = Colors.white.withAlpha(76)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 0; i < 18; i++) {
      final dx = size.width * ((i * 0.19) % 1);
      final dy = size.height * (0.18 + ((i * 0.13) % 0.58));
      final width = 24 + math.sin(i) * 8;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(dx, dy), width: width, height: 10),
        math.pi * 0.08,
        math.pi * 0.84,
        false,
        ripplePaint,
      );
    }
  }

  void _drawLand(Canvas canvas, Path path) {
    canvas.drawPath(path, Paint()..color = const Color(0xFFE5DDCA));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF86A984).withAlpha(180)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(covariant _LocalWaterMapPainter oldDelegate) => false;
}

class _SpotMarker extends StatelessWidget {
  const _SpotMarker({
    required this.spot,
    required this.locale,
    required this.selected,
    required this.onTap,
  });

  final Spot spot;
  final AppLocale locale;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF0E5B5A) : const Color(0xFFE85D3F);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: selected ? 44 : 38,
            height: selected ? 44 : 38,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.phishing, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(235),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              spot.name(locale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceLocationMarker extends StatelessWidget {
  const _DeviceLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0x334C8EFF),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFF2F6FED),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.my_location, color: Colors.white, size: 15),
          ),
        ],
      ),
    );
  }
}

class _LocateButton extends StatelessWidget {
  const _LocateButton({
    required this.strings,
    required this.loading,
    required this.hasFix,
    required this.onPressed,
  });

  final AppStrings strings;
  final bool loading;
  final bool hasFix;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = hasFix ? Colors.white : const Color(0xFF143C44);
    final background = hasFix ? const Color(0xFF0E5B5A) : Colors.white;

    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          disabledBackgroundColor: Colors.white,
          foregroundColor: foreground,
          disabledForegroundColor: const Color(0xFF143C44),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: SizedBox.square(
          dimension: 20,
          child: loading
              ? const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Color(0xFF0E5B5A),
                )
              : Icon(hasFix ? Icons.my_location : Icons.near_me, size: 20),
        ),
        label: Text(
          loading ? strings.locating : strings.locateMe,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.strings, required this.locale});

  final AppStrings strings;
  final AppLocale locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVip = ref.watch(vipProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(238),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.appTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.mapHint,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(238),
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: strings.language,
                onPressed: () {
                  ref.read(localeProvider.notifier).state =
                      locale == AppLocale.zh ? AppLocale.en : AppLocale.zh;
                },
                icon: const Icon(Icons.translate),
              ),
              IconButton(
                tooltip: strings.vip,
                isSelected: isVip,
                onPressed: () => ref.read(vipProvider.notifier).state = !isVip,
                selectedIcon: const Icon(Icons.workspace_premium),
                icon: const Icon(Icons.lock_open),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BriefingStatusSheet extends StatelessWidget {
  const _BriefingStatusSheet({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8F7),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24000000),
              blurRadius: 26,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: 12),
                TextButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotSheet extends ConsumerWidget {
  const _SpotSheet({
    required this.briefing,
    required this.strings,
    required this.locale,
    required this.isVip,
  });

  final SpotBriefing briefing;
  final AppStrings strings;
  final AppLocale locale;
  final bool isVip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final observation = briefing.observation;
    final tide = briefing.tide;
    final forecast = briefing.forecast;

    return DraggableScrollableSheet(
      initialChildSize: 0.34,
      minChildSize: 0.18,
      maxChildSize: 0.82,
      builder: (context, scrollController) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFFF6F8F7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Color(0x24000000),
                blurRadius: 26,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          briefing.spot.name(locale),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          strings.markerOnly,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _ScoreBadge(
                    score: forecast.score,
                    label: forecast.status(locale),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SectionTitle(title: strings.weather, icon: Icons.cloud),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 420;
                  return GridView.count(
                    crossAxisCount: compact ? 2 : 4,
                    childAspectRatio: compact ? 1.25 : 1.35,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: [
                      MetricTile(
                        icon: Icons.thermostat,
                        label: strings.temperature,
                        value: '${observation.temperatureC} C',
                      ),
                      MetricTile(
                        icon: Icons.air,
                        label: strings.windDirection,
                        value:
                            '${observation.windDirection(locale)} ${observation.windLevel}',
                      ),
                      MetricTile(
                        icon: Icons.compress,
                        label: strings.pressure,
                        value: '${observation.pressureHpa} hPa',
                      ),
                      MetricTile(
                        icon: Icons.water_drop,
                        label: strings.rainChance,
                        value: '${observation.rainChance}%',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              _SectionTitle(title: strings.tide, icon: Icons.waves),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: MetricTile(
                      icon: Icons.stacked_line_chart,
                      label: strings.tideHeight,
                      value: '${tide.heightM.toStringAsFixed(1)} m',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricTile(
                      icon: Icons.schedule,
                      label: strings.nextChange,
                      value: tide.nextChangeTime,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricTile(
                      icon: Icons.swap_vert,
                      label: strings.flow,
                      value: tide.flow(locale),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SectionTitle(title: strings.fishForecast, icon: Icons.insights),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: isVip
                    ? _VipForecast(
                        key: const ValueKey('vip'),
                        forecast: forecast,
                        strings: strings,
                        locale: locale,
                      )
                    : _VipLock(key: const ValueKey('lock'), strings: strings),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.score, required this.label});

  final int score;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 86,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF0E5B5A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$score',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _VipLock extends ConsumerWidget {
  const _VipLock({super.key, required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lock, color: Color(0xFFE85D3F)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.vipLocked,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              strings.premiumShell,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => ref.read(vipProvider.notifier).state = true,
              icon: const Icon(Icons.workspace_premium),
              label: Text(strings.trial),
            ),
          ],
        ),
      ),
    );
  }
}

class _VipForecast extends StatelessWidget {
  const _VipForecast({
    super.key,
    required this.forecast,
    required this.strings,
    required this.locale,
  });

  final FishForecast forecast;
  final AppStrings strings;
  final AppLocale locale;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _InfoBlock(
                    label: strings.bestTime,
                    value: forecast.bestWindows.join('\n'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoBlock(
                    label: strings.recommendedSpecies,
                    value: forecast.species(locale).join(' / '),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              strings.reason,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 6),
            Text(
              forecast.reason(locale),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Text(
              strings.trend,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 8),
            _ForecastTimeline(
              forecast: forecast,
              strings: strings,
              locale: locale,
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastTimeline extends StatelessWidget {
  const _ForecastTimeline({
    required this.forecast,
    required this.strings,
    required this.locale,
  });

  final FishForecast forecast;
  final AppStrings strings;
  final AppLocale locale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 184,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: forecast.timeline.length,
        itemBuilder: (context, index) => _TimelineNode(
          node: forecast.timeline[index],
          locale: locale,
          scoreLabel: strings.forecastScore,
          isFirst: index == 0,
          isLast: index == forecast.timeline.length - 1,
        ),
      ),
    );
  }
}

const _timelineNodeWidth = 154.0;

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({
    required this.node,
    required this.locale,
    required this.scoreLabel,
    required this.isFirst,
    required this.isLast,
  });

  final ForecastTimeNode node;
  final AppLocale locale;
  final String scoreLabel;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = _scoreColor(node.fishScore);
    final lineColor = Theme.of(context).colorScheme.primary.withAlpha(60);
    return SizedBox(
      width: _timelineNodeWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            node.time,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: isFirst ? _timelineNodeWidth / 2 : 0.0,
                  right: isLast ? _timelineNodeWidth / 2 : 0.0,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: lineColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 12,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: Text(
                        '${node.fishScore}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            scoreLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.black54,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          _TimelineMetric(
            icon: Icons.air,
            text: '${node.windDirection(locale)} ${node.windLevel}',
          ),
          const SizedBox(height: 6),
          _TimelineMetric(icon: Icons.waves, text: node.tide(locale)),
          const SizedBox(height: 6),
          _TimelineMetric(icon: Icons.water_drop, text: '${node.rainChance}%'),
        ],
      ),
    );
  }

  Color _scoreColor(int score) {
    if (score >= 80) return const Color(0xFF0E5B5A);
    if (score >= 65) return const Color(0xFF357A38);
    if (score >= 50) return const Color(0xFFE0982E);
    return const Color(0xFFE85D3F);
  }
}

class _TimelineMetric extends StatelessWidget {
  const _TimelineMetric({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.black45),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFEEF5F2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
