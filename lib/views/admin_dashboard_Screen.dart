import 'package:adminpanel_medimeet/viewmodel/admin_bashboard_controller.dart';
import 'package:adminpanel_medimeet/views/widgets/user_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ═══════════════════════════════════════════════════════════════
// ADMIN DASHBOARD SCREEN
// 4 bottom nav tabs: Overview · Staff · Appointments · Referrals
// All sub-sections appear as expandable cards inside Overview.
// ═══════════════════════════════════════════════════════════════

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  static const Color _bg         = Color(0xFFF1F5F9);
  static const Color _surface    = Color(0xFFFFFFFF);
  static const Color _purple     = Color(0xFF8B5CF6);
  static const Color _purpleDark = Color(0xFF6D28D9);
  static const Color _amber      = Color(0xFFF59E0B);
  static const Color _red        = Color(0xFFEF4444);
  static const Color _green      = Color(0xFF10B981);
  static const Color _blue       = Color(0xFF3B82F6);
  static const Color _ink        = Color(0xFF0F172A);
  static const Color _slate      = Color(0xFF64748B);
  static const Color _border     = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminDashboardController());
    final isWide     = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: isWide
            ? _WideLayout(controller: controller)
            : _NarrowLayout(controller: controller),
      ),
    );
  }
}

// ── Wide layout ──────────────────────────────────────────────
class _WideLayout extends StatelessWidget {
  final AdminDashboardController controller;
  const _WideLayout({required this.controller});

  static const _tabs = [
    _TabMeta(Icons.grid_view_rounded,      'Overview'),
    _TabMeta(Icons.people_alt_rounded,     'Staff'),
    _TabMeta(Icons.calendar_month_rounded, 'Appointments'),
    _TabMeta(Icons.swap_horiz_rounded,     'Referrals'),
    _TabMeta(Icons.person_add_rounded,     'Register Staff'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _SideRail(controller: controller, tabs: _tabs),
      Expanded(
        child: Column(children: [
          _TopBar(controller: controller),
          Expanded(child: _BodyContent(controller: controller)),
        ]),
      ),
    ]);
  }
}

// ── Narrow layout ────────────────────────────────────────────
class _NarrowLayout extends StatelessWidget {
  final AdminDashboardController controller;
  const _NarrowLayout({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _TopBar(controller: controller),
      Expanded(child: _BodyContent(controller: controller)),
      _BottomNav(controller: controller),
    ]);
  }
}

// ── Tab metadata ─────────────────────────────────────────────
class _TabMeta {
  final IconData icon;
  final String   label;
  const _TabMeta(this.icon, this.label);
}

// ── Side rail (wide) ─────────────────────────────────────────
class _SideRail extends StatelessWidget {
  final AdminDashboardController controller;
  final List<_TabMeta>           tabs;
  const _SideRail({required this.controller, required this.tabs});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: AdminDashboardScreen._ink,
      child: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AdminDashboardScreen._purple,
                              AdminDashboardScreen._purpleDark]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Obx(() => Expanded(
              child: Text(
                controller.hospitalName.value.isNotEmpty
                    ? controller.hospitalName.value
                    : 'Admin Panel',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            )),
          ]),
        ),
        const Divider(color: Color(0xFF1E293B), height: 1),
        const SizedBox(height: 12),
        Obx(() => Column(
          children: List.generate(tabs.length, (i) {
            final t          = tabs[i];
            final isSelected = controller.selectedTab.value == i;
            return GestureDetector(
              onTap: () => controller.selectTab(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AdminDashboardScreen._purple.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AdminDashboardScreen._purple.withOpacity(0.4)
                        : Colors.transparent,
                  ),
                ),
                child: Row(children: [
                  Icon(t.icon,
                      size: 18,
                      color: isSelected
                          ? AdminDashboardScreen._purple
                          : const Color(0xFF64748B)),
                  const SizedBox(width: 10),
                  Text(t.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected
                            ? AdminDashboardScreen._purple
                            : const Color(0xFF94A3B8),
                      )),
                ]),
              ),
            );
          }),
        )),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: controller.logout,
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E293B),
                foregroundColor: AdminDashboardScreen._red,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Top bar ──────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final AdminDashboardController controller;
  const _TopBar({required this.controller});

  static const _tabTitles = [
    'Overview',
    'Staff Management',
    'Appointments',
    'Referrals',
    // 'Register Staff',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      color: AdminDashboardScreen._surface,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Obx(() {
          final name = controller.hospitalName.value;
          if (name.isEmpty) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AdminDashboardScreen._purple.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: AdminDashboardScreen._purple.withOpacity(0.2)),
            ),
            child: Row(children: [
              const Icon(Icons.local_hospital_rounded,
                  size: 13, color: AdminDashboardScreen._purple),
              const SizedBox(width: 6),
              Expanded(
                child: Text(name,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AdminDashboardScreen._purple),
                    overflow: TextOverflow.ellipsis),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AdminDashboardScreen._purple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Admin',
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AdminDashboardScreen._purple)),
              ),
            ]),
          );
        }),
        Row(children: [
          Obx(() => Text(
                _tabTitles[controller.selectedTab.value.clamp(0, 4)],
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AdminDashboardScreen._ink),
              )),
          const Spacer(),
          GestureDetector(
            onTap: controller.loadStats,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AdminDashboardScreen._bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AdminDashboardScreen._border),
              ),
              child: const Icon(Icons.refresh_rounded,
                  size: 18, color: AdminDashboardScreen._slate),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: controller.logout,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AdminDashboardScreen._bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AdminDashboardScreen._border),
              ),
              child: const Icon(Icons.logout_rounded,
                  size: 18, color: AdminDashboardScreen._red),
            ),
          ),
        ]),
      ]),
    );
  }
}

// ── Body content ─────────────────────────────────────────────
class _BodyContent extends StatelessWidget {
  final AdminDashboardController controller;
  const _BodyContent({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return Obx(() {
      switch (controller.selectedTab.value) {
        case 0:  return _OverviewTab(controller: controller, isWide: isWide);
        case 1:  return _StaffTab(controller: controller);
        case 2:  return _AppointmentsTab(controller: controller);
        case 3:  return _ReferralsTab(controller: controller);
        case 4:  return _RegisterStaffTab(controller: controller);
        default: return _OverviewTab(controller: controller, isWide: isWide);
      }
    });
  }
}

// ═══════════════════════════════════════════════════════════════
// TAB 0 — OVERVIEW
// ═══════════════════════════════════════════════════════════════
class _OverviewTab extends StatelessWidget {
  final AdminDashboardController controller;
  final bool isWide;
  const _OverviewTab({required this.controller, required this.isWide});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _StatsGrid(controller: controller, isWide: isWide),
        const SizedBox(height: 20),
        _SectionCard(
          icon: Icons.hourglass_top_rounded,
          color: AdminDashboardScreen._amber,
          title: 'Pending Approvals',
          subtitle: 'Doctors and nurses awaiting review',
          child: _PendingApprovalsContent(controller: controller),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: Icons.assignment_ind_rounded,
          color: AdminDashboardScreen._purple,
          title: 'Nurse Assignment',
          subtitle: 'Assign nurses to doctors',
          child: _NurseAssignmentContent(controller: controller),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          icon: Icons.event_repeat_rounded,
          color: AdminDashboardScreen._blue,
          title: 'Reschedule Monitor',
          subtitle: 'Track appointment rescheduling trends',
          child: _RescheduleMonitorContent(controller: controller),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

// ── Stats grid ───────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final AdminDashboardController controller;
  final bool isWide;
  const _StatsGrid({required this.controller, required this.isWide});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.statsLoading.value) {
        return const Center(
            child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(
              color: AdminDashboardScreen._purple),
        ));
      }
      final s = controller.stats;
      final cards = [
        _StatTile(label: 'Pending Doctors',  value: '${s['pendingDoctors']  ?? 0}', icon: Icons.hourglass_top_rounded,     color: AdminDashboardScreen._amber),
        _StatTile(label: 'Pending Nurses',   value: '${s['pendingNurses']   ?? 0}', icon: Icons.hourglass_top_rounded,     color: AdminDashboardScreen._purple),
        _StatTile(label: 'Active Doctors',   value: '${s['approvedDoctors'] ?? 0}', icon: Icons.medical_services_rounded,  color: AdminDashboardScreen._green),
        _StatTile(label: 'Active Nurses',    value: '${s['approvedNurses']  ?? 0}', icon: Icons.local_hospital_rounded,    color: AdminDashboardScreen._blue),
        _StatTile(label: 'Total Patients',   value: '${s['totalPatients']   ?? 0}', icon: Icons.people_rounded,            color: AdminDashboardScreen._red),
      ];
      if (isWide) {
        return Row(
          children: cards.map((c) => Expanded(
            child: Padding(padding: const EdgeInsets.only(right: 10), child: c),
          )).toList(),
        );
      }
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.0,
        children: cards,
      );
    });
  }
}

