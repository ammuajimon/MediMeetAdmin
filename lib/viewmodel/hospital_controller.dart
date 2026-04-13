import 'package:adminpanel_medimeet/services/auth_services.dart';
import 'package:adminpanel_medimeet/viewmodel/hospital_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HospitalRegistrationController extends GetxController {
  // ── Form controllers ─────────────────────────────────────────
  final adminNameCtrl = TextEditingController();
  final emailCtrl     = TextEditingController();
  final passwordCtrl  = TextEditingController();
  final confirmPwCtrl = TextEditingController();
  final phoneCtrl     = TextEditingController();
  final addressCtrl   = TextEditingController();

  // ── State ────────────────────────────────────────────────────
  var isLoading         = false.obs;
  var isPasswordVisible = false.obs;
  var isConfirmVisible  = false.obs;
  var currentStep       = 0.obs;

  // ── Selected hospital ─────────────────────────────────────────
  var selectedHospitalName = ''.obs;
  var selectedDistrict     = ''.obs;
  var selectedAddress      = ''.obs;
  var selectedPincode      = ''.obs;
  var selectedLat          = 0.0.obs;
  var selectedLng          = 0.0.obs;

  // ── Hospital search ───────────────────────────────────────────
  var searchQuery            = ''.obs;
  var selectedDistrictFilter = 'All'.obs;

  final AdminAuthService _authService = AdminAuthService();

  // ── Filtered hospitals ────────────────────────────────────────
  List<HospitalItem> get filteredHospitals {
    final q    = searchQuery.value.toLowerCase().trim();
    final dist = selectedDistrictFilter.value;
    return allKeralaHospitals.where((h) {
      final matchName     = q.isEmpty || h.name.toLowerCase().contains(q);
      final matchDistrict = dist == 'All' || h.district == dist;
      return matchName && matchDistrict;
    }).toList();
  }

  List<String> get districtList => [
        'All',
        ...{...allKeralaHospitals.map((h) => h.district)}
            .where((d) => d.isNotEmpty)
            .toList()
          ..sort()
      ];

  void togglePassword()        => isPasswordVisible.value = !isPasswordVisible.value;
  void toggleConfirmPassword() => isConfirmVisible.value  = !isConfirmVisible.value;

  void selectHospital(HospitalItem hospital) {
    selectedHospitalName.value = hospital.name;
    selectedDistrict.value     = hospital.district;
    selectedAddress.value      = hospital.address;
    selectedPincode.value      = hospital.pincode;
    selectedLat.value          = hospital.lat;
    selectedLng.value          = hospital.lng;
    if (addressCtrl.text.isEmpty) {
      addressCtrl.text = hospital.address;
    }
    currentStep.value = 1;
  }

  void goBackToHospitalPicker() => currentStep.value = 0;

  // ── Validation ────────────────────────────────────────────────
  String? validate() {
    if (selectedHospitalName.value.isEmpty) return 'Please select a hospital.';
    if (adminNameCtrl.text.trim().isEmpty)  return 'Please enter your name.';
    if (emailCtrl.text.trim().isEmpty)      return 'Please enter your email.';
    if (!GetUtils.isEmail(emailCtrl.text.trim()))
      return 'Please enter a valid email.';
    if (phoneCtrl.text.trim().isEmpty)   return 'Please enter contact phone.';
    if (passwordCtrl.text.isEmpty)       return 'Please enter a password.';
    if (passwordCtrl.text.length < 6)
      return 'Password must be at least 6 characters.';
    if (passwordCtrl.text != confirmPwCtrl.text)
      return 'Passwords do not match.';
    return null;
  }

  // ── Register ──────────────────────────────────────────────────
  Future<void> register() async {
    final error = validate();
    if (error != null) {
      Get.snackbar('Validation Error', error,
          snackPosition:   SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText:       Colors.red.shade900,
          margin:          const EdgeInsets.all(16),
          borderRadius:    12);
      return;
    }

    isLoading.value = true;

    final result = await _authService.registerHospitalAdmin(
      email:        emailCtrl.text.trim(),
      password:     passwordCtrl.text,
      hospitalName: selectedHospitalName.value,
      district:     selectedDistrict.value,
      address:      selectedAddress.value,
      pincode:      selectedPincode.value,
      contactPhone: phoneCtrl.text.trim(),
      adminName:    adminNameCtrl.text.trim(),
      lat:          selectedLat.value,
      lng:          selectedLng.value,
    );

    isLoading.value = false;

    if (result['success'] == true) {
      Get.snackbar(
        '✅ Registration Successful!',
        'Welcome, ${result['adminName']}! Your hospital admin account is ready.',
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText:       Colors.green.shade900,
        margin:          const EdgeInsets.all(16),
        borderRadius:    12,
        duration:        const Duration(seconds: 3),
      );
      await Future.delayed(const Duration(milliseconds: 600));
      Get.offAllNamed('/dashboard');
    } else {
      Get.snackbar(
        'Registration Failed',
        result['message'] ?? 'Something went wrong.',
        snackPosition:   SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText:       Colors.red.shade900,
        margin:          const EdgeInsets.all(16),
        borderRadius:    12,
        duration:        const Duration(seconds: 4),
      );
    }
  }

  @override
  void onClose() {
    adminNameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPwCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    super.onClose();
  }
}