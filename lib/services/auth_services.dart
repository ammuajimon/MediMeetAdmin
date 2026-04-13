import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

class AdminAuthService {
  static final AdminAuthService _instance = AdminAuthService._internal();
  factory AdminAuthService() => _instance;
  AdminAuthService._internal();

  final FirebaseAuth      _auth      = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _projectId = 'medimeet-1befe';

  static const String _serviceAccountEmail =
      'firebase-adminsdk-fbsvc@medimeet-1befe.iam.gserviceaccount.com';

  static const String _privateKey = '''-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQCYhN/Ck+l4W7qc\nkIP6GFzExTLXuHitioqsDYY2eiGzpIzKhU01RItIeUhzkkjIaBm58Vkpc4qCpcE5\n/mU01mC0mKh6n4YkqeMQ/5oITiqjrAUe/G6Le2yWli0TZtR3NCR3eAI+gDqLnXd7\n8TWioXOqd583XGG5fFNn661aQabOzPuxM+B8ds38SqkoBLQLU30ltyElj6W4aroL\np5ihY5V2L6g4w0dNJ0dph+WPbTi2eIVL/KEOE/ipKno/2Tcu8vGBHiRuLp97jcxN\n7Ocq8Jg+yNmn0b6/c4X4mfWm5lAztqDxqLyjzJbQng8MB8ogCBh4890vmmFfYJmN\n1TkgIXJVAgMBAAECggEAHaOOt0mWsJLE2jmUSCT1XDDFP1okK3dVmPdc2lfUFky3\nJoEOnrgmCAy3qWvnVHi0bSfLb6x6IYb0HKDFCqZRby8OaJv5DcVs8Kf3Rz9ndlyO\ntzWPhvASi1X+Rvuv9MVPg97wsrQpDGoqps2aYnMVHu61pGTBwfG45KROURCaiavL\nvQGjBjU8XRY981vpDYAEXbNK49dX2Azw7IqUrCqoLKenyV0zp5Zb9hW+kfAqkEXC\nRA4+NKEel8SAlZ5FZ6rZfOGOi/aCvKjd7Wuo+MdhJU3ayKTGFTuv/yZ4lNfuTAiY\nYYLjs0b8d2TY+6N0D5YEzYxCHwpTJ6tOOmGBUegsWQKBgQDHpfnPUuwK2YFNv7Tg\nifoj96nezHE+L9IHcgcn7aRryBOOn6XTZk9a1Q7+ZHrKyxEvwCWSxlpAzO9rqW+m\nL2tzYoHxMXBzozA+ROER2rrZiX0/SGOUiiLLpZqHU+iMIHJBkZsrLyeq7B0xL4Qe\nl/4y77FAyY5b7N6uCH7WJfItnQKBgQDDkXfYtkc8o6qWPFlTXSVZm5F/AotnIPDC\nnF7SU8S0LI7RJiiDTFkBj7gkb8hkschw2h4oTvH4m4dtpGuqnjSmEgvTr/CgIq+5\nvSxy+dbhWnl02CzeGeHaCBept0yt4SryVz0EYlqLEaikziYEFcngo+hhL3gVtYO/\nCKgtnHWWGQKBgAwtHkA7wXOj8lPolkJ/h8b7yttwwpNVXUzg8njH8Jg2OqMfL4Dm\nI37ZsbFoNWj625B6+o+qE0USeqOpUMrk53vBDUXFiyMyV7Xkg4mQOocb8IyUgKZF\ninu7HOKWBn/NVsqS89C9boDpJ5qhWEB5aqJ2pevanxkSKD6a/AlZhRytAoGAVqGO\nzFHadpMtksWC8Dm3vNz7855F8FYYMK0iF9uBrCp8zUsw8RCV8OogMQvPYkOavdrx\nNvvZlj4XHMuT4g2Y1uPxl0E9v0H+Q7H4CaqAtGzmlorYPT6L3JBvIwAOmIvBAX8B\niXqkDyywXuju0Cpyte8Fll93u24fwTTtgt7m+6kCgYAkjyy+td+45HLGK22Oy9bk\n5vaUpn7UtuIvp70IxuheUR6EuEEpjJuTnFxEluqHGP6LFJlRq+1IIdYEIFz+P2D6\n88Dm5sZXtyawaomaO3Y8N79ajuX3eK0qCnNs3pTxQqbUrRdp2+sEjPRt0Qb6QBDg\ncQ79em84l+0TRfjWCpJZJA==\n-----END PRIVATE KEY-----\n''';