class _StatTile extends StatelessWidget {
  final String   label, value;
  final IconData icon;
  final Color    color;
  const _StatTile({required this.label, required this.value,
      required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminDashboardScreen._border),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.07),
              blurRadius: 10, offset: const Offset(0, 3))
        ],
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AdminDashboardScreen._ink,
                      height: 1.1)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 10, color: AdminDashboardScreen._slate),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Expandable section card ──────────────────────────────────
class _SectionCard extends StatefulWidget {
  final IconData icon;
  final Color    color;
  final String   title, subtitle;
  final Widget   child;
  const _SectionCard({required this.icon, required this.color,
      required this.title, required this.subtitle, required this.child});

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AdminDashboardScreen._surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminDashboardScreen._border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 10, offset: const Offset(0, 2))
        ],
      ),
      child: Column(children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.icon, color: widget.color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AdminDashboardScreen._ink)),
                    const SizedBox(height: 2),
                    Text(widget.subtitle,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AdminDashboardScreen._slate)),
                  ],
                ),
              ),
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 220),
                child: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: AdminDashboardScreen._slate, size: 22),
              ),
            ]),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Column(children: [
            const Divider(height: 1, color: AdminDashboardScreen._border),
            Padding(padding: const EdgeInsets.all(16), child: widget.child),
          ]),
          crossFadeState: _expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
        ),
      ]),
    );
  }
}

// ── Pending approvals content ────────────────────────────────
class _PendingApprovalsContent extends StatelessWidget {
  final AdminDashboardController controller;
  const _PendingApprovalsContent({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _pendingSection(context, controller.pendingDoctors, 'Pending Doctors', 'doctor'),
      const SizedBox(height: 16),
      _pendingSection(context, controller.pendingNurses, 'Pending Nurses', 'nurse'),
    ]);
  }

  Widget _pendingSection(BuildContext context,
      Stream<List<Map<String, dynamic>>> stream, String label, String role) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AdminDashboardScreen._slate)),
      const SizedBox(height: 10),
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AdminDashboardScreen._purple));
          }
          final items = snap.data ?? [];
          if (items.isEmpty) return _emptyChip('No pending ${role}s');
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => UserCard(
              data: items[i], role: role, showActions: true,
              onApprove: () => controller.approveUser(
                  uid: items[i]['uid'], role: role,
                  name: items[i]['fullName'] ?? 'Unknown'),
              onReject: () => controller.rejectUser(
                  uid: items[i]['uid'], role: role,
                  name: items[i]['fullName'] ?? 'Unknown'),
            ),
          );
        },
      ),
    ]);
  }

  Widget _emptyChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminDashboardScreen._border),
      ),
      child: Row(children: [
        const Icon(Icons.check_circle_outline_rounded,
            size: 15, color: AdminDashboardScreen._green),
        const SizedBox(width: 8),
        Text(text,
            style: const TextStyle(
                fontSize: 13, color: AdminDashboardScreen._slate)),
      ]),
    );
  }
}

// ── Nurse assignment content ─────────────────────────────────
class _NurseAssignmentContent extends StatelessWidget {
  final AdminDashboardController controller;
  const _NurseAssignmentContent({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.assignmentLoading.value) {
        return const Center(
            child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(
              color: AdminDashboardScreen._purple),
        ));
      }
      return Column(children: [
        // Summary chips
        Wrap(spacing: 8, runSpacing: 8, children: [
          _chip('${controller.approvedNursesList.length} Nurses',
              Icons.local_hospital_rounded, const Color(0xFFEC4899)),
          _chip('${controller.approvedDoctorsList.length} Doctors',
              Icons.medical_services_rounded, AdminDashboardScreen._purple),
          _chip('${controller.nurseAssignments.length} Assignments',
              Icons.link_rounded, AdminDashboardScreen._green),
        ]),
        const SizedBox(height: 16),
        _AssignNurseForm(controller: controller),
        if (controller.nurseAssignments.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Divider(height: 1, color: AdminDashboardScreen._border),
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Current Assignments',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AdminDashboardScreen._slate)),
          ),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.nurseAssignments.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) =>
                _assignmentRow(controller, controller.nurseAssignments[i]),
          ),
        ],
      ]);
    });
  }

  Widget _chip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }

  Widget _assignmentRow(AdminDashboardController ctrl, Map<String, dynamic> a) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminDashboardScreen._border),
      ),
      child: Row(children: [
        const Icon(Icons.local_hospital_rounded,
            size: 14, color: Color(0xFFEC4899)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(a['nurseName'] ?? 'Nurse',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminDashboardScreen._ink),
              overflow: TextOverflow.ellipsis),
        ),
        const Icon(Icons.arrow_forward_rounded,
            size: 13, color: AdminDashboardScreen._slate),
        const SizedBox(width: 6),
        Expanded(
          child: Text('Dr. ${a['doctorName'] ?? ''}',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminDashboardScreen._ink),
              overflow: TextOverflow.ellipsis),
        ),
        IconButton(
          onPressed: () => ctrl.removeAssignment(
            assignmentId: a['assignmentId'] ?? '',
            nurseUid:     a['nurseUid']     ?? '',
            doctorUid:    a['doctorUid']    ?? '',
            nurseName:    a['nurseName']    ?? '',
            doctorName:   a['doctorName']   ?? '',
          ),
          icon: const Icon(Icons.link_off_rounded,
              color: AdminDashboardScreen._red, size: 17),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: 'Remove',
        ),
      ]),
    );
  }
}

