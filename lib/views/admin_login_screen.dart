import 'package:adminpanel_medimeet/viewmodel/admin_login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ─────────────────────────────────────────────────────────────
// AdminLoginScreen — Hospital Admin Login
// Now has "Register your hospital" link at the bottom
// ─────────────────────────────────────────────────────────────
class AdminLoginScreen extends StatelessWidget {
  const AdminLoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminLoginController());
    final size   = MediaQuery.of(context).size;
    final isWide = size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? size.width * 0.3 : 24,
              vertical: 32,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Logo ─────────────────────────────────────
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withOpacity(0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.local_hospital_rounded,
                      color: Colors.white, size: 40),
                ),
                const SizedBox(height: 24),

                // ── Title ────────────────────────────────────
                const Text('MediMeet Admin',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5)),
                const SizedBox(height: 6),
                const Text('Hospital Admin Panel',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF8B5CF6),
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                const Text('Sign in to manage your hospital',
                    style: TextStyle(
                        fontSize: 13, color: Color(0xFF94A3B8))),
                const SizedBox(height: 40),

                // ── Login Card ───────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF334155)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Email
                      _buildLabel('Email Address'),
                      const SizedBox(height: 8),
                      _buildEmailField(controller),
                      const SizedBox(height: 20),

                      // Password
                      _buildLabel('Password'),
                      const SizedBox(height: 8),
                      _buildPasswordField(controller),
                      const SizedBox(height: 32),

                      // Login button
                      _buildLoginButton(controller),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── Register your hospital ────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_business_rounded,
                            size: 18, color: Color(0xFF8B5CF6)),
                        SizedBox(width: 8),
                        Text('New to MediMeet?',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Register your hospital to manage doctors, nurses, and appointments',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: controller.goToRegister,
                        icon: const Icon(Icons.app_registration_rounded,
                            size: 16),
                        label: const Text('Register Your Hospital',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF8B5CF6),
                          side: const BorderSide(
                              color: Color(0xFF8B5CF6), width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ]),
                ),

                const SizedBox(height: 24),
                const Text('🔒  Secure hospital admin access',
                    style: TextStyle(
                        fontSize: 12, color: Color(0xFF475569))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text,
      style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF94A3B8)));

  Widget _buildEmailField(AdminLoginController controller) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: TextField(
        controller:   controller.emailController,
        keyboardType: TextInputType.emailAddress,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: const InputDecoration(
          hintText:   'admin@hospital.com',
          hintStyle:  TextStyle(color: Color(0xFF475569), fontSize: 14),
          prefixIcon: Icon(Icons.email_outlined,
              color: Color(0xFF475569), size: 20),
          border: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildPasswordField(AdminLoginController controller) {
    return Obx(() => Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: TextField(
        controller:  controller.passwordController,
        obscureText: !controller.isPasswordVisible.value,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText:   '••••••••',
          hintStyle:  const TextStyle(color: Color(0xFF475569), fontSize: 14),
          prefixIcon: const Icon(Icons.lock_outline_rounded,
              color: Color(0xFF475569), size: 20),
          suffixIcon: IconButton(
            icon: Icon(
              controller.isPasswordVisible.value
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: const Color(0xFF475569), size: 20,
            ),
            onPressed: controller.togglePassword,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    ));
  }

  Widget _buildLoginButton(AdminLoginController controller) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: controller.isLoading.value ? null : controller.login,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8B5CF6),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 0,
          disabledBackgroundColor:
              const Color(0xFF8B5CF6).withOpacity(0.5),
        ),
        child: controller.isLoading.value
            ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : const Text('Sign In to Admin Panel',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3)),
      ),
    ));
  }
}