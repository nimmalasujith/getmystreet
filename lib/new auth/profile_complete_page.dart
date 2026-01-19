// lib/pages/uv profile_complete_page.dart
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:getmystreet/utilities/widgets/text_field.dart';
import 'package:image_picker/image_picker.dart';

import '../shop view/model/owner_model.dart';
import '../shop view/services/owner_service.dart';
import 'so Role Redirect.dart';

// lib/shop_view/pages/so_profile_complete_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class SOProfileCompletePage extends StatefulWidget {
  final bool newUser;
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final bool fromGoogle;
  final String? prefilledPhone;
  final bool phoneEditable;

  const SOProfileCompletePage({
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.fromGoogle,
    this.prefilledPhone,
    this.phoneEditable = true,
    this.newUser = false,
    super.key,
  });

  @override
  State<SOProfileCompletePage> createState() => _SOProfileCompletePageState();
}

class _SOProfileCompletePageState extends State<SOProfileCompletePage> {
  final _nameCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _whatsappCtl = TextEditingController();
  final _gstCtl = TextEditingController();
  final _aboutCtl = TextEditingController();
  final _ageCtl = TextEditingController();

  final _passCtl = TextEditingController();
  final _confirmCtl = TextEditingController();

  File? _pickedImage;
  bool _loading = false;
  bool _showPasswordError = false;

  @override
  void initState() {
    super.initState();
    _nameCtl.text = widget.name;
    if (widget.prefilledPhone != null) {
      _phoneCtl.text = widget.prefilledPhone!;
    }
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _phoneCtl.dispose();
    _whatsappCtl.dispose();
    _gstCtl.dispose();
    _aboutCtl.dispose();
    _ageCtl.dispose();
    _passCtl.dispose();
    _confirmCtl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);

    if (img != null) {
      setState(() => _pickedImage = File(img.path));
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameCtl.text.trim();
    final phone = _phoneCtl.text.trim();
    final whatsapp = _whatsappCtl.text.trim();
    final gst = _gstCtl.text.trim();
    final about = _aboutCtl.text.trim();
    final ageTxt = _ageCtl.text.trim();

    if (name.isEmpty || phone.isEmpty || ageTxt.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Name, phone & age required")));
      return;
    }

    final age = int.tryParse(ageTxt);
    if (age == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Invalid age")));
      return;
    }

    // -------------------------
    // NEW USER — Create Email/Password Account
    // -------------------------
    if (widget.newUser) {
      final pass = _passCtl.text.trim();
      final confirm = _confirmCtl.text.trim();

      if (pass != confirm) {
        setState(() => _showPasswordError = true);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Passwords do not match")));
        return;
      }
      if (pass.length < 6) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Minimum 6 characters required")));
        return;
      }

      setState(() => _loading = true);

      try {
        UserCredential cred = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: widget.email, password: pass);

        final newUid = cred.user!.uid;

        String? finalPhotoUrl = widget.photoUrl;

        if (_pickedImage != null) {
          final ref = FirebaseStorage.instance
              .ref()
              .child("owner_profiles")
              .child("$newUid-${DateTime.now().millisecondsSinceEpoch}.jpg");
          await ref.putFile(_pickedImage!);
          finalPhotoUrl = await ref.getDownloadURL();
        }

        final now = DateTime.now().millisecondsSinceEpoch;

        final owner = OwnerModel(
          ownerId: newUid,
          name: name,
          phone: phone,
          whatsapp: whatsapp,
          email: widget.email,
          profileUrl: finalPhotoUrl,
          about: about,
          gstNumber: gst,
          isVerified: false,
          createdAt: now,
          updatedAt: now,
        );

        await SOService().saveOwner(owner);

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ShopOwnerRoleRedirectPage(
              provider: "email",
              prefillData: {}, mode: '',
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed: $e")));
      } finally {
        setState(() => _loading = false);
      }

      return;
    }

    // -------------------------
    // EXISTING USER — Update Data
    // -------------------------
    setState(() => _loading = true);

    try {
      String? finalPhotoUrl = widget.photoUrl;

      if (_pickedImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child("owner_profiles")
            .child("${widget.uid}-${DateTime.now().millisecondsSinceEpoch}.jpg");
        await ref.putFile(_pickedImage!);
        finalPhotoUrl = await ref.getDownloadURL();
      }

      final now = DateTime.now().millisecondsSinceEpoch;

      final owner = OwnerModel(
        ownerId: widget.uid,
        name: name,
        phone: phone,
        whatsapp: whatsapp,
        email: widget.email,
        profileUrl: finalPhotoUrl,
        about: about,
        gstNumber: gst,
        isVerified: false,
        createdAt: 0,
        updatedAt: now,
      );

      await SOService().saveOwner(owner);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ShopOwnerRoleRedirectPage(
            provider: "update",
            prefillData: {}, mode: '',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: $e")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _pickedImage != null
        ? Image.file(_pickedImage!, height: 100, width: 100)
        : (widget.photoUrl != null
        ? Image.network(widget.photoUrl!, height: 100, width: 100)
        : const Icon(Icons.person, size: 100));

    return Scaffold(
      appBar: AppBar(title: const Text("Complete Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          preview,
          TextButton(onPressed: _pickImage, child: const Text("Pick Photo")),

          TextFieldWidget(controller: _nameCtl, hintText: "Name"),
          TextFieldWidget(controller: _phoneCtl, hintText: "Phone", isEnabled: widget.phoneEditable),
          TextFieldWidget(controller: _whatsappCtl, hintText: "WhatsApp"),
          TextFieldWidget(controller: _gstCtl, hintText: "GST Number"),
          TextFieldWidget(controller: _aboutCtl, hintText: "About (optional)"),
          TextFieldWidget(controller: _ageCtl, hintText: "Age", keyboardType: TextInputType.number),

          if (widget.newUser) ...[
            const SizedBox(height: 20),
            TextFieldWidget(
              controller: _passCtl,
              hintText: "Password",
              obscureText: true,
            ),
            TextFieldWidget(
              controller: _confirmCtl,
              hintText: "Confirm Password",
              obscureText: true,
            ),
          ],

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _loading ? null : _saveProfile,
            child: _loading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Save"),
          ),
        ]),
      ),
    );
  }
}