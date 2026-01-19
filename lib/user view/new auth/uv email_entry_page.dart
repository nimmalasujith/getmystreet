// lib/pages/uv email_entry_page.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getmystreet/utilities/widgets/text_field.dart';
import '../../services/email_service.dart';
import 'package:uuid/uuid.dart';

import 'uv otp_verify_page.dart' show UVOTPVerifyPage;

const int otpLength = 4;
const int otpValidMinutes = 5;
const int maxOtpAttempts = 3;

class UVRegistration extends StatefulWidget {
  const UVRegistration({super.key});
  @override
  State<UVRegistration> createState() => _UVRegistrationState();
}

class _UVRegistrationState extends State<UVRegistration> {
  final _emailCtl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtl.dispose();
    super.dispose();
  }

  String _generateOtp(int length) {
    final rnd = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      final d = rnd.nextInt(9) + 1; // 1..9
      buffer.write(d.toString());
    }
    return buffer.toString();
  }

  Future<void> _sendOtp() async {
    final email = _emailCtl.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter email')));
      return;
    }
    setState(() => _loading = true);
    final emailService = EmailService(smtpUser:'sujithnimmala03@gmail.com', smtpPassword:  'jommccifbjyrvejq'); // replace
    try {
      final otp = _generateOtp(otpLength);
      final now = DateTime.now().toUtc();
      final expires = now.add(Duration(minutes: otpValidMinutes));
      final docRef = FirebaseFirestore.instance.collection('tempOtps').doc(const Uuid().v4());
      await docRef.set({
        'email': email,
        'otp': otp,
        'createdAt': now,
        'expiresAt': Timestamp.fromDate(expires),
        'attempts': 0,
        'used': false,
      });
      // send email - might throw
      await emailService.sendOtpEmail(to: email, otp: otp);
      Navigator.push(context, MaterialPageRoute(builder: (_) => UVOTPVerifyPage(otpDocId: docRef.id, email: email)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to send OTP: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Email Registration')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          TextFieldWidget(controller: _emailCtl,hintText: 'Email', keyboardType: TextInputType.emailAddress),
          InkWell(
            onTap: _loading ? null : _sendOtp,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 5),
              margin: EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.blueGrey.shade900,
              ),
              child: _loading ? const CircularProgressIndicator() : const Text('Send OTP',style: TextStyle(color: Colors.white,fontSize: 15,fontWeight: FontWeight.w500),)
            ),
          ),
        ]),
      ),
    );
  }
}