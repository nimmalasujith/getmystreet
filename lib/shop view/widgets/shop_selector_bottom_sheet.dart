// lib/widgets/shop_selector_bottom_sheet.dart
import 'package:flutter/material.dart';
import '../model/shop model.dart';
import '../services/firestore_service.dart';
import 'dart:async';

class ShopSelectorBottomSheet extends StatefulWidget {
  final ShopModel? initialSelected;
  final List<ShopModel> shops;
  final VoidCallback? onCreateNew;
  final FutureOr<void> Function()? onRefresh;

  const ShopSelectorBottomSheet({
    Key? key,
    this.initialSelected,
    required this.shops,
    this.onCreateNew,
    this.onRefresh,
  }) : super(key: key);

  @override
  State<ShopSelectorBottomSheet> createState() => _ShopSelectorBottomSheetState();
}

class _ShopSelectorBottomSheetState extends State<ShopSelectorBottomSheet> {
  final _searchCtl = TextEditingController();
  List<ShopModel> _filtered = [];
  ShopModel? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelected;
    _filtered = widget.shops;
    _searchCtl.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchCtl.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = widget.shops;
      } else {
        _filtered = widget.shops.where((s) {
          return (s.name.toLowerCase().contains(q) ||
              (s.categoryId ?? '').toLowerCase().contains(q) ||
              (s.address.fullAddress ?? '').toLowerCase().contains(q));
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(12),
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtl,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search shops or categories',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () async {
                      if (widget.onRefresh != null) await widget.onRefresh!();
                      setState(() {});
                    },
                  )
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _filtered.isEmpty
                    ? const Center(child: Text('No shops found'))
                    : ListView.separated(
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (ctx, i) {
                    final s = _filtered[i];
                    return ListTile(
                      title: Text(s.name),
                      subtitle: Text(s.address.fullAddress ?? ''),
                      trailing: _selected?.shopId == s.shopId ? const Icon(Icons.check_circle, color: Colors.green) : null,
                      onTap: () => Navigator.pop(context, s),
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Create new shop'),
                      onPressed: () async {
                        Navigator.pop(context); // close sheet first
                        widget.onCreateNew?.call();
                      },
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}