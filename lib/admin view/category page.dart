import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_vertexai/firebase_vertexai.dart';
import 'package:flutter/material.dart';

class VegetableListPage extends StatefulWidget {
  const VegetableListPage({Key? key}) : super(key: key);

  @override
  State<VegetableListPage> createState() => _VegetableListPageState();
}

class _VegetableListPageState extends State<VegetableListPage> {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  // Example sidebar items; you can load it dynamically if you want.
  final List<SidebarMenuItem> menuItems = [
    SidebarMenuItem(
      id: 'profile',
      title: 'GetMyStreet',
      subtitle: 'Owner',
      imageUrl:
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&q=60', // replace with asset if needed
    ),
    SidebarMenuItem(
      id: 'vegetables',
      title: 'Vegetables',
      subtitle: 'Fresh & Cut',
      imageUrl:
          'https://images.unsplash.com/photo-1506806732259-39c2d0268443?w=400&q=60',
    ),
    SidebarMenuItem(
      id: 'fruits',
      title: 'Fruits',
      subtitle: 'Seasonal',
      imageUrl:
          'https://images.unsplash.com/photo-1502741126161-b048400d7f3f?w=400&q=60',
    ),
  ];

  // Vertex AI model (Gemini) - initialized once
  final model = FirebaseVertexAI.instance.generativeModel(
    model: "gemini-2.0-flash",
  );

  // languages map (code -> human)
  final Map<String, String> languages = {
    "te": "Telugu",
    "hi": "Hindi",
    "ta": "Tamil",
    "ml": "Malayalam",
    "kn": "Kannada",
    "bn": "Bengali",
    "mr": "Marathi",
    "gu": "Gujarati",
  };

