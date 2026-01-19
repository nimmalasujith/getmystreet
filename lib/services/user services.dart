// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// import '../main.dart';
// import '../models/address_model.dart';
// import '../models/user_model.dart';
//
// class UserService {
//   static final UserService _instance = UserService._internal();
//   factory UserService() => _instance;
//   UserService._internal();
//
//   final _firestore = FirebaseFirestore.instance;
//   final _auth = FirebaseAuth.instance;
//
//   static const String _collection = "users";
//
//   Future<UserModel?> getCurrentUser() async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return null;
//
//     final snap = await _firestore.collection(_collection).doc(uid).get();
//     if (!snap.exists) return null;
//
//     return UserModel.fromJson(snap.data()!);
//   }
//
//   /// ✅ Add or update address safely
//   Future<void> addOrUpdateAddress(AddressModel newAddress) async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return;
//
//     final userDoc = _firestore.collection(_collection).doc(uid);
//     final snap = await userDoc.get();
//
//     List<AddressModel> addresses = [];
//
//     if (snap.exists && snap.data()!.containsKey('addresses')) {
//       final user = UserModel.fromJson(snap.data()!);
//       addresses = List<AddressModel>.from(user.addresses);
//     }
//
//     final index = addresses.indexWhere((a) => a.addressId == newAddress.addressId);
//     if (index >= 0) {
//       addresses[index] = newAddress;
//     } else {
//       addresses.add(newAddress);
//     }
//
//     // Ensure only one default address
//     if (newAddress.isDefault) {
//       for (int i = 0; i < addresses.length; i++) {
//         addresses[i] = addresses[i].copyWith(
//           isDefault: addresses[i].addressId == newAddress.addressId,
//         );
//       }
//     }
//
//     await userDoc.set({
//       "addresses": addresses.map((e) => e.toJson()).toList(),
//     }, SetOptions(merge: true)); // 👈 merge ensures creation or update
//   }
//
//   /// ✅ Add new address
//   Future<void> addAddress(AddressModel newAddress) async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return;
//
//     final userDoc = _firestore.collection(_collection).doc(uid);
//     final snap = await userDoc.get();
//
//     List<AddressModel> addresses = [];
//     if (snap.exists && snap.data()!.containsKey('addresses')) {
//       final user = UserModel.fromJson(snap.data()!);
//       addresses = List<AddressModel>.from(user.addresses);
//     }
//
//     addresses.add(newAddress);
//
//     await userDoc.set({
//       "addresses": addresses.map((e) => e.toJson()).toList(),
//     }, SetOptions(merge: true));
//   }
//
//   /// ✅ Delete address safely
//   Future<void> deleteAddress(String addressId) async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return;
//
//     final userDoc = _firestore.collection(_collection).doc(uid);
//     final snap = await userDoc.get();
//     if (!snap.exists) return;
//
//     final user = UserModel.fromJson(snap.data()!);
//     var updated = user.addresses.where((a) => a.addressId != addressId).toList();
//
//     // Make first one default if none remain marked
//     if (!updated.any((a) => a.isDefault) && updated.isNotEmpty) {
//       updated[0] = updated[0].copyWith(isDefault: true);
//     }
//
//     await userDoc.set({
//       "addresses": updated.map((e) => e.toJson()).toList(),
//     }, SetOptions(merge: true));
//   }
//
//   /// ✅ Set address as default
//   Future<void> setDefaultAddress(String addressId) async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return;
//
//     final userDoc = _firestore.collection(_collection).doc(uid);
//     final snap = await userDoc.get();
//     if (!snap.exists) return;
//
//     final user = UserModel.fromJson(snap.data()!);
//     final updated = user.addresses.map((a) {
//       return a.copyWith(isDefault: a.addressId == addressId);
//     }).toList();
//
//     await userDoc.set({
//       "addresses": updated.map((e) => e.toJson()).toList(),
//     }, SetOptions(merge: true));
//   }
//
//   Future<AddressModel?> getDefaultAddress() async {
//     final user = await getCurrentUser();
//     if (user == null) return null;
//     if (user.addresses.isEmpty) return null;
//
//     return user.addresses.firstWhere(
//           (a) => a.isDefault,
//       orElse: () => user.addresses.first,
//     );
//   }
//
//   /// ✅ Real-time updates
//   Stream<UserModel?> userStream() {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return const Stream.empty();
//
//     return _firestore.collection(_collection).doc(uid).snapshots().map((snap) {
//       if (!snap.exists) return null;
//       return UserModel.fromJson(snap.data()!);
//     });
//   }
// }