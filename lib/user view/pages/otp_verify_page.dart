// lib/pages/uv otp_verify_page.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../auth/a1.dart';


const int otpLength = 4;
const int maxOtpAttempts = 3;

class OTPVerifyPage extends StatefulWidget {
  final String otpDocId;
  final String email;
  const OTPVerifyPage({required this.otpDocId, required this.email, super.key});
  @override
  State<OTPVerifyPage> createState() => _OTPVerifyPageState();
}

class _OTPVerifyPageState extends State<OTPVerifyPage> {
  final _otpCtl = TextEditingController();
  bool _loading = false;
  DateTime? _expiresAt;

  @override
  void initState() {
    super.initState();
    _loadExpiry();
  }

  Future<void> _loadExpiry() async {
    final doc = await FirebaseFirestore.instance.collection('tempOtps').doc(widget.otpDocId).get();
    if (doc.exists) {
      final ts = doc.data()!['expiresAt'] as Timestamp?;
      if (ts != null) {
        setState(() => _expiresAt = ts.toDate());
      }
    }
  }

  Future<void> _verifyOtp() async {
    final entered = _otpCtl.text.trim();
    if (entered.length != otpLength) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter full OTP')));
      return;
    }
    setState(() => _loading = true);
    final docRef = FirebaseFirestore.instance.collection('tempOtps').doc(widget.otpDocId);

    try {
      final snap = await docRef.get();
      if (!snap.exists) throw 'OTP not found. Please request again.';
      final data = snap.data()!;
      final String otp = data['otp'] as String;
      final bool used = data['used'] as bool? ?? false;
      final int attempts = data['attempts'] as int? ?? 0;
      final ts = data['expiresAt'] as Timestamp?;
      final expiresAt = ts?.toDate().toUtc();

      if (used) throw 'OTP already used. Request a new one.';
      if (expiresAt != null && DateTime.now().toUtc().isAfter(expiresAt)) throw 'OTP expired. Request a new one.';
      if (attempts >= maxOtpAttempts) throw 'Maximum attempts reached. Request new OTP.';

      if (entered == otp) {
        // mark used
        await docRef.update({'used': true});
        // create a firebase user with email and a random password (temporary)
        final randomPwd = _randomPassword();
        UserCredential cred;
        try {
          cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: widget.email, password: randomPwd);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'email-already-in-use') {
            // If email already exists, we won't overwrite; prompt user to login or use Google
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email already in use. Please sign in with password or Google.')));
            Navigator.popUntil(context, (route) => route.isFirst);
            return;
          } else {
            rethrow;
          }
        }
        final user = cred.user!;
        // mark email verified flag in firestore user doc
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': widget.email,
          'emailVerified': true,
        }, SetOptions(merge: true));

        // Navigate to profile page
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileCompletePage(uid: user.uid, email: widget.email, name: '', photoUrl: null, fromGoogle: false)));
        return;
      } else {
        final newAttempts = attempts + 1;
        await docRef.update({'attempts': newAttempts});
        if (newAttempts >= maxOtpAttempts) throw 'Maximum attempts reached (3). Please request a new OTP.';
        throw 'Invalid OTP. Attempts left: ${maxOtpAttempts - newAttempts}';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  String _randomPassword() {
    final rnd = Random.secure();
    final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*()';
    return List.generate(12, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  Future<void> _resendOtp() async {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Go back and request a new OTP')));
  }

  @override
  Widget build(BuildContext context) {
    final expired = _expiresAt != null && DateTime.now().isAfter(_expiresAt!);
    final expiresText = _expiresAt != null ? 'Expires at: ${_expiresAt!.toLocal().toString()}' : '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Text('OTP sent to: ${widget.email}'),
          const SizedBox(height: 10),
          if (expiresText.isNotEmpty) Text(expiresText),
          if (expired) const Text('OTP expired', style: TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          TextField(controller: _otpCtl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Enter OTP')),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loading || expired ? null : _verifyOtp, child: _loading ? const CircularProgressIndicator() : const Text('Verify OTP')),
          const SizedBox(height: 12),
          TextButton(onPressed: _resendOtp, child: const Text('Resend OTP'))
        ]),
      ),
    );
  }
}