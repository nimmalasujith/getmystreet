import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class LocalCacheService<T> {
  String get cacheKey;
  String get collectionPath;

  T fromJson(Map<String, dynamic> json, String id);
  Map<String, dynamic> toJson(T model);
  String getId(T model);

  /// Fetch once from Firebase and save locally
  Future<List<T>> syncFromFirebase() async {
    final snap = await FirebaseFirestore.instance
        .collection(collectionPath)
        .get();

    final list = snap.docs
        .map((d) => fromJson(d.data(), d.id))
        .toList();

    await _saveToLocal(list);
    return list;
  }

  /// Load from SharedPreferences
  Future<List<T>> loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(cacheKey);

    if (raw == null) return [];

    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((e) => fromJson(Map<String, dynamic>.from(e), e['id']))
        .toList();
  }

  /// Get model by ID
  Future<T?> getById(String id) async {
    final list = await loadFromLocal();
    try {
      return list.firstWhere((e) => getId(e) == id);
    } catch (_) {
      return null;
    }
  }

  /// Save locally
  Future<void> _saveToLocal(List<T> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = list.map((e) {
      final json = toJson(e);
      json['id'] = getId(e);
      return json;
    }).toList();

    await prefs.setString(cacheKey, jsonEncode(encoded));
  }
}