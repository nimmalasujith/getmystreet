import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../model/owner_model.dart';
import '../../../services/owner_service.dart';
import '../owner_details_page.dart';

class SOProfileWidget extends StatefulWidget {

  @override
  State<SOProfileWidget> createState() => _SOProfileWidgetState();
}

class _SOProfileWidgetState extends State<SOProfileWidget> {
  OwnerModel? _owner;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOwner();
  }

  Future<void> _loadOwner() async {
    final owner = await SOService().getOwner(FirebaseAuth.instance.currentUser!.uid);
    setState(() {
      _owner = owner;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_owner == null) {
      return  Text("Owner profile not found");
    }

    return  InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OwnerDetailsPage(owner: _owner!),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.blueGrey.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            // Profile Image
            CircleAvatar(
              radius: 28,
              backgroundImage: _owner!.profileUrl != null
                  ? NetworkImage(_owner!.profileUrl!)
                  : null,
              child: _owner!.profileUrl == null
                  ? const Icon(Icons.person, size: 32)
                  : null,
            ),

            const SizedBox(width: 16),

            // Text Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Verified
                  Row(
                    children: [
                      Text(
                        _owner!.name ?? "No Name",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(width: 6),

                      if (_owner!.isVerified)
                        const Icon(Icons.verified,
                            color: Colors.green, size: 20),
                    ],
                  ),

                  const SizedBox(height: 3),

                  Text(
                    _owner!.email ?? "",
                    style: TextStyle(
                      color: Colors.blueGrey.shade700,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    "GST: ${_owner!.gstNumber ?? 'Not Added'}",
                    style: TextStyle(
                      color: Colors.blueGrey.shade900,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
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