// ── Reschedule monitor content ───────────────────────────────
class _RescheduleMonitorContent extends StatelessWidget {
  final AdminDashboardController controller;
  const _RescheduleMonitorContent({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.rescheduleLoading.value) {
        return const Center(
            child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(
              color: AdminDashboardScreen._blue),
        ));
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Total banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AdminDashboardScreen._purple,
                        AdminDashboardScreen._purpleDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            const Icon(Icons.event_repeat_rounded,
                color: Colors.white, size: 28),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${controller.totalRescheduled.value}',
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1)),
              const Text('Total Rescheduled',
                  style: TextStyle(fontSize: 12, color: Colors.white70)),
            ]),
            const Spacer(),
            IconButton(
              onPressed: controller.loadRescheduleMonitor,
              icon: const Icon(Icons.refresh_rounded,
                  color: Colors.white, size: 18),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        if (controller.frequentDoctors.isNotEmpty) ...[
          const Text('Top Rescheduled Doctors',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AdminDashboardScreen._slate)),
          const SizedBox(height: 8),
          ...controller.frequentDoctors.take(3).map((doc) {
            final count = doc['count'] as int;
            final max =
                (controller.frequentDoctors.first['count'] as int).toDouble();
            final pct = max > 0 ? count / max : 0.0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AdminDashboardScreen._bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AdminDashboardScreen._border),
              ),
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: Text('Dr. ${doc['doctorName']}',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AdminDashboardScreen._ink),
                        overflow: TextOverflow.ellipsis),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AdminDashboardScreen._blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('$count',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AdminDashboardScreen._blue)),
                  ),
                ]),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 5,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AdminDashboardScreen._blue),
                  ),
                ),
              ]),
            );
          }).toList(),
        ],
        if (controller.rescheduleHistoryList.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('Recent History',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AdminDashboardScreen._slate)),
          const SizedBox(height: 8),
          ...controller.rescheduleHistoryList.take(5).map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AdminDashboardScreen._bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AdminDashboardScreen._border),
              ),
              child: Row(children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      AdminDashboardScreen._purple.withOpacity(0.12),
                  child: Text(
                    (item['patientName'] as String? ?? 'P')
                        .substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AdminDashboardScreen._purple,
                        fontSize: 12),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['patientName'] ?? 'Patient',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AdminDashboardScreen._ink),
                          overflow: TextOverflow.ellipsis),
                      Text(
                        '${item['oldDate']} → ${item['newDate']}',
                        style: const TextStyle(
                            fontSize: 11,
                            color: AdminDashboardScreen._slate),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ]),
            );
          }).toList(),
        ],
      ]);
    });
  }
}

