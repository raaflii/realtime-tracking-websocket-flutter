import 'package:flutter/material.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:latlong2/latlong.dart';
import 'package:maps_otello/src/models/user_marker.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  IO.Socket socket = IO.io('http://10.0.2.2:3000', <String, dynamic>{
    'transports': ['websocket'],
    'autoConnect': false,
  });

  void connectSocket() {
    try {
      socket.connect();
    } catch (err) {
      print(err);
    }
  }

  void sendLocation(latitude, longitude) {
    try {
      socket.emit("location", {
        'id': socket.id,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().toString(),
      });
    } catch (err) {
      print(err);
    }
  }

  Function(String socketId, LatLng coordinate)? _onLocationReceived;

  void setOnLocationReceivedListener(Function(String, LatLng) listener) {
    _onLocationReceived = listener;
  }

  void getOtherLocation(Map<String, UserMarker> userMarkers) {
    try {
      socket.on("location", (coordinate) {
        final position = LatLng(
          coordinate['coordinate']['latitude'],
          coordinate['coordinate']['longitude'],
        );

        _onLocationReceived?.call(coordinate['coordinate']['id'], position);
      });
    } catch (err) {
      print(err);
    }
  }
}
