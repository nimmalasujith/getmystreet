// lib/pages/uv login page.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/utilities/widgets/text_field.dart';


import 'dv email_entry_page.dart';
import 'dv phone_login_page.dart';
import 'services/google auth.dart';
import 'dv Role Redirect.dart';

class DVLoginPage extends StatefulWidget {
  bool isPhone;
   DVLoginPage({this.isPhone = true});

  @override
  State<DVLoginPage> createState() => _DVLoginPageState();
}

class _DVLoginPageState extends State<DVLoginPage> {
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();

  bool _loading = false;

  Future<void> _login() async {
    final email = _emailCtl.text.trim();
    final pass = _passCtl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter email & password")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final cred = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: pass);

      // SUCCESS → redirect to home
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>DVRoleRedirectPage(provider: "", prefillData: {}, )));

    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Login failed: ${e.message}")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(height: 20),

              Column(
                children: [
                  Container(
                    height: 150,
                    width: 150,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage("assets/logo.png"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Text(
                    "Get MY Street - GMS",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.blueGrey.shade900,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Welcome, User!",
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Column(
                children: [
                  TextFieldWidget(hintText: "email",controller: _emailCtl,),
                  TextFieldWidget(hintText: "password",controller: _passCtl,),
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DVForgotPasswordPage(),
                        ),
                      ),
                      child: Text(
                        "Forgot Password?",
                        style: TextStyle(
                          color: Colors.blueGrey.shade900,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  InkWell(
                    onTap: _loading ? null : _login,
                    child: Container(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: Colors.blueGrey.shade900,
                      ),
                      child: _loading
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        "Login",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60.0),
                child: Row(children: [Expanded(child: Divider()), Text(" or Login with "), Expanded(child: Divider())]),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: UVGoogleLoginButton(
                      builder: (loading) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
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
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.red,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text("Signing in..."),
                            ],
                          )
                              : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.login),
                              SizedBox(width: 8),
                              Text("Log In with Google"),
                            ],
                          ),
                        );
                      },
                      onLoginSuccess: (user) async {
                        // on success Google -> RoleRedirect (RoleRedirectPage will route)
                        Navigator.pushReplacementNamed(context, '/');
                      },
                    ),
                  ),
                  if(widget.isPhone)InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) =>  DVPhoneLoginPage()),
                    ),
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: Icon(Icons.phone)
                      ,
                    ),
                  )
                ],
              ),

              const SizedBox(height: 20),



              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DVRegistration()),
                  );
                },
                child: const Text.rich(
                  TextSpan(
                    text: "You Don't Have Account? ",  // normal text
                    style: TextStyle(color: Colors.black),
                    children: [
                      TextSpan(
                        text: "Register",              // 🔴 only this is red
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

            ],
          ),
        ),
      ),
    );
  }
}

class DVForgotPasswordPage extends StatefulWidget {
  const DVForgotPasswordPage({super.key});

  @override
  State<DVForgotPasswordPage> createState() => _DVForgotPasswordPageState();
}

class _DVForgotPasswordPageState extends State<DVForgotPasswordPage> {
  final _emailCtl = TextEditingController();
  bool _loading = false;

  Future<void> _resetPassword() async {
    final email = _emailCtl.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Enter your email")));
      return;
    }

    setState(() => _loading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Reset link sent to your email!"),
        ),
      );

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextFieldWidget(
              controller: _emailCtl,
              hintText: "Enter your email",
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _resetPassword,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Send Reset Link"),
            ),
          ],
        ),
      ),
    );
  }
}
