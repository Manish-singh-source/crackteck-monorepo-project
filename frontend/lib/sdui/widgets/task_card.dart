import 'package:flutter/material.dart';

/// Task card widget for sales dashboard
/// Displays meeting/follow-up task information in a horizontal scrollable card
class TaskCard extends StatelessWidget {
  final String kind; // "Meeting" or "Follow-Up"
  final String leadId;
  final String meetingId;
  final String name;
  final String email;
  final String date;
  final String time;
  final String status;
  final String notes;
  final VoidCallback? onView;

  const TaskCard({
    super.key,
    required this.kind,
    required this.leadId,
    required this.meetingId,
    required this.name,
    required this.email,
    required this.date,
    required this.time,
    required this.status,
    required this.notes,
    this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row with badge and view button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Kind badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F2EC),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    kind,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF007C2F),
                    ),
                  ),
                ),
                // View button
                GestureDetector(
                  onTap: onView,
                  child: Container(
                    height: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF007C2F)),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Center(
                      child: Text(
                        'View',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF007C2F),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Task details
            _buildDetailRow('Lead ID', leadId),
            _buildDetailRow('Follow up ID', meetingId),
            _buildDetailRow('Number', '+91 **** ****'),
            _buildDetailRow('Location', 'ABC Corp HQ'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1C1C1E),
            ),
          ),
        ],
      ),
    );
  }
}

/// Task detail bottom sheet
/// Shows detailed information about a task with action buttons
class TaskDetailSheet extends StatelessWidget {
  final String leadId;
  final String meetingId;
  final String name;
  final String title;
  final String date;
  final String time;
  final String status;
  final String type;
  final String location;
  final String agenda;
  final String followUpTask;
  final String attachments;

  const TaskDetailSheet({
    super.key,
    required this.leadId,
    required this.meetingId,
    required this.name,
    required this.title,
    required this.date,
    required this.time,
    required this.status,
    required this.type,
    required this.location,
    required this.agenda,
    required this.followUpTask,
    required this.attachments,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE0E0E0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildDetailRow('Lead ID', leadId),
                  _buildDetailRow('Meeting ID', meetingId),
                  _buildDetailRow('Name', name),
                  _buildDetailRow('Title', title),
                  _buildDetailRow('Date', date),
                  _buildDetailRow('Time', time),
                  _buildDetailRow('Status', status, isStatus: true),
                  _buildDetailRow('Type', type),
                  _buildDetailRow('Location / Meeting Link', location),
                  _buildDetailRow('Meeting Agenda / Notes', agenda),
                  _buildDetailRow('Follow-up Task', followUpTask),
                  _buildDetailRow('Attachments', ''),
                  const SizedBox(height: 12),
                  // Attachment placeholder
                  Container(
                    width: 120,
                    height: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'IMAGE',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          'Call',
                          const Color(0xFF007C2F),
                          Colors.white,
                          Icons.phone,
                          () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          'Chat',
                          const Color(0xFF007C2F),
                          Colors.white,
                          Icons.chat,
                          () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          'Edit',
                          const Color(0xFFFFEFE5),
                          const Color(0xFFFF8A3D),
                          Icons.edit,
                          () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          'Delete',
                          const Color(0xFFFFE8E8),
                          const Color(0xFFFF3B30),
                          Icons.delete,
                          () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isStatus && value == 'Pending'
                    ? const Color(0xFFFF3B30)
                    : const Color(0xFF1C1C1E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    Color backgroundColor,
    Color textColor,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: textColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
