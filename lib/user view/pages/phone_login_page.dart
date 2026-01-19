// lib/pages/uv phone_login_page.dart
import 'package:flutter/material.dart';
import 'package:getmystreet/auth/a1.dart' hide ProfileCompletePage;
import '../../services/auth_service.dart';
import 'profile_complete_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});
  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final _phoneCtl = TextEditingController();
  final _smsCtl = TextEditingController();
  bool _loading = false;
  String? _verificationId;
  final _authService = AuthService();

  @override
  void dispose() {
    _phoneCtl.dispose();
    _smsCtl.dispose();
    super.dispose();
  }

  Future<void> _startPhoneAuth() async {
    final phone = _phoneCtl.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter phone number with country code')));
      return;
    }
    setState(() => _loading = true);
    await _authService.signInWithPhone(
      phone: phone,
      onCodeSent: (verificationId) {
        setState(() {
          _verificationId = verificationId;
          _loading = false;
        });
        // show the UI for entering SMS
      },
      onAutoVerified: (credential) async {
        // automatically signed in
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          // navigate to profile page with phone prefilled read-only
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileCompletePage(uid: user.uid, email: user.email ?? '', name: user.displayName ?? '', photoUrl: user.photoURL, fromGoogle: false, prefilledPhone: phone, phoneEditable: false)));
        }
      },
      onFailed: (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Phone new auth failed: ${e.message}')));
        setState(() => _loading = false);
      },
    );
  }

  Future<void> _confirmSmsCodeAndSignIn() async {
    final sms = _smsCtl.text.trim();
    if (_verificationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No verification in progress')));
      return;
    }
    try {
      final userCred = await _authService.signInWithPhoneCredential(_verificationId!, sms);
      final user = userCred.user!;
      // After successful sign in, navigate to profile page with phone prefilled and not editable
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileCompletePage(uid: user.uid, email: user.email ?? '', name: user.displayName ?? '', photoUrl: user.photoURL, fromGoogle: false, prefilledPhone: _phoneCtl.text.trim(), phoneEditable: false)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('SMS sign-in failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final codeInProgress = _verificationId != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Phone Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          TextField(controller: _phoneCtl, decoration: const InputDecoration(labelText: 'Phone (with country code)'), keyboardType: TextInputType.phone, enabled: !codeInProgress),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loading ? null : _startPhoneAuth, child: _loading ? const CircularProgressIndicator() : const Text('Send Code')),
          const SizedBox(height: 20),
          if (codeInProgress) ...[
            TextField(controller: _smsCtl, decoration: const InputDecoration(labelText: 'SMS Code')),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _confirmSmsCodeAndSignIn, child: const Text('Confirm code'))
          ]
        ]),
      ),
    );
  }
}