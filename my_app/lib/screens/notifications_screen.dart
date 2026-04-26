import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../services/providers.dart';
import '../services/concern_service.dart';
import '../services/user_service.dart';
import '../models/concern.dart';
import '../models/audit_trail.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _selectedFilter = 'All Notifications';

  @override
  Widget build(BuildContext context) {
    final userRole = ref.watch(userRoleProvider);
    final userId = ref.watch(userIdProvider) ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildHeader(isDark),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildMainContent(isDark, userRole, userId)),
                  const SizedBox(width: 32),
                  Expanded(flex: 1, child: _buildRightSidebar(isDark)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(40, 40, 40, 20),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Notifications', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(height: 4),
              Text('Stay updated with the latest activity on your concerns and system updates.', 
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.notifications_none_rounded, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isDark, String? userRole, String userId) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildFilterTabs(isDark),
          Expanded(child: _buildNotificationsList(isDark, userRole, userId)),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('You\'ve reached the end of notifications', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(bool isDark) {
    final tabs = ['All Notifications', 'Concern Updates', 'System Updates', 'Reminders'];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          ...tabs.map((tab) => _tabItem(tab, isDark)),
          const Spacer(),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.grey),
            label: const Text('Mark all as read', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(String label, bool isDark) {
    bool isSelected = _selectedFilter == label;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 24),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: isSelected ? const Border(bottom: BorderSide(color: Colors.red, width: 2)) : null,
        ),
        child: Text(label, style: TextStyle(
          color: isSelected ? Colors.red : Colors.grey,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        )),
      ),
    );
  }

  Widget _buildNotificationsList(bool isDark, String? userRole, String userId) {
    final concernsAsync = ref.watch(allConcernsProvider);

    return concernsAsync.when(
      data: (concerns) {
        final myConcerns = concerns.where((c) => c.studentId == userId).toList();
        List<Widget> notificationWidgets = [];

        int idx = 0;
        for (var c in myConcerns) {
          if (c.status == ConcernStatus.resolved) {
            notificationWidgets.add(_buildNotificationItem(
              icon: Icons.check_circle_outline,
              color: Colors.green,
              title: 'Your concern has been resolved',
              message: 'Your concern "${c.title}" has been marked as Resolved.',
              time: c.resolvedAt ?? c.lastUpdatedAt ?? c.createdAt,
              isDark: isDark,
              isUnread: false,
            ));
          }

          if (c.status == ConcernStatus.read || c.status == ConcernStatus.resolved) {
            notificationWidgets.add(_buildNotificationItem(
              icon: Icons.mark_chat_read_outlined,
              color: Colors.blue,
              title: 'Admin is reviewing your concern',
              message: 'Admin has read your concern "${c.title}" and is now working on it.',
              time: c.readAt ?? c.createdAt.add(const Duration(hours: 1)),
              isDark: isDark,
              isUnread: idx % 3 == 0, 
            ));
          }

          notificationWidgets.add(_buildNotificationItem(
            icon: Icons.assignment_outlined,
            color: Colors.redAccent,
            title: 'Concern successfully submitted',
            message: 'Your concern "${c.title}" has been received by the system.',
            time: c.createdAt,
            isDark: isDark,
            isUnread: false,
          ));
          idx++;
        }

        notificationWidgets.add(_buildNotificationItem(
          icon: Icons.settings_input_component,
          color: Colors.purpleAccent,
          title: 'Upcoming maintenance',
          message: 'The system will undergo maintenance on May 25, 2025 from 12:00 AM to 2:00 AM.',
          time: DateTime.now().subtract(const Duration(days: 1)),
          isDark: isDark,
          isUnread: false,
        ));

        if (notificationWidgets.isEmpty) return _buildEmptyState();

        return ListView(
          padding: EdgeInsets.zero,
          children: notificationWidgets,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required DateTime time,
    required bool isDark,
    bool isUnread = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.05))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(message, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black54)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(_formatTime(time), style: const TextStyle(fontSize: 11, color: Colors.grey)),
          if (isUnread) ...[
            const SizedBox(width: 8),
            const CircleAvatar(radius: 3, backgroundColor: Colors.red),
          ]
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return DateFormat('MMM dd, yyyy').format(time);
  }

  Widget _buildRightSidebar(bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notification Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              const Text('Choose what you want to be notified about.', style: TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 24),
              _preferenceSwitch('Concern Updates', true),
              _preferenceSwitch('Messages', true),
              _preferenceSwitch('System Updates', true),
              _preferenceSwitch('Reminders', true),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.settings_outlined, size: 16),
                  label: const Text('Manage Preferences', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _preferenceSwitch(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const Text('Updates on your submitted concerns', style: TextStyle(fontSize: 9, color: Colors.grey)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (v) {},
            activeColor: Colors.red,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.notifications_none, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('No notifications found', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
