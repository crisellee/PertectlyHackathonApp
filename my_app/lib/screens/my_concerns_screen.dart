import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/concern.dart';
import '../services/concern_service.dart';
import '../services/providers.dart';
import 'concern_detail_screen.dart';

final studentConcernsProvider = StreamProvider.family<List<Concern>, String>((ref, studentId) {
  return ref.watch(concernServiceProvider).getConcernsByStudent(studentId);
});

class MyConcernsScreen extends ConsumerStatefulWidget {
  const MyConcernsScreen({super.key});

  @override
  ConsumerState<MyConcernsScreen> createState() => _MyConcernsScreenState();
}

class _MyConcernsScreenState extends ConsumerState<MyConcernsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(userIdProvider) ?? '';
    final concernsAsync = ref.watch(studentConcernsProvider(userId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isDark),
          _buildTabAndFilter(isDark),
          Expanded(
            child: concernsAsync.when(
              data: (concerns) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildList(concerns, null, isDark), // All
                    _buildList(concerns, 'progress', isDark), // In Progress
                    _buildList(concerns, 'resolved', isDark), // Resolved
                    _buildList(concerns, 'closed', isDark), // Closed
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My Concerns', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text('View and track all your submitted concerns.', 
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildTabAndFilter(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: Colors.red,
              labelColor: Colors.red,
              unselectedLabelColor: Colors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: const [
                Tab(text: 'All Concerns'),
                Tab(text: 'In Progress'),
                Tab(text: 'Resolved'),
                Tab(text: 'Closed'),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.filter_list, size: 16),
            label: const Text('Filter', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black87,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildList(List<Concern> concerns, String? filter, bool isDark) {
    var filtered = concerns.where((c) {
      if (filter == 'progress') return c.status != ConcernStatus.resolved && c.status != ConcernStatus.submitted;
      if (filter == 'resolved') return c.status == ConcernStatus.resolved;
      if (filter == 'closed') return c.status == ConcernStatus.escalated;
      return true;
    }).toList();

    if (filtered.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _concernCard(filtered[index], isDark),
    );
  }

  Widget _concernCard(Concern c, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          // Left Border Color based on category
          Container(
            width: 4,
            height: 180,
            decoration: BoxDecoration(
              color: _getCategoryColor(c.category),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _getCategoryColor(c.category).withOpacity(0.1),
                        radius: 18,
                        child: Icon(_getCategoryIcon(c.category), color: _getCategoryColor(c.category), size: 18),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            _tag(c.category.name.toUpperCase(), _getCategoryColor(c.category)),
                          ],
                        ),
                      ),
                      _statusBadge(c.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Submitted on ${DateFormat('MMM dd, yyyy').format(c.createdAt)} • ${timeAgo(c.createdAt)}', 
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  Text('Concern ID: #GRC-2024-${c.id.substring(0,4).toUpperCase()}', 
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  
                  const SizedBox(height: 20),
                  _buildProgressTimeline(c.status, isDark),
                  
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.help_outline, size: 16, color: Colors.red),
                        label: const Text('Chat with Support', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ConcernDetailScreen(concern: c)));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                          foregroundColor: isDark ? Colors.white : Colors.black87,
                          elevation: 0,
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('View Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTimeline(ConcernStatus status, bool isDark) {
    final steps = ['Submitted', 'Routed', 'Read', 'Screened', 'Resolved'];
    int currentStep = 0;
    if (status == ConcernStatus.submitted) currentStep = 0;
    else if (status == ConcernStatus.routed) currentStep = 1;
    else if (status == ConcernStatus.read) currentStep = 2;
    else if (status == ConcernStatus.screened) currentStep = 3;
    else if (status == ConcernStatus.resolved) currentStep = 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Progress', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        Row(
          children: List.generate(steps.length, (index) {
            bool isPast = index <= currentStep;
            bool isLast = index == steps.length - 1;
            return Expanded(
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isPast ? Colors.orange : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(steps[index], style: TextStyle(fontSize: 8, color: isPast ? Colors.black87 : Colors.grey)),
                    ],
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: index < currentStep ? Colors.orange : Colors.grey.shade300,
                        margin: const EdgeInsets.only(bottom: 12),
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _statusBadge(ConcernStatus status) {
    Color color = Colors.orange;
    if (status == ConcernStatus.resolved) color = Colors.green;
    if (status == ConcernStatus.escalated) color = Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(status.name.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Color _getCategoryColor(ConcernCategory cat) {
    switch (cat) {
      case ConcernCategory.academic: return Colors.blue;
      case ConcernCategory.financial: return Colors.green;
      case ConcernCategory.welfare: return Colors.orange;
    }
  }

  IconData _getCategoryIcon(ConcernCategory cat) {
    switch (cat) {
      case ConcernCategory.academic: return Icons.school_outlined;
      case ConcernCategory.financial: return Icons.account_balance_wallet_outlined;
      case ConcernCategory.welfare: return Icons.volunteer_activism_outlined;
    }
  }

  String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays > 0) return '${diff.inDays} days ago';
    if (diff.inHours > 0) return '${diff.inHours} hours ago';
    return 'Just now';
  }

  Widget _buildEmptyState() {
    return const Center(child: Text('No concerns found.'));
  }
}