// ═══════════════════════════════════════════════════════════════
// TAB 1 — STAFF (Doctors + Nurses with inner TabBar)
// ═══════════════════════════════════════════════════════════════
class _StaffTab extends StatelessWidget {
  final AdminDashboardController controller;
  const _StaffTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(children: [
        Container(
          color: AdminDashboardScreen._surface,
          child: TabBar(
            labelColor: AdminDashboardScreen._purple,
            unselectedLabelColor: AdminDashboardScreen._slate,
            indicatorColor: AdminDashboardScreen._purple,
            tabs: const [Tab(text: 'Doctors'), Tab(text: 'Nurses')],
          ),
        ),
        Expanded(
          child: TabBarView(children: [
            _staffList(controller.allDoctors, 'doctor'),
            _staffList(controller.allNurses,  'nurse'),
          ]),
        ),
      ]),
    );
  }

  Widget _staffList(
      Stream<List<Map<String, dynamic>>> stream, String role) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: AdminDashboardScreen._purple));
        }
        final items = snap.data ?? [];
        if (items.isEmpty) return _emptyState('No ${role}s registered yet.');
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => UserCard(
            data:        items[i],
            role:        role,
            showActions: (items[i]['status'] ?? '') == 'pending',
            onApprove: () => controller.approveUser(
                uid: items[i]['uid'], role: role,
                name: items[i]['fullName'] ?? 'Unknown'),
            onReject: () => controller.rejectUser(
                uid: items[i]['uid'], role: role,
                name: items[i]['fullName'] ?? 'Unknown'),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// TAB 2 — APPOINTMENTS
// ═══════════════════════════════════════════════════════════════
class _AppointmentsTab extends StatelessWidget {
  final AdminDashboardController controller;
  const _AppointmentsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: controller.allAppointments,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: AdminDashboardScreen._purple));
        }
        final items = snap.data ?? [];
        if (items.isEmpty) return _emptyState('No appointments yet.');
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) =>
              _AppointmentCard(controller: controller, appt: items[i]),
        );
      },
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AdminDashboardController controller;
  final Map<String, dynamic>     appt;
  const _AppointmentCard({required this.controller, required this.appt});
 
  @override
  Widget build(BuildContext context) {
    final refundStatus    = (appt['refundStatus']  ?? 'none').toString();
    final paymentStatus   = (appt['paymentStatus'] ?? 'unpaid').toString();
    final status          = (appt['status']        ?? 'pending').toString();
    final amountPaid      = ((appt['amountPaid']      ?? 0) as num).toDouble();
    final consultationFee = ((appt['consultationFee'] ?? 0) as num).toDouble();
    final appointmentId   = (appt['uid'] ?? '').toString();
    final patientId       = (appt['patientId'] ?? '').toString();
    final patientName     = (appt['patientName'] ?? 'Patient').toString();
 
    final isCompleted = status == 'completed';
    final isCancelled = status == 'cancelled';
    final isHalfPaid  = paymentStatus == 'half_paid';
    final isPaid      = paymentStatus == 'paid';
    final isRefunded  = paymentStatus == 'refunded';
 
    Color statusColor;
    switch (status) {
      case 'confirmed': statusColor = AdminDashboardScreen._green; break;
      case 'cancelled': statusColor = AdminDashboardScreen._red;   break;
      case 'completed': statusColor = AdminDashboardScreen._blue;  break;
      default:          statusColor = AdminDashboardScreen._amber;
    }
 
    // ── Determine the highlight border ───────────────────────────
    // Refund pending (cancelled + half_paid, not yet initiated) → amber
    // Refund requested → orange
    // Payment pending at clinic (completed + half_paid) → blue
    final needsRefundAction  = isCancelled && isHalfPaid && refundStatus == 'none';
    final refundRequested    = refundStatus == 'requested';
    final needsPaymentAction = isCompleted && isHalfPaid;
 
    Border cardBorder;
    if (needsRefundAction || refundRequested) {
      cardBorder = Border.all(
          color: AdminDashboardScreen._amber.withOpacity(0.5), width: 1.5);
    } else if (needsPaymentAction) {
      cardBorder = Border.all(
          color: AdminDashboardScreen._blue.withOpacity(0.5), width: 1.5);
    } else {
      cardBorder = Border.all(color: AdminDashboardScreen._border);
    }
 
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._surface,
        borderRadius: BorderRadius.circular(16),
        border: cardBorder,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
 
        // ── Header row ────────────────────────────────────────────
        Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patientName,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AdminDashboardScreen._ink)),
                const SizedBox(height: 2),
                Text(
                  'Dr. ${appt['doctorName'] ?? ''}  ·  '
                  '${appt['specialization'] ?? ''}',
                  style: const TextStyle(
                      fontSize: 12, color: AdminDashboardScreen._slate),
                ),
              ],
            ),
          ),
 
          // ── Alert badges ─────────────────────────────────────
          if (needsRefundAction)
            _alertBadge('Refund Needed',
                Icons.notification_important_rounded,
                AdminDashboardScreen._red),
          if (refundRequested)
            _alertBadge('Refund Pending',
                Icons.notification_important_rounded,
                AdminDashboardScreen._amber),
          if (needsPaymentAction)
            _alertBadge('Payment Due',
                Icons.payments_rounded,
                AdminDashboardScreen._blue),
 
          const SizedBox(width: 6),
 
          // ── Status badge ──────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(status.toUpperCase(),
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor)),
          ),
        ]),
 
        const SizedBox(height: 10),
        const Divider(height: 1, color: AdminDashboardScreen._border),
        const SizedBox(height: 10),
 
        // ── Date / fee row ────────────────────────────────────────
        Row(children: [
          const Icon(Icons.calendar_today,
              size: 13, color: AdminDashboardScreen._slate),
          const SizedBox(width: 6),
          Text('${appt['date']}  ·  ${appt['timeSlot']}',
              style: const TextStyle(
                  fontSize: 12, color: AdminDashboardScreen._slate)),
          const Spacer(),
          const Icon(Icons.currency_rupee,
              size: 13, color: AdminDashboardScreen._slate),
          Text(
            '${amountPaid.toStringAsFixed(0)} / '
            '${consultationFee.toStringAsFixed(0)}',
            style: const TextStyle(
                fontSize: 12, color: AdminDashboardScreen._slate),
          ),
        ]),
 
        const SizedBox(height: 12),
 
        // ══════════════════════════════════════════════════════════
        // PAYMENT SECTION — depends on appointment status
        // ══════════════════════════════════════════════════════════
 
        // ── CASE 1: COMPLETED + half_paid
        //    Patient needs to pay remaining 50% at clinic.
        //    Admin confirms they've collected it.
        if (isCompleted && isHalfPaid) ...[
          _paymentBanner(
            icon:    Icons.payments_rounded,
            color:   AdminDashboardScreen._blue,
            message: 'Collect remaining ₹${(consultationFee / 2).toStringAsFixed(0)} '
                     'from $patientName at the clinic',
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => controller.markPaymentComplete(
                appointmentId: appointmentId,
                consultationFee: consultationFee,
                patientName: patientName,
              ),
              icon: const Icon(Icons.check_circle_rounded, size: 15),
              label: const Text('Mark Full Payment Received',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDashboardScreen._blue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ]
 
        // ── CASE 2: COMPLETED + paid (full payment confirmed)
        else if (isCompleted && isPaid) ...[
          _paymentBanner(
            icon:    Icons.check_circle_rounded,
            color:   AdminDashboardScreen._green,
            message: 'Full payment of ₹${consultationFee.toStringAsFixed(0)} received',
          ),
        ]
 
        // ── CASE 3: CANCELLED + half_paid + refund not yet started
        //    Admin needs to initiate refund via Razorpay
        else if (isCancelled && isHalfPaid && refundStatus == 'none') ...[
          _paymentBanner(
            icon:    Icons.undo_rounded,
            color:   AdminDashboardScreen._red,
            message: 'Advance of ₹${amountPaid.toStringAsFixed(0)} '
                     'paid — refund required for $patientName',
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => controller.initiateRefund(
                appointmentId: appointmentId,
                amountPaid:    amountPaid,
                patientName:   patientName,
                patientId:     patientId,
              ),
              icon: const Icon(Icons.undo_rounded, size: 15),
              label: const Text('Initiate Refund',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDashboardScreen._red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ]
 
        // ── CASE 4: CANCELLED + refund requested (initiated, not yet complete)
        else if (isCancelled && refundStatus == 'requested') ...[
          _paymentBanner(
            icon:    Icons.hourglass_top_rounded,
            color:   AdminDashboardScreen._amber,
            message: 'Refund of ₹${amountPaid.toStringAsFixed(0)} '
                     'initiated — process via Razorpay dashboard',
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => controller.markRefundComplete(
                appointmentId: appointmentId,
                amountPaid:    amountPaid,
                patientName:   patientName,
              ),
              icon: const Icon(Icons.check_circle_outline, size: 15),
              label: const Text('Mark Refund Completed',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDashboardScreen._green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ]
 
        // ── CASE 5: Refund completed
        else if (refundStatus == 'completed' || isRefunded) ...[
          _paymentBanner(
            icon:    Icons.check_circle_rounded,
            color:   AdminDashboardScreen._green,
            message: 'Refund of ₹${amountPaid.toStringAsFixed(0)} '
                     'successfully completed for $patientName',
          ),
        ]
 
        // ── CASE 6: Old half_paid refund flow (patient-requested)
        //    Kept for backwards compatibility with existing appointments
        else if (paymentStatus == 'half_paid' && amountPaid > 0 &&
            refundStatus == 'requested') ...[
          _paymentBanner(
            icon:    Icons.hourglass_top_rounded,
            color:   AdminDashboardScreen._amber,
            message: '$patientName requested a refund of '
                     '₹${amountPaid.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => controller.markRefundComplete(
                appointmentId: appointmentId,
                amountPaid:    amountPaid,
                patientName:   patientName,
              ),
              icon: const Icon(Icons.check_circle_outline, size: 15),
              label: const Text('Mark Refund Completed',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDashboardScreen._green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ]),
    );
  }
 
  // ── Alert badge (top-right of card) ──────────────────────────
  Widget _alertBadge(String label, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Text(label,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color)),
      ]),
    );
  }
 
  // ── Payment / refund info banner ──────────────────────────────
  Widget _paymentBanner({
    required IconData icon,
    required Color    color,
    required String   message,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(message,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                  height: 1.4)),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// TAB 3 — REFERRALS
// ═══════════════════════════════════════════════════════════════
// ═══════════════════════════════════════════════════════════════
// TAB 3 — REFERRALS  (Incoming + Sent sub-tabs)
// ═══════════════════════════════════════════════════════════════
class _ReferralsTab extends StatelessWidget {
  final AdminDashboardController controller;
  const _ReferralsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(children: [
        // ── Sub-tab bar ────────────────────────────────────────
        Container(
          color: AdminDashboardScreen._surface,
          child: TabBar(
            labelColor:          AdminDashboardScreen._purple,
            unselectedLabelColor: AdminDashboardScreen._slate,
            indicatorColor:      AdminDashboardScreen._purple,
            indicatorWeight:     3,
            tabs: [
              // Incoming — live count badge
              Tab(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: controller.incomingReferrals,
                  builder: (_, snap) {
                    final count = snap.data?.where(
                          (r) => (r['status'] ?? '') == 'pending_admin',
                        ).length ?? 0;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.call_received_rounded, size: 15),
                        const SizedBox(width: 6),
                        const Text('Incoming'),
                        if (count > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AdminDashboardScreen._red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('$count',
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
              // Sent
              const Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.call_made_rounded, size: 15),
                    SizedBox(width: 6),
                    Text('Sent'),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Tab views ──────────────────────────────────────────
        Expanded(
          child: TabBarView(children: [
            // ── INCOMING ──────────────────────────────────────
            _ReferralList(
              stream:     controller.incomingReferrals,
              controller: controller,
              type:       _ReferralListType.incoming,
            ),
            // ── SENT ──────────────────────────────────────────
            _ReferralList(
              stream:     controller.sentReferrals,
              controller: controller,
              type:       _ReferralListType.sent,
            ),
          ]),
        ),
      ]),
    );
  }
}

// ── Enum to distinguish list rendering mode ──────────────────
enum _ReferralListType { incoming, sent }

// ── Generic list wrapper used by both sub-tabs ───────────────
class _ReferralList extends StatelessWidget {
  final Stream<List<Map<String, dynamic>>> stream;
  final AdminDashboardController           controller;
  final _ReferralListType                  type;

  const _ReferralList({
    required this.stream,
    required this.controller,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(
                  color: AdminDashboardScreen._purple));
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return _emptyState(
            type == _ReferralListType.incoming
                ? 'No incoming referrals yet.'
                : 'No referrals sent yet.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => type == _ReferralListType.incoming
              ? _ReferralCard(controller: controller, ref: items[i])
              : _SentReferralCard(ref: items[i]),
        );
      },
    );
  }
}

// ── SENT REFERRAL CARD (read-only history view) ──────────────
class _SentReferralCard extends StatelessWidget {
  final Map<String, dynamic> ref;
  const _SentReferralCard({required this.ref});

  @override
  Widget build(BuildContext context) {
    final status      = (ref['status'] ?? 'pending_admin') as String;
    final isAccepted  = status == 'accepted';
    final isCompleted = status == 'completed';

    Color  statusColor;
    String statusLabel;
    IconData statusIcon;
    if (isCompleted) {
      statusColor  = AdminDashboardScreen._green;
      statusLabel  = 'Completed';
      statusIcon   = Icons.done_all_rounded;
    } else if (isAccepted) {
      statusColor  = const Color(0xFF3B82F6);
      statusLabel  = 'Accepted';
      statusIcon   = Icons.check_circle_rounded;
    } else {
      statusColor  = AdminDashboardScreen._amber;
      statusLabel  = 'Pending';
      statusIcon   = Icons.hourglass_top_rounded;
    }

    // Safely read referredAt as String (may already be formatted or raw)
    final referredAt = (ref['referredAt'] ?? '').toString();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AdminDashboardScreen._purple.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        // ── Header row ──────────────────────────────────────
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AdminDashboardScreen._purple.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.call_made_rounded,
                color: AdminDashboardScreen._purple, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ref['patientName'] ?? 'Patient',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AdminDashboardScreen._ink)),
                const SizedBox(height: 2),
                Text(
                  'By Dr. ${ref['referringDoctorName'] ?? ''}',
                  style: const TextStyle(
                      fontSize: 12,
                      color: AdminDashboardScreen._slate),
                ),
              ],
            ),
          ),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: statusColor.withOpacity(0.3)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(statusIcon, size: 11, color: statusColor),
              const SizedBox(width: 4),
              Text(statusLabel,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusColor)),
            ]),
          ),
        ]),

        const SizedBox(height: 12),
        const Divider(height: 1, color: AdminDashboardScreen._border),
        const SizedBox(height: 12),

        // ── Destination ─────────────────────────────────────
        _infoRow(Icons.local_hospital_rounded, 'To Hospital',
            ref['receivingHospitalName'] ?? ''),
        const SizedBox(height: 8),

        // If accepted — show assigned doctor + date + token
        if (isAccepted || isCompleted) ...[
          if ((ref['receivingDoctorName'] ?? '').isNotEmpty)
            _infoRow(Icons.medical_services_rounded,
                'Assigned Doctor',
                'Dr. ${ref['receivingDoctorName']}'),
          const SizedBox(height: 8),
          if ((ref['assignedDate'] ?? '').isNotEmpty)
            _infoRow(Icons.calendar_today_rounded,
                'Appointment Date', ref['assignedDate']),
          const SizedBox(height: 8),
          if ((ref['tokenNumber'] ?? 0) > 0)
            _infoRow(Icons.confirmation_number_rounded,
                'Token', '#${ref['tokenNumber']}'),
          const SizedBox(height: 8),
        ] else ...[
          // Pending — show reason
          _infoRow(Icons.info_outline_rounded, 'Reason',
              ref['reason'] ?? ''),
          const SizedBox(height: 8),
        ],

        // Notes if any
        if ((ref['notes'] ?? '').toString().isNotEmpty) ...[
          _infoRow(Icons.notes_rounded, 'Notes', ref['notes']),
          const SizedBox(height: 8),
        ],

        // Date referred
        if (referredAt.isNotEmpty)
          _infoRow(Icons.schedule_rounded, 'Referred On',
              referredAt),

        // Pending notice
        if (!isAccepted && !isCompleted) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AdminDashboardScreen._amber.withOpacity(0.07),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: AdminDashboardScreen._amber
                      .withOpacity(0.25)),
            ),
            child: Row(children: const [
              Icon(Icons.hourglass_top_rounded,
                  size: 14,
                  color: AdminDashboardScreen._amber),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Waiting for the receiving hospital admin '
                  'to assign a doctor and confirm.',
                  style: TextStyle(
                      fontSize: 11,
                      color: AdminDashboardScreen._amber,
                      height: 1.4),
                ),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: AdminDashboardScreen._purple.withOpacity(0.08),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon,
            size: 13,
            color: AdminDashboardScreen._purple),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: AdminDashboardScreen._slate)),
            Text(value.isEmpty ? '—' : value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AdminDashboardScreen._ink)),
          ],
        ),
      ),
    ]);
  }
}

