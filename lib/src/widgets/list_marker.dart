import 'package:flutter/material.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:latlong2/latlong.dart';

class ListMarker extends StatefulWidget {
  final List<AnimatedMarker> markerList;
  final AnimatedMapController animatedMapController;

  const ListMarker({
    super.key,
    required this.markerList,
    required this.animatedMapController,
  });

  @override
  State<ListMarker> createState() => _ListMarkerState();
}

class _ListMarkerState extends State<ListMarker> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 3,
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.markerList.length,
              itemBuilder: (context, index) {
                final marker = widget.markerList[index];
                final lat = marker.point.latitude;
                final lon = marker.point.longitude;

                return GestureDetector(
                  onTap: () {
                    widget.animatedMapController.animateTo(
                      dest: LatLng(lat, lon),
                      zoom: 15.0,
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeInOut,
                      rotation: 0,
                    );
                  },
                  child: Card(
                    margin: EdgeInsets.all(8.0),
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Column(children: [Text('$lat'), Text('$lon')]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
