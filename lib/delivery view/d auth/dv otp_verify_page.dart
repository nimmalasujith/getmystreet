// lib/pages/uv otp_verify_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getmystreet/user%20view/new%20auth/uv%20profile_complete_page.dart';


const int otpLength = 4;
const int maxOtpAttempts = 3;

class DVOTPVerifyPage extends StatefulWidget {
  final String otpDocId;
  final String email;

  const DVOTPVerifyPage({
    required this.otpDocId,
    required this.email,
    super.key,
  });

  @override
  State<DVOTPVerifyPage> createState() => _DVOTPVerifyPageState();
}

class _DVOTPVerifyPageState extends State<DVOTPVerifyPage> {
  final _otpCtl = TextEditingController();
  bool _loading = false;
  DateTime? _expiresAt;

  @override
  void initState() {
    super.initState();
    _loadExpiry();
  }

  Future<void> _loadExpiry() async {
    final doc = await FirebaseFirestore.instance
        .collection('tempOtps')
        .doc(widget.otpDocId)
        .get();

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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter full OTP')));
      return;
    }

    setState(() => _loading = true);

    final docRef =
    FirebaseFirestore.instance.collection('tempOtps').doc(widget.otpDocId);

    try {
      final snap = await docRef.get();
      if (!snap.exists) throw 'OTP not found. Please request again.';

      final data = snap.data()!;
      final String otp = data['otp'];
      final bool used = data['used'] ?? false;
      final int attempts = data['attempts'] ?? 0;

      final Timestamp? ts = data['expiresAt'];
      final expiresAt = ts?.toDate().toUtc();

      if (used) throw 'OTP already used.';
      if (expiresAt != null && DateTime.now().toUtc().isAfter(expiresAt)) {
        throw 'OTP expired.';
      }
      if (attempts >= maxOtpAttempts) {
        throw 'Maximum attempts reached.';
      }

      // ---------------------------
      // OTP MATCH
      // ---------------------------
      if (entered == otp) {
        // mark used
        await docRef.update({'used': true});

        // navigate to profile page WITHOUT creating Firebase user
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => UVProfileCompletePage(
              uid: "",                       // NO UID YET
              email: widget.email,
              name: "",
              photoUrl: null,
              fromGoogle: false,
              newUser: true,                // 🔥 IMPORTANT
              phoneEditable: true,
            ),
          ),
        );
        return;
      }

      // ---------------------------
      // OTP WRONG → increase attempt count
      // ---------------------------
      final newAttempts = attempts + 1;
      await docRef.update({'attempts': newAttempts});

      if (newAttempts >= maxOtpAttempts) {
        throw 'Maximum attempts reached. Request new OTP.';
      }

      throw 'Invalid OTP. Attempts left: ${maxOtpAttempts - newAttempts}';
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _resendOtp() async {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Go back and request a new OTP')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expired =
        _expiresAt != null && DateTime.now().isAfter(_expiresAt!);
    final expiresText =
    _expiresAt != null ? "Expires at: ${_expiresAt!.toLocal()}" : "";

    return Scaffold(
      appBar: AppBar(title: const Text("Verify OTP")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("OTP sent to: ${widget.email}"),
            const SizedBox(height: 12),

            if (expiresText.isNotEmpty) Text(expiresText),
            if (expired)
              const Text("OTP expired", style: TextStyle(color: Colors.red)),

            const SizedBox(height: 20),

            TextField(
              controller: _otpCtl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Enter OTP"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _loading || expired ? null : _verifyOtp,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Verify OTP"),
            ),

            TextButton(
              onPressed: _resendOtp,
              child: const Text("Resend OTP"),
            ),
          ],
        ),
      ),
    );
  }
}