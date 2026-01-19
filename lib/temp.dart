import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class FirestoreShopDocumentMigrationService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  /// 🚀 ENTRY POINT
  Future<void> migrateSingleShopDocument() async {
    /// OLD SHOP DOCUMENT
    final oldShopDocRef = _fs
        .collection("India")
        .doc("Telangana")
        .collection("Hyderabad")
        .doc("shops"); // ✅ DOCUMENT (important)

    final oldShopSnap = await oldShopDocRef.get();

    if (!oldShopSnap.exists) {
      throw Exception("Old shops document not found");
    }

    /// 🔥 Generate NEW shopId
    final newShopId = _uuid.v4();

    /// NEW SHOP DOCUMENT REF
    final newShopDocRef = _fs
        .collection("regions")
        .doc("India")
        .collection("Telangana")
        .doc("Hyderabad")
        .collection("shops")
        .doc(newShopId);

    /// 1️⃣ COPY SHOP DOCUMENT DATA
    await newShopDocRef.set({
      ...oldShopSnap.data()!,
      "shopId": newShopId,
      "migratedAt": FieldValue.serverTimestamp(),
      "migratedFrom": "India/Telangana/Hyderabad/shops",
    });

    /// 2️⃣ COPY PRODUCTS SUBCOLLECTION
    final productsSnap =
    await oldShopDocRef.collection("products").get();

    for (final productDoc in productsSnap.docs) {
      await newShopDocRef
          .collection("products")
          .doc(productDoc.id)
          .set(productDoc.data());
    }

    /// ✅ DONE
  }

  /// ⚠️ OPTIONAL: DELETE OLD SHOP DOCUMENT
  Future<void> deleteOldShop() async {
    final oldShopDocRef = _fs
        .collection("India")
        .doc("Telangana")
        .collection("Hyderabad")
        .doc("shops");

    /// delete products first
    final products =
    await oldShopDocRef.collection("products").get();
    for (final p in products.docs) {
      await p.reference.delete();
    }

    /// delete shop doc
    await oldShopDocRef.delete();
  }
}

class ShopDocumentMigrationPage extends StatefulWidget {
  const ShopDocumentMigrationPage({super.key});

  @override
  State<ShopDocumentMigrationPage> createState() =>
      _ShopDocumentMigrationPageState();
}

class _ShopDocumentMigrationPageState
    extends State<ShopDocumentMigrationPage> {
  bool _loading = false;
  String _status = "Idle";

  Future<void> _runMigration() async {
    setState(() {
      _loading = true;
      _status = "Migrating shop document…";
    });

    try {
      final service = FirestoreShopDocumentMigrationService();
      await service.migrateSingleShopDocument();

      setState(() {
        _status = "✅ Shop migrated successfully";
      });
    } catch (e) {
      setState(() {
        _status = "❌ Error: $e";
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shop Migration")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Move SINGLE shop document:\n\n"
                  "India / Telangana / Hyderabad / shops (DOC)\n\n"
                  "➡️ regions / India / Telangana / Hyderabad / shops / {newShopId}",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _runMigration,
              child: const Text("Migrate Shop"),
            ),
            const SizedBox(height: 20),
            if (_loading) const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(_status),
          ],
        ),
      ),
    );
  }
}