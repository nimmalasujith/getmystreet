// lib/pages/uv login page.dart
import 'package:flutter/material.dart';
import 'package:getmystreet/user%20view/pages/phone_login_page.dart';

import '../../auth/a1.dart';
import '../../auth/google auth.dart';


class EntryPage extends StatelessWidget {
  const EntryPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PG App - Auth')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const SizedBox(height: 20),
          ElevatedButton(
            child: const Text('Register / Login with Email (OTP)'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmailEntryPage())),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            child: const Text('Login with Phone Number'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PhoneLoginPage())),
          ),
          const SizedBox(height: 12),
          Center(
            child: GoogleLoginButton(
              builder: (loading) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.grey.shade400)),
                  child: loading
                      ? const Row(mainAxisSize: MainAxisSize.min, children: [SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red)), SizedBox(width: 10), Text("Signing in...")])
                      : const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.login), SizedBox(width: 8), Text("Log In with Google")]),
                );
              },
              onLoginSuccess: (user) async {
                // on success Google -> RoleRedirect (RoleRedirectPage will route)
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ),
        ]),
      ),
    );
  }
}