import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:maps_otello/src/helper/location.dart';
import 'package:maps_otello/src/models/coordinate.dart';
import 'package:maps_otello/src/models/user_marker.dart';
import 'package:maps_otello/src/socket/socket_service.dart';
import 'package:maps_otello/src/widgets/coordinate_form.dart';
import 'package:maps_otello/src/widgets/list_marker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with TickerProviderStateMixin {
  double latitude = -6.200000;
  double longitude = 106.816666;

  bool showForm = false;

  List<AnimatedMarker> markerList = <AnimatedMarker>[];
  final Map<String, UserMarker> userMarkers = {};

  final LocationHelper currentLocation = LocationHelper();

  final SocketService socketService = SocketService();

  late final AnimatedMapController _animatedMapController;

  late final Stream<LocationMarkerPosition?> _positionStream;
  late final Stream<LocationMarkerHeading?> _headingStream;

  @override
  void initState() {
    super.initState();
    _animatedMapController = AnimatedMapController(vsync: this);
    const factory = LocationMarkerDataStreamFactory();
    _positionStream = factory
        .fromGeolocatorPositionStream()
        .asBroadcastStream();
    _headingStream = factory
        .fromRotationSensorHeadingStream()
        .asBroadcastStream();
    socketService.connectSocket();
    socketService.getOtherLocation(userMarkers);
    currentLocation.getUserLocation();
    socketService.setOnLocationReceivedListener((id, coordinate) {
      setState(() {
        userMarkers[id] = UserMarker(
          socketId: id,
          marker: AnimatedMarker(
            point: coordinate,
            builder: (_, animation) {
              final size = 50.0 * animation.value;
              return Icon(Icons.location_on, size: size);
            },
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _animatedMapController.dispose();
    super.dispose();
  }

  void _updateCoordinate(Coordinate coordinate) async {
    latitude = coordinate.latitude;
    longitude = coordinate.longitude;

    setState(() {
      markerList.add(
        AnimatedMarker(
          point: LatLng(latitude, longitude),
          builder: (_, animation) {
            final size = 50.0 * animation.value;
            return Icon(Icons.location_on, size: size);
          },
        ),
      );
    });

    _animatedMapController.animateTo(
      dest: LatLng(latitude, longitude),
      zoom: 15.0,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      rotation: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _animatedMapController.mapController,
            options: MapOptions(
              initialCenter: LatLng(latitude, longitude),
              initialZoom: 5,
              minZoom: 3,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app',
              ),
              AnimatedMarkerLayer(
                markers: userMarkers.values.map((u) => u.marker).toList(),
              ),
              CurrentLocationLayer(
                positionStream: _positionStream,
                headingStream: _headingStream,
                alignPositionOnUpdate: AlignOnUpdate.always,
                alignDirectionOnUpdate: AlignOnUpdate.always,
              ),
            ],
          ),
          ListMarker(
            markerList: markerList,
            animatedMapController: _animatedMapController,
          ),
          if (showForm)
            Positioned(
              bottom: 120,
              child: CoordinateForm(onCoordinateChanged: _updateCoordinate),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromRGBO(82, 170, 94, 1.0),
        onPressed: () {
          setState(() {
            showForm = !showForm;
          });
        },
        child: Icon(
          showForm ? Icons.close : Icons.add,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
