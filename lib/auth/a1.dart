// main.dart
import 'dart:async';
import 'dart:math';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';
import 'package:uuid/uuid.dart';
import 'google auth.dart';


/// ---------- CONFIG ----------
const int otpLength = 4;
const int otpValidMinutes = 5;
const int maxOtpAttempts = 3;
/// ----------------------------


/// ENTRY PAGE: Choose Email or Google
class EntryPage extends StatelessWidget {
  const EntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PG App - Auth')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text('Register / Login with Email (OTP)'),
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const EmailEntryPage()));
              },
            ),
            const SizedBox(height: 12),
            Center(
              child: GoogleLoginButton(
                builder: (loading) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: loading
                        ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red),
                        ),
                        SizedBox(width: 10),
                        Text("Signing in..."),
                      ],
                    )
                        : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(FontAwesomeIcons.google, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Text("Log In with Google"),
                      ],
                    ),
                  );
                },
                onLoginSuccess: (user) async {
                  print("object");
                  // if (!context.mounted) return; // <-- IMPORTANT FIX

                  final uid = user.uid;

                  // Check Firestore user record
                  final doc = await FirebaseFirestore.instance
                      .collection("users")
                      .doc(uid)
                      .get();

                  // if (!context.mounted) return;

                  if (doc.exists) {
                    // Navigator.pushReplacement(
                    //   context,
                    //   MaterialPageRoute(builder: (_) => DemoHome()),
                    // );
                    return;
                  }

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfileCompletePage(
                        uid: uid,
                        email: user.email ?? "",
                        name: user.displayName ?? "",
                        photoUrl: user.photoURL,
                        fromGoogle: true,
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

}

/// EMAIL ENTRY PAGE
class EmailEntryPage extends StatefulWidget {
  const EmailEntryPage({super.key});
  @override
  State<EmailEntryPage> createState() => _EmailEntryPageState();
}

class _EmailEntryPageState extends State<EmailEntryPage> {
  final _emailCtl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final email = _emailCtl.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter email')));
      return;
    }
    setState(() => _loading = true);

    try {
      // Generate OTP: 4 digits, each from 1..9
      final otp = _generateOtp(otpLength);
      final now = DateTime.now().toUtc();
      final expires = now.add(Duration(minutes: otpValidMinutes));

      // Save temp OTP in Firestore
      final docRef = FirebaseFirestore.instance
          .collection('tempOtps')
          .doc(const Uuid().v4());
      await docRef.set({
        'email': email,
        'otp': otp,
        'createdAt': now,
        'expiresAt': expires,
        'attempts': 0,
        'used': false,
      });

      // Send OTP by email
      await _sendEmailUsingClient(email, otp);

      // navigate to OTP verify screen with doc id
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OTPVerifyPage(otpDocId: docRef.id, email: email),
        ),
      );
    } catch (e) {
      debugPrint('Send OTP error: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to send OTP: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  String _generateOtp(int length) {
    final rnd = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      final d = rnd.nextInt(9) + 1; // 1..9 (no zero)
      buffer.write(d.toString());
    }
    return buffer.toString();
  }

  // WARNING: This example sends email directly from client using SMTP.
  // For production use a Cloud Function / secure backend to avoid exposing credentials.
  Future<void> _sendEmailUsingClient(String mail, String otp) async {
    final smtpServer = gmail('sujithnimmala03@gmail.com', 'jommccifbjyrvejq');
    final message = Message()
      ..from = Address('sujithnimmala03@gmail.com')
      ..recipients.add(mail)
      ..subject = 'OTP from NS Ideas'
      ..text = 'Your Otp : $otp';

    try {
      final sendReport = await send(message, smtpServer);
      print('Message sent: ${sendReport.toString()}');
    } catch (e) {
      print('Error sending email: $e');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Email Registration')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          TextField(
            controller: _emailCtl,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loading ? null : _sendOtp,
            child: _loading ? const CircularProgressIndicator() : const Text('Send OTP'),
          ),
        ]),
      ),
    );
  }
}

