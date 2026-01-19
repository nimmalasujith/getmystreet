import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:getmystreet/auth/logout%20widget.dart';
import 'package:getmystreet/user%20view/new%20auth/uv%20login%20page.dart';
import 'package:intl/intl.dart';

import '../../../models/user_model.dart';
import '../../../services/user_service.dart';
import '../address_page.dart';

class UVSettingsPage extends StatelessWidget {
  const UVSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: StreamBuilder<UserModel?>(
        stream: UserService().userStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = snap.data;
          if (user == null) {
            return const Center(child: Text('User not found'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _profileSection(user),
              const SizedBox(height: 24),
              _locationSection(context, user),
              const SizedBox(height: 24),
              _addressSection(context, user),
              const SizedBox(height: 24),
              _accountSection(context),
            ],
          );
        },
      ),
    );
  }

  // ───────────────── PROFILE ─────────────────

  Widget _profileSection(UserModel user) {
    return _section(
      title: 'Profile',
      children: [
        _infoTile('Name', user.name ?? 'Not set'),
        _infoTile('Username', user.username ?? 'Not set'),
        _verifiedTile('Email', user.email, user.emailVerified),
        _verifiedTile('Phone', user.phone, user.phoneVerified),
      ],
    );
  }

  // ───────────────── LOCATION ─────────────────

  Widget _locationSection(BuildContext context, UserModel user) {
    final loc = user.initialLocation;

    return _section(
      title: 'Initial Location',
      children: [
        if (loc == null)
          const ListTile(
            title: Text('Not captured'),
          )
        else ...[
          _infoTile('Latitude', loc.lat.toStringAsFixed(6)),
          _infoTile('Longitude', loc.lng.toStringAsFixed(6)),
          if (loc.updatedAt != null)
            _infoTile(
              'Updated',
              DateFormat.yMMMd().add_jm().format(
                DateTime.fromMillisecondsSinceEpoch(loc.updatedAt! * 1000),
              ),
            ),
        ],
      ],
    );
  }

  // ───────────────── ADDRESSES ─────────────────

  Widget _addressSection(BuildContext context, UserModel user) {
    final defaultAddr = user.defaultAddress;

    return _section(
      title: 'Addresses',
      children: [
        if (defaultAddr == null)
          const ListTile(
            title: Text('No address added'),
          )
        else
          ListTile(
            title: Text(defaultAddr.label),
            subtitle: Text(defaultAddr.city),
            trailing: const Chip(
              label: Text('Default'),
              backgroundColor: Colors.orangeAccent,
            ),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.location_on),
          title: const Text('Manage addresses'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddressPage()),
            );
          },
        ),
      ],
    );
  }

  // ───────────────── ACCOUNT ─────────────────

  Widget _accountSection(BuildContext context) {
    return _section(
      title: 'Account',
      children: [
        LogOutWidget(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text(
            'Logout',
            style: TextStyle(color: Colors.red),
          ),
          onTap: () async {
            await FirebaseAuth.instance.signOut();

            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => UVLoginPage()),
                  (_) => false,
            );
          },
        ),
      ],
    );
  }

  // ───────────────── HELPERS ─────────────────

  Widget _section({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _infoTile(String title, String value) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value),
    );
  }

  Widget _verifiedTile(String title, String? value, bool verified) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value ?? 'Not set'),
      trailing: Icon(
        verified ? Icons.verified : Icons.error_outline,
        color: verified ? Colors.green : Colors.grey,
      ),
    );
  }
}