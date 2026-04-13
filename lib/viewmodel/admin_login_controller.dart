import 'package:adminpanel_medimeet/services/auth_services.dart';
import 'package:adminpanel_medimeet/views/hospital_register_screen_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminLoginController extends GetxController {
  final emailController    = TextEditingController();
  final passwordController = TextEditingController();

  var isLoading         = false.obs;
  var isPasswordVisible = false.obs;

  final AdminAuthService _authService = AdminAuthService();

  void togglePassword() => isPasswordVisible.value = !isPasswordVisible.value;

  Future<void> login() async {
    final email    = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Missing Fields', 'Please enter email and password.',
          snackPosition:   SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText:       Colors.red.shade900,
          margin:          const EdgeInsets.all(16),
          borderRadius:    12);
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Invalid Email', 'Please enter a valid email address.',
          snackPosition:   SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText:       Colors.red.shade900,
          margin:          const EdgeInsets.all(16),
          borderRadius:    12);
      return;
    }

    isLoading.value = true;

    final result = await _authService.loginAdmin(
      email:    email,
      password: password,
    );

    isLoading.value = false;

    if (result['success'] == true) {
      // ✅ Fixed: use 'name' and 'hospitalName' keys
      final name         = result['name']         ?? '';
      final hospitalName = result['hospitalName'] ?? '';
      final greeting     = hospitalName.isNotEmpty
          ? 'Hello $name — $hospitalName'
          : 'Hello $name';

      Get.snackbar(
        'Welcome! 👋',
        greeting,
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText:       Colors.green.shade900,
        margin:          const EdgeInsets.all(16),
        borderRadius:    12,
        duration:        const Duration(seconds: 2),
      );
      await Future.delayed(const Duration(milliseconds: 400));
      Get.offAllNamed('/dashboard');
    } else {
      Get.snackbar(
        'Login Failed',
        result['message'] ?? 'Something went wrong.',
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText:       Colors.red.shade900,
        margin:          const EdgeInsets.all(16),
        borderRadius:    12,
        duration:        const Duration(seconds: 3),
      );
    }
  }

  void goToRegister() {
    Get.to(() => const HospitalRegistrationScreen());
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}