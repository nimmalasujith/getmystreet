import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/address_model.dart';
import '../../services/user_service.dart';
import 'map_address_picker.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  Stream<List<AddressModel>> _getAddresses() {
    return UserService().userStream().map((user) {
      if (user == null) return <AddressModel>[];
      return user.addresses;
    });
  }

  Future<void> _useCurrentLocation() async {
    final newAddress = await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => MapAddressPicker(useCurrentLocation: true),
        transitionsBuilder: (_, animation, __, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(position: animation.drive(tween), child: child);
        },
      ),
    );

    if (newAddress != null && newAddress is AddressModel) {
      await UserService().addOrUpdateAddress(newAddress);
    }
  }

  Future<void> _addAddress() async {
    final newAddress = await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => MapAddressPicker(useCurrentLocation: false),
        transitionsBuilder: (_, animation, __, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(position: animation.drive(tween), child: child);
        },
      ),
    );

    if (newAddress != null && newAddress is AddressModel) {
      await UserService().addOrUpdateAddress(newAddress);
    }
  }

  Future<void> _editAddress(AddressModel address) async {
    final edited = await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => MapAddressPicker(editAddress: address, useCurrentLocation: false),
        transitionsBuilder: (_, animation, __, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(position: animation.drive(tween), child: child);
        },
      ),
    );

    if (edited != null && edited is AddressModel) {
      await UserService().addOrUpdateAddress(edited);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Select a location', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[100], foregroundColor: Colors.black87),
              onPressed: _useCurrentLocation,
              icon: const Icon(Icons.my_location, color: Colors.green),
              label: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Use current location', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Tap to pick current location', style: TextStyle(fontSize: 12),),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[100], foregroundColor: Colors.black87),
              onPressed: _addAddress,
              icon: const Icon(Icons.add, color: Colors.green),
              label: const Text('Add address'),
            ),
          ),
          const SizedBox(height: 10),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('SAVED ADDRESSES', style: TextStyle(color: Colors.black54))),
          Expanded(
            child: StreamBuilder<List<AddressModel>>(
              stream: _getAddresses(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snap.hasData || snap.data!.isEmpty) {
                  return const Center(child: Text('No saved addresses'));
                }
                final list = snap.data!;
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final a = list[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(Icons.home, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(child: Text(a.label, style: const TextStyle(fontWeight: FontWeight.bold))),
                                    if (a.isDefault) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(8)), child: const Text('DEFAULT', style: TextStyle(color: Colors.orange)))
                                  ]),
                                  const SizedBox(height: 6),
                                  Text('${a.line1}${a.line2 != null ? ', ${a.line2}' : ''}, ${a.area}, ${a.city}'),
                                  if (a.recipientPhone != null) Text('Recipient: ${a.recipientName ?? ''} - ${a.recipientPhone}')
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(icon: const Icon(Icons.edit), onPressed: () => _editAddress(a)),
                                IconButton(icon: const Icon(Icons.send, color: Colors.green), onPressed: () => Navigator.pop(context, a)),
                                IconButton(icon: a.isDefault ? const Icon(Icons.check_circle, color: Colors.orange) : const Icon(Icons.radio_button_unchecked), onPressed: () => UserService().setDefaultAddress(a.addressId)),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemCount: list.length,
                );
              },
            ),
          )
        ],
      ),
    );
  }
}