/// OTP VERIFY PAGE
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
  Timer? _expiryTimer;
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
        setState(() {
          _expiresAt = ts.toDate().toLocal();
        });
        final diff = _expiresAt!.difference(DateTime.now());
        if (!diff.isNegative) {
          _expiryTimer?.cancel();
          _expiryTimer = Timer(diff, () {
            setState(() {});
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _otpCtl.dispose();
    _expiryTimer?.cancel();
    super.dispose();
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
      final String otp = data['otp'] as String;
      final bool used = data['used'] as bool? ?? false;
      final int attempts = data['attempts'] as int? ?? 0;
      final ts = data['expiresAt'] as Timestamp?;
      final expiresAt = ts?.toDate().toUtc();

      if (used) throw 'OTP already used. Request a new one.';
      if (expiresAt != null && DateTime.now().toUtc().isAfter(expiresAt)) {
        throw 'OTP expired. Request a new one.';
      }
      if (attempts >= maxOtpAttempts) {
        throw 'Maximum attempts reached. Request new OTP.';
      }

      if (entered == otp) {
        // mark used, create Firebase user and continue profile collect
        await docRef.update({'used': true});
        // Create or sign-in a Firebase user with email/passwordless approach:
        // We'll create a Firebase Auth user with temporary password (or custom token).
        // Simpler approach: use Firebase anonymous -> link with email credential.
        // But since you asked for password creation step later, we'll create a new user
        // using FirebaseAuth.createUserWithEmailAndPassword with a random password,
        // then let user set password later if desired. But you told not to save password
        // in Firestore, which we won't.
        final email = widget.email;
        final randomPwd = _randomPassword();
        UserCredential cred;
        try {
          // Try sign up
          cred = await FirebaseAuth.instance
              .createUserWithEmailAndPassword(email: email, password: randomPwd);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'email-already-in-use') {
            // existing account (maybe Google). Sign-in using signInWithEmailAndPassword with randomPwd will fail,
            // so we fallback to send signIn link or just signInAnonymously then link? Simpler:
            // We'll sign in with email/password by trying to sign in with the email using a "custom" flow.
            // But that's complex. Instead we attempt to signInWithEmailAndPassword (assuming user knows password).
            // For clarity and reliability: if email already exists, sign-in is required by user.
            // For now throw instructive message.
            throw 'Email already in use. Please sign in via Google or use password sign-in.';
          } else {
            rethrow;
          }
        }

        final user = cred.user!;
        // Save user details via a profile completion screen
        await Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => ProfileCompletePage(
                  uid: user.uid,
                  email: user.email ?? email,
                  name: '',
                  photoUrl: null,
                  fromGoogle: false,
                )));
        return;
      } else {
        // increment attempts
        final newAttempts = attempts + 1;
        await docRef.update({'attempts': newAttempts});
        if (newAttempts >= maxOtpAttempts) {
          throw 'Maximum attempts reached (3). Please request a new OTP.';
        }
        throw 'Invalid OTP. Attempts left: ${maxOtpAttempts - newAttempts}';
      }
    } catch (e) {
      debugPrint('OTP verify error: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  String _randomPassword() {
    // random temp password; user can reset/set password later
    final rnd = Random.secure();
    final chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*()';
    return List.generate(12, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  Future<void> _resendOtp() async {
    // For simplicity: create new tempOtp doc and send a new email.
    // Inform user to navigate back and request again.
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Go back and request a new OTP')));
  }

  @override
  Widget build(BuildContext context) {
    final expired = _expiresAt != null && DateTime.now().isAfter(_expiresAt!);
    final expiresText = _expiresAt != null
        ? 'Expires at: ${_expiresAt!.toLocal().toString()}'
        : '';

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
          TextField(
            controller: _otpCtl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Enter OTP'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loading || expired ? null : _verifyOtp,
            child: _loading ? const CircularProgressIndicator() : const Text('Verify OTP'),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: _resendOtp, child: const Text('Resend OTP'))
        ]),
      ),
    );
  }
}

/// PROFILE COMPLETE PAGE (collect name, phone, age, optional photo)
class ProfileCompletePage extends StatefulWidget {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final bool fromGoogle;
  const ProfileCompletePage({
    required this.uid,
    required this.email,
    required this.name,
    required this.photoUrl,
    required this.fromGoogle,
    super.key,
  });

  @override
  State<ProfileCompletePage> createState() => _ProfileCompletePageState();
}

class _ProfileCompletePageState extends State<ProfileCompletePage> {
  final _nameCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _ageCtl = TextEditingController();
  File? _pickedImage;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtl.text = widget.name;
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _phoneCtl.dispose();
    _ageCtl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (x != null) {
      setState(() {
        _pickedImage = File(x.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameCtl.text.trim();
    final phone = _phoneCtl.text.trim();
    final ageTxt = _ageCtl.text.trim();
    if (name.isEmpty || phone.isEmpty || ageTxt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name, phone & age are mandatory')));
      return;
    }
    final age = int.tryParse(ageTxt);
    if (age == null || age <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter valid age')));
      return;
    }

    setState(() => _loading = true);

    try {
      String? photoUrl = widget.photoUrl;
      if (_pickedImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('user_photos')
            .child('${widget.uid}_${DateTime.now().millisecondsSinceEpoch}');
        await ref.putFile(_pickedImage!);
        photoUrl = await ref.getDownloadURL();
      }

      final docRef = FirebaseFirestore.instance.collection('users').doc(widget.uid);
      await docRef.set({
        'userId': widget.uid,
        'email': widget.email,
        'name': name,
        'phone': phone,
        'age': age,
        'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Navigate to home page
      // Navigator.pushAndRemoveUntil(
      //   context,
      //   MaterialPageRoute(builder: (_) => DemoHome()),
      //       (route) => false,
      // );
    } catch (e) {
      debugPrint('Save profile error: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoPreview = _pickedImage != null
        ? Image.file(_pickedImage!, width: 100, height: 100, fit: BoxFit.cover)
        : (widget.photoUrl != null
        ? Image.network(widget.photoUrl!, width: 100, height: 100, fit: BoxFit.cover)
        : const Icon(Icons.person, size: 100));

    return Scaffold(
      appBar: AppBar(title: const Text('Complete Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          photoPreview,
          TextButton(onPressed: _pickImage, child: const Text('Pick Photo (optional)')),
          TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Name')),
          TextField(controller: _phoneCtl, decoration: const InputDecoration(labelText: 'Phone'), keyboardType: TextInputType.phone),
          TextField(controller: _ageCtl, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loading ? null : _saveProfile, child: _loading ? const CircularProgressIndicator() : const Text('Save')),
        ]),
      ),
    );
  }
}

