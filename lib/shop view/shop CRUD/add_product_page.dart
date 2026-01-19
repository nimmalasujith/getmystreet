// lib/pages/add_product_page.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:getmystreet/shop%20view/services/firestore_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../model/product model.dart';
import '../model/shop address model.dart';

class AddProductPage extends StatefulWidget {
  final String shopId;
  final String shopName;
  final ShopAddressModel? locationAddress;

  // 🔥 NEW — edit product mode
  final ProductModel? existingProduct;

  const AddProductPage({
    Key? key,
    required this.shopId,
    required this.shopName,
    this.locationAddress,
    this.existingProduct,
  }) : super(key: key);

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _barcodeCtl = TextEditingController();
  final _nameCtl = TextEditingController();
  final _priceCtl = TextEditingController();
  final _unitCtl = TextEditingController();
  final _brandCtl = TextEditingController();

  XFile? _pickedImage;
  String? _apiImageUrl;
  String? _existingImageUrl;     // 🔥 For edit mode

  bool _loading = false;
  bool _showManualForm = false;

  final ImagePicker _picker = ImagePicker();
  final FirestoreService _fs = FirestoreService();

  bool get isEditMode => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();

    if (isEditMode) {
      final p = widget.existingProduct!;

      _barcodeCtl.text = p.barcode ?? "";
      _nameCtl.text = p.name;
      _priceCtl.text = p.price.toString();
      _unitCtl.text = p.unit ?? "";
      _brandCtl.text = p.brand ?? "";

      _existingImageUrl = p.imageUrl;
      _showManualForm = true; // Show fields
    }
  }

  @override
  void dispose() {
    _barcodeCtl.dispose();
    _nameCtl.dispose();
    _priceCtl.dispose();
    _unitCtl.dispose();
    _brandCtl.dispose();
    super.dispose();
  }

  // Internet API fetch...
  Future<Map<String, dynamic>?> fetchProductFromOpenFoodFacts(String barcode) async {
    try {
      final url = "https://world.openfoodfacts.org/api/v0/product/$barcode.json";
      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body);
      if ((data['status'] ?? 0) == 0) return null;

      final p = data['product'];
      return {
        'name': p['product_name'] ?? '',
        'unit': p['quantity'] ?? '',
        'image': p['image_front_small_url'] ?? ''
      };
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchProductFallback(String barcode) async {
    try {
      final url = "https://api.upcitemdb.com/prod/trial/lookup?upc=$barcode";
      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body);
      if (data['code'] != 'OK') return null;

      final item = data['items'][0];
      return {
        'name': item['title'] ?? '',
        'unit': '',
        'image': item['images']?.isNotEmpty == true ? item['images'][0] : ""
      };
    } catch (e) {
      return null;
    }
  }
  Future<void> scanBarcode() async {
    final status = await Permission.camera.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Camera permission is required')));
      return;
    }

    // Implement BarcodeScannerPage in your app and return barcode string
    final code = await Navigator.push(context, MaterialPageRoute(builder: (_) => BarcodeScannerPage()));
    if (code == null) return;
    _barcodeCtl.text = code as String;
    await fetchProductDetails();

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Implement BarcodeScannerPage to use scanning')));
  }


  Future<void> fetchProductDetails() async {
    setState(() => _loading = true);

    final code = _barcodeCtl.text.trim();
    if (code.isEmpty) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter barcode or scan it')),
      );
      return;
    }

    Map<String, dynamic>? data = await fetchProductFromOpenFoodFacts(code);
    data ??= await fetchProductFallback(code);

    setState(() {
      _loading = false;

      if (data == null || (data['name']?.toString().isEmpty ?? true)) {
        _showManualForm = true;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('No product found. Fill manually.')));
      } else {
        _nameCtl.text = data['name'] ?? '';
        _unitCtl.text = data['unit'] ?? '';
        _apiImageUrl = data['image'];
        _showManualForm = true;
      }
    });
  }

  Future<void> pickImage() async {
    final x = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 900);
    if (x != null) setState(() => _pickedImage = x);
  }

  // 🔥 SAVE PRODUCT (Add / Update)
  Future<void> saveProduct() async {
    final name = _nameCtl.text.trim();
    final price = double.tryParse(_priceCtl.text.trim()) ?? 0.0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product name required')),
      );
      return;
    }
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid price')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      String? finalImage =
      _pickedImage != null ? _pickedImage!.path : _apiImageUrl ?? _existingImageUrl;

      // ✨ EDIT PRODUCT MODE
      if (isEditMode) {
        final existing = widget.existingProduct!;
        final updated = existing.copyWith(
          name: name,
          price: price,
          brand: _brandCtl.text.trim().isEmpty ? null : _brandCtl.text.trim(),
          unit: _unitCtl.text.trim().isEmpty ? null : _unitCtl.text.trim(),
          barcode: _barcodeCtl.text.isEmpty ? null : _barcodeCtl.text,
          imageUrl: finalImage,
          updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        );

        await _fs.updateProduct(
          shopId: widget.shopId,
          product: updated,
          locationAddress: widget.locationAddress,
        );

        Navigator.pop(context, updated);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product updated')),
        );
        return;
      }

      // ✨ ADD PRODUCT MODE
      final product = await _fs.prepareAndSaveProduct(
        shopId: widget.shopId,
        name: name,
        barcode: _barcodeCtl.text.trim().isEmpty ? null : _barcodeCtl.text.trim(),
        price: price,
        unit: _unitCtl.text.trim().isEmpty ? null : _unitCtl.text.trim(),
        brand: _brandCtl.text.trim().isEmpty ? null : _brandCtl.text.trim(),
        imagePathOrUrl: finalImage,
        tags: null,
        inStock: true,
        toGlobalProductsCollection: true,
        locationAddress: widget.locationAddress,
      );

      Navigator.pop(context, product);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product saved')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  // -----------------------------------------
  // UI
  // -----------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? "Edit Product" : "Add Product - ${widget.shopName}"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _barcodeCtl, decoration: const InputDecoration(labelText: 'Barcode / UPC / EAN')),

          const SizedBox(height: 8),

          Row(children: [
            ElevatedButton.icon(
              onPressed: scanBarcode,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan'),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _loading ? null : fetchProductDetails,
              icon: const Icon(Icons.search),
              label: const Text('Lookup'),
            ),
          ]),

          const SizedBox(height: 16),

          // Show existing or API or picked image
          if (_existingImageUrl != null && _pickedImage == null && _apiImageUrl == null)
            Image.network(_existingImageUrl!, height: 120),

          if (_apiImageUrl != null)
            Image.network(_apiImageUrl!, height: 120),

          if (_pickedImage != null)
            Image.file(File(_pickedImage!.path), height: 120),

          if (_loading) const CircularProgressIndicator(),

          if (_showManualForm) ...[
            const SizedBox(height: 12),
            TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Product name')),
            const SizedBox(height: 8),
            TextField(controller: _priceCtl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price')),
            const SizedBox(height: 8),
            TextField(controller: _unitCtl, decoration: const InputDecoration(labelText: 'Unit')),
            const SizedBox(height: 8),
            TextField(controller: _brandCtl, decoration: const InputDecoration(labelText: 'Brand')),
            const SizedBox(height: 12),

            Row(children: [
              ElevatedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.photo),
                label: const Text('Pick Image'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: saveProduct,
                child: Text(isEditMode ? "Save Changes" : "Save Product"),
              ),
            ]),
          ],
        ]),
      ),
    );
  }
}

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  bool _isReturned = false; // prevent multiple pops

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Barcode')),
      body: Stack(
        children: [
          MobileScanner(
            controller: MobileScannerController(
              detectionSpeed: DetectionSpeed.normal,
              facing: CameraFacing.back,
            ),
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;

              if (_isReturned) return;
              if (barcodes.isEmpty) return;

              final value = barcodes.first.rawValue;
              if (value == null) return;

              _isReturned = true;
              Navigator.pop(context, value);
            },
          ),

          // Overlay message
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black54,
              child: const Text(
                "Point the camera at a barcode",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          )
        ],
      ),
    );
  }
}