class _ReferralCard extends StatelessWidget {
  final AdminDashboardController controller;
  final Map<String, dynamic>     ref;
  const _ReferralCard({required this.controller, required this.ref});

  @override
  Widget build(BuildContext context) {
    final status     = ref['status'] ?? 'pending_admin';
    final isAccepted = status == 'accepted';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isAccepted
                ? AdminDashboardScreen._green.withOpacity(0.3)
                : AdminDashboardScreen._purple.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ref['patientName'] ?? 'Patient',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AdminDashboardScreen._ink)),
              const SizedBox(height: 2),
              Text(
                'From: Dr. ${ref['referringDoctorName']} · '
                '${ref['referringHospitalName']}',
                style: const TextStyle(
                    fontSize: 12, color: AdminDashboardScreen._slate),
              ),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isAccepted
                  ? AdminDashboardScreen._green.withOpacity(0.1)
                  : AdminDashboardScreen._amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isAccepted ? 'Accepted' : 'Pending',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isAccepted
                      ? AdminDashboardScreen._green
                      : AdminDashboardScreen._amber),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Text('Reason: ${ref['reason']}',
            style: const TextStyle(
                fontSize: 12, color: AdminDashboardScreen._slate)),
        if ((ref['notes'] ?? '').toString().isNotEmpty)
          Text('Notes: ${ref['notes']}',
              style: const TextStyle(
                  fontSize: 12, color: AdminDashboardScreen._slate)),
        if (!isAccepted) ...[
          const SizedBox(height: 14),
          const Divider(height: 1, color: AdminDashboardScreen._border),
          const SizedBox(height: 12),
          _AcceptReferralForm(referral: ref, controller: controller),
        ] else ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AdminDashboardScreen._green.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: AdminDashboardScreen._green.withOpacity(0.2)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Dr. ${ref['receivingDoctorName']}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AdminDashboardScreen._ink)),
              Text('Date: ${ref['assignedDate']}',
                  style: const TextStyle(
                      fontSize: 12, color: AdminDashboardScreen._slate)),
              Text('Token: #${ref['tokenNumber']}',
                  style: const TextStyle(
                      fontSize: 12, color: AdminDashboardScreen._slate)),
            ]),
          ),
        ],
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ACCEPT REFERRAL FORM
// ═══════════════════════════════════════════════════════════════
class _AcceptReferralForm extends StatefulWidget {
  final Map<String, dynamic>     referral;
  final AdminDashboardController controller;
  const _AcceptReferralForm(
      {required this.referral, required this.controller});

  @override
  State<_AcceptReferralForm> createState() => _AcceptReferralFormState();
}

// ═══════════════════════════════════════════════════════════════
// ACCEPT REFERRAL FORM  — working-day aware date picker
// ═══════════════════════════════════════════════════════════════


class _AcceptReferralFormState extends State<_AcceptReferralForm> {
  int?      _doctorIndex;
  DateTime? _selectedDate;
  final     _tokenCtrl      = TextEditingController();
  bool      _isLoadingToken = false;

  // ── Working-day abbreviation → weekday int mapping ────────
  static const Map<String, int> _dayToWeekday = {
    'Mon': 1, 'Tue': 2, 'Wed': 3, 'Thu': 4,
    'Fri': 5, 'Sat': 6, 'Sun': 7,
  };

  Map<String, dynamic>? get _selectedDoctor {
    final docs = widget.controller.approvedDoctorsList;
    if (_doctorIndex == null || _doctorIndex! >= docs.length) return null;
    return docs[_doctorIndex!];
  }

  Set<int> get _allowedWeekdays {
    final doctor = _selectedDoctor;
    if (doctor == null) return {};
    final days = (doctor['workingDays'] as List?)?.cast<String>() ?? [];
    return days.map((d) => _dayToWeekday[d] ?? -1).toSet()..remove(-1);
  }

