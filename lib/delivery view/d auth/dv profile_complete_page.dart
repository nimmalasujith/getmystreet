// lib/pages/uv_profile_complete_page.dart

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:getmystreet/user%20view/new%20auth/uv%20Role%20Redirect.dart';
import 'package:image_picker/image_picker.dart';

import '../models/delivery_person_model.dart';
import 'dv_document_upload_page.dart';
import 'services/uv_services.dart';
import '../../models/user_model.dart';
import '../../utilities/widgets/text_field.dart';

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/delivery_partner_service.dart';

class DVProfileCompletePage extends StatefulWidget {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final bool fromGoogle;

  const DVProfileCompletePage({
    super.key,
    required this.uid,
    required this.email,
    required this.name,
    this.photoUrl,
    this.fromGoogle = false,
  });

  @override
  State<DVProfileCompletePage> createState() => _DVProfileCompletePageState();
}

class _DVProfileCompletePageState extends State<DVProfileCompletePage> {
  final _nameCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _ageCtl = TextEditingController();

  File? _pickedImage;
  bool _loading = false;

  final _service = DeliveryPartnerService();

  @override
  void initState() {
    super.initState();
    _nameCtl.text = widget.name;
  }

  Future<void> _pickImage() async {
    final img =
    await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() => _pickedImage = File(img.path));
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameCtl.text.trim();
    final phone = _phoneCtl.text.trim();
    final ageTxt = _ageCtl.text.trim();

    if (name.isEmpty || phone.isEmpty || ageTxt.isEmpty) {
      _show("All fields are required");
      return;
    }

    final age = int.tryParse(ageTxt);
    if (age == null || age < 18) {
      _show("Age must be 18 or above");
      return;
    }

    setState(() => _loading = true);

    try {
      String? photoUrl = widget.photoUrl;

      if (_pickedImage != null) {
        photoUrl =
        await _service.uploadProfileImage(widget.uid, _pickedImage!);
      }

      final partner = DeliveryPartnerModel(
        partnerId: widget.uid,
        name: name,
        phone: phone,
        age: age,
        email: widget.email,
        profileUrl: photoUrl,
        status: DeliveryPartnerStatus.onboarding,
        documentVerification: DocumentVerificationModel(),
        faceVerification: FaceVerificationModel(), vehicleVerification: VehicleVerificationModel(),
      );

      await _service.saveBasicProfile(partner);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DVDocumentUploadPage(partner: partner),
        ),
      );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Complete Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _pickedImage != null
                    ? FileImage(_pickedImage!)
                    : (widget.photoUrl != null
                    ? NetworkImage(widget.photoUrl!)
                    : null) as ImageProvider?,
                child: _pickedImage == null && widget.photoUrl == null
                    ? const Icon(Icons.person, size: 50)
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: _phoneCtl, decoration: const InputDecoration(labelText: "Phone")),
            TextField(
              controller: _ageCtl,
              decoration: const InputDecoration(labelText: "Age"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _loading ? null : _saveProfile,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}