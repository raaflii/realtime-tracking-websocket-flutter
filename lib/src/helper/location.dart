import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:maps_otello/src/socket/socket_service.dart';

class LocationHelper {
  SocketService socket = SocketService();

  Future<bool> requestPermission() async {
    bool serviceEnabled;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }

  Future<void> getUserLocation() async {
    bool reqGranted = await requestPermission();
    if (!reqGranted) return;

    Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3,
      ),
    ).listen((Position position) {
      try {
        socket.sendLocation(position.latitude, position.longitude);
      } catch (err) {
        print(err);
      }
    });
  }
}
