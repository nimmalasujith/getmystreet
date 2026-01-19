import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ManualLocationPicker extends StatefulWidget {
  final LatLng initial;

  const ManualLocationPicker({Key? key, required this.initial})
      : super(key: key);

  @override
  State<ManualLocationPicker> createState() => _ManualLocationPickerState();
}

class _ManualLocationPickerState extends State<ManualLocationPicker> {
  late LatLng selected;

  @override
  void initState() {
    super.initState();
    selected = widget.initial; // 🔥 Use the passed initial value
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pick Location")),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: selected,
          zoom: 14,
        ),
        onTap: (pos) => setState(() => selected = pos),
        markers: {
          Marker(
            markerId: const MarkerId("selected"),
            position: selected,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure,
            ),
          ),
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: const Text("Select"),
        onPressed: () => Navigator.pop(context, selected),
      ),
    );
  }
}