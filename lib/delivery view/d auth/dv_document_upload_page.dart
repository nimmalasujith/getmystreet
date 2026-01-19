import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/delivery_person_model.dart';
import '../services/delivery_partner_service.dart';


class DVDocumentUploadPage extends StatefulWidget {
  final DeliveryPartnerModel partner;

  const DVDocumentUploadPage({super.key, required this.partner});

  @override
  State<DVDocumentUploadPage> createState() => _DVDocumentUploadPageState();
}

class _DVDocumentUploadPageState extends State<DVDocumentUploadPage> {
  final _service = DeliveryPartnerService();
  final _picker = ImagePicker();

  final List<File> _aadhaar = [];
  final List<File> _dl = [];
  final List<File> _pan = [];
  final List<File> _police = [];
  final List<File> _rc = [];
  final List<File> _insurance = [];

  final _dlReasonCtl = TextEditingController();
  bool _loading = false;

  Future<void> _pick(List<File> list) async {
    final img = await _picker.pickImage(source: ImageSource.camera);
    if (img != null) {
      setState(() => list.add(File(img.path)));
    }
  }

  Future<void> _submit() async {
    if (_aadhaar.isEmpty) {
      _show("Aadhaar is mandatory");
      return;
    }

    if (_dl.isEmpty && _dlReasonCtl.text.trim().isEmpty) {
      _show("Driving license or reason is required");
      return;
    }

    setState(() => _loading = true);

    try {
      final uid = widget.partner.partnerId;

      Future<List<String>> uploadAll(String key, List<File> files) async {
        final urls = <String>[];
        for (final f in files) {
          urls.add(await _service.uploadDoc(uid: uid, folder: key, file: f));
        }
        return urls;
      }

      final data = DocumentVerificationModel(
        uploaded: true,
        isVerified: false,
        aadhaarImages: await uploadAll("aadhaar", _aadhaar),
        drivingLicenseImages: await uploadAll("driving_license", _dl),
        dlNotAvailableReason:
        _dl.isEmpty ? _dlReasonCtl.text.trim() : null,
        panImages: await uploadAll("pan", _pan),
        policeVerificationImages:
        await uploadAll("police", _police),
        rcImages: await uploadAll("rc", _rc),
        insuranceImages: await uploadAll("insurance", _insurance),
      ).toJson();

      await _service.saveDocuments(uid: uid, data: data);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _show(e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _section(String title, List<File> list, VoidCallback onAdd) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          children: list
              .map((f) => Padding(
            padding: const EdgeInsets.all(4),
            child: Image.file(f, height: 60, width: 60),
          ))
              .toList(),
        ),
        TextButton(onPressed: onAdd, child: const Text("Add")),
        const Divider(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Documents")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _section("Aadhaar (Mandatory)", _aadhaar, () => _pick(_aadhaar)),
            _section("Driving License", _dl, () => _pick(_dl)),
            if (_dl.isEmpty)
              TextField(
                controller: _dlReasonCtl,
                decoration: const InputDecoration(
                  labelText: "Reason if DL not available",
                ),
              ),
            _section("PAN (Optional)", _pan, () => _pick(_pan)),
            _section("Police Verification (Optional)", _police,
                    () => _pick(_police)),
            _section("Vehicle RC (Optional)", _rc, () => _pick(_rc)),
            _section("Insurance (Optional)", _insurance,
                    () => _pick(_insurance)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Submit for Verification"),
            ),
          ],
        ),
      ),
    );
  }
}