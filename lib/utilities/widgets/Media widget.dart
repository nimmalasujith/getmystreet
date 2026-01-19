import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mime/mime.dart';


class MediaModel {

  final String? type;
  final String? url;
  final String? alt;

  MediaModel({ this.type, this.url, this.alt});

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    return MediaModel(

      type: json['type']?.toString(),
      alt: json['alt']?.toString(),
      url: json['url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'type': type, 'alt': alt, 'url': url};
  }
}

typedef OnUploadComplete = void Function(List<MediaModel> uploaded);

class MediaUploadWidget extends StatefulWidget {
  final bool single; // true: single image, false: multiple
  final String storagePath; // Firebase Storage path
  final OnUploadComplete onComplete;

  const MediaUploadWidget({
    super.key,
    required this.single,
    required this.storagePath,
    required this.onComplete,
  });

  @override
  State<MediaUploadWidget> createState() => _MediaUploadWidgetState();
}

class _MediaUploadWidgetState extends State<MediaUploadWidget> {
  List<File> _selectedFiles = [];
  List<double> _progress = [];
  List<TextEditingController> _altCtrls = [];

  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImages() async {
    if (widget.single) {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked != null) {
        setState(() {
          _selectedFiles = [File(picked.path)];
          _altCtrls = [TextEditingController()];
          _progress = [0.0];
        });
      }
    } else {
      final pickedFiles = await _picker.pickMultiImage(imageQuality: 80);
      if (pickedFiles != null && pickedFiles.isNotEmpty) {
        setState(() {
          _selectedFiles = pickedFiles.map((e) => File(e.path)).toList();
          _altCtrls = List.generate(_selectedFiles.length, (_) => TextEditingController());
          _progress = List.generate(_selectedFiles.length, (_) => 0.0);
        });
      }
    }
  }

  Future<void> _uploadFiles() async {
    if (_selectedFiles.isEmpty) return;

    setState(() => _isUploading = true);
    List<MediaModel> uploaded = [];

    for (int i = 0; i < _selectedFiles.length; i++) {
      final file = _selectedFiles[i];
      final fileName = DateTime.now().millisecondsSinceEpoch.toString() + file.path.split('/').last;
      final ref = FirebaseStorage.instance.ref('${widget.storagePath}/$fileName');
      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((snapshot) {
        final prog = snapshot.bytesTransferred / snapshot.totalBytes;
        setState(() => _progress[i] = prog);
      });

      await uploadTask;
      final url = await ref.getDownloadURL();
      final mimeType = lookupMimeType(file.path) ?? 'image';

      uploaded.add(
        MediaModel(
          type: mimeType,
          url: url,
          alt: _altCtrls[i].text.trim(),
        ),
      );
    }

    widget.onComplete(uploaded);
    setState(() => _isUploading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElevatedButton.icon(
          onPressed: _pickImages,
          icon: const Icon(Icons.upload_file),
          label: Text(widget.single ? "Upload Image" : "Upload Images"),
        ),
        const SizedBox(height: 8),
        ..._selectedFiles.asMap().entries.map((entry) {
          final index = entry.key;
          final file = entry.value;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Image.file(file, width: 120, height: 120, fit: BoxFit.cover),
                const SizedBox(height: 4),
                TextField(
                  controller: _altCtrls[index],
                  decoration: const InputDecoration(
                    hintText: "Alt Text",
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: _progress[index]),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _isUploading ? null : _uploadFiles,
          child: Text(_isUploading ? "Uploading..." : "Submit"),
        ),
      ],
    );
  }
}