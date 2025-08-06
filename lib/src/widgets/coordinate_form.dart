import 'package:flutter/material.dart';
import 'package:maps_otello/src/models/coordinate.dart';

class CoordinateForm extends StatefulWidget {
  final Function(Coordinate) onCoordinateChanged;

  const CoordinateForm({super.key, required this.onCoordinateChanged});

  @override
  State<CoordinateForm> createState() => _CoordinateFormState();
}

class _CoordinateFormState extends State<CoordinateForm> {
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();

  void _handleSubmit() {
    final lat = double.tryParse(_latitudeController.text) ?? 0.0;
    final lon = double.tryParse(_longitudeController.text) ?? 0.0;

    widget.onCoordinateChanged(Coordinate(latitude: lat, longitude: lon));

    // _latitudeController.clear();
    // _longitudeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        height: 122,
        child: Row(
          children: [
            SizedBox(
              height: 150,
              width: MediaQuery.of(context).size.width - 120,
              child: Column(
                children: [
                  TextField(
                    controller: _latitudeController,
                    decoration: InputDecoration(
                      labelText: 'Enter latitude here',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: _longitudeController,
                    decoration: InputDecoration(
                      labelText: 'Enter longitude here',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 20),
            SizedBox(
              height: 200,
              width: 100,
              child: ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(100, 100),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.green[400],
                ),
                child: const Text('Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
