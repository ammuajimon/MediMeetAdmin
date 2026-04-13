// ════════════════════════════════════════════════════════════════════════════
// 📦  adminpanel_medimeet/lib/views/widgets/admin_notification_bell.dart
//
//  Shows the count of pending doctors + nurses as a live badge.
//  Tapping opens the Pending Doctors tab (index 0).
//
//  Usage in admin top bar:
//    AdminNotificationBell(controller: controller)
// ════════════════════════════════════════════════════════════════════════════

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../viewmodel/admin_bashboard_controller.dart';

class AdminNotificationBell extends StatelessWidget {
  final AdminDashboardController controller;
  const AdminNotificationBell({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _pendingCountStream(),
      builder: (context, snap) {
        final count = snap.data ?? 0;

        return GestureDetector(
          onTap: () => controller.selectTab(0), // jump to Pending Doctors
          child: Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Tooltip(
                  message: count > 0
                      ? '$count pending application${count == 1 ? '' : 's'}'
                      : 'No pending applications',
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: count > 0
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.notifications_rounded,
                      color: count > 0
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF94A3B8),
                      size: 22,
                    ),
                  ),
                ),
                if (count > 0)
                  Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Combines pending doctors + pending nurses into a single count stream.
  Stream<int> _pendingCountStream() {
    final db = FirebaseFirestore.instance;

    final doctorStream = db
        .collection('doctors')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((s) => s.docs.length);

    final nurseStream = db
        .collection('nurses')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((s) => s.docs.length);

    // Combine both streams
    return _combineLatest2(doctorStream, nurseStream, (a, b) => a + b);
  }

  /// Simple combineLatest2 without rxdart dependency.
  Stream<R> _combineLatest2<A, B, R>(
    Stream<A> streamA,
    Stream<B> streamB,
    R Function(A, B) combine,
  ) async* {
    A? latestA;
    B? latestB;
    bool hasA = false;
    bool hasB = false;

    await for (final _ in _merge([
      streamA.map((a) {
        latestA = a;
        hasA = true;
      }),
      streamB.map((b) {
        latestB = b;
        hasB = true;
      }),
    ])) {
      if (hasA && hasB) {
        yield combine(latestA as A, latestB as B);
      }
    }
  }

  Stream<void> _merge(List<Stream<void>> streams) async* {
    final controller = StreamController<void>.broadcast();
    final subs = streams.map((s) => s.listen(controller.add)).toList();
    yield* controller.stream;
    await Future.wait(subs.map((s) => s.cancel()));
    await controller.close();
  }
}

