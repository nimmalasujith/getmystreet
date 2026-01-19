import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../models/address_model.dart';
import '../../services/location_service.dart';
import '../../services/user_service.dart';

class MapAddressPicker extends StatefulWidget {
  final bool useCurrentLocation;
  final AddressModel? editAddress;

  const MapAddressPicker({super.key, required this.useCurrentLocation, this.editAddress});

  @override
  State<MapAddressPicker> createState() => _MapAddressPickerState();
}

class _MapAddressPickerState extends State<MapAddressPicker> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng? _selected;
  String _area = '';
  String _fullAddr = '';
  bool _confirmPressed = false;
  bool _loading = true;

  final _saveAs = TextEditingController();
  final _flat = TextEditingController();
  final _road = TextEditingController();
  bool _makeDefault = false;

  final _locService = LocationService();

  @override
  void initState() {
    super.initState();
    _init();
    if (widget.editAddress != null) {
      final e = widget.editAddress!;
      _saveAs.text = e.label;
      _flat.text = e.line1;
      if (e.line2 != null) _road.text = e.line2!;
      _makeDefault = e.isDefault;
      _selected = e.location;
      _updateAddress(_selected!);
    }
  }

  Future<void> _init() async {
    try {
      if (widget.useCurrentLocation) {
        final pos = await _locService.getCurrentPosition();
        _selected = LatLng(pos.latitude, pos.longitude);
      } else {
        // fallback or default to a city
        _selected = const LatLng(16.5439, 81.5230);
      }
      await _updateAddress(_selected!);
    } catch (e) {
      _selected = const LatLng(16.5439, 81.5230);
      await _updateAddress(_selected!);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateAddress(LatLng pos) async {
    final r = await _locService.reverseGeocode(pos.latitude, pos.longitude);
    if (r != null) {
      setState(() {
        _area = r['locality'] ?? r['subLocality'] ?? '';
        _fullAddr = '${r['street'] ?? ''}, ${r['locality'] ?? ''}, ${r['administrativeArea'] ?? ''}, ${r['country'] ?? ''}';
      });
    }
  }

  void _onConfirm() {
    setState(() => _confirmPressed = true);
  }
  Future<void> moveMapToSearchedPlace(String query) async {
    if (query.trim().isEmpty) return;

    try {
      final locations = await locationFromAddress(query);
      if (locations.isEmpty) return;

      final loc = locations.first;
      final target = LatLng(loc.latitude, loc.longitude);

      final controller = await _controller.future;

      // Move map
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: 15, // city / area level
          ),
        ),
      );

      // Update selected position & address
      _selected = target;
      await _updateAddress(target);

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Search move error: $e");
    }
  }
  Future<void> _save() async {
    if (_selected == null) return;
    final newAddress = await UserService().createAddressFromLatLng(
      lat: _selected!.latitude,
      lng: _selected!.longitude,
      saveAs: _saveAs.text.isNotEmpty ? _saveAs.text : null,
      makeDefault: _makeDefault,
    );

    // fill flat and road into line1/line2 if user provided
    final updated = newAddress.copyWith(
      line1: _flat.text.isNotEmpty ? _flat.text : newAddress.line1,
      line2: _road.text.isNotEmpty ? _road.text : newAddress.line2,
      isDefault: _makeDefault,
    );

    Navigator.pop(context, updated);
  }



  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _selected!, zoom: 17),
            onMapCreated: (c) => _controller.complete(c),
            onCameraMove: (pos) {
              if (!_confirmPressed) _selected = pos.target;
            },
            onCameraIdle: () async {
              if (_selected != null && !_confirmPressed) {
                await _updateAddress(_selected!);
              }
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),
          if (!_confirmPressed)
            const Center(child: Icon(Icons.location_pin, color: Colors.red, size: 48)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      padding:  EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(50), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
                      child: TextField(
                        decoration: const InputDecoration(border: InputBorder.none, hintText: 'Search area or address'),
                        onSubmitted: (value) => moveMapToSearchedPlace(value),                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              crossFadeState: _confirmPressed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: _confirmSection(),
              secondChild: _detailsSection(),
            ),
          )
        ],
      ),
    );
  }

  Widget _confirmSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(_area, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 6),
        Text(_fullAddr, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: _onConfirm, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: const Size.fromHeight(48)), child: const Text('Confirm & proceed')),
      ]),
    );
  }

  Widget _detailsSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_area, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Text(_fullAddr, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 10),
          TextField(controller: _flat, decoration: const InputDecoration(labelText: 'House / Flat / Block No.')),
          TextField(controller: _road, decoration: const InputDecoration(labelText: 'Apartment / Road / Area (Recommended)')),
          Row(children: [Checkbox(value: _makeDefault, onChanged: (v) => setState(() => _makeDefault = v ?? false)), const Text('Make this as default')]),
          TextField(controller: _saveAs, decoration: const InputDecoration(labelText: 'Save as (Home/Work/PG)')),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _save, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: const Size.fromHeight(48)), child: const Text('Save Address')),
        ]),
      ),
    );
  }
}