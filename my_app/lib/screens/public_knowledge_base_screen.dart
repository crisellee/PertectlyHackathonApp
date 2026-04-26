import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/concern.dart';
import '../services/concern_service.dart';
import 'ai_chat_screen.dart';
import 'knowledge_article_detail_screen.dart';

class PublicKnowledgeBaseScreen extends ConsumerStatefulWidget {
  const PublicKnowledgeBaseScreen({super.key});

  @override
  ConsumerState<PublicKnowledgeBaseScreen> createState() => _PublicKnowledgeBaseScreenState();
}

class _PublicKnowledgeBaseScreenState extends ConsumerState<PublicKnowledgeBaseScreen> {
  String _searchQuery = "";
  String _selectedTopic = "All Topics"; 

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isDark),
            const SizedBox(height: 24),
            _buildHelpBanner(isDark),
            const SizedBox(height: 24),
            _buildTopicFilters(isDark),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _buildArticlesGrid(isDark)),
                const SizedBox(width: 24),
                Expanded(flex: 1, child: _buildRightSidebar(isDark)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Knowledge Base', 
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        Text('Browse articles and guides for common concerns and questions.', 
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildHelpBanner(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('How can we help you?', 
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF8B1D1D))),
                const Text('Search our knowledge base for answers to common questions.', 
                  style: TextStyle(fontSize: 14, color: Color(0xFFD32F2F))),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      icon: Icon(Icons.search, color: Colors.grey),
                      hintText: 'Search for articles, topics, or keywords...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 40),
          const Opacity(
            opacity: 0.9,
            child: Icon(Icons.psychology_alt_outlined, size: 120, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicFilters(bool isDark) {
    final topics = ["All Topics", "Academic", "Financial", "Welfare"];
    final icons = [Icons.grid_view_rounded, Icons.school_outlined, Icons.account_balance_wallet_outlined, Icons.volunteer_activism_outlined];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(topics.length, (index) {
          bool isSelected = _selectedTopic == topics[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              avatar: Icon(icons[index], size: 16, color: isSelected ? Colors.white : Colors.grey),
              label: Text(topics[index]),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedTopic = topics[index]),
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              selectedColor: Colors.red,
              labelStyle: TextStyle(color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87), fontWeight: FontWeight.bold, fontSize: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.withOpacity(0.2))),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildArticlesGrid(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Popular Articles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('View All Articles →', style: TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.8,
          children: [
            _articleCard(context, 'How to request TOR', 'ACADEMIC', 'A step-by-step guide on how to request your Transcript of Records.', Icons.description_outlined, Colors.blue, isDark),
            _articleCard(context, 'Scholarship application process', 'ACADEMIC', 'Learn about the requirements and steps in applying for a scholarship.', Icons.school_outlined, Colors.blue, isDark),
            _articleCard(context, 'Payment options and deadlines', 'FINANCIAL', 'Find information about tuition fees, payment methods, and deadlines.', Icons.payment_outlined, Colors.green, isDark),
            _articleCard(context, 'Guidelines for student assistance', 'WELFARE', 'Programs and services available for students in need of assistance.', Icons.handshake_outlined, Colors.orange, isDark),
          ],
        ),
      ],
    );
  }

  Widget _articleCard(BuildContext context, String title, String tag, String desc, IconData icon, Color color, bool isDark) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => KnowledgeArticleDetailScreen(title: title, tag: tag))),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                _tag(tag, color),
              ],
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Expanded(child: Text(desc, style: TextStyle(fontSize: 11, color: Colors.grey.shade600), maxLines: 2, overflow: TextOverflow.ellipsis)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.remove_red_eye_outlined, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                const Text('1.2k views', style: TextStyle(fontSize: 10, color: Colors.grey)),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildRightSidebar(bool isDark) {
    return Column(
      children: [
        _sidebarCard('Trending Topics', [
          _trendingItem('1', 'How to request TOR'),
          _trendingItem('2', 'Scholarship application process'),
          _trendingItem('3', 'Payment options and deadlines'),
        ], isDark),
        const SizedBox(height: 24),
        _buildNeedMoreHelp(isDark),
        const SizedBox(height: 24),
        _buildSuggestArticle(isDark),
      ],
    );
  }

  Widget _sidebarCard(String title, List<Widget> items, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 16),
          ...items,
        ],
      ),
    );
  }

  Widget _trendingItem(String rank, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rank, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildNeedMoreHelp(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Need more help?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          const Text('Still can\'t find what you\'re looking for?', style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AIChatScreen())),
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text('Chat with AI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSuggestArticle(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Suggest a Topic', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.redAccent)),
              child: const Text('Suggest Topic', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}
final publicConcernsProvider = StreamProvider<List<Concern>>((ref) {
  return ref.watch(concernServiceProvider).getPublicConcerns();
});