  // selected menu index
  int selectedMenu = 1; // default to index 1 -> vegetables

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            // ---------- LEFT SIDEBAR ----------
            Expanded(
              child: Column(
                children: [
                  // top image (first item)
                  if (menuItems.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: menuItems[0].imageUrl,
                        height: 90,
                        width: 90,
                        fit: BoxFit.cover,
                        placeholder: (c, _) => Container(
                          height: 90,
                          width: 90,
                          color: Colors.grey[200],
                        ),
                        errorWidget: (c, _, __) => Container(
                          height: 90,
                          width: 90,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),

                  // menu items vertically
                  Expanded(
                    child: ListView.separated(
                      itemCount: menuItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final it = menuItems[i];
                        final selected = i == selectedMenu;
                        return InkWell(
                          onTap: () => setState(() => selectedMenu = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 6,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.blueGrey.shade50
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 48,
                                  width: 48,
                                  child: CachedNetworkImage(
                                    imageUrl: it.imageUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (c, _) =>
                                        Container(color: Colors.grey[200]),
                                    errorWidget: (c, _, __) => Container(
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.image),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  it.title,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle,
                                    size: 12,
                                    color: Colors.green,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // bottom small text / copyright
                  const SizedBox(height: 8),
                  const Text(
                    'v1.0',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

            // ---------- RIGHT CONTENT (grid) ----------
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12.0,
                      horizontal: 16,
                    ),
                    child: Row(
                      children: [
                        Text(
                          menuItems[selectedMenu].title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          child: const Icon(Icons.refresh),
                          onTap: () => setState(() {}),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          child: const Icon(Icons.upload_file),
                          onTap: () {
                            // navigate to your uploader if you have it
                          },
                        ),
                      ],
                    ),
                  ),

                  // Stream grid from collection "vegetables"
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _fs
                          .collection('vegetables')
                          .orderBy('created_at', descending: true)
                          .snapshots(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final docs = snap.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return const Center(
                            child: Text('No items found in "vegetables"'),
                          );
                        }

                        return GridView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.6,
                              ),
                          itemCount: docs.length,
                          itemBuilder: (ctx, i) {
                            final d = docs[i];
                            final data = d.data();
                            final name = data['name'] as String? ?? '';
                            final imageUrl =
                                data['third_party_url'] as String? ?? '';
                            final tags =
                                (data['tags'] as List<dynamic>?)
                                    ?.map((e) => e.toString())
                                    .toList() ??
                                [];
                            final otherNames =
                                (data['other_names']
                                    as Map<String, dynamic>?) ??
                                {};

                            return Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Image
                                  Expanded(
                                    child: AspectRatio(
                                      aspectRatio: 1,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: imageUrl.isNotEmpty
                                            ? Image.network(
                                                imageUrl,
                                                fit: BoxFit.cover,


                                              )
                                            : Container(
                                                color: Colors.grey[100],
                                                child: const Center(
                                                  child: Icon(
                                                    Icons.inventory_2,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(

                                        onSelected: (value) async {
                                          if (value == 'edit') {
                                            final changed = await Navigator.push<bool>(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => VegetableEditPage(
                                                  docId: d.id,
                                                  initialData: data,
                                                  languages: languages,
                                                  model: model,
                                                ),
                                              ),
                                            );

                                            if (changed == true) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Saved')),
                                              );
                                            }
                                          } else if (value == 'delete') {
                                            _confirmDelete(d.id, name);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                Icon(Icons.edit, size: 18),
                                                SizedBox(width: 10),
                                                Text("Edit"),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(Icons.delete, size: 18, color: Colors.red),
                                                SizedBox(width: 10),
                                                Text("Delete"),
                                              ],
                                            ),
                                          ),
                                        ],

                                        child: const Icon(Icons.more_vert, size: 20),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(      // removes default min size
                                          minWidth: 0,
                                          minHeight: 0,
                                        ),
                                      ),

                                    ],
                                  ),
                                  Text(
                                    tags.join(', '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),


                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------ delete confirmation bottom sheet ------------
  void _confirmDelete(String docId, String name) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.warning, color: Colors.orange),
              title: Text('Delete "$name"?'),
              subtitle: const Text('This action cannot be undone.'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx); // close sheet
                      try {
                        await _fs.collection('vegetables').doc(docId).delete();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Deleted')),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Delete failed: $e')),
                        );
                      }
                    },
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------
// VegetableEditPage
// ------------------------------
class VegetableEditPage extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> initialData;
  final Map<String, String> languages;
  final GenerativeModel model;

  const VegetableEditPage({
    Key? key,
    required this.docId,
    required this.initialData,
    required this.languages,
    required this.model,
  }) : super(key: key);

  @override
  State<VegetableEditPage> createState() => _VegetableEditPageState();
}

class _VegetableEditPageState extends State<VegetableEditPage> {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtl;
  bool _loading = false;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _nameCtl = TextEditingController(
      text: widget.initialData['name'] as String? ?? '',
    );
    _imageUrl = widget.initialData['third_party_url'] as String?;
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    super.dispose();
  }

  // Uses VertexAI model to translate into each language and return map
  Future<Map<String, String>> _generateOtherNames(String english) async {
    final Map<String, String> result = {};
    // loop languages sequentially to avoid rate/parallel issues
    for (final code in widget.languages.keys) {
      final langName = widget.languages[code]!;
      // Prompt: just return the translation
      final prompt =
          "Translate the English vegetable name \"$english\" into $langName. Only return the translated word or short phrase (no explanation).";
      try {
        final resp = await widget.model.generateContent([Content.text(prompt)]);
        final out = (resp.text ?? '').trim();
        // Some clean-up
        result[langName] = out;
      } catch (e) {
        // On error keep empty value to avoid crashing — caller can handle
        result[langName] = '';
      }
    }
    return result;
  }

  // Build tags from english + translated names
  List<String> _buildTags(String english, Map<String, String> otherNames) {
    final tags = <String>{};
    tags.add(english.toLowerCase());
    for (final v in otherNames.values) {
      if (v.trim().isNotEmpty) tags.add(v.toLowerCase());
    }
    return tags.toList();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final newName = _nameCtl.text.trim();
    setState(() => _loading = true);

    try {
      // generate translated names
      final otherNames = await _generateOtherNames(newName);

      final tags = _buildTags(newName, otherNames);

      // Update Firestore document: name, other_names, tags, updated_at
      await _fs.collection('vegetables').doc(widget.docId).update({
        'name': newName,
        'other_names': otherNames,
        'tags': tags,
        'updated_at': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Updated')));
      Navigator.pop(context, true); // indicate change
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final createdAt = widget.initialData['created_at'];
    final createdText = createdAt is Timestamp
        ? createdAt.toDate().toLocal().toString()
        : (createdAt?.toString() ?? '');

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Vegetable')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_imageUrl != null && _imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: _imageUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (c, _) =>
                      Container(height: 180, color: Colors.grey[200]),
                ),
              ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtl,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                  ),
                  const SizedBox(height: 12),
                  // show other names (read-only preview)
                  FutureBuilder<Map<String, dynamic>>(
                    future: Future.value(
                      Map<String, dynamic>.from(
                        widget.initialData['other_names'] ?? {},
                      ),
                    ),
                    builder: (ctx, snap) {
                      final map = snap.data ?? {};
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Current translations:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          if (map.isEmpty)
                            const Text(
                              '— none —',
                              style: TextStyle(color: Colors.grey),
                            ),
                          for (final e in map.entries)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 2.0,
                              ),
                              child: Text(
                                '${e.key}: ${e.value}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: _loading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save),
                          label: const Text('Save (translates & updates tags)'),
                          onPressed: _loading ? null : _save,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Created at: $createdText',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SidebarMenuItem {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl; // can be asset or network

  SidebarMenuItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });
}