  bool _isWorkingDay(DateTime date) {
    if (_selectedDoctor == null) return false;
    return _allowedWeekdays.contains(date.weekday);
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  DateTime _firstWorkingDayFrom(DateTime from) {
    var d = from;
    for (int i = 0; i < 90; i++) {
      if (_isWorkingDay(d)) return d;
      d = d.add(const Duration(days: 1));
    }
    return from;
  }

  Future<void> _fetchNextToken() async {
    final doctor = _selectedDoctor;
    final date   = _selectedDate;
    if (doctor == null || date == null) return;

    setState(() => _isLoadingToken = true);
    try {
      final dateKey   = _fmtDate(date);
      final counterId = '${doctor['uid']}_$dateKey';
      final snap = await FirebaseFirestore.instance
          .collection('token_counters')
          .doc(counterId)
          .get();
      final lastIssued = (snap.data()?['lastIssuedToken'] as int?) ?? 0;
      _tokenCtrl.text = '${lastIssued + 1}';
    } catch (e) {
      _tokenCtrl.text = '1';
    } finally {
      if (mounted) setState(() => _isLoadingToken = false);
    }
  }

  Widget _fieldBox({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminDashboardScreen._border),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final doctors = widget.controller.approvedDoctorsList;

      if (widget.controller.assignmentLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                    color: AdminDashboardScreen._purple),
                SizedBox(height: 12),
                Text('Loading doctors…',
                    style: TextStyle(
                        fontSize: 12,
                        color: AdminDashboardScreen._slate)),
              ],
            ),
          ),
        );
      }

      if (doctors.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AdminDashboardScreen._bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AdminDashboardScreen._border),
          ),
          child: const Row(children: [
            Icon(Icons.info_outline_rounded,
                size: 15, color: AdminDashboardScreen._slate),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'No approved doctors available. '
                'Approve a doctor from the Staff tab first.',
                style: TextStyle(
                    fontSize: 12,
                    color: AdminDashboardScreen._slate),
              ),
            ),
          ]),
        );
      }

      final doctor      = _selectedDoctor;
      final hoursFrom   = doctor?['workingHoursFrom'] as String? ?? '';
      final hoursTo     = doctor?['workingHoursTo']   as String? ?? '';
      final slotMinutes = (doctor?['slotDuration'] as num?)?.toInt() ?? 10;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Assign Doctor & Date',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AdminDashboardScreen._ink)),
          const SizedBox(height: 10),

          // ── Doctor dropdown ──────────────────────────────
          _fieldBox(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _doctorIndex,
                isExpanded: true,
                hint: const Text('Select doctor…',
                    style: TextStyle(
                        fontSize: 13,
                        color: AdminDashboardScreen._slate)),
                items: List.generate(doctors.length, (i) {
                  final d = doctors[i];
                  return DropdownMenuItem<int>(
                    value: i,
                    child: Text(
                      'Dr. ${d['fullName']} · ${d['specialization']}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }),
                onChanged: (i) {
                  setState(() {
                    _doctorIndex  = i;
                    _selectedDate = null; // reset when doctor changes
                    _tokenCtrl.clear();
                  });
                },
              ),
            ),
          ),

          // ── Date picker ──────────────────────────────────
          // Non-working days are silently greyed out / blocked.
          // No working-day labels or hours are shown to the admin.
          GestureDetector(
            onTap: doctor == null
                ? null
                : () async {
                    final now         = DateTime.now();
                    final from        = now.add(const Duration(days: 1));
                    final initialDate = _firstWorkingDayFrom(from);

                    final picked = await showDatePicker(
                      context: context,
                      initialDate: initialDate,
                      firstDate:   from,
                      lastDate:    now.add(const Duration(days: 90)),
                      selectableDayPredicate: _isWorkingDay,
                      builder: (ctx, child) => Theme(
                        data: ThemeData.light().copyWith(
                          colorScheme: const ColorScheme.light(
                              primary: AdminDashboardScreen._purple),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                      _fetchNextToken();
                    }
                  },
            child: _fieldBox(
              child: SizedBox(
                height: 48,
                child: Row(children: [
                  Icon(Icons.calendar_today_rounded,
                      size: 15,
                      color: doctor == null
                          ? AdminDashboardScreen._border
                          : AdminDashboardScreen._slate),
                  const SizedBox(width: 8),
                  Text(
                    doctor == null
                        ? 'Select a doctor first'
                        : _selectedDate == null
                            ? 'Select appointment date…'
                            : _fmtDate(_selectedDate!),
                    style: TextStyle(
                      fontSize: 13,
                      color: doctor == null
                          ? AdminDashboardScreen._border
                          : _selectedDate == null
                              ? AdminDashboardScreen._slate
                              : AdminDashboardScreen._ink,
                    ),
                  ),
                ]),
              ),
            ),
          ),

          // ── Token number field ───────────────────────────
          _fieldBox(
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _tokenCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: _isLoadingToken
                        ? 'Fetching next token…'
                        : 'Token number',
                    hintStyle: const TextStyle(
                        fontSize: 13,
                        color: AdminDashboardScreen._slate),
                    prefixIcon: const Icon(
                        Icons.confirmation_number_outlined,
                        size: 15,
                        color: AdminDashboardScreen._slate),
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (_selectedDoctor != null && _selectedDate != null)
                GestureDetector(
                  onTap: _isLoadingToken ? null : _fetchNextToken,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: _isLoadingToken
                        ? const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AdminDashboardScreen._purple))
                        : const Icon(Icons.refresh_rounded,
                            size: 18,
                            color: AdminDashboardScreen._purple),
                  ),
                ),
            ]),
          ),

          // ── Token info banner ────────────────────────────
          if (_selectedDoctor != null &&
              _selectedDate != null &&
              _tokenCtrl.text.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AdminDashboardScreen._purple.withOpacity(0.06),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AdminDashboardScreen._purple.withOpacity(0.2)),
              ),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded,
                    size: 13, color: AdminDashboardScreen._purple),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Token #${_tokenCtrl.text} will be assigned. '
                    'You can edit this if needed.',
                    style: const TextStyle(
                        fontSize: 11,
                        color: AdminDashboardScreen._purple),
                  ),
                ),
              ]),
            ),
          ],

          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: (_selectedDoctor == null ||
                      _selectedDate == null ||
                      _tokenCtrl.text.trim().isEmpty ||
                      _isLoadingToken)
                  ? null
                  : () async {
                      await widget.controller.acceptReferral(
                        referralId:   widget.referral['uid'],
                        patientId:    widget.referral['patientId']   ?? '',
                        patientName:  widget.referral['patientName'] ?? '',
                        doctorUid:    _selectedDoctor!['uid'],
                        doctorName:   _selectedDoctor!['fullName'],
                        assignedDate: _fmtDate(_selectedDate!),
                        tokenNumber:
                            int.tryParse(_tokenCtrl.text.trim()) ?? 1,
                        receivingHospitalName:
                            widget.controller.hospitalName.value,
                        workingHoursFrom: hoursFrom,
                        workingHoursTo:   hoursTo,
                        slotDuration:     slotMinutes,
                        consultationFee:
                            (_selectedDoctor!['consultationFee'] as num?)
                                    ?.toDouble() ??
                                0,
                      );
                    },
              icon: const Icon(Icons.check_rounded, size: 15),
              label: const Text('Confirm Referral',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDashboardScreen._purple,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AdminDashboardScreen._purple.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      );
    });
  }
}

// ═══════════════════════════════════════════════════════════════
// ASSIGN NURSE FORM
// ═══════════════════════════════════════════════════════════════
class _AssignNurseForm extends StatefulWidget {
  final AdminDashboardController controller;
  const _AssignNurseForm({required this.controller});

  @override
  State<_AssignNurseForm> createState() => _AssignNurseFormState();
}

class _AssignNurseFormState extends State<_AssignNurseForm> {
  int? _nurseIndex;
  int? _doctorIndex;

  Map<String, dynamic>? get _nurse {
    final list = widget.controller.approvedNursesList;
    if (_nurseIndex == null || _nurseIndex! >= list.length) return null;
    return list[_nurseIndex!];
  }

  Map<String, dynamic>? get _doctor {
    final list = widget.controller.approvedDoctorsList;
    if (_doctorIndex == null || _doctorIndex! >= list.length) return null;
    return list[_doctorIndex!];
  }

