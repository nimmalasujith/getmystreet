import 'dart:async';
import 'package:flutter/material.dart';
import '../models/address_model.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../user view/pages/address_page.dart';

class HomeAddressBar extends StatefulWidget {
  const HomeAddressBar({super.key});

  @override
  State<HomeAddressBar> createState() => _HomeAddressBarState();
}

class _HomeAddressBarState extends State<HomeAddressBar> {
  AddressModel? _selectedAddress;
  bool _loading = true;
  StreamSubscription<UserModel?>? _userSub;

  @override
  void initState() {
    super.initState();
    _userSub = UserService().userStream().listen((user) {
      if (!mounted) return;
      setState(() {
        if (user == null) {
          _selectedAddress = null;
        } else {
          _selectedAddress = user.defaultAddress ??
              (user.addresses.isNotEmpty ? user.addresses.first : null);
        }
        _loading = false;
      });
    }, onError: (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _userSub?.cancel();
    super.dispose();
  }

  Future<void> _openAddressPage(BuildContext context) async {
    final selectedAddress = await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const AddressPage(),
        transitionsBuilder: (_, animation, __, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(position: animation.drive(tween), child: child);
        },
      ),
    );

    if (selectedAddress != null && selectedAddress is AddressModel && mounted) {
      setState(() {
        _selectedAddress = selectedAddress;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 1.5),
        ),
      );
    }
    return GestureDetector(
      onTap: () => _openAddressPage(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: Colors.orange, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              _selectedAddress != null
                  ? "${_selectedAddress!.label}: ${_selectedAddress!.line1}, ${_selectedAddress!.city}"
                  : "Please select address",
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: Colors.black54, size: 20),
        ],
      ),
    );
  }
}