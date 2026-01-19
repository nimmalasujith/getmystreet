import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utilities/widgets/text_field.dart';
import '../../model/owner_model.dart';
import '../../services/owner_service.dart';

class OwnerDetailsPage extends StatefulWidget {
  final OwnerModel owner;
  const OwnerDetailsPage({super.key, required this.owner});

  @override
  State<OwnerDetailsPage> createState() => _OwnerDetailsPageState();
}

class _OwnerDetailsPageState extends State<OwnerDetailsPage> {
  bool _editing = false;
  File? _pickedFile;

  late TextEditingController nameCtl;
  late TextEditingController phoneCtl;
  late TextEditingController whatsappCtl;
  late TextEditingController emailCtl;
  late TextEditingController gstCtl;
  late TextEditingController aboutCtl;

  @override
  void initState() {
    super.initState();
    nameCtl = TextEditingController(text: widget.owner.name);
    phoneCtl = TextEditingController(text: widget.owner.phone);
    whatsappCtl = TextEditingController(text: widget.owner.whatsapp);
    emailCtl = TextEditingController(text: widget.owner.email);
    gstCtl = TextEditingController(text: widget.owner.gstNumber);
    aboutCtl = TextEditingController(text: widget.owner.about);
  }

  Future<void> _pickImage() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x != null) setState(() => _pickedFile = File(x.path));
  }

  Future<void> _save() async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    String? profileUrl = widget.owner.profileUrl;

    if (_pickedFile != null) {
      profileUrl = await SOService()
          .uploadProfileImage(widget.owner.ownerId, _pickedFile!);
    }

    final updatedOwner = OwnerModel(
      ownerId: widget.owner.ownerId,
      name: nameCtl.text.trim(),
      phone: phoneCtl.text.trim(),
      whatsapp: whatsappCtl.text.trim(),
      email: emailCtl.text.trim(),
      profileUrl: profileUrl,
      about: aboutCtl.text.trim(),
      gstNumber: gstCtl.text.trim(),
      isVerified: widget.owner.isVerified, // no change here
      createdAt: widget.owner.createdAt,
      updatedAt: now,
    );

    await SOService().saveOwner(updatedOwner);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.owner;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Owner Details"),
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.check : Icons.edit),
            onPressed: () {
              if (_editing) {
                _save();
              } else {
                setState(() => _editing = true);
              }
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: InkWell(
              onTap: _editing ? _pickImage : null,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _pickedFile != null
                    ? FileImage(_pickedFile!)
                    : (o.profileUrl != null
                    ? NetworkImage(o.profileUrl!)
                    : null) as ImageProvider?,
                child: (o.profileUrl == null && _pickedFile == null)
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 20),

          TextFieldWidget(
            controller: nameCtl,
            hintText: "Name",
            isEnabled: _editing,
          ),
          TextFieldWidget(
            controller: phoneCtl,
            hintText: "Phone",
            isEnabled: _editing,
          ),
          TextFieldWidget(
            controller: whatsappCtl,
            hintText: "WhatsApp",
            isEnabled: _editing,
          ),
          TextFieldWidget(
            controller: emailCtl,
            hintText: "Email",
            isEnabled: _editing,
          ),
          TextFieldWidget(
            controller: gstCtl,
            hintText: "GST Number",
            isEnabled: _editing,
          ),
          TextFieldWidget(
            controller: aboutCtl,
            hintText: "About",
            maxLines: 4,
            isEnabled: _editing,
          ),
        ],
      ),
    );
  }
}