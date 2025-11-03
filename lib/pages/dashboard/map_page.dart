import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  YandexMapController? _mapController;
  final MapObjectId _myPlacemarkId = const MapObjectId('my_location');
  List<MapObject> _mapObjects = const [];
  final MapObjectId _routePolylineId = const MapObjectId('route_polyline');
  final MapObjectId _destPlacemarkId = const MapObjectId('destination');
  List<MapObject> _routeObjects = const [];
  final MapObjectId _navigatorPlacemarkId = const MapObjectId('navigator');
  StreamSubscription<Position>? _positionSub;
  StreamSubscription<CompassEvent>? _headingSub;
  bool _followMe = true;
  Position? _lastPos;
  double? _compassDeg;

  Future<void> _ensurePermissions() async {
    final geo = GeolocatorPlatform.instance;
    bool serviceEnabled = await geo.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled';
    }

    LocationPermission permission = await geo.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await geo.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw 'Location permission denied';
    }
  }

  Future<void> _goToMyLocation() async {
    try {
      await _ensurePermissions();
      final geo = GeolocatorPlatform.instance;
      final pos = await geo.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final point = Point(latitude: pos.latitude, longitude: pos.longitude);
      final placemark = PlacemarkMapObject(
        mapId: _myPlacemarkId,
        point: point,
        icon: PlacemarkIcon.single(
          PlacemarkIconStyle(
            image: BitmapDescriptor.fromAssetImage('assets/images/current.png'),
            scale: 1,
          ),
        ),
      );
      setState(() {
        _mapObjects = [placemark];
      });
      if (_mapController != null) {
        await _mapController!.moveCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: point, zoom: 15),
          ),
          // animation: const MapAnimation(smooth: true, duration: 0.3),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _buildRouteTo(Point destination) async {
    try {
      await _ensurePermissions();
      final geo = GeolocatorPlatform.instance;
      final pos = await geo.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      // Use yandex_mapkit Driving API (no Navikit)
      final start = RequestPoint(
        point: Point(latitude: pos.latitude, longitude: pos.longitude),
        requestPointType: RequestPointType.wayPoint,
      );
      final end = RequestPoint(
        point: destination,
        requestPointType: RequestPointType.wayPoint,
      );

      final (session, resultFuture) = await YandexDriving.requestRoutes(
        points: [start, end],
        drivingOptions: const DrivingOptions(
          initialAzimuth: 0,
          routesCount: 1,
        ),
      );

      final result = await resultFuture;
      final routes = result.routes ?? [];
      if (routes.isNotEmpty) {
        final geometry = routes.first.geometry;

        final routePolyline = PolylineMapObject(
          mapId: _routePolylineId,
          polyline: geometry, // expects List<Point>
          strokeColor: Colors.blue,
          outlineColor: Colors.white,
          strokeWidth: 5,
        );
        final dest = PlacemarkMapObject(
          mapId: _destPlacemarkId,
          point: destination,
          icon: PlacemarkIcon.single(
            PlacemarkIconStyle(
              image: BitmapDescriptor.fromAssetImage('assets/images/current.png'),
              scale: 1,
            ),
          ),
        );

        setState(() {
          _routeObjects = [routePolyline, dest];
        });

        if (_mapController != null) {
          await _mapController!.moveCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: destination, zoom: 14),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Route error: no routes')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _startFollow();
  }

  void _startFollow() {
    _positionSub?.cancel();
    _positionSub = GeolocatorPlatform.instance
        .getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 2,
          ),
        )
        .listen((pos) async {
      final userPoint = Point(latitude: pos.latitude, longitude: pos.longitude);
      double heading = (pos.heading.isNaN || pos.heading.isInfinite) ? -1.0 : pos.heading;

      // Prefer compass when available (works when standing still)
      if (_compassDeg != null) {
        heading = _compassDeg!;
      }

      // If still unreliable, compute bearing from last position
      if (heading < 0 && _lastPos != null) {
        heading = _computeBearing(
          _lastPos!.latitude,
          _lastPos!.longitude,
          pos.latitude,
          pos.longitude,
        );
      }
      _lastPos = pos;

      // Update moving navigator placemark (arrow/car)
      final navigator = PlacemarkMapObject(
        mapId: _navigatorPlacemarkId,
        point: userPoint,
        direction: heading < 0 ? 0 : heading,
        icon: PlacemarkIcon.single(
          PlacemarkIconStyle(
            image: BitmapDescriptor.fromAssetImage('assets/images/current.png'),
            scale: 1.2,
          ),
        ),
      );

      setState(() {
        // replace/add navigator marker; keep route objects rendered separately
        _mapObjects = [navigator];
      });

      if (_followMe && _mapController != null) {
        await _mapController!.moveCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: userPoint, zoom: 16, azimuth: heading < 0 ? 0 : heading),
          ),
        );
      }
    });

    // Compass heading (works even when standing still)
    _headingSub?.cancel();
    _headingSub = FlutterCompass.events?.listen((event) {
      final h = event.heading;
      if (h == null) return;
      _compassDeg = h;
    });
  }

  // Bearing in degrees [0, 360)
  double _computeBearing(double lat1, double lon1, double lat2, double lon2) {
    final phi1 = lat1 * math.pi / 180.0;
    final phi2 = lat2 * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final y = math.sin(dLon) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) - math.sin(phi1) * math.cos(phi2) * math.cos(dLon);
    double brng = math.atan2(y, x) * 180.0 / math.pi;
    brng = (brng + 360.0) % 360.0;
    return brng;
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _headingSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xarita'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          YandexMap(
            onMapCreated: (controller) async {
              _mapController = controller;
            },
            onMapTap: (point) => _buildRouteTo(point),
            mapObjects: [..._mapObjects, ..._routeObjects],
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: FloatingActionButton.small(
                onPressed: () {
                  _followMe = true;
                  _goToMyLocation();
                },
                child: const Icon(Icons.navigation, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}