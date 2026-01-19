import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/temp.dart';
import 'package:getmystreet/user%20view/new%20auth/uv%20login%20page.dart';
import 'admin view/a main page.dart';
import 'delivery view/d auth/dv Role Redirect.dart';
import 'delivery view/delivery_partner_home.dart';
import 'firebase_options.dart';
import 'new auth/so Role Redirect.dart';
import 'notification/notification_service.dart';
import 'user view/new auth/uv Role Redirect.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // await NotificationService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.orange, fontFamily: 'Roboto'),

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (!snapshot.hasData) return UVLoginPage();
          // return DeliveryFaceDetectionTestPage();
          return Selector();
        },
        // return VegetableUploadPage();},
      ),
    );
  }
}

class Selector extends StatelessWidget {
  const Selector({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              /// 🔹 Title
              const Text(
                "Choose Your Role",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                "Select how you want to use the app",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 30),

              /// 🔹 USER
              _roleCard(
                context: context,
                icon: Icons.shopping_cart_outlined,
                title: "User",
                subtitle: "Browse shops, place orders, and track delivery",
                color: Colors.blue,
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          UVRoleRedirectPage(provider: "", prefillData: {}),
                    ),
                  );
                },
              ),

              /// 🔹 SHOP OWNER
              _roleCard(
                context: context,
                icon: Icons.storefront_outlined,
                title: "Shop Owner",
                subtitle: "Manage your shop, orders, and deliveries",
                color: Colors.green,
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ShopOwnerRoleRedirectPage(
                        provider: "",
                        prefillData: {},
                        mode: '',
                      ),
                    ),
                  );
                },
              ),

              /// 🔹 DELIVERY PARTNER
              _roleCard(
                context: context,
                icon: Icons.delivery_dining_outlined,
                title: "Delivery Partner",
                subtitle: "Accept orders and deliver to customers",
                color: Colors.orange,
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DVRoleRedirectPage(provider: "", prefillData: {}),
                    ),
                  );
                },
              ),

              /// 🔹 ADMIN (optional / future)
              _roleCard(
                context: context,
                icon: Icons.admin_panel_settings_outlined,
                title: "Admin",
                subtitle: "Monitor platform activity and analytics",
                color: Colors.purple,
                onTap: () {
                  // TODO: Admin flow
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AdminMainPage(),
                    ),
                  );

                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Reusable Role Card
  Widget _roleCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              /// Icon
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),

              const SizedBox(width: 16),

              /// Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}