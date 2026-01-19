// lib/pages/owner_info_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/owner_model.dart';
import '../services/owner_service.dart';

class OwnerInfoPage extends StatefulWidget {
  const OwnerInfoPage({Key? key}) : super(key: key);

  @override
  State<OwnerInfoPage> createState() => _OwnerInfoPageState();
}

class _OwnerInfoPageState extends State<OwnerInfoPage> {
  final _nameCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _whatsappCtl = TextEditingController();
  final _aboutCtl = TextEditingController();
  final _gstCtl = TextEditingController();

  String? _email;
  String? _profileUrl;
  bool _loading = true;
  bool _saving = false;
  File? _pickedImage;

  final ImagePicker _picker = ImagePicker();
  final SOService _ownerService = SOService();

  @override
  void initState() {
    super.initState();
    _loadOwner();
  }

  Future<void> _loadOwner() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    _email = FirebaseAuth.instance.currentUser?.email;

    if (uid == null) return;

    final owner = await _ownerService.getOwner(uid);

    if (owner != null) {
      _nameCtl.text = owner.name ?? "";
      _phoneCtl.text = owner.phone ?? "";
      _whatsappCtl.text = owner.whatsapp ?? "";
      _aboutCtl.text = owner.about ?? "";
      _gstCtl.text = owner.gstNumber ?? "";
      _profileUrl = owner.profileUrl;
    }

    setState(() => _loading = false);
  }

  Future<void> _pickImage() async {
    final img = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 900);
    if (img != null) {
      setState(() => _pickedImage = File(img.path));
    }
  }

  Future<void> _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    if (_nameCtl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name is required")),
      );
      return;
    }

    setState(() => _saving = true);

    String? finalProfileUrl = _profileUrl;

    if (_pickedImage != null) {
      finalProfileUrl =
      await _ownerService.uploadProfileImage(uid, _pickedImage!);
    }

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final owner = OwnerModel(
      ownerId: uid,
      name: _nameCtl.text.trim(),
      phone: _phoneCtl.text.trim().isEmpty ? null : _phoneCtl.text.trim(),
      whatsapp: _whatsappCtl.text.trim().isEmpty ? null : _whatsappCtl.text.trim(),
      email: _email,
      about: _aboutCtl.text.trim().isEmpty ? null : _aboutCtl.text.trim(),
      gstNumber: _gstCtl.text.trim().isEmpty ? null : _gstCtl.text.trim(),
      profileUrl: finalProfileUrl,
      isVerified: false,
      createdAt: now,
      updatedAt: now,
    );

    await _ownerService.saveOwner(owner);

    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Owner information saved")),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final imageWidget = _pickedImage != null
        ? CircleAvatar(
      radius: 45,
      backgroundImage: FileImage(_pickedImage!),
    )
        : (_profileUrl != null
        ? CircleAvatar(radius: 45, backgroundImage: NetworkImage(_profileUrl!))
        : const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 40)));

    return Scaffold(
      appBar: AppBar(title: const Text("Owner Information")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Image
            Center(
              child: InkWell(
                onTap: _pickImage,
                child: imageWidget,
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _nameCtl,
              decoration: const InputDecoration(labelText: "Owner Name"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _phoneCtl,
              decoration: const InputDecoration(labelText: "Phone Number"),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _whatsappCtl,
              decoration: const InputDecoration(labelText: "WhatsApp Number"),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),

            _email != null
                ? TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: "Email",
                hintText: _email,
              ),
            )
                : const SizedBox(),

            const SizedBox(height: 10),


            const SizedBox(height: 10),

            TextField(
              controller: _gstCtl,
              decoration: const InputDecoration(labelText: "GST Number (Optional)"),
            ),
            const SizedBox(height: 10),


            const SizedBox(height: 10),

            TextField(
              controller: _aboutCtl,
              decoration: const InputDecoration(labelText: "About (Optional)"),
              maxLines: 3,
            ),

            const SizedBox(height: 30),

            _saving
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _save,
              child: const Text("Save Information"),
            ),
          ],
        ),
      ),
    );
  }
}