  Widget _dropdown({
    required int? value,
    required String hint,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AdminDashboardScreen._bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminDashboardScreen._border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          hint: Text(hint,
              style: const TextStyle(
                  fontSize: 13, color: AdminDashboardScreen._slate)),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AdminDashboardScreen._slate),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final nurses  = widget.controller.approvedNursesList;
      final doctors = widget.controller.approvedDoctorsList;
      return Column(children: [
        _dropdown(
          value: _nurseIndex,
          hint: 'Choose a nurse…',
          items: List.generate(nurses.length, (i) => DropdownMenuItem<int>(
            value: i,
            child: Text(
              '${nurses[i]['fullName'] ?? 'Nurse'} · '
              '${nurses[i]['qualification'] ?? ''}',
              style: const TextStyle(fontSize: 13),
            ),
          )),
          onChanged: (i) => setState(() => _nurseIndex = i),
        ),
        _dropdown(
          value: _doctorIndex,
          hint: 'Choose a doctor…',
          items: List.generate(doctors.length, (i) => DropdownMenuItem<int>(
            value: i,
            child: Text(
              'Dr. ${doctors[i]['fullName'] ?? 'Doctor'}  ·  '
              '${doctors[i]['specialization'] ?? ''}',
              style: const TextStyle(fontSize: 13),
            ),
          )),
          onChanged: (i) => setState(() => _doctorIndex = i),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (_nurse == null || _doctor == null)
                ? null
                : () async {
                    await widget.controller.assignNurseToDoctor(
                      nurseUid:             _nurse!['uid']           ?? '',
                      nurseName:            _nurse!['fullName']      ?? '',
                      nurseQualification:   _nurse!['qualification'] ?? '',
                      nurseShift:           _nurse!['shift']         ?? '',
                      doctorUid:            _doctor!['uid']             ?? '',
                      doctorName:           _doctor!['fullName']         ?? '',
                      doctorSpecialization: _doctor!['specialization']   ?? '',
                    );
                    setState(() { _nurseIndex = null; _doctorIndex = null; });
                  },
            icon: const Icon(Icons.link_rounded, size: 16),
            label: const Text('Assign',
                style: TextStyle(fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminDashboardScreen._purple,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  AdminDashboardScreen._purple.withOpacity(0.4),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
      ]);
    });
  }
}

// ═══════════════════════════════════════════════════════════════
// BOTTOM NAV (phone only)
// ═══════════════════════════════════════════════════════════════
class _BottomNav extends StatelessWidget {
  final AdminDashboardController controller;
  const _BottomNav({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 12,
                  offset: Offset(0, -3))
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: controller.selectedTab.value.clamp(0, 4),
            onTap: controller.selectTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: AdminDashboardScreen._purple,
            unselectedItemColor: AdminDashboardScreen._slate,
            selectedFontSize: 10,
            unselectedFontSize: 9,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_rounded), label: 'Overview'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.people_alt_rounded), label: 'Staff'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month_rounded),
                  label: 'Appointments'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.swap_horiz_rounded), label: 'Referrals'),
              // BottomNavigationBarItem(
              //     icon: Icon(Icons.person_add_rounded), label: 'Register'),
            ],
          ),
          
        ));
  }
}

// ═══════════════════════════════════════════════════════════════
// SHARED EMPTY STATE
// ═══════════════════════════════════════════════════════════════
Widget _emptyState(String message) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(48),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.inbox_rounded, size: 52, color: Color(0xFFCBD5E1)),
        const SizedBox(height: 12),
        Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 14,
                color: AdminDashboardScreen._slate,
                fontWeight: FontWeight.w500)),
      ]),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════
// TAB 4 — REGISTER STAFF
// Admin registers a doctor or nurse — status = pending,
// admin approves from Staff tab as normal.
// ═══════════════════════════════════════════════════════════════
class _RegisterStaffTab extends StatefulWidget {
  final AdminDashboardController controller;
  const _RegisterStaffTab({required this.controller});

  @override
  State<_RegisterStaffTab> createState() => _RegisterStaffTabState();
}

class _RegisterStaffTabState extends State<_RegisterStaffTab>
    with SingleTickerProviderStateMixin {
  late TabController _tc;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        color: AdminDashboardScreen._surface,
        child: TabBar(
          controller: _tc,
          labelColor: AdminDashboardScreen._purple,
          unselectedLabelColor: AdminDashboardScreen._slate,
          indicatorColor: AdminDashboardScreen._purple,
          indicatorWeight: 3,
          tabs: const [
            Tab(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.medical_services_rounded, size: 15),
                SizedBox(width: 6),
                Text('Doctor'),
              ]),
            ),
            Tab(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.local_hospital_rounded, size: 15),
                SizedBox(width: 6),
                Text('Nurse'),
              ]),
            ),
          ],
        ),
      ),
      Expanded(
        child: TabBarView(
          controller: _tc,
          children: [
            _DoctorRegistrationForm(controller: widget.controller),
            _NurseRegistrationForm(controller: widget.controller),
          ],
        ),
      ),
    ]);
  }
}

// ── DOCTOR REGISTRATION FORM ─────────────────────────────────
class _DoctorRegistrationForm extends StatefulWidget {
  final AdminDashboardController controller;
  const _DoctorRegistrationForm({required this.controller});

  @override
  State<_DoctorRegistrationForm> createState() =>
      _DoctorRegistrationFormState();
}

