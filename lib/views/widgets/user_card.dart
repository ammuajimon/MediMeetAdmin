import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String role;
  final bool showActions;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const UserCard({
    Key? key,
    required this.data,
    required this.role,
    required this.showActions,
    this.onApprove,
    this.onReject,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String name            = data['fullName'] ?? 'Unknown';
    final String email           = data['email'] ?? '';
    final String status          = data['status'] ?? 'pending';
    final String profileImageUrl = data['profileImageUrl'] ?? '';   // ← NEW
    final Timestamp? ts          = data['createdAt'] as Timestamp?;
    final String dateStr         = ts != null ? _formatDate(ts.toDate()) : 'N/A';

    // Role-specific fields
    final String subtitle = role == 'doctor'
        ? (data['specialization'] ?? 'Doctor')
        : (data['qualification'] ?? data['department'] ?? 'Nurse');

    final String extra = role == 'doctor'
        ? 'License: ${data['licenseNumber'] ?? 'N/A'}'
        : 'License: ${data['nursingLicenseNumber'] ?? 'N/A'}';

    final String extra2 = role == 'doctor'
        ? 'Hospital: ${data['hospitalName'] ?? 'N/A'}'
        : 'Qualification: ${data['qualification'] ?? 'N/A'}';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _statusBorderColor(status),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ──────────────────────────────────
          Row(
            children: [
              // ── Avatar: profile photo or initials ───────
              _buildAvatar(name, profileImageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: _roleColor(role),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Status badge
              _buildStatusBadge(status),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),

          // ── Details ─────────────────────────────────────
          _buildInfoRow(Icons.email_outlined, email),
          const SizedBox(height: 6),
          _buildInfoRow(Icons.badge_outlined, extra),
          const SizedBox(height: 6),
          _buildInfoRow(
            role == 'doctor'
                ? Icons.local_hospital_outlined
                : Icons.school_outlined,
            extra2,
          ),
          const SizedBox(height: 6),
          _buildInfoRow(Icons.calendar_today_outlined, 'Applied: $dateStr'),

          // ── Rejection reason if rejected ─────────────────
          if (status == 'rejected' &&
              data['rejectionReason'] != null &&
              data['rejectionReason'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 14, color: Color(0xFFEF4444)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Reason: ${data['rejectionReason']}',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFFEF4444)),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ── Action buttons for pending ───────────────────
          if (showActions && status == 'pending') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                // Reject
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Approve
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── Profile photo avatar ───────────────────────────────────
  Widget _buildAvatar(String name, String imageUrl) {
    final Color color    = _roleColor(role);
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    // Fallback initials widget (reused in two places below)
    Widget initialsWidget = Center(
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.10),
        border: Border.all(
          color: imageUrl.isNotEmpty
              ? color.withOpacity(0.50)
              : color.withOpacity(0.20),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                // ── Spinner while image loads ──────────────
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(color),
                        value: progress.expectedTotalBytes != null
                            ? progress.cumulativeBytesLoaded /
                                progress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
                // ── Fall back to initials if URL is broken ─
                errorBuilder: (context, error, stack) => initialsWidget,
              )
            : initialsWidget,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg, fg;
    IconData icon;
    String label;

    switch (status) {
      case 'approved':
        bg    = const Color(0xFFD1FAE5);
        fg    = const Color(0xFF065F46);
        icon  = Icons.check_circle_rounded;
        label = 'Approved';
        break;
      case 'rejected':
        bg    = const Color(0xFFFEE2E2);
        fg    = const Color(0xFF991B1B);
        icon  = Icons.cancel_rounded;
        label = 'Rejected';
        break;
      default:
        bg    = const Color(0xFFFEF3C7);
        fg    = const Color(0xFF92400E);
        icon  = Icons.hourglass_top_rounded;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }

  Color _statusBorderColor(String status) {
    switch (status) {
      case 'approved': return const Color(0xFF10B981).withOpacity(0.3);
      case 'rejected': return const Color(0xFFEF4444).withOpacity(0.3);
      default:         return const Color(0xFFF59E0B).withOpacity(0.3);
    }
  }

  Color _roleColor(String role) {
    return role == 'doctor'
        ? const Color(0xFF3B82F6)
        : const Color(0xFFEC4899);
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}