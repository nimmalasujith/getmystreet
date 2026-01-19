// lib/pages/uv profile_complete_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileCompletePage extends StatefulWidget {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final bool fromGoogle;
  final String? prefilledPhone;
  final bool phoneEditable;

  const ProfileCompletePage({
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.fromGoogle,
    this.prefilledPhone,
    this.phoneEditable = true,
    super.key,
  });

  @override
  State<ProfileCompletePage> createState() => _ProfileCompletePageState();
}

class _ProfileCompletePageState extends State<ProfileCompletePage> {
  final _nameCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _ageCtl = TextEditingController();
  File? _pickedImage;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtl.text = widget.name;
    if (widget.prefilledPhone != null) _phoneCtl.text = widget.prefilledPhone!;
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _phoneCtl.dispose();
    _ageCtl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (x != null) setState(() => _pickedImage = File(x.path));
  }

  Future<void> _saveProfile() async {
    final name = _nameCtl.text.trim();
    final phone = _phoneCtl.text.trim();
    final ageTxt = _ageCtl.text.trim();
    if (name.isEmpty || phone.isEmpty || ageTxt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name, phone & age are mandatory')));
      return;
    }
    final age = int.tryParse(ageTxt);
    if (age == null || age <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid age')));
      return;
    }

    setState(() => _loading = true);
    try {
      String? photoUrl = widget.photoUrl;
      if (_pickedImage != null) {
        final ref = FirebaseStorage.instance.ref().child('user_photos').child('${widget.uid}_${DateTime.now().millisecondsSinceEpoch}');
        await ref.putFile(_pickedImage!);
        photoUrl = await ref.getDownloadURL();
      }

      final docRef = FirebaseFirestore.instance.collection('users').doc(widget.uid);
      await docRef.set({
        'userId': widget.uid,
        'email': widget.email,
        'name': name,
        'phone': phone,
        'age': age,
        'photoUrl': photoUrl,
        'emailVerified': widget.fromGoogle ? true : FieldValue.delete(),
        'phoneVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // navigate to home (clear stack)
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoPreview = _pickedImage != null ? Image.file(_pickedImage!, width: 100, height: 100, fit: BoxFit.cover) : (widget.photoUrl != null ? Image.network(widget.photoUrl!, width: 100, height: 100, fit: BoxFit.cover) : const Icon(Icons.person, size: 100));
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          photoPreview,
          TextButton(onPressed: _pickImage, child: const Text('Pick Photo (optional)')),
          TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Name')),
          TextField(controller: _phoneCtl, decoration: const InputDecoration(labelText: 'Phone'), keyboardType: TextInputType.phone, enabled: widget.phoneEditable),
          TextField(controller: _ageCtl, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loading ? null : _saveProfile, child: _loading ? const CircularProgressIndicator() : const Text('Save')),
        ]),
      ),
    );
  }
}