class _DoctorRegistrationFormState
    extends State<_DoctorRegistrationForm> {
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _licCtrl     = TextEditingController();
  final _qualCtrl    = TextEditingController();
  final _feeCtrl     = TextEditingController(text: '0');
  final _slotCtrl    = TextEditingController(text: '10');
  bool  _showPass    = false;

  static const Color _bg     = Color(0xFFF1F5F9);
  static const Color _white  = Color(0xFFFFFFFF);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _ink    = Color(0xFF0F172A);
  static const Color _slate  = Color(0xFF64748B);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _green  = Color(0xFF10B981);
  static const Color _red    = Color(0xFFEF4444);

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    _licCtrl.dispose();  _qualCtrl.dispose();  _feeCtrl.dispose();
    _slotCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Info banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _purple.withOpacity(0.07),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _purple.withOpacity(0.25)),
          ),
          child: Row(children: [
            const Icon(Icons.info_outline_rounded,
                size: 15, color: _purple),
            const SizedBox(width: 8),
            Expanded(
              child: Obx(() => Text(
                'Hospital: ${widget.controller.hospitalName.value}  '
                '— doctor will be registered here. '
                'Status: Pending (approve from Staff tab).',
                style: const TextStyle(
                    fontSize: 11, color: _purple, height: 1.4),
              )),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        _label('Full Name'),
        _field(_nameCtrl, 'Dr. John Smith'),
        const SizedBox(height: 12),

        _label('Email'),
        _field(_emailCtrl, 'doctor@hospital.com',
            type: TextInputType.emailAddress),
        const SizedBox(height: 12),

        _label('Password'),
        _passField(),
        const SizedBox(height: 12),

        _label('Specialization'),
        _specDropdown(),
        const SizedBox(height: 12),

        _label('Qualification'),
        _field(_qualCtrl, 'e.g. MBBS, MD, MS'),
        const SizedBox(height: 12),

        _label('Medical License Number'),
        _field(_licCtrl, 'MED-12345'),
        const SizedBox(height: 12),

        _label('Consultation Fee (₹)'),
        _field(_feeCtrl, 'e.g. 300',
            type: TextInputType.number),
        const SizedBox(height: 12),

        _label('Slot Duration (minutes)'),
        _field(_slotCtrl, 'e.g. 10',
            type: TextInputType.number),
        const SizedBox(height: 12),

        _label('Working Days'),
        _workingDaysPicker(),
        const SizedBox(height: 12),

        _label('Working Hours'),
        _timePicker(),
        const SizedBox(height: 20),

        _submitButton(),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _slate)),
    );
  }

  Widget _field(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        style: const TextStyle(fontSize: 13, color: _ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _passField() {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: TextField(
        controller: _passCtrl,
        obscureText: !_showPass,
        style: const TextStyle(fontSize: 13, color: _ink),
        decoration: InputDecoration(
          hintText: 'Min 6 characters',
          hintStyle:
              const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          suffixIcon: IconButton(
            icon: Icon(
                _showPass
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                size: 18, color: _slate),
            onPressed: () => setState(() => _showPass = !_showPass),
          ),
        ),
      ),
    );
  }

  Widget _specDropdown() {
    return Obx(() {
      final val = widget.controller.regDoctorSpec.value.isEmpty
          ? null
          : widget.controller.regDoctorSpec.value;
      return Container(
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: val,
            isExpanded: true,
            dropdownColor: _white,
            hint: const Text('Select specialization',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: _slate),
            items: widget.controller.doctorSpecializations
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s,
                          style: const TextStyle(
                              fontSize: 13, color: _ink)),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) widget.controller.regDoctorSpec.value = v;
            },
          ),
        ),
      );
    });
  }

  Widget _workingDaysPicker() {
    return Obx(() {
      final selected = widget.controller.regDoctorWorkingDays.toList();
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: widget.controller.doctorWorkingDays.map((day) {
          final isSel = selected.contains(day);
          return GestureDetector(
            onTap: () => widget.controller.toggleDoctorWorkingDay(day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 46, height: 40,
              decoration: BoxDecoration(
                color: isSel ? _purple : _white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: isSel ? _purple : _border),
              ),
              child: Center(
                child: Text(day,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSel ? Colors.white : _slate)),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _timePicker() {
    return Obx(() => Row(children: [
          Expanded(child: _timeBtn('From',
              widget.controller.regDoctorFromTime.value, true)),
          const SizedBox(width: 10),
          Expanded(child: _timeBtn('To',
              widget.controller.regDoctorToTime.value, false)),
        ]));
  }

  Widget _timeBtn(String label, String time, bool isFrom) {
    return GestureDetector(
      onTap: () => widget.controller.selectDoctorTime(context, isFrom),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$label: $time',
                style: const TextStyle(fontSize: 13, color: _ink)),
            const Icon(Icons.access_time_rounded,
                size: 15, color: _slate),
          ],
        ),
      ),
    );
  }

  Widget _submitButton() {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: widget.controller.isRegistering.value
            ? null
            : _submit,
        icon: widget.controller.isRegistering.value
            ? const SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.medical_services_rounded, size: 18),
        label: Text(widget.controller.isRegistering.value
            ? 'Registering…'
            : 'Register Doctor'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _purple,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _purple.withOpacity(0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 0,
          textStyle: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    ));
  }

  Future<void> _submit() async {
    await widget.controller.registerDoctor(
      fullName:        _nameCtrl.text.trim(),
      email:           _emailCtrl.text.trim(),
      password:        _passCtrl.text.trim(),
      specialization:  widget.controller.regDoctorSpec.value,
      qualification:   _qualCtrl.text.trim(),
      licenseNumber:   _licCtrl.text.trim(),
      workingDays:     widget.controller.regDoctorWorkingDays.toList(),
      workingHoursFrom: widget.controller.regDoctorFromTime.value,
      workingHoursTo:   widget.controller.regDoctorToTime.value,
      slotDuration:    int.tryParse(_slotCtrl.text.trim()) ?? 10,
      consultationFee: double.tryParse(_feeCtrl.text.trim()) ?? 0,
    );

    if (!widget.controller.isRegistering.value) {
      // Clear form on success
      _nameCtrl.clear(); _emailCtrl.clear(); _passCtrl.clear();
      _licCtrl.clear();  _qualCtrl.clear();
      _feeCtrl.text  = '0';
      _slotCtrl.text = '10';
      widget.controller.regDoctorSpec.value = '';
      widget.controller.regDoctorWorkingDays.clear();
    }
  }
}

// ── NURSE REGISTRATION FORM ──────────────────────────────────
class _NurseRegistrationForm extends StatefulWidget {
  final AdminDashboardController controller;
  const _NurseRegistrationForm({required this.controller});

  @override
  State<_NurseRegistrationForm> createState() =>
      _NurseRegistrationFormState();
}

class _NurseRegistrationFormState
    extends State<_NurseRegistrationForm> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _licCtrl   = TextEditingController();
  String? _selectedQual;
  bool    _showPass = false;

  static const Color _white  = Color(0xFFFFFFFF);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _ink    = Color(0xFF0F172A);
  static const Color _slate  = Color(0xFF64748B);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _pink   = Color(0xFFEC4899);

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _licCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Info banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _pink.withOpacity(0.07),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _pink.withOpacity(0.25)),
          ),
          child: Row(children: [
            const Icon(Icons.info_outline_rounded,
                size: 15, color: _pink),
            const SizedBox(width: 8),
            Expanded(
              child: Obx(() => Text(
                'Hospital: ${widget.controller.hospitalName.value}  '
                '— nurse will be registered here. '
                'Status: Pending (approve from Staff tab).',
                style: const TextStyle(
                    fontSize: 11, color: _pink, height: 1.4),
              )),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        _label('Full Name'),
        _field(_nameCtrl, 'Jane Smith'),
        const SizedBox(height: 12),

        _label('Email'),
        _field(_emailCtrl, 'nurse@hospital.com',
            type: TextInputType.emailAddress),
        const SizedBox(height: 12),

        _label('Password'),
        _passField(),
        const SizedBox(height: 12),

        _label('Qualification'),
        _qualDropdown(),
        const SizedBox(height: 12),

        _label('Nursing License Number'),
        _field(_licCtrl, 'RN-12345'),
        const SizedBox(height: 20),

        _submitButton(),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _slate)),
      );

  Widget _field(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        style: const TextStyle(fontSize: 13, color: _ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              fontSize: 13, color: Color(0xFF94A3B8)),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _passField() {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: TextField(
        controller: _passCtrl,
        obscureText: !_showPass,
        style: const TextStyle(fontSize: 13, color: _ink),
        decoration: InputDecoration(
          hintText: 'Min 6 characters',
          hintStyle: const TextStyle(
              fontSize: 13, color: Color(0xFF94A3B8)),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          suffixIcon: IconButton(
            icon: Icon(
                _showPass
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                size: 18, color: _slate),
            onPressed: () => setState(() => _showPass = !_showPass),
          ),
        ),
      ),
    );
  }

  Widget _qualDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedQual,
          isExpanded: true,
          dropdownColor: _white,
          hint: const Text('Select qualification',
              style: TextStyle(
                  fontSize: 13, color: Color(0xFF94A3B8))),
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: _slate),
          items: widget.controller.nurseQualifications
              .map((q) => DropdownMenuItem(
                    value: q,
                    child: Text(q,
                        style: const TextStyle(
                            fontSize: 13, color: _ink)),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _selectedQual = v),
        ),
      ),
    );
  }

  Widget _submitButton() {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: widget.controller.isRegistering.value
            ? null
            : _submit,
        icon: widget.controller.isRegistering.value
            ? const SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.local_hospital_rounded, size: 18),
        label: Text(widget.controller.isRegistering.value
            ? 'Registering…'
            : 'Register Nurse'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _pink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _pink.withOpacity(0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 0,
          textStyle: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
    ));
  }

  Future<void> _submit() async {
    await widget.controller.registerNurse(
      fullName:      _nameCtrl.text.trim(),
      email:         _emailCtrl.text.trim(),
      password:      _passCtrl.text.trim(),
      qualification: _selectedQual ?? '',
      licenseNumber: _licCtrl.text.trim(),
    );

    if (!widget.controller.isRegistering.value) {
      _nameCtrl.clear(); _emailCtrl.clear();
      _passCtrl.clear(); _licCtrl.clear();
      setState(() => _selectedQual = null);
    }
  }
}