// lib/pages/create_shop_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:getmystreet/shop%20view/pages/map_picker.dart';
import 'package:getmystreet/shop%20view/services/firestore_service.dart';
import 'package:getmystreet/shop%20view/services/owner_service.dart';
import 'package:getmystreet/shop%20view/shop%20CRUD/data/categories.dart';
import 'package:getmystreet/shop%20view/widgets/category_selector.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../model/shop address model.dart';
import '../model/shop model.dart';


class CreateShopPage extends StatefulWidget {
  final ShopModel? editShop;
  const CreateShopPage({Key? key, this.editShop}) : super(key: key);

  @override
  State<CreateShopPage> createState() => _CreateShopPageState();
}

class _CreateShopPageState extends State<CreateShopPage> {
  final _nameCtl = TextEditingController();
  final _whatsappCtl = TextEditingController();
  final _descriptionCtl = TextEditingController();
  final _deliveryFeeCtl = TextEditingController();
  final _minOrderCtl = TextEditingController();

  ShopAddressModel? _pickedAddress;
  String? _selectedCategory;
  CategoryType _selectedType = CategoryType.shop;

  final FirestoreService _fs = FirestoreService();
  final SOService _ownerService = SOService();

  GoogleMapController? _mapController;
  BitmapDescriptor? meIcon;
  LatLng? selectedLatLng;
  String locationInfo = "Tap to pick location";

  String? _shopId;
  bool _saving = false;
  String? _ownerPhone;
  String? _ownerEmail;
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();

    if (widget.editShop != null) {
      final s = widget.editShop!;
      _nameCtl.text = s.name;
      _whatsappCtl.text = s.whatsapp ?? "";
      _descriptionCtl.text = s.description ?? "";
      _deliveryFeeCtl.text = s.deliveryFee?.toString() ?? "";
      _minOrderCtl.text = s.minOrderValue?.toString() ?? "";

      selectedLatLng = s.address.location ?? const LatLng(17.3850, 78.4867);

      _pickedAddress = s.address;
      locationInfo = s.address.fullAddress;
      _selectedCategory = s.categoryId;

      _shopId = s.shopId;
    } else {
      _shopId = const Uuid().v4();
      selectedLatLng = const LatLng(17.3850, 78.4867);
    }

