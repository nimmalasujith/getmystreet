// lib/pages/settings_page.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/shop%20view/pages/so%20settings%20page/widgets/so%20profile%20Widget.dart';
import '../../../new auth/widgets/logout widget.dart';
import '../../model/owner_model.dart';
import '../../services/firestore_service.dart';
import '../../services/owner_service.dart';
import '../../shop CRUD/create_shop_page.dart';
import 'owner_details_page.dart';

class SOSettingsPage extends StatelessWidget {
  const SOSettingsPage({Key? key}) : super(key: key);

  Future<void> _createShop(BuildContext context) async {
    final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateShopPage()));
    // if created, return true to caller so home page can refresh
    if (res == true) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    // representation of owner info + button to add shop
    return Scaffold(
      
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Settings',style: TextStyle(fontWeight: FontWeight.w500,color: Colors.blueGrey.shade900,fontSize: 16),),
              SOProfileWidget(),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.store),
                label: const Text('Add New Shop'),
                onPressed: () => _createShop(context),
              ),
              const SizedBox(height: 10),
              // Additional settings placeholders
              ListTile(
                leading: const Icon(Icons.notifications),
                title: const Text('Notifications'),
              ),
        
              SOLogOutWidget()
            ],
          ),
        ),
      ),
    );
  }
}



