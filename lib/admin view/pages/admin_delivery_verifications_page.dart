import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../delivery view/models/delivery_person_model.dart';
import 'admin_delivery_partner_detail_page.dart';

class AdminDeliveryVerificationsPage extends StatelessWidget {
  const AdminDeliveryVerificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Delivery Partner Verifications")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('delivery_partner_profiles')
            .where('status', whereIn: [
          'onboarding',
          'pendingVerification',
        ])
            .snapshots(),
        builder: (c, s) {
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = s.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No pending verifications"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final partner =
              DeliveryPartnerModel.fromJson(docs[i].data() as Map<String, dynamic>);

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: partner.profileUrl != null
                      ? NetworkImage(partner.profileUrl!)
                      : null,
                  child: partner.profileUrl == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                title: Text(partner.name),
                subtitle: Text(
                  "Docs: ${partner.documentVerification.isVerified ? "✔" : "⏳"} | "
                      "Face: ${partner.faceVerification.isVerified ? "✔" : "⏳"}",
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AdminDeliveryPartnerDetailPage(partner: partner),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}