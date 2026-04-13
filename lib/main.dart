import 'package:adminpanel_medimeet/views/admin_dashboard_Screen.dart';
import 'package:adminpanel_medimeet/views/admin_login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final User? currentUser = FirebaseAuth.instance.currentUser;

  runApp(MedimeetAdminApp(
    startScreen: currentUser != null
        ? const AdminDashboardScreen()
        : const AdminLoginScreen(),
  ));
}

class MedimeetAdminApp extends StatelessWidget {
  final Widget startScreen;
  const MedimeetAdminApp({Key? key, required this.startScreen})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Medimeet Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.purple,
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        fontFamily: 'Poppins',
      ),
      home: startScreen,
      getPages: [
        GetPage(name: '/login',     page: () => const AdminLoginScreen()),
        GetPage(name: '/dashboard', page: () => const AdminDashboardScreen()),
      ],
    );
  }
}