    _loadOwner();
    _loadMarkerIcon();
  }

  Future<void> _loadMarkerIcon() async {
    meIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      "assets/marker.png",
    );
    setState(() {});
  }

  Future<void> _updateLocationFromLatLng(LatLng pos) async {
    selectedLatLng = pos;
    setState(() {});

    List<Placemark> marks =
    await placemarkFromCoordinates(pos.latitude, pos.longitude);
    Placemark p = marks.first;

    locationInfo =
    "${p.street}, ${p.subLocality}, ${p.locality}, ${p.administrativeArea}, ${p.country}, ${p.postalCode}";

    _pickedAddress = ShopAddressModel(
      line1: p.street ?? "",
      area: p.subLocality ?? "",
      city: p.locality ?? "",
      district: p.subAdministrativeArea,
      state: p.administrativeArea ?? "",
      country: p.country ?? "",
      pincode: p.postalCode ?? "",
      location: pos,
      geoPoint: GeoPoint(pos.latitude, pos.longitude),
      geoHash: null,
    );

    setState(() {});
  }

  Future<void> _loadOwner() async {
    if (_uid.isEmpty) return;
    try {
      final owner = await _ownerService.getOwner(_uid);
      if (owner != null) {
        setState(() {
          _ownerPhone = owner.phone;
          _ownerEmail = owner.email;
        });
      }
    } catch (_) {}
  }



  Future<void> _save() async {
    final name = _nameCtl.text.trim();

    if (name.isEmpty || _pickedAddress == null || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide name, category and location')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      final shop = ShopModel(
        shopId: _shopId!,
        ownerId: _uid,
        name: name,
        categoryId: _selectedCategory!,
        address: _pickedAddress!,
        phone: _ownerPhone,
        whatsapp: _whatsappCtl.text.trim().isEmpty
            ? null
            : _whatsappCtl.text.trim(),
        email: _ownerEmail,
        description: _descriptionCtl.text.trim().isEmpty
            ? null
            : _descriptionCtl.text.trim(),
        images: [],
        rating: 0.0,
        ratingCount: 0,
        homeDelivery: true,
        deliveryFee:
        double.tryParse(_deliveryFeeCtl.text.trim()) ?? 0.0,
        minOrderValue:
        double.tryParse(_minOrderCtl.text.trim()) ?? 0.0,
        timings: {},
        isOpen: true,
        extraFields: {},
        isVerified: false,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      if (widget.editShop == null) {
        await _fs.createShop(shop: shop, address: _pickedAddress!);
        await _fs.appendShopToOwner(ownerId: _uid, shop: shop);
      } else {
        await _fs.updateShop(shop: shop, address: _pickedAddress!);
        await _fs.appendShopToOwner(ownerId: _uid, shop: shop);
      }

      Navigator.pop(context, true);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Shop saved')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _whatsappCtl.dispose();
    _descriptionCtl.dispose();
    _deliveryFeeCtl.dispose();
    _minOrderCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editShop == null ? "Create Shop" : "Edit Shop"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// ---------------------------
            ///  MAP SECTION
            /// ---------------------------
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: GoogleMap(
                      key: ValueKey(selectedLatLng),
                      initialCameraPosition: CameraPosition(
                        target: selectedLatLng!,
                        zoom: 15,
                      ),
                      markers: {
                        Marker(
                          markerId: const MarkerId("me"),
                          position: selectedLatLng!,
                          icon: meIcon ??
                              BitmapDescriptor.defaultMarkerWithHue(
                                  BitmapDescriptor.hueAzure),
                        )
                      },
                      onMapCreated: (c) => _mapController = c,
                      zoomControlsEnabled: false,
                      myLocationButtonEnabled: false,
                      onTap: (_) async {
                        final picked = await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ManualLocationPicker(initial: selectedLatLng!,)),
                        );
                        if (picked != null) _updateLocationFromLatLng(picked);
                      },
                    ),
                  ),
                ),

                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    onTap: () async {
                      final picked = await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ManualLocationPicker(initial: selectedLatLng!,)),
                      );
                      if (picked != null) _updateLocationFromLatLng(picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 3, horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(35),
                        color: Colors.white,
                      ),
                      child: const Text(
                        "Change Manually",
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Text("📍 $locationInfo"),

            const SizedBox(height: 20),

            /// ---------------------------
            ///  INPUT FIELDS
            /// ---------------------------
            TextField(
                controller: _nameCtl,
                decoration: const InputDecoration(labelText: "Shop Name")),

            const SizedBox(height: 12),

            CategorySelector(
              initialType: _selectedType,
              initialCategory: _selectedCategory,
              onChanged: (t, c) {
                setState(() {
                  _selectedType = t;
                  _selectedCategory =
                  c.isEmpty ? null : c;
                });
              },
            ),

            ListTile(
              title: const Text("Owner Phone"),
              subtitle: Text(_ownerPhone ?? "Not available"),
            ),

            ListTile(
              title: const Text("Owner Email"),
              subtitle: Text(_ownerEmail ?? "Not available"),
            ),

            TextField(
                controller: _whatsappCtl,
                decoration: const InputDecoration(labelText: "WhatsApp")),

            const SizedBox(height: 12),

            TextField(
                controller: _descriptionCtl,
                decoration: const InputDecoration(labelText: "Description")),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _deliveryFeeCtl,
                    decoration:
                    const InputDecoration(labelText: "Delivery fee ₹"),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _minOrderCtl,
                    decoration:
                    const InputDecoration(labelText: "Min order ₹"),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _saving
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _save,
              child: Text(
                  widget.editShop == null ? "Create" : "Update"),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}