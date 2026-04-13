import 'package:adminpanel_medimeet/services/auth_services.dart';
import 'package:adminpanel_medimeet/views/admin_login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminDashboardController extends GetxController {
  final AdminAuthService _authService = AdminAuthService();
  final FirebaseFirestore _firestore  = FirebaseFirestore.instance;

  var hospitalName = ''.obs;
  var adminName    = ''.obs;
  var district     = ''.obs;
  var hospitalId   = ''.obs;

  var selectedTab = 0.obs;

  // ── Registration state ────────────────────────────────────
  var isRegistering         = false.obs;
  var regDoctorSpec         = ''.obs;
  var regDoctorWorkingDays  = <String>[].obs;
  var regDoctorFromTime     = '09:00'.obs;
  var regDoctorToTime       = '17:00'.obs;

  final List<String> doctorSpecializations = [
    'Allergist / Immunologist', 'Anesthesiologist', 'Cardiologist',
    'Cardiothoracic Surgeon', 'Colorectal Surgeon', 'Dentist',
    'Dermatologist', 'Diabetologist', 'Emergency Medicine Physician',
    'Endocrinologist', 'Family Medicine Physician', 'Gastroenterologist',
    'General Practitioner', 'General Surgeon', 'Geriatrician',
    'Gynecologist', 'Hematologist', 'Hepatologist',
    'Infectious Disease Specialist', 'Internal Medicine Physician',
    'Nephrologist', 'Neurologist', 'Neurosurgeon', 'Obstetrician',
    'Oncologist', 'Ophthalmologist', 'Orthopedic Surgeon',
    'Otolaryngologist (ENT)', 'Pathologist', 'Pediatrician',
    'Psychiatrist', 'Pulmonologist', 'Radiologist', 'Rheumatologist',
    'Sports Medicine Physician', 'Urologist', 'Vascular Surgeon',
  ];

  final List<String> nurseQualifications = [
    'ANM (Auxiliary Nurse Midwife)',
    'GNM (General Nursing & Midwifery)',
    'B.Sc Nursing',
    'M.Sc Nursing',
    'Post Basic B.Sc Nursing',
    'Pharmacist (D.Pharm)',
    'Pharmacist (B.Pharm)',
    'MLHP (Mid-Level Health Provider)',
    'Other',
  ];

  final List<String> doctorWorkingDays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'
  ];

  void toggleDoctorWorkingDay(String day) {
    if (regDoctorWorkingDays.contains(day)) {
      regDoctorWorkingDays.remove(day);
    } else {
      regDoctorWorkingDays.add(day);
    }
  }

  Future<void> selectDoctorTime(BuildContext context, bool isFrom) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
              primary: Color(0xFF8B5CF6)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final s = '${picked.hour.toString().padLeft(2, '0')}:'
                '${picked.minute.toString().padLeft(2, '0')}';
      if (isFrom) regDoctorFromTime.value = s;
      else        regDoctorToTime.value   = s;
    }
  }

  var stats        = <String, int>{}.obs;
  var statsLoading = false.obs;

  var rescheduleLoading        = false.obs;
  var totalRescheduled         = 0.obs;
  var frequentDoctors          = <Map<String, dynamic>>[].obs;
  var patientRescheduleHistory = <Map<String, dynamic>>[].obs;
  var rescheduleHistoryList    = <Map<String, dynamic>>[].obs;

  var assignmentLoading   = false.obs;
  var approvedNursesList  = <Map<String, dynamic>>[].obs;
  var approvedDoctorsList = <Map<String, dynamic>>[].obs;
  var nurseAssignments    = <Map<String, dynamic>>[].obs;

  String get _hid => _authService.hospitalId;

  @override
  void onInit() {
    super.onInit();
    _loadAdminInfo();
  }

  Future<void> _loadAdminInfo() async {
    final ok = await _authService.loadCurrentAdminInfo();
    if (!ok) {
      Get.offAll(() => const AdminLoginScreen());
      return;
    }
    hospitalName.value = _authService.hospitalName;
    hospitalId.value   = _authService.hospitalId;
    loadStats();
    _loadNurseAssignmentData();
    loadRescheduleMonitor();
  }

  void selectTab(int index) {
    final tab = index.clamp(0, 4);
    selectedTab.value = tab;
    if (tab == 0) {
      _loadNurseAssignmentData();
      loadRescheduleMonitor();
    }
    if (tab == 3) {
      _loadNurseAssignmentData();
    }
  }

  Stream<List<Map<String, dynamic>>> get pendingDoctors =>
      _streamCollection('doctors', statusFilter: 'pending');

  Stream<List<Map<String, dynamic>>> get pendingNurses =>
      _streamCollection('nurse', statusFilter: 'pending');

  Stream<List<Map<String, dynamic>>> get allDoctors =>
      _streamCollection('doctors');

  Stream<List<Map<String, dynamic>>> get allNurses =>
      _streamCollection('nurse');

  Stream<List<Map<String, dynamic>>> get allAppointments =>
      _streamCollection('appointments');

  Stream<List<Map<String, dynamic>>> get incomingReferrals {
    return _firestore
        .collection('referrals')
        .where('receivingHospitalId', isEqualTo: _hid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) {
        final data  = Map<String, dynamic>.from(d.data());
        data['uid'] = d.id;
        return data;
      }).toList();
      list.sort((a, b) {
        final ta = a['referredAt'];
        final tb = b['referredAt'];
        if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
        return 0;
      });
      return list;
    });
  }

  Stream<List<Map<String, dynamic>>> get sentReferrals {
    return _firestore
        .collection('referrals')
        .where('referringHospitalId', isEqualTo: _hid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) {
        final data  = Map<String, dynamic>.from(d.data());
        data['uid'] = d.id;
        return data;
      }).toList();
      list.sort((a, b) {
        final ta = a['referredAt'];
        final tb = b['referredAt'];
        if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
        return 0;
      });
      return list;
    });
  }

  Stream<List<Map<String, dynamic>>> _streamCollection(
    String collection, {
    String? statusFilter,
  }) {
    Query<Map<String, dynamic>> q = _firestore.collection(collection);
    if (_hid.isNotEmpty) {
      q = q.where('hospitalId', isEqualTo: _hid);
    }
    return q.snapshots().map((snap) {
      var list = snap.docs.map((d) {
        final data  = Map<String, dynamic>.from(d.data());
        data['uid'] = d.id;
        return data;
      }).toList();
      if (statusFilter != null) {
        list = list
            .where((item) =>
                (item['status'] ?? 'pending').toString() == statusFilter)
            .toList();
      }
      list.sort((a, b) {
        final ta = a['createdAt'];
        final tb = b['createdAt'];
        if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
        return 0;
      });
      return list;
    });
  }

  // ════════════════════════════════════════════════════════════
  // LOAD STATS
  // ════════════════════════════════════════════════════════════
  Future<void> loadStats() async {
    statsLoading.value = true;
    try {
      if (_hid.isNotEmpty) {
        final results = await Future.wait([
          _firestore.collection('doctors')
              .where('hospitalId', isEqualTo: _hid).get(),
          _firestore.collection('nurse')
              .where('hospitalId', isEqualTo: _hid).get(),
          _firestore.collection('appointments')
              .where('hospitalId', isEqualTo: _hid).get(),
        ]);

        final doctors      = results[0].docs;
        final nurses       = results[1].docs;
        final appointments = results[2].docs;

        final uniquePatientIds = appointments
            .map((d) {
              final data = d.data();
              return (data['patientId'] ?? data['patientUid'] ?? '').toString();
            })
            .where((id) => id.isNotEmpty)
            .toSet();

        stats.value = {
          'pendingDoctors':  doctors.where((d) =>
              (d.data()['status'] ?? 'pending') == 'pending').length,
          'pendingNurses':   nurses.where((d) =>
              (d.data()['status'] ?? 'pending') == 'pending').length,
          'approvedDoctors': doctors.where((d) =>
              (d.data()['status'] ?? '') == 'approved').length,
          'approvedNurses':  nurses.where((d) =>
              (d.data()['status'] ?? '') == 'approved').length,
          'totalPatients':   uniquePatientIds.length,
        };
      } else {
        final results = await Future.wait([
          _firestore.collection('doctors').get(),
          _firestore.collection('nurse').get(),
          _firestore.collection('appointments').get(),
        ]);

        final uniquePatientIds = results[2].docs
            .map((d) {
              final data = d.data();
              return (data['patientId'] ?? data['patientUid'] ?? '').toString();
            })
            .where((id) => id.isNotEmpty)
            .toSet();

        stats.value = {
          'pendingDoctors':  results[0].docs.where((d) =>
              (d.data()['status'] ?? 'pending') == 'pending').length,
          'pendingNurses':   results[1].docs.where((d) =>
              (d.data()['status'] ?? 'pending') == 'pending').length,
          'approvedDoctors': results[0].docs.where((d) =>
              (d.data()['status'] ?? '') == 'approved').length,
          'approvedNurses':  results[1].docs.where((d) =>
              (d.data()['status'] ?? '') == 'approved').length,
          'totalPatients':   uniquePatientIds.length,
        };
      }
    } catch (e) {
      debugPrint('loadStats error: $e');
    }
    statsLoading.value = false;
  }

  Future<void> _loadNurseAssignmentData() async {
    assignmentLoading.value = true;
    try {
      final nursesSnap = await _firestore
          .collection('nurse')
          .where('hospitalId', isEqualTo: _hid)
          .get();
      approvedNursesList.value = nursesSnap.docs
          .where((d) => (d.data()['status'] ?? '') == 'approved')
          .map((d) {
            final data  = Map<String, dynamic>.from(d.data());
            data['uid'] = d.id;
            return data;
          }).toList();

      final doctorsSnap = await _firestore
          .collection('doctors')
          .where('hospitalId', isEqualTo: _hid)
          .get();
      approvedDoctorsList.value = doctorsSnap.docs
          .where((d) => (d.data()['status'] ?? '') == 'approved')
          .map((d) {
            final data  = Map<String, dynamic>.from(d.data());
            data['uid'] = d.id;
            return data;
          }).toList();

      final assignSnap = await _firestore
          .collection('nurse_assignments')
          .where('hospitalId', isEqualTo: _hid)
          .get();
      final assignments = assignSnap.docs.map((d) {
        final data           = Map<String, dynamic>.from(d.data());
        data['assignmentId'] = d.id;
        return data;
      }).toList();
      assignments.sort((a, b) {
        final ta = a['assignedAt'];
        final tb = b['assignedAt'];
        if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
        return 0;
      });
      nurseAssignments.value = assignments;
    } catch (e) {
      debugPrint('_loadNurseAssignmentData error: $e');
      _snack('Error', 'Failed to load assignment data.', isError: true);
    }
    assignmentLoading.value = false;
  }

  Future<void> assignNurseToDoctor({
    required String nurseUid,
    required String nurseName,
    required String nurseQualification,
    required String nurseShift,
    required String doctorUid,
    required String doctorName,
    required String doctorSpecialization,
  }) async {
    final existing = await _firestore
        .collection('nurse_assignments')
        .where('nurseUid',  isEqualTo: nurseUid)
        .where('doctorUid', isEqualTo: doctorUid)
        .get();
    if (existing.docs.isNotEmpty) {
      _snack('⚠️ Already Assigned',
          '$nurseName is already assigned to Dr. $doctorName.');
      return;
    }
    try {
      await _firestore.collection('nurse_assignments').add({
        'nurseUid':             nurseUid,
        'nurseName':            nurseName,
        'nurseQualification':   nurseQualification,
        'nurseShift':           nurseShift,
        'doctorUid':            doctorUid,
        'doctorName':           doctorName,
        'doctorSpecialization': doctorSpecialization,
        'hospitalId':           _hid,
        'assignedAt':           FieldValue.serverTimestamp(),
        'status':               'active',
      });
      await _firestore.collection('nurse').doc(nurseUid).update({
        'assignedDoctors': FieldValue.arrayUnion([doctorUid]),
        'lastAssignedAt':  FieldValue.serverTimestamp(),
      });
      await _firestore.collection('doctors').doc(doctorUid).update({
        'assignedNurses': FieldValue.arrayUnion([nurseUid]),
      });
      _snack('✅ Assigned!',
          '$nurseName assigned to Dr. $doctorName successfully.');
      await _loadNurseAssignmentData();
    } catch (e) {
      _snack('Error', 'Failed to assign nurse.', isError: true);
    }
  }

  Future<void> removeAssignment({
    required String assignmentId,
    required String nurseUid,
    required String doctorUid,
    required String nurseName,
    required String doctorName,
  }) async {
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Remove Assignment',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      content: Text('Remove $nurseName from Dr. $doctorName\'s team?',
          style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            try {
              await _firestore
                  .collection('nurse_assignments')
                  .doc(assignmentId)
                  .delete();
              await _firestore.collection('nurse').doc(nurseUid).update({
                'assignedDoctors': FieldValue.arrayRemove([doctorUid]),
              });
              await _firestore.collection('doctors').doc(doctorUid).update({
                'assignedNurses': FieldValue.arrayRemove([nurseUid]),
              });
              _snack('✅ Removed', 'Assignment removed successfully.');
              await _loadNurseAssignmentData();
            } catch (e) {
              _snack('Error', 'Failed to remove assignment.', isError: true);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Remove',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }

  Future<void> loadRescheduleMonitor() async {
    rescheduleLoading.value = true;
    try {
      final doctorSnap = await _firestore
          .collection('doctors')
          .where('hospitalId', isEqualTo: _hid)
          .get();
      final doctorIds = doctorSnap.docs.map((d) => d.id).toList();

      if (doctorIds.isEmpty) {
        rescheduleHistoryList.value    = [];
        totalRescheduled.value         = 0;
        frequentDoctors.value          = [];
        patientRescheduleHistory.value = [];
        rescheduleLoading.value = false;
        return;
      }

      final allDocs = <Map<String, dynamic>>[];
      for (int i = 0; i < doctorIds.length; i += 30) {
        final chunk = doctorIds.sublist(
            i, (i + 30) > doctorIds.length ? doctorIds.length : i + 30);
        final snap = await _firestore
            .collection('rescheduleHistory')
            .where('doctorId', whereIn: chunk)
            .get();
        for (final d in snap.docs) {
          final data        = Map<String, dynamic>.from(d.data());
          data['historyId'] = d.id;
          allDocs.add(data);
        }
      }

      allDocs.sort((a, b) {
        final ta = a['rescheduledAt'];
        final tb = b['rescheduledAt'];
        if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
        return 0;
      });

      rescheduleHistoryList.value = allDocs;
      totalRescheduled.value      = allDocs.length;

      final Map<String, Map<String, dynamic>> doctorMap = {};
      for (final data in allDocs) {
        final dId   = data['doctorId']   ?? '';
        final dName = data['doctorName'] ?? 'Unknown';
        if (dId.isEmpty) continue;
        doctorMap[dId] ??= {'doctorId': dId, 'doctorName': dName, 'count': 0};
        doctorMap[dId]!['count'] = (doctorMap[dId]!['count'] as int) + 1;
      }
      final sortedDoctors = doctorMap.values.toList()
        ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
      frequentDoctors.value = sortedDoctors.take(10).toList();

      final Map<String, Map<String, dynamic>> patientMap = {};
      for (final data in allDocs) {
        final pId   = data['patientId']   ?? '';
        final pName = data['patientName'] ?? 'Unknown';
        if (pId.isEmpty) continue;
        patientMap[pId] ??= {
          'patientId': pId, 'patientName': pName,
          'count': 0, 'appointments': <Map<String, dynamic>>[],
        };
        patientMap[pId]!['count'] = (patientMap[pId]!['count'] as int) + 1;
        (patientMap[pId]!['appointments'] as List).add({
          'doctorName':  data['doctorName']  ?? '',
          'oldDate':     data['oldDate']     ?? '',
          'oldTimeSlot': data['oldTimeSlot'] ?? '',
          'newDate':     data['newDate']     ?? '',
          'newTimeSlot': data['newTimeSlot'] ?? '',
          'reason':      data['reason']      ?? '',
        });
      }
      final sortedPatients = patientMap.values.toList()
        ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
      patientRescheduleHistory.value = sortedPatients.take(20).toList();
    } catch (e) {
      _snack('Error', 'Failed to load reschedule data.', isError: true);
    }
    rescheduleLoading.value = false;
  }

  // ════════════════════════════════════════════════════════════
  // ACCEPT REFERRAL — working-day aware, stores doctor schedule
  // ════════════════════════════════════════════════════════════
  Future<void> acceptReferral({
    required String referralId,
    required String patientId,
    required String patientName,
    required String doctorUid,
    required String doctorName,
    required String assignedDate,
    required int    tokenNumber,
    required String receivingHospitalName,
    // ── Doctor schedule fields (from form) ──────────────────
    String workingHoursFrom = '',
    String workingHoursTo   = '',
    int    slotDuration     = 10,
    double consultationFee  = 0,
  }) async {
    try {
      final now = FieldValue.serverTimestamp();

      // ── 1. Resolve slot duration ───────────────────────────
      // Prefer the value passed in from the form; fall back to Firestore.
      int avgMinutesPerToken = slotDuration > 0 ? slotDuration : 10;
      if (avgMinutesPerToken == 10 && workingHoursFrom.isEmpty) {
        try {
          final docSnap = await _firestore
              .collection('doctors')
              .doc(doctorUid)
              .get();
          if (docSnap.exists) {
            avgMinutesPerToken =
                (docSnap.data()?['slotDuration'] as int?) ?? 10;
          }
        } catch (_) {}
      }

      // ── 2. Update referral status ──────────────────────────
      await _firestore.collection('referrals').doc(referralId).update({
        'status':              'accepted',
        'receivingDoctorId':   doctorUid,
        'receivingDoctorName': doctorName,
        'assignedDate':        assignedDate,
        'tokenNumber':         tokenNumber,
        'updatedAt':           now,
      });

      // ── 3. Issue token counter update ──────────────────────
      await _issueSpecificToken(
        doctorId:           doctorUid,
        date:               assignedDate,
        tokenNumber:        tokenNumber,
        avgMinutesPerToken: avgMinutesPerToken,
      );

      // ── 4. Build human-readable time slot label ────────────
      // e.g.  "Token #3  (~10:20 AM)"
      String timeSlotLabel = 'Token #$tokenNumber';
      if (workingHoursFrom.isNotEmpty && avgMinutesPerToken > 0) {
        try {
          final parts  = workingHoursFrom.split(':');
          int h = int.parse(parts[0]);
          int m = parts.length > 1 ? int.parse(parts[1]) : 0;
          final totalMin = h * 60 + m + (tokenNumber - 1) * avgMinutesPerToken;
          final eh     = (totalMin ~/ 60) % 24;
          final em     = totalMin % 60;
          final suffix = eh >= 12 ? 'PM' : 'AM';
          final hour12 = eh > 12 ? eh - 12 : (eh == 0 ? 12 : eh);
          timeSlotLabel =
              'Token #$tokenNumber  (~$hour12:${em.toString().padLeft(2, '0')} $suffix)';
        } catch (_) {}
      }

      // ── 5. Create appointment ──────────────────────────────
      await _firestore.collection('appointments').add({
        'patientId':        patientId,
        'patientName':      patientName,
        'doctorId':         doctorUid,
        'doctorName':       doctorName,
        'hospitalId':       _hid,
        'hospitalName':     receivingHospitalName,
        'date':             assignedDate,
        'tokenNumber':      tokenNumber,
        // timeSlot stores the human-readable label shown in the patient app
        'timeSlot':         timeSlotLabel,
        'tokenStatus':      'waiting',
        'appointmentType':  'Referral',
        'status':           'confirmed',
        'paymentStatus':    'unpaid',
        // ── Doctor schedule — used by patient app for gate checks ──
        'workingHoursFrom': workingHoursFrom,
        'workingHoursTo':   workingHoursTo,
        'slotDuration':     avgMinutesPerToken,
        'consultationFee':  consultationFee,
        // ── Referral flags ─────────────────────────────────────────
        'isReferral':       true,
        'referralId':       referralId,
        'amountPaid':       0,
        'remainingAmount':  0,
        'refundStatus':     'none',
        'rescheduleCount':  0,
        'createdAt':        now,
        'updatedAt':        now,
      });

      // ── 6. Notify patient ──────────────────────────────────
      if (patientId.isNotEmpty) {
        await _firestore
            .collection('patients')
            .doc(patientId)
            .collection('notifications')
            .add({
          'title':      '✅ Referral Confirmed',
          'body':       'Your referral appointment with Dr. $doctorName '
                        'has been confirmed. '
                        'Date: $assignedDate, $timeSlotLabel.',
          'type':       'referral_confirmed',
          'referralId': referralId,
          'isRead':     false,
          'createdAt':  now,
        });
      }

      _snack('✅ Referral Accepted',
          'Appointment created for $patientName — $timeSlotLabel.');
    } catch (e) {
      debugPrint('❌ acceptReferral: $e');
      _snack('Error', 'Failed to accept referral.', isError: true);
    }
  }

  Future<void> _issueSpecificToken({
    required String doctorId,
    required String date,
    required int    tokenNumber,
    required int    avgMinutesPerToken,
  }) async {
    try {
      final counterId  = '${doctorId}_$date';
      final counterRef = _firestore
          .collection('token_counters')
          .doc(counterId);

      await _firestore.runTransaction((tx) async {
        final snap = await tx.get(counterRef);

        if (!snap.exists) {
          tx.set(counterRef, {
            'doctorId':           doctorId,
            'date':               date,
            'lastIssuedToken':    tokenNumber,
            'currentToken':       0,
            'avgMinutesPerToken': avgMinutesPerToken,
            'isOnBreak':          false,
            'isEmergency':        false,
            'createdAt':          FieldValue.serverTimestamp(),
            'updatedAt':          FieldValue.serverTimestamp(),
          });
        } else {
          final current =
              (snap.data()?['lastIssuedToken'] as int?) ?? 0;
          if (tokenNumber > current) {
            tx.update(counterRef, {
              'lastIssuedToken': tokenNumber,
              'updatedAt':       FieldValue.serverTimestamp(),
            });
          }
        }
      });

      debugPrint('✅ Token counter updated: $doctorId / $date → #$tokenNumber');
    } catch (e) {
      debugPrint('❌ _issueSpecificToken error: $e');
    }
  }

  void approveUser({
    required String uid,
    required String role,
    required String name,
  }) {
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFD1FAE5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.check_circle_rounded,
              color: Color(0xFF10B981), size: 22),
        ),
        const SizedBox(width: 12),
        const Text('Approve',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ]),
      content: Text(
        'Approve $name as a ${role == 'doctor' ? 'Doctor' : 'Nurse'}?\n\n'
        'They will be able to login and access their dashboard.',
        style: const TextStyle(
            fontSize: 14, color: Color(0xFF6B7280), height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            final success =
                await _authService.approveUser(uid: uid, role: role);
            if (success) {
              loadStats();
              _snack('✅ Approved!', '$name has been approved successfully.');
            } else {
              _snack('Error', 'Failed to approve. Try again.', isError: true);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Approve',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }

  void rejectUser({
    required String uid,
    required String role,
    required String name,
  }) {
    final reasonController = TextEditingController();
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.cancel_rounded,
              color: Color(0xFFEF4444), size: 22),
        ),
        const SizedBox(width: 12),
        const Text('Reject',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ]),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reject $name\'s application?',
              style: const TextStyle(
                  fontSize: 14, color: Color(0xFF6B7280), height: 1.5)),
          const SizedBox(height: 16),
          const Text('Reason (optional)',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF374151))),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g. Invalid license number...',
                hintStyle: TextStyle(
                    color: Color(0xFFD1D5DB), fontSize: 13),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            final success = await _authService.rejectUser(
              uid:    uid,
              role:   role,
              reason: reasonController.text.trim(),
            );
            if (success) {
              loadStats();
              _snack('❌ Rejected', '$name\'s application has been rejected.');
            } else {
              _snack('Error', 'Failed to reject. Try again.', isError: true);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Reject',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }

  void markPaymentComplete({
    required String appointmentId,
    required double consultationFee,
    required String patientName,
  }) {
    if (appointmentId.trim().isEmpty) {
      _snack('Error', 'Appointment ID is missing.', isError: true);
      return;
    }
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFD1FAE5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.payments_rounded,
              color: Color(0xFF10B981), size: 22),
        ),
        const SizedBox(width: 12),
        const Text('Confirm Full Payment',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
      content: Text(
        'Has $patientName paid the remaining balance of '
        '₹${(consultationFee / 2).toStringAsFixed(0)} at the clinic?\n\n'
        'This will mark the full payment as complete.',
        style: const TextStyle(
            fontSize: 14, color: Color(0xFF6B7280), height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            try {
              await _firestore
                  .collection('appointments')
                  .doc(appointmentId)
                  .update({
                'paymentStatus':     'paid',
                'remainingAmount':    0,
                'paymentCompletedAt': FieldValue.serverTimestamp(),
                'updatedAt':          FieldValue.serverTimestamp(),
              });
              _snack('✅ Payment Complete',
                  'Full payment for $patientName has been recorded.');
            } catch (e) {
              debugPrint('markPaymentComplete error: $e');
              _snack('Error', 'Failed to update payment status.',
                  isError: true);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Yes, Mark Paid',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }

  void markRefundComplete({
    required String appointmentId,
    required double amountPaid,
    required String patientName,
  }) {
    if (appointmentId.trim().isEmpty) {
      _snack('Error',
          'Appointment ID is missing. Cannot process refund.',
          isError: true);
      return;
    }
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.currency_rupee_rounded,
              color: Color(0xFFF59E0B), size: 22),
        ),
        const SizedBox(width: 12),
        const Text('Confirm Refund',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
      content: Text(
        'Have you already processed the '
        '₹${amountPaid.toStringAsFixed(0)} refund to $patientName '
        'via Razorpay dashboard?\n\n'
        'This will notify the patient that their refund is complete.',
        style: const TextStyle(
            fontSize: 14, color: Color(0xFF6B7280), height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('No',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            try {
              await _firestore
                  .collection('appointments')
                  .doc(appointmentId)
                  .update({
                'refundStatus':      'completed',
                'paymentStatus':     'refunded',
                'refundCompletedAt': FieldValue.serverTimestamp(),
                'updatedAt':         FieldValue.serverTimestamp(),
              });
              try {
                final apptDoc = await _firestore
                    .collection('appointments')
                    .doc(appointmentId)
                    .get();
                final patientId =
                    (apptDoc.data()?['patientId'] ?? '').toString();
                if (patientId.isNotEmpty) {
                  await _firestore
                      .collection('patients')
                      .doc(patientId)
                      .collection('notifications')
                      .add({
                    'title':     '✅ Refund Processed',
                    'body':      'Your refund of ₹${amountPaid.toStringAsFixed(0)} '
                                 'has been successfully credited to your account.',
                    'type':      'refund_completed',
                    'apptId':   appointmentId,
                    'isRead':    false,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                }
              } catch (notifErr) {
                debugPrint('Refund notification error: $notifErr');
              }
              _snack('✅ Refund Completed',
                  'Refund of ₹${amountPaid.toStringAsFixed(0)} '
                  'marked as completed for $patientName.');
            } catch (e) {
              debugPrint('markRefundComplete error: $e');
              _snack('Error', 'Failed to update refund status.',
                  isError: true);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Yes, Mark Complete',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }

  void initiateRefund({
    required String appointmentId,
    required double amountPaid,
    required String patientName,
    required String patientId,
  }) {
    if (appointmentId.trim().isEmpty) {
      _snack('Error', 'Appointment ID is missing.', isError: true);
      return;
    }
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.undo_rounded,
              color: Color(0xFFEF4444), size: 22),
        ),
        const SizedBox(width: 12),
        const Text('Initiate Refund',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ]),
      content: Text(
        '$patientName paid an advance of ₹${amountPaid.toStringAsFixed(0)} '
        'for this cancelled appointment.\n\n'
        'Do you want to initiate a refund? '
        'You can then process it via your Razorpay dashboard.',
        style: const TextStyle(
            fontSize: 14, color: Color(0xFF6B7280), height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Later',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            try {
              await _firestore
                  .collection('appointments')
                  .doc(appointmentId)
                  .update({
                'refundStatus':      'requested',
                'refundRequestedAt': FieldValue.serverTimestamp(),
                'updatedAt':         FieldValue.serverTimestamp(),
              });
              if (patientId.isNotEmpty) {
                await _firestore
                    .collection('patients')
                    .doc(patientId)
                    .collection('notifications')
                    .add({
                  'title':     '🔄 Refund Initiated',
                  'body':      'Your refund of ₹${amountPaid.toStringAsFixed(0)} '
                               'has been initiated and will be credited to '
                               'your account within 5–7 business days.',
                  'type':      'refund_initiated',
                  'apptId':   appointmentId,
                  'isRead':    false,
                  'createdAt': FieldValue.serverTimestamp(),
                });
              }
              _snack('🔄 Refund Initiated',
                  'Process the ₹${amountPaid.toStringAsFixed(0)} refund '
                  'via your Razorpay dashboard, then mark it complete here.');
            } catch (e) {
              debugPrint('initiateRefund error: $e');
              _snack('Error', 'Failed to initiate refund.', isError: true);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Initiate Refund',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }

  void logout() {
    Get.dialog(AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Logout',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      content: const Text('Are you sure you want to logout?',
          style: TextStyle(color: Color(0xFF6B7280))),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel',
              style: TextStyle(color: Color(0xFF6B7280))),
        ),
        ElevatedButton(
          onPressed: () async {
            await _authService.logout();
            Get.back();
            Get.offAll(() => const AdminLoginScreen());
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Logout',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }

  // ════════════════════════════════════════════════════════════
  // REGISTER DOCTOR
  // ════════════════════════════════════════════════════════════
  Future<void> registerDoctor({
    required String       fullName,
    required String       email,
    required String       password,
    required String       specialization,
    required String       qualification,
    required String       licenseNumber,
    required List<String> workingDays,
    required String       workingHoursFrom,
    required String       workingHoursTo,
    required int          slotDuration,
    required double       consultationFee,
  }) async {
    if (fullName.isEmpty || email.isEmpty || password.isEmpty ||
        specialization.isEmpty || licenseNumber.isEmpty ||
        workingDays.isEmpty) {
      _snack('Missing Fields', 'Please fill all required fields.',
          isError: true);
      return;
    }
    if (password.length < 6) {
      _snack('Weak Password',
          'Password must be at least 6 characters.',
          isError: true);
      return;
    }
    try {
      isRegistering.value = true;
      final uid = await _createAuthUserViaAdminSDK(
          email: email.trim(), password: password.trim());
      if (uid == null) throw Exception('Could not create Auth user.');
      final now = FieldValue.serverTimestamp();
      await _firestore.collection('doctors').doc(uid).set({
        'uid':               uid,
        'fullName':          fullName.trim(),
        'email':             email.trim().toLowerCase(),
        'specialization':    specialization,
        'qualification':     qualification.trim(),
        'licenseNumber':     licenseNumber.trim(),
        'hospitalName':      hospitalName.value,
        'hospitalId':        hospitalId.value,
        'workingDays':       workingDays,
        'workingHoursFrom':  workingHoursFrom,
        'workingHoursTo':    workingHoursTo,
        'slotDuration':      slotDuration,
        'consultationFee':   consultationFee,
        'maxAppointmentsPerDay': 30,
        'profileImageUrl':   '',
        'status':            'pending',
        'isActive':          false,
        'registeredByAdmin': true,
        'adminHospitalId':   _hid,
        'createdAt':         now,
        'updatedAt':         now,
      });
      _snack('✅ Doctor Registered',
          'Dr. $fullName is pending approval. Approve from the Staff tab.');
      loadStats();
    } catch (e) {
      debugPrint('❌ registerDoctor: $e');
      _snack('Registration Failed',
          e.toString().contains('EMAIL_EXISTS') ||
                  e.toString().contains('email-already-in-use')
              ? 'This email is already registered.'
              : 'Failed to register. Please try again.',
          isError: true);
    } finally {
      isRegistering.value = false;
    }
  }

  // ════════════════════════════════════════════════════════════
  // REGISTER NURSE
  // ════════════════════════════════════════════════════════════
  Future<void> registerNurse({
    required String fullName,
    required String email,
    required String password,
    required String qualification,
    required String licenseNumber,
  }) async {
    if (fullName.isEmpty || email.isEmpty || password.isEmpty ||
        qualification.isEmpty || licenseNumber.isEmpty) {
      _snack('Missing Fields', 'Please fill all required fields.',
          isError: true);
      return;
    }
    if (password.length < 6) {
      _snack('Weak Password',
          'Password must be at least 6 characters.',
          isError: true);
      return;
    }
    try {
      isRegistering.value = true;
      final uid = await _createAuthUserViaAdminSDK(
          email: email.trim(), password: password.trim());
      if (uid == null) throw Exception('Could not create Auth user.');
      final now = FieldValue.serverTimestamp();
      await _firestore.collection('nurse').doc(uid).set({
        'uid':               uid,
        'fullName':          fullName.trim(),
        'email':             email.trim().toLowerCase(),
        'qualification':     qualification,
        'licenseNumber':     licenseNumber.trim(),
        'hospitalName':      hospitalName.value,
        'hospitalId':        hospitalId.value,
        'status':            'pending',
        'isActive':          false,
        'registeredByAdmin': true,
        'adminHospitalId':   _hid,
        'assignedDoctors':   <String>[],
        'createdAt':         now,
        'updatedAt':         now,
      });
      _snack('✅ Nurse Registered',
          '$fullName is pending approval. Approve from the Staff tab.');
      loadStats();
    } catch (e) {
      debugPrint('❌ registerNurse: $e');
      _snack('Registration Failed',
          e.toString().contains('EMAIL_EXISTS') ||
                  e.toString().contains('email-already-in-use')
              ? 'This email is already registered.'
              : 'Failed to register. Please try again.',
          isError: true);
    } finally {
      isRegistering.value = false;
    }
  }

  Future<String?> _createAuthUserViaAdminSDK({
    required String email,
    required String password,
  }) async {
    try {
      try { await Firebase.app('adminReg').delete(); } catch (_) {}
      final secondary = await Firebase.initializeApp(
        name: 'adminReg',
        options: Firebase.app().options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondary);
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
          email: email, password: password);
      final uid = cred.user!.uid;
      await secondaryAuth.signOut();
      await secondary.delete();
      return uid;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ _createAuthUserViaAdminSDK: ${e.code}');
      rethrow;
    }
  }

  void _snack(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title, message,
      snackPosition:   SnackPosition.BOTTOM,
      backgroundColor: isError ? Colors.red.shade100 : Colors.green.shade100,
      colorText:       isError ? Colors.red.shade900 : Colors.green.shade900,
      margin:          const EdgeInsets.all(16),
      borderRadius:    12,
      duration:        const Duration(seconds: 4),
    );
  }
}