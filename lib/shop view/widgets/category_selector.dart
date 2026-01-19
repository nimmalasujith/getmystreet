// lib/widgets/category_selector.dart
import 'package:flutter/material.dart';

import '../shop CRUD/data/categories.dart';

typedef CategoryCallback = void Function(CategoryType type, String category);

class CategorySelector extends StatefulWidget {
  final CategoryType initialType;
  final String? initialCategory;
  final CategoryCallback onChanged;

  const CategorySelector({
    Key? key,
    required this.initialType,
    this.initialCategory,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  late CategoryType _type;
  late List<String> _items;
  String? _selected;
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _selected = widget.initialCategory;
    _items = _listForType(_type);
  }

  List<String> _listForType(CategoryType t) {
    switch (t) {
      case CategoryType.service:
        return List.from(defaultServiceCategories);
      case CategoryType.emergency:
        return List.from(defaultEmergencyCategories);
      case CategoryType.shop:
      default:
        return List.from(defaultShopCategories);
    }
  }

  void _onTypeChanged(CategoryType t) {
    setState(() {
      _type = t;
      _items = _listForType(t);
      _selected = null;
    });
    widget.onChanged(_type, _selected ?? '');
  }

  List<String> _filtered() {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((s) => s.toLowerCase().contains(q)).toList();
  }

  Future<void> _addNewCategory() async {
    final ctrl = TextEditingController();
    final added = await showDialog<String?>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add new category'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Category name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Add')),
        ],
      ),
    );

    if (added != null && added.isNotEmpty) {
      setState(() {
        _items.insert(0, added);
        _selected = added;
      });
      widget.onChanged(_type, added);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Type'),
        Row(children: [
          ChoiceChip(
            label: const Text('Shop'),
            selected: _type == CategoryType.shop,
            onSelected: (_) => _onTypeChanged(CategoryType.shop),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Service'),
            selected: _type == CategoryType.service,
            onSelected: (_) => _onTypeChanged(CategoryType.service),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Emergency'),
            selected: _type == CategoryType.emergency,
            onSelected: (_) => _onTypeChanged(CategoryType.emergency),
          ),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search category'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...filtered.take(20).map((c) {
              final selected = c == _selected;
              return ChoiceChip(
                label: Text(c),
                selected: selected,
                onSelected: (_) {
                  setState(() => _selected = c);
                  widget.onChanged(_type, c);
                },
              );
            }),
            ActionChip(label: const Text('+ Add new'), onPressed: _addNewCategory),
          ],
        ),
        const SizedBox(height: 8),
        if (_selected != null) Text('Selected: $_selected'),
      ],
    );
  }
}