  String?   _cachedToken;
  DateTime? _tokenExpiry;

  String _hospitalId   = '';
  String _hospitalName = '';
  String _districtVal  = '';
  String _adminName    = '';

  String get hospitalId   => _hospitalId;
  String get hospitalName => _hospitalName;
  String get district     => _districtVal;
  String get adminName    => _adminName;

  User?   get currentUser => _auth.currentUser;
  String  get currentUid  => _auth.currentUser?.uid ?? '';
  bool    get isLoggedIn  => _auth.currentUser != null;

  // ══════════════════════════════════════════════════════════
  // REGISTER HOSPITAL ADMIN
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> registerHospitalAdmin({
    required String email,
    required String password,
    required String hospitalName,
    required String district,
    required String address,
    required String pincode,
    required String contactPhone,
    required String adminName,
    required double lat,
    required double lng,
  }) async {
    try {
      // 1. Create Firebase Auth account FIRST (establishes request.auth)
      final cred = await _auth.createUserWithEmailAndPassword(
        email:    email.trim(),
        password: password,
      );
      final uid        = cred.user!.uid;
      final hospitalId = 'hosp_$uid';

      // 2. Check duplicate AFTER auth — user is now authenticated
      final existing = await _firestore
          .collection('hospital_admins')
          .where('hospitalName', isEqualTo: hospitalName)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        await cred.user!.delete(); // rollback auth account
        return {
          'success': false,
          'message': 'This hospital already has an admin account registered.',
        };
      }

      // 3. Save to hospital_admins collection
      await _firestore.collection('hospital_admins').doc(uid).set({
        'uid':          uid,
        'email':        email.trim(),
        'adminName':    adminName,
        'hospitalId':   hospitalId,
        'hospitalName': hospitalName,
        'district':     district,
        'address':      address,
        'pincode':      pincode,
        'contactPhone': contactPhone,
        'role':         'hospital_admin',
        'createdAt':    FieldValue.serverTimestamp(),
        'isActive':     true,
        'lat':          lat,
        'lng':          lng,
      });

      _hospitalId   = hospitalId;
      _hospitalName = hospitalName;
      _districtVal  = district;
      _adminName    = adminName;

      return {
        'success':      true,
        'uid':          uid,
        'hospitalId':   hospitalId,
        'hospitalName': hospitalName,
        'adminName':    adminName,
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _handleAuthError(e.code)};
    } catch (e) {
      print('❌ registerHospitalAdmin ERROR: $e');
      return {'success': false, 'message': 'Something went wrong. Try again.'};
    }
  }

  // ══════════════════════════════════════════════════════════
  // LOGIN ADMIN
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> loginAdmin({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential cred = await _auth.signInWithEmailAndPassword(
        email:    email.trim(),
        password: password.trim(),
      );
      final String uid = cred.user!.uid;

      // Try hospital_admins first
      final hospitalDoc = await _firestore
          .collection('hospital_admins')
          .doc(uid)
          .get();

      if (hospitalDoc.exists) {
        final data = hospitalDoc.data()!;

        if (data['isActive'] != true) {
          await _auth.signOut();
          return {
            'success': false,
            'message': 'Your admin account has been deactivated.',
          };
        }

        _hospitalId   = data['hospitalId']   ?? '';
        _hospitalName = data['hospitalName'] ?? '';
        _districtVal  = data['district']     ?? '';
        _adminName    = data['adminName']    ?? '';

        return {
          'success':      true,
          'uid':          uid,
          'name':         _adminName,
          'email':        cred.user!.email,
          'hospitalId':   _hospitalId,
          'hospitalName': _hospitalName,
          'district':     _districtVal,
          'type':         'hospital_admin',
        };
      }

      // Fallback: legacy admins collection
      final adminDoc = await _firestore
          .collection('admins')
          .doc(uid)
          .get();

      if (adminDoc.exists) {
        final data = adminDoc.data()!;
        if ((data['role'] ?? '') != 'admin') {
          await _auth.signOut();
          return {
            'success': false,
            'message': 'Access denied. Invalid admin account.',
          };
        }
        return {
          'success':      true,
          'uid':          uid,
          'name':         data['fullName'] ?? 'Admin',
          'email':        cred.user!.email,
          'hospitalName': '',
          'type':         'super_admin',
        };
      }

      await _auth.signOut();
      return {
        'success': false,
        'message': 'Access denied. No admin account found for this email.',
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _handleAuthError(e.code)};
    } catch (e) {
      print('❌ ADMIN LOGIN ERROR: $e');
      return {'success': false, 'message': 'Something went wrong.'};
    }
  }

  // ══════════════════════════════════════════════════════════
  // LOAD CURRENT ADMIN INFO
  // ══════════════════════════════════════════════════════════
  Future<bool> loadCurrentAdminInfo() async {
    try {
      final uid = currentUid;
      if (uid.isEmpty) return false;

      final doc = await _firestore
          .collection('hospital_admins')
          .doc(uid)
          .get();

      if (!doc.exists) return false;

      final data    = doc.data()!;
      _hospitalId   = data['hospitalId']   ?? '';
      _hospitalName = data['hospitalName'] ?? '';
      _districtVal  = data['district']     ?? '';
      _adminName    = data['adminName']    ?? '';
      return true;
    } catch (e) {
      print('❌ loadCurrentAdminInfo error: $e');
      return false;
    }
  }

  // ══════════════════════════════════════════════════════════
  // LOGOUT
  // ══════════════════════════════════════════════════════════
  Future<void> logout() async {
    _hospitalId   = '';
    _hospitalName = '';
    _districtVal  = '';
    _adminName    = '';
    await _auth.signOut();
  }

  // ══════════════════════════════════════════════════════════
  // APPROVE
  // ══════════════════════════════════════════════════════════
  Future<bool> approveUser({
    required String uid,
    required String role,
  }) async {
    try {
      final collection = role == 'doctor' ? 'doctors' : 'nurse';

      final userDoc = await _firestore.collection(collection).doc(uid).get();
      final data    = userDoc.data() ?? {};
      final name    = (data['fullName'] ?? data['name'] ?? 'User').toString();
      final token   = (data['fcmToken'] ?? '').toString();

      await _firestore.collection(collection).doc(uid).update({
        'status':     'approved',
        'isActive':   true,
        'approvedAt': FieldValue.serverTimestamp(),
        'approvedBy': currentUid,
      });

      await _firestore.collection('notifications').add({
        'recipientUid':  uid,
        'recipientRole': role,
        'title':         '🎉 Application Approved!',
        'body':          'Congratulations $name! Your MediMeet '
                         '${role == 'doctor' ? 'Doctor' : 'Nurse'} account '
                         'has been approved. You can now log in.',
        'type':          'approval',
        'isRead':        false,
        'createdAt':     FieldValue.serverTimestamp(),
      });

      if (token.isNotEmpty) {
        await _sendPush(
          token: token,
          title: '🎉 Application Approved!',
          body:  'Congratulations $name! Your '
                 '${role == 'doctor' ? 'Doctor' : 'Nurse'} account is '
                 'approved. Log in now.',
          data:  {'type': 'approval', 'role': role},
        );
      }

      print('✅ $role $uid approved');
      return true;
    } catch (e) {
      print('❌ APPROVE ERROR: $e');
      return false;
    }
  }

  // ══════════════════════════════════════════════════════════
  // REJECT
  // ══════════════════════════════════════════════════════════
  Future<bool> rejectUser({
    required String uid,
    required String role,
    required String reason,
  }) async {
    try {
      final collection = role == 'doctor' ? 'doctors' : 'nurse';

      final userDoc = await _firestore.collection(collection).doc(uid).get();
      final data    = userDoc.data() ?? {};
      final name    = (data['fullName'] ?? data['name'] ?? 'User').toString();
      final token   = (data['fcmToken'] ?? '').toString();

      await _firestore.collection(collection).doc(uid).update({
        'status':          'rejected',
        'isActive':        false,
        'rejectedAt':      FieldValue.serverTimestamp(),
        'rejectedBy':      currentUid,
        'rejectionReason': reason,
      });

      final bodyText = reason.isNotEmpty
          ? 'Your ${role == 'doctor' ? 'Doctor' : 'Nurse'} application '
            'was not approved. Reason: $reason.'
          : 'Your ${role == 'doctor' ? 'Doctor' : 'Nurse'} application '
            'was not approved. Contact support.';

      await _firestore.collection('notifications').add({
        'recipientUid':  uid,
        'recipientRole': role,
        'title':         '❌ Application Not Approved',
        'body':          bodyText,
        'type':          'rejection',
        'isRead':        false,
        'createdAt':     FieldValue.serverTimestamp(),
        'extra':         {'reason': reason},
      });

      if (token.isNotEmpty) {
        await _sendPush(
          token: token,
          title: '❌ Application Not Approved',
          body:  reason.isNotEmpty
              ? 'Your application was not approved. Reason: $reason'
              : 'Your application was not approved. Contact support.',
          data:  {'type': 'rejection', 'role': role},
        );
      }

      print('✅ $role $uid rejected');
      return true;
    } catch (e) {
      print('❌ REJECT ERROR: $e');
      return false;
    }
  }

  // ══════════════════════════════════════════════════════════
  // STATS
  // ══════════════════════════════════════════════════════════
  Future<Map<String, int>> getStats() async {
    try {
      if (_hospitalId.isNotEmpty) {
        final results = await Future.wait([
          _firestore.collection('doctors')
              .where('hospitalId', isEqualTo: _hospitalId)
              .where('status', isEqualTo: 'pending').get(),
          _firestore.collection('nurse')
              .where('hospitalId', isEqualTo: _hospitalId)
              .where('status', isEqualTo: 'pending').get(),
          _firestore.collection('doctors')
              .where('hospitalId', isEqualTo: _hospitalId)
              .where('status', isEqualTo: 'approved').get(),
          _firestore.collection('nurse')
              .where('hospitalId', isEqualTo: _hospitalId)
              .where('status', isEqualTo: 'approved').get(),
          _firestore.collection('appointments')
              .where('hospitalId', isEqualTo: _hospitalId)
              .get(),
        ]);

        final patientIds = results[4].docs
            .map((d) => d.data()['patientId'] ?? d.data()['patientUid'] ?? '')
            .where((id) => id.toString().isNotEmpty)
            .toSet();

        return {
          'pendingDoctors':  results[0].size,
          'pendingNurses':   results[1].size,
          'approvedDoctors': results[2].size,
          'approvedNurses':  results[3].size,
          'totalPatients':   patientIds.length,
        };
      }

      // Legacy super-admin
      final r = await Future.wait([
        _firestore.collection('doctors').where('status', isEqualTo: 'pending').get(),
        _firestore.collection('nurse').where('status',   isEqualTo: 'pending').get(),
        _firestore.collection('doctors').where('status', isEqualTo: 'approved').get(),
        _firestore.collection('nurse').where('status',   isEqualTo: 'approved').get(),
        _firestore.collection('patient').get(),
      ]);
      return {
        'pendingDoctors':  r[0].docs.length,
        'pendingNurses':   r[1].docs.length,
        'approvedDoctors': r[2].docs.length,
        'approvedNurses':  r[3].docs.length,
        'totalPatients':   r[4].docs.length,
      };
    } catch (e) {
      print('❌ STATS ERROR: $e');
      return {};
    }
  }

  // ══════════════════════════════════════════════════════════
  // STREAMS
  // ══════════════════════════════════════════════════════════
  Stream<List<Map<String, dynamic>>> getPendingDoctors() {
    if (_hospitalId.isNotEmpty) {
      return _firestore.collection('doctors')
          .where('hospitalId', isEqualTo: _hospitalId)
          .where('status',     isEqualTo: 'pending')
          .snapshots().map(_toList);
    }
    return _firestore.collection('doctors')
        .where('status', isEqualTo: 'pending')
        .snapshots().map(_toList);
  }

  Stream<List<Map<String, dynamic>>> getPendingNurses() {
    if (_hospitalId.isNotEmpty) {
      return _firestore.collection('nurse')
          .where('hospitalId', isEqualTo: _hospitalId)
          .where('status',     isEqualTo: 'pending')
          .snapshots().map(_toList);
    }
    return _firestore.collection('nurse')
        .where('status', isEqualTo: 'pending')
        .snapshots().map(_toList);
  }

  Stream<List<Map<String, dynamic>>> getAllDoctors() {
    if (_hospitalId.isNotEmpty) {
      return _firestore.collection('doctors')
          .where('hospitalId', isEqualTo: _hospitalId)
          .where('status', isEqualTo: 'approved')
          .snapshots().map(_toList);
    }
    return _firestore.collection('doctors')
        .orderBy('createdAt', descending: true)
        .snapshots().map(_toList);
  }

  Stream<List<Map<String, dynamic>>> getAllNurses() {
    if (_hospitalId.isNotEmpty) {
      return _firestore.collection('nurse')
          .where('hospitalId', isEqualTo: _hospitalId)
          .snapshots().map(_toList);
    }
    return _firestore.collection('nurse')
        .orderBy('createdAt', descending: true)
        .snapshots().map(_toList);
  }

  Stream<List<Map<String, dynamic>>> getAllAppointments() {
    if (_hospitalId.isNotEmpty) {
      return _firestore.collection('appointments')
          .where('hospitalId', isEqualTo: _hospitalId)
          .snapshots().map(_toList);
    }
    return _firestore.collection('appointments')
        .orderBy('createdAt', descending: true)
        .snapshots().map(_toList);
  }

  List<Map<String, dynamic>> _toList(
      QuerySnapshot<Map<String, dynamic>> snap) {
    return snap.docs.map((d) {
      final data = d.data();
      data['uid'] = d.id;
      return data;
    }).toList();
  }

  // ══════════════════════════════════════════════════════════
  // FCM PUSH
  // ══════════════════════════════════════════════════════════
  Future<void> _sendPush({
    required String             token,
    required String             title,
    required String             body,
    Map<String, String>         data = const {},
  }) async {
    try {
      final accessToken = await _getAccessToken();
      if (accessToken == null) {
        print('❌ No access token — push skipped');
        return;
      }

      final response = await http.post(
        Uri.parse(
            'https://fcm.googleapis.com/v1/projects/$_projectId/messages:send'),
        headers: {
          'Content-Type':  'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'message': {
            'token':        token,
            'notification': {'title': title, 'body': body},
            'android': {
              'priority': 'high',
              'notification': {
                'channel_id': 'medimeet_main',
                'sound':      'default',
              },
            },
            'apns': {
              'payload': {
                'aps': {'sound': 'default', 'badge': 1},
              },
            },
            'data': data,
          },
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Push sent');
      } else {
        print('❌ Push failed ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('❌ _sendPush error: $e');
    }
  }

  Future<String?> _getAccessToken() async {
    if (_cachedToken != null &&
        _tokenExpiry  != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _cachedToken;
    }

    try {
      final now = DateTime.now();

      final jwt = JWT({
        'iss':   _serviceAccountEmail,
        'scope': 'https://www.googleapis.com/auth/firebase.messaging',
        'aud':   'https://oauth2.googleapis.com/token',
        'iat':   now.millisecondsSinceEpoch ~/ 1000,
        'exp':   (now.millisecondsSinceEpoch ~/ 1000) + 3600,
      });

      final signedJwt = jwt.sign(
        RSAPrivateKey(_privateKey),
        algorithm: JWTAlgorithm.RS256,
      );

      final response = await http.post(
        Uri.parse('https://oauth2.googleapis.com/token'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer',
          'assertion':  signedJwt,
        },
      );

      if (response.statusCode == 200) {
        final tokenData  = jsonDecode(response.body);
        _cachedToken     = tokenData['access_token'] as String?;
        _tokenExpiry     = now.add(const Duration(minutes: 55));
        return _cachedToken;
      } else {
        print('❌ Token exchange failed: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ _getAccessToken error: $e');
      return null;
    }
  }

  String _handleAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}