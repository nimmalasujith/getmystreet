// import 'dart:convert';
// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_vertexai/firebase_vertexai.dart';
//
// class VegetableUploadPage extends StatefulWidget {
//   const VegetableUploadPage({super.key});
//
//   @override
//   State<VegetableUploadPage> createState() => _VegetableUploadPageState();
// }
//
// class _VegetableUploadPageState extends State<VegetableUploadPage> {
//   List<dynamic> items = [];
//   bool loading = false;
//   double progress = 0;
//   String statusText = "";
//   final TextEditingController collectionController = TextEditingController();
//   final TextEditingController pasteController = TextEditingController();
//
//   // Languages list
//   final Map<String, String> languages = {
//     "te": "Telugu",
//     "hi": "Hindi",
//     "ta": "Tamil",
//     "ml": "Malayalam",
//     "kn": "Kannada",
//     "bn": "Bengali",
//     "mr": "Marathi",
//     "gu": "Gujarati",
//   };
//
//   // Load Gemini Model
//   final model = FirebaseVertexAI.instance
//       .generativeModel(model: "gemini-2.0-flash");
//
//   // Pick JSON from file
//   Future<void> pickJson() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: ['json'],
//       withData: true,
//     );
//
//     if (result == null) return;
//
//     final bytes = result.files.single.bytes!;
//     final content = utf8.decode(bytes);
//
//     try {
//       items = jsonDecode(content);
//       setState(() {});
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Invalid JSON file")),
//       );
//     }
//   }
//
//   // Load JSON from pasted text
//   void loadPastedJson() {
//     try {
//       items = jsonDecode(pasteController.text.trim());
//       setState(() {});
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("JSON loaded successfully")),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Invalid JSON format")),
//       );
//     }
//   }
//
//   // Translate English name into multiple languages
//   Future<Map<String, dynamic>> translateNames(String englishName) async {
//     Map<String, dynamic> translated = {};
//
//     for (String langCode in languages.keys) {
//       final prompt =
//           "Translate the English vegetable name '$englishName' into ${languages[langCode]}. Only return the translated word.";
//
//       final response = await model.generateContent([Content.text(prompt)]);
//
//       translated[languages[langCode]!] = response.text!.trim();
//     }
//
//     return translated;
//   }
//
//   // Upload to Firestore
//   Future<void> uploadToFirebase() async {
//     if (items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please pick or paste JSON first.")),
//       );
//       return;
//     }
//
//     if (collectionController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Enter a collection name.")),
//       );
//       return;
//     }
//
//     loading = true;
//     progress = 0;
//     statusText = "Starting upload…";
//     setState(() {});
//
//     final firestore = FirebaseFirestore.instance;
//     final collectionName = collectionController.text.trim();
//
//     int total = items.length;
//     int index = 0;
//
//     for (var item in items) {
//       final englishName = item["name"];
//       final imageUrl = item["third_party_url"];
//
//       statusText = "Translating $englishName…";
//       setState(() {});
//
//       final translatedNames = await translateNames(englishName);
//
//       final tags = [
//         englishName.toLowerCase(),
//         ...translatedNames.values.map((e) => e.toLowerCase())
//       ];
//
//       await firestore.collection(collectionName).add({
//         "name": englishName,
//         "third_party_url": imageUrl,
//         "other_names": translatedNames,
//         "tags": tags,
//         "created_at": DateTime.now(),
//       });
//
//       index++;
//       progress = index / total;
//       statusText = "Uploaded $index of $total";
//       setState(() {});
//     }
//
//     loading = false;
//     statusText = "Completed Successfully!";
//     setState(() {});
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Vegetable JSON Uploader")),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Upload JSON File
//             ElevatedButton(
//               onPressed: pickJson,
//               child: const Text("Pick JSON File"),
//             ),
//
//             const SizedBox(height: 10),
//
//             // Paste JSON manually
//             const Text("Or paste JSON here:", style: TextStyle(fontSize: 16)),
//             const SizedBox(height: 10),
//
//             TextField(
//               controller: pasteController,
//               maxLines: 10,
//               decoration: const InputDecoration(
//                 hintText: "Paste JSON array here...",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 10),
//
//             ElevatedButton(
//               onPressed: loadPastedJson,
//               child: const Text("Load Pasted JSON"),
//             ),
//
//             const SizedBox(height: 20),
//
//             if (items.isNotEmpty)
//               Text("Loaded ${items.length} items ✔",
//                   style: const TextStyle(fontSize: 16, color: Colors.green)),
//
//             const SizedBox(height: 20),
//
//             // Collection name field
//             TextField(
//               controller: collectionController,
//               decoration: const InputDecoration(
//                 labelText: "Firestore Collection Name",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // Upload to Firebase
//             ElevatedButton(
//               onPressed: uploadToFirebase,
//               child: const Text("Upload to Firebase"),
//             ),
//
//             const SizedBox(height: 20),
//
//             // Progress UI
//             if (loading) ...[
//               LinearProgressIndicator(value: progress),
//               const SizedBox(height: 10),
//               Text(statusText),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }