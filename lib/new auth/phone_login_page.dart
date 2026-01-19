// lib/pages/uv phone_login_page.dart
import 'package:flutter/material.dart';
import 'package:getmystreet/auth/a1.dart' hide ProfileCompletePage;
import 'package:getmystreet/services/auth_service.dart';
import 'package:getmystreet/utilities/widgets/text_field.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'profile_complete_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:intl_phone_field/intl_phone_field.dart';

class SOPhoneLoginPage extends StatefulWidget {
  const SOPhoneLoginPage({super.key});

  @override
  State<SOPhoneLoginPage> createState() => _SOPhoneLoginPageState();
}

class _SOPhoneLoginPageState extends State<SOPhoneLoginPage> {
  final _smsCtl = TextEditingController();
  String _fullPhone = "";
  bool _loading = false;
  String? _verificationId;

  final _authService = AuthService();

  Future<void> _startPhoneAuth() async {
    if (_fullPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter phone number")),
      );
      return;
    }

    setState(() => _loading = true);

    await _authService.signInWithPhone(
      phone: _fullPhone,
      onCodeSent: (verificationId) {
        setState(() {
          _verificationId = verificationId;
          _loading = false;
        });
      },
      onAutoVerified: (credential) async {
        final user = FirebaseAuth.instance.currentUser;

        if (user != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => SOProfileCompletePage(
                uid: user.uid,
                email: user.email ?? "",
                name: user.displayName ?? "",
                photoUrl: user.photoURL,
                fromGoogle: false,
                prefilledPhone: _fullPhone,
                phoneEditable: false,
              ),
            ),
          );
        }
      },
      onFailed: (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Phone new auth failed: ${e.message}")),
        );
        setState(() => _loading = false);
      },
    );
  }


  bool _confirming = false;
  Future<void> _confirmSmsCodeAndSignIn() async {
    final sms = _smsCtl.text.trim();

    if (_verificationId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("No verification in progress")));
      return;
    }

    setState(() => _confirming = true);

    try {
      final userCred =
      await _authService.signInWithPhoneCredential(_verificationId!, sms);

      final user = userCred.user!;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SOProfileCompletePage(
            uid: user.uid,
            email: user.email ?? "",
            name: user.displayName ?? "",
            photoUrl: user.photoURL,
            fromGoogle: false,
            prefilledPhone: _fullPhone,
            phoneEditable: false,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("SMS verification failed: $e")));
    } finally {
      setState(() => _confirming = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final inVerification = _verificationId != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Phone Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 6),
              padding: EdgeInsets.only(
                left: 12,
                right: 12,
                bottom: 2,
                top: 2
              ),
              decoration: BoxDecoration(
                color: Colors.blueGrey.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                // boxShadow: [
                //
                //     BoxShadow(
                //       color: theme.colorScheme.primary.withOpacity(0.08),
                //       blurRadius: 5,
                //       offset: const Offset(0, 2),
                //     ),
                // ],
              ),

              child: IntlPhoneField(
                initialCountryCode: "IN",
                disableLengthCheck: true,           // remove "Invalid number"
                showDropdownIcon: false,
                decoration: const InputDecoration(
                  hintText: "Phone Number",
                  border: InputBorder.none,
                ),
                onChanged: (phone) {
                  _fullPhone = phone.completeNumber; // +91xxxxxxxxxx
                },
                enabled: !inVerification,



              ),
            ),

            const SizedBox(height: 20),

            InkWell(
              onTap: _loading ? null : _startPhoneAuth,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: _loading
                      ? Colors.blueGrey.shade700
                      : Colors.blueGrey.shade900,
                ),
                child: _loading
                    ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      "Sending...",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                )
                    : const Text(
                  "Send Code",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (inVerification) ...[
              TextFieldWidget(
                controller: _smsCtl,
                keyboardType: TextInputType.number,
                  hintText: "SMS Code",
              ),
              const SizedBox(height: 15),
              InkWell(
                onTap: _confirming ? null : _confirmSmsCodeAndSignIn,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: _confirming
                        ? Colors.blueGrey.shade700
                        : Colors.blueGrey.shade900,
                  ),
                  child: _confirming
                      ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        "Verifying...",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  )
                      : const Text(
                    "Confirm Code",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              )

            ]
          ],
        ),
      ),
    );
  }
}