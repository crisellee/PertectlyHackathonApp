import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/concern.dart';
import '../services/concern_service.dart';
import '../services/providers.dart';
import '../services/user_service.dart';
import 'concern_detail_screen.dart';
import 'ai_chat_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'my_concerns_screen.dart';

final studentConcernsProvider = StreamProvider.family<List<Concern>, String>((ref, studentId) {
  return ref.watch(concernServiceProvider).getConcernsByStudent(studentId);
});

class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(userIdProvider) ?? '';
    final userDataAsync = ref.watch(userDataProvider(userId));
    final concernsAsync = ref.watch(studentConcernsProvider(userId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopHeader(context, userDataAsync, isDark),
            const SizedBox(height: 24),
            _buildWelcomeBanner(userDataAsync, isDark),
            const SizedBox(height: 24),
            
            concernsAsync.when(
              data: (concerns) => Column(
                children: [
                  _buildKpiGrid(context, concerns, isDark),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildRecentConcerns(context, concerns, isDark)),
                      const SizedBox(width: 24),
                      Expanded(flex: 1, child: _buildNeedHelpCard(context, isDark)),
                    ],
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text('Error: $err'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, AsyncValue<dynamic> userDataAsync, bool isDark) {
    return Row(
      children: [
        Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        const Spacer(),
        // Search Bar (Mock)
        Container(
          width: 250,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: const TextField(
            decoration: InputDecoration(
              icon: Icon(Icons.search, size: 20, color: Colors.grey),
              hintText: 'Search anything...',
              border: InputBorder.none,
              hintStyle: TextStyle(fontSize: 13),
            ),
          ),
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen())),
          icon: const Icon(Icons.notifications_none_rounded, color: Colors.grey),
        ),
        const SizedBox(width: 16),
        // Eto yung Profile Button sa taas bandang kanan
        userDataAsync.when(
          data: (user) => InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const Scaffold(body: ProfileScreen()))),
            borderRadius: BorderRadius.circular(20),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(user?.name ?? 'Student', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const Text('Student', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.red.withOpacity(0.1),
                  backgroundImage: user?.profileImageUrl != null && user!.profileImageUrl!.isNotEmpty 
                    ? NetworkImage(user.profileImageUrl!) : null,
                  child: user?.profileImageUrl == null || user!.profileImageUrl!.isEmpty 
                    ? const Icon(Icons.person, size: 20, color: Colors.red) : null,
                ),
              ],
            ),
          ),
          loading: () => const SizedBox(width: 40, height: 40, child: CircularProgressIndicator(strokeWidth: 2)),
          error: (_, __) => const Icon(Icons.error_outline),
        ),
      ],
    );
  }

  Widget _buildWelcomeBanner(AsyncValue<dynamic> userDataAsync, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              userDataAsync.when(
                data: (user) => Text('Welcome back, ${user?.name ?? "Student"}! 👋', 
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF8B1D1D))),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 8),
              const Text("We're here to help. Submit your concern\nand we'll take care of the rest.", 
                style: TextStyle(fontSize: 14, color: Color(0xFFD32F2F), height: 1.5)),
            ],
          ),
          Positioned(
            right: 0,
            bottom: -20,
            child: Opacity(
              opacity: 0.6,
              child: Image.asset(
                'assets/images/GRC.png', // GRC Logo asset
                height: 100,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.school, size: 80, color: Colors.redAccent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid(BuildContext context, List<Concern> concerns, bool isDark) {
    final total = concerns.length;
    final inProgress = concerns.where((c) => c.status != ConcernStatus.resolved && c.status != ConcernStatus.submitted).length;
    final resolved = concerns.where((c) => c.status == ConcernStatus.resolved).length;

    return Row(
      children: [
        _kpiCard(context, 'My Concerns', total.toString(), Icons.assignment_outlined, Colors.red, isDark, 0),
        const SizedBox(width: 16),
        _kpiCard(context, 'In Progress', inProgress.toString(), Icons.hourglass_empty_rounded, Colors.orange, isDark, 1),
        const SizedBox(width: 16),
        _kpiCard(context, 'Resolved', resolved.toString(), Icons.check_circle_outline, Colors.green, isDark, 2),
        const SizedBox(width: 16),
        _kpiCard(context, 'Closed', '0', Icons.inventory_2_outlined, Colors.grey, isDark, 3),
      ],
    );
  }

  Widget _kpiCard(BuildContext context, String title, String val, IconData icon, Color color, bool isDark, int tabIndex) {
    return Expanded(
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const MyConcernsScreen()));
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                radius: 20,
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 16),
              Text(val, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('View all', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 10, color: color),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentConcerns(BuildContext context, List<Concern> concerns, bool isDark) {
    final recent = concerns.take(3).toList();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Concerns', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyConcernsScreen())),
                child: const Text('View all', style: TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold))
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (recent.isEmpty) const Text('No recent activities.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ...recent.map((c) => _recentItem(context, c, isDark)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyConcernsScreen())),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFFFF5F5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('View all my concerns', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, size: 16, color: Colors.red),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentItem(BuildContext context, Concern c, bool isDark) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(c.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      subtitle: Text('#GRC-2024-${c.id.substring(0, 4).toUpperCase()} • Submitted ${DateFormat('MMM dd').format(c.createdAt)}', 
        style: const TextStyle(fontSize: 11, color: Colors.grey)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(c.status.name.toUpperCase(), style: const TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
        ],
      ),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => ConcernDetailScreen(concern: c)));
      },
    );
  }

  Widget _buildNeedHelpCard(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Need Help?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Search our knowledge base\nor chat with our AI assistant.', 
            style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.5)),
          const SizedBox(height: 24),
          _helpButton(Icons.search, 'Search Knowledge Base', isDark, () {}),
          const SizedBox(height: 12),
          _helpButton(Icons.auto_awesome, 'Chat with AI Assistant', isDark, () {
             Navigator.push(context, MaterialPageRoute(builder: (context) => const AIChatScreen()));
          }, isPrimary: true),
          const SizedBox(height: 24),
          Center(
            child: Opacity(
              opacity: 0.8,
              child: Icon(Icons.support_agent_rounded, size: 80, color: Colors.red.withOpacity(0.2)),
            ),
          )
        ],
      ),
    );
  }

  Widget _helpButton(IconData icon, String label, bool isDark, VoidCallback onTap, {bool isPrimary = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFFFFF5F5) : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isPrimary ? Colors.red : Colors.grey),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isPrimary ? Colors.red : Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }
}
