import 'dart:async';

import 'package:flutter/material.dart';

import '../models/address_model.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import '../user view/pages/address_page.dart';
import '../user view/user_location_service.dart';

class HomeAddressBar extends StatefulWidget {
  const HomeAddressBar({super.key});

  @override
  State<HomeAddressBar> createState() => _HomeAddressBarState();
}

class _HomeAddressBarState extends State<HomeAddressBar> {
  AddressModel? _selectedAddress;
  Region? _currentRegion;
  bool _loading = true;

  StreamSubscription<UserModel?>? _userSub;

  @override
  void initState() {
    super.initState();

    _userSub = UserService().userStream().listen((user) async {
      if (!mounted) return;

      // 1️⃣ Address available → highest priority
      if (user != null && user.addresses.isNotEmpty) {
        final addr = user.addresses.firstWhere(
              (a) => a.isDefault,
          orElse: () => user.addresses.first,
        );

        final region = addr.toRegion();

        await UserService().saveCurrentRegion(region);

        setState(() {
          _selectedAddress = addr;
          _currentRegion = region;
          _loading = false;
        });
        return;
      }

      // 2️⃣ Fallback → GPS / Forced Region
      final region = await UserLocationService.getCurrentRegion();
      await UserService().saveCurrentRegion(region);

      setState(() {
        _selectedAddress = null;
        _currentRegion = region;
        _loading = false;
      });
    });
  }

  @override
  void dispose() {
    _userSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(strokeWidth: 1.5),
      );
    }

    return GestureDetector(
      onTap: () => _openAddressPage(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: Colors.deepOrange, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              _selectedAddress != null
                  ? "${_selectedAddress!.label}: ${_selectedAddress!.line1}, ${_selectedAddress!.city}"
                  : "${_currentRegion?.city}, ${_currentRegion?.state}",
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, size: 20),
        ],
      ),
    );
  }

  Future<void> _openAddressPage(BuildContext context) async {
    final selectedAddress = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddressPage()),
    );

    if (selectedAddress is AddressModel && mounted) {
      final region = selectedAddress.toRegion();
      await UserService().saveCurrentRegion(region);

      setState(() {
        _selectedAddress = selectedAddress;
        _currentRegion = region;
      });
    }
  }
}