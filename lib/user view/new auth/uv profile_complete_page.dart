// lib/pages/uv_profile_complete_page.dart

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:getmystreet/user%20view/new%20auth/uv%20Role%20Redirect.dart';
import 'package:image_picker/image_picker.dart';

import 'services/uv_services.dart';
import '../../models/user_model.dart';
import '../../utilities/widgets/text_field.dart';

class UVProfileCompletePage extends StatefulWidget {
  final bool newUser;
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final bool fromGoogle;
  final String? prefilledPhone;
  final bool phoneEditable;

  const UVProfileCompletePage({
    super.key,
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.fromGoogle,
    this.prefilledPhone,
    this.phoneEditable = true,
    this.newUser = false,
  });

  @override
  State<UVProfileCompletePage> createState() => _UVProfileCompletePageState();
}

class _UVProfileCompletePageState extends State<UVProfileCompletePage> {
  final _nameCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _ageCtl = TextEditingController();

  final _passCtl = TextEditingController();
  final _confirmCtl = TextEditingController();

  File? _pickedImage;
  bool _loading = false;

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
    _ageCtl.dispose();
    _passCtl.dispose();
    _confirmCtl.dispose();
    super.dispose();
  }

  // -------------------------
  // Pick Profile Image
  // -------------------------
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
    );
    if (img != null) {
      setState(() => _pickedImage = File(img.path));
    }
  }

  // -------------------------
  // Save Profile
  // -------------------------
  Future<void> _saveProfile() async {
    final name = _nameCtl.text.trim();
    final phone = _phoneCtl.text.trim();
    final ageTxt = _ageCtl.text.trim();

    if (name.isEmpty || phone.isEmpty || ageTxt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name, phone & age required")),
      );
      return;
    }

    if (int.tryParse(ageTxt) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid age")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      String uid = widget.uid;
      String? finalPhotoUrl = widget.photoUrl;

      // -------------------------
      // NEW USER (Email/Password)
      // -------------------------
      if (widget.newUser) {
        final pass = _passCtl.text.trim();
        final confirm = _confirmCtl.text.trim();

        if (pass != confirm) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Passwords do not match")),
          );
          setState(() => _loading = false);
          return;
        }

        if (pass.length < 6) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Minimum 6 characters required")),
          );
          setState(() => _loading = false);
          return;
        }

        final cred = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: widget.email,
          password: pass,
        );

        uid = cred.user!.uid;
      }

      // -------------------------
      // Upload Profile Image
      // -------------------------
      if (_pickedImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child("user_profiles")
            .child("$uid/profile.jpg");

        await ref.putFile(_pickedImage!);
        finalPhotoUrl = await ref.getDownloadURL();
      }

      // -------------------------
      // Save User Model
      // -------------------------
      final user = UserModel(
        uid: uid,
        name: name,
        email: widget.email,
        emailVerified: widget.fromGoogle,
        phone: phone,
        phoneVerified: false,
      );

      await UVService().saveUser(user);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => UVRoleRedirectPage(
            provider: widget.newUser ? "email" : "update",
            prefillData: const {},
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  // -------------------------
  // UI
  // -------------------------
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
        child: Column(
          children: [
            preview,
            TextButton(
              onPressed: _pickImage,
              child: const Text("Pick Photo"),
            ),

            TextFieldWidget(
              controller: _nameCtl,
              hintText: "Name",
            ),
            TextFieldWidget(
              controller: _phoneCtl,
              hintText: "Phone",
              isEnabled: widget.phoneEditable,
            ),
            TextFieldWidget(
              controller: _ageCtl,
              hintText: "Age",
              keyboardType: TextInputType.number,
            ),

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

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _loading ? null : _saveProfile,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}