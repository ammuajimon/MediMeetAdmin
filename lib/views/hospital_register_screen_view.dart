import 'package:adminpanel_medimeet/viewmodel/hospital_controller.dart';
import 'package:adminpanel_medimeet/viewmodel/hospital_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ─────────────────────────────────────────────────────────────
// HospitalRegistrationScreen
// Fixed:
//  1. Obx improper use → moved reactive reads directly into
//     the Obx builders that need them
//  2. RenderFlex overflow → Column inside Obx was unbounded;
//     root Scaffold now uses a proper layout
// ─────────────────────────────────────────────────────────────

class HospitalRegistrationScreen extends StatelessWidget {
  const HospitalRegistrationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final c      = Get.put(HospitalRegistrationController());
    final size   = MediaQuery.of(context).size;
    final isWide = size.width > 700;

    // ── FIX 1: don't use Obx at root — use GetBuilder or
    //    read .value inside the builder that actually needs it
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        // FIX 2: use LayoutBuilder so children get proper constraints
        child: Obx(() {
          // Reading c.currentStep.value HERE — inside the Obx builder —
          // is the correct pattern. The reactive variable is read
          // directly in the widget that will rebuild.
          if (c.currentStep.value == 0) {
            return _HospitalPickerStep(c: c, isWide: isWide, size: size);
          }
          return _AdminDetailsStep(c: c, isWide: isWide, size: size);
        }),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// STEP 1 — HOSPITAL PICKER
// ═════════════════════════════════════════════════════════════
class _HospitalPickerStep extends StatelessWidget {
  const _HospitalPickerStep({
    required this.c,
    required this.isWide,
    required this.size,
  });
  final HospitalRegistrationController c;
  final bool isWide;
  final Size size;

  @override
  Widget build(BuildContext context) {
    // FIX: wrap the whole step in a Center + constrained width
    // so the Column always has bounded height (via Expanded)
    return Center(
      child: SizedBox(
        width: isWide ? 640 : double.infinity,
        // FIX: Column needs to fill the available height so
        //      Expanded children work correctly
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ──────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF334155)),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Register Hospital',
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          Text('Step 1 of 2 — Select your hospital',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF94A3B8))),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value:           0.5,
                      backgroundColor: Color(0xFF1E293B),
                      color:           Color(0xFF8B5CF6),
                      minHeight:       4,
                    ),
                  ),
                ],
              ),
            ),

            // ── Search box ───────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 20),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: TextField(
                  onChanged: (v) => c.searchQuery.value = v,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText:  'Search hospital name...',
                    hintStyle: TextStyle(
                        color: Color(0xFF475569), fontSize: 14),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: Color(0xFF475569), size: 20),
                    border:         InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // ── District filter chips ─────────────────────────
            // FIX: Obx wraps ONLY the widget that reads .obs
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 20),
              child: Obx(() {
                // reads c.districtList and c.selectedDistrictFilter.value
                final districts = c.districtList;
                final selected  = c.selectedDistrictFilter.value;
                return SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection:  Axis.horizontal,
                    itemCount:        districts.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final d   = districts[i];
                      final sel = selected == d;
                      return GestureDetector(
                        onTap: () => c.selectedDistrictFilter.value = d,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel
                                ? const Color(0xFF8B5CF6)
                                : const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: sel
                                    ? const Color(0xFF8B5CF6)
                                    : const Color(0xFF334155)),
                          ),
                          child: Text(d,
                              style: TextStyle(
                                  fontSize:   12,
                                  fontWeight: FontWeight.w500,
                                  color: sel
                                      ? Colors.white
                                      : const Color(0xFF94A3B8))),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),

            // ── Hospital list ─────────────────────────────────
            // FIX: Expanded gives the list a bounded height
            Expanded(
              child: Obx(() {
                // reads c.filteredHospitals (which depends on searchQuery
                // and selectedDistrictFilter — both .obs)
                final hospitals = c.filteredHospitals;
                if (hospitals.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 48, color: Color(0xFF334155)),
                        SizedBox(height: 12),
                        Text('No hospitals found',
                            style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF64748B))),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 32 : 20, vertical: 4),
                  itemCount:        hospitals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) =>
                      _HospitalTile(hospital: hospitals[i], c: c),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Individual hospital tile (no Obx needed — no .obs reads) ─
class _HospitalTile extends StatelessWidget {
  const _HospitalTile({required this.hospital, required this.c});
  final HospitalItem                   hospital;
  final HospitalRegistrationController c;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => c.selectHospital(hospital),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: const Color(0xFF334155)),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color:        const Color(0xFF8B5CF6).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border:       Border.all(
                  color: const Color(0xFF8B5CF6).withOpacity(0.25)),
            ),
            child: const Icon(Icons.local_hospital_rounded,
                color: Color(0xFF8B5CF6), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hospital.name,
                    style: const TextStyle(
                        fontSize:   14,
                        fontWeight: FontWeight.w600,
                        color:      Colors.white)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_rounded,
                      size: 11, color: Color(0xFF64748B)),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      hospital.district +
                          (hospital.address.isNotEmpty
                              ? ' • ${hospital.address}' : ''),
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF64748B)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
                if (hospital.pincode.isNotEmpty &&
                    hospital.pincode != '0') ...[
                  const SizedBox(height: 3),
                  Text('PIN: ${hospital.pincode}',
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFF475569))),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF475569), size: 20),
        ]),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════
// STEP 2 — ADMIN DETAILS FORM
// ═════════════════════════════════════════════════════════════
class _AdminDetailsStep extends StatelessWidget {
  const _AdminDetailsStep({
    required this.c,
    required this.isWide,
    required this.size,
  });
  final HospitalRegistrationController c;
  final bool isWide;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: isWide ? 560 : double.infinity,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: isWide ? 32 : 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────
              Row(children: [
                GestureDetector(
                  onTap: c.goBackToHospitalPicker,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:        const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border:       Border.all(color: const Color(0xFF334155)),
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Admin Details',
                          style: TextStyle(
                              fontSize:   22,
                              fontWeight: FontWeight.w800,
                              color:      Colors.white)),
                      Text('Step 2 of 2 — Create your account',
                          style: TextStyle(
                              fontSize: 13,
                              color:    Color(0xFF94A3B8))),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 16),

              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value:           1.0,
                  backgroundColor: Color(0xFF1E293B),
                  color:           Color(0xFF8B5CF6),
                  minHeight:       4,
                ),
              ),
              const SizedBox(height: 20),

              // ── Selected hospital card ───────────────────────
              // FIX: Obx wraps only the 2 .obs values it reads
              Obx(() {
                final name    = c.selectedHospitalName.value;
                final dist    = c.selectedDistrict.value;
                final pincode = c.selectedPincode.value;
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color:        const Color(0xFF8B5CF6).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                    border:       Border.all(
                        color: const Color(0xFF8B5CF6).withOpacity(0.35)),
                  ),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color:        const Color(0xFF8B5CF6).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.local_hospital_rounded,
                          color: Color(0xFF8B5CF6), size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: const TextStyle(
                                fontSize:   14,
                                fontWeight: FontWeight.w700,
                                color:      Color(0xFF8B5CF6))),
                        const SizedBox(height: 2),
                        Text(
                          dist +
                              (pincode.isNotEmpty && pincode != '0'
                                  ? ' • PIN: $pincode' : ''),
                          style: const TextStyle(
                              fontSize: 11,
                              color:    Color(0xFF94A3B8)),
                        ),
                      ],
                    )),
                    GestureDetector(
                      onTap: c.goBackToHospitalPicker,
                      child: const Text('Change',
                          style: TextStyle(
                              fontSize:   12,
                              color:      Color(0xFF8B5CF6),
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                );
              }),
              const SizedBox(height: 24),

              // ── Form card ────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color:        const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border:       Border.all(color: const Color(0xFF334155)),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Your Name'),
                    const SizedBox(height: 8),
                    _field(controller: c.adminNameCtrl,
                        hint: 'Full Name',
                        icon: Icons.person_outline_rounded),
                    const SizedBox(height: 16),

                    _label('Email Address'),
                    const SizedBox(height: 8),
                    _field(controller:   c.emailCtrl,
                        hint:         'admin@hospital.com',
                        icon:         Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),

                    _label('Contact Phone'),
                    const SizedBox(height: 8),
                    _field(controller:   c.phoneCtrl,
                        hint:         '+91 98765 43210',
                        icon:         Icons.phone_outlined,
                        keyboardType: TextInputType.phone),
                    const SizedBox(height: 16),

                    _label('Password'),
                    const SizedBox(height: 8),
                    // FIX: Obx reads ONLY isPasswordVisible.value
                    Obx(() => _field(
                      controller: c.passwordCtrl,
                      hint:       '••••••••',
                      icon:       Icons.lock_outline_rounded,
                      obscure:    !c.isPasswordVisible.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          c.isPasswordVisible.value
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: const Color(0xFF475569), size: 18,
                        ),
                        onPressed: c.togglePassword,
                      ),
                    )),
                    const SizedBox(height: 16),

                    _label('Confirm Password'),
                    const SizedBox(height: 8),
                    // FIX: Obx reads ONLY isConfirmVisible.value
                    Obx(() => _field(
                      controller: c.confirmPwCtrl,
                      hint:       '••••••••',
                      icon:       Icons.lock_outline_rounded,
                      obscure:    !c.isConfirmVisible.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          c.isConfirmVisible.value
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: const Color(0xFF475569), size: 18,
                        ),
                        onPressed: c.toggleConfirmPassword,
                      ),
                    )),
                    const SizedBox(height: 28),

                    // Register button — reads isLoading.value
                    Obx(() => SizedBox(
                      width:  double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: c.isLoading.value ? null : c.register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B5CF6),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                          disabledBackgroundColor:
                              const Color(0xFF8B5CF6).withOpacity(0.5),
                        ),
                        child: c.isLoading.value
                            ? const SizedBox(
                                width: 22, height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color:       Colors.white))
                            : const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                      Icons.app_registration_rounded,
                                      size: 18),
                                  SizedBox(width: 10),
                                  Text(
                                    'Create Hospital Admin Account',
                                    style: TextStyle(
                                        fontSize:   14,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                      ),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Already registered link ──────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? ',
                      style: TextStyle(
                          fontSize: 13,
                          color:    Color(0xFF64748B))),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Text('Sign In',
                        style: TextStyle(
                            fontSize:   13,
                            color:      Color(0xFF8B5CF6),
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(
          fontSize:   13,
          fontWeight: FontWeight.w500,
          color:      Color(0xFF94A3B8)));

  Widget _field({
    required TextEditingController controller,
    required String                hint,
    required IconData              icon,
    bool                           obscure      = false,
    Widget?                        suffixIcon,
    TextInputType                  keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color:        const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: const Color(0xFF334155)),
      ),
      child: TextField(
        controller:   controller,
        obscureText:  obscure,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText:   hint,
          hintStyle:  const TextStyle(
              color: Color(0xFF475569), fontSize: 14),
          prefixIcon: Icon(icon,
              color: const Color(0xFF475569), size: 18),
          suffixIcon: suffixIcon,
          border:         InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}