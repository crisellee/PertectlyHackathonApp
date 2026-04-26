import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../services/ai_service.dart';

// Simple model for a Chat Session
class ChatSession {
  final String id;
  final String title;
  final List<Map<String, dynamic>> messages;
  final DateTime lastUpdated;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.lastUpdated,
  });
}

// Provider to persist chat history during the app session
final chatHistoryProvider = StateProvider<List<ChatSession>>((ref) => []);

class AIChatScreen extends ConsumerStatefulWidget {
  const AIChatScreen({super.key});

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String? _currentSessionId;
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startNewChat();
  }

  void _startNewChat() {
    setState(() {
      _currentSessionId = DateTime.now().millisecondsSinceEpoch.toString();
      _messages = [
        {
          'text': 'Hello! 👋\nI\'m your AI Assistant. How can I help you today?',
          'isUser': false,
          'time': DateTime.now(),
        }
      ];
    });
  }

  void _loadSession(ChatSession session) {
    setState(() {
      _currentSessionId = session.id;
      _messages = List.from(session.messages);
    });
    _scrollToBottom();
  }

  void _saveCurrentSession() {
    if (_messages.length <= 1) return; // Don't save empty greetings

    final history = ref.read(chatHistoryProvider);
    final firstUserMessage = _messages.firstWhere((m) => m['isUser'], orElse: () => {'text': 'New Conversation'})['text'];
    
    final newSession = ChatSession(
      id: _currentSessionId!,
      title: firstUserMessage,
      messages: List.from(_messages),
      lastUpdated: DateTime.now(),
    );

    final index = history.indexWhere((s) => s.id == _currentSessionId);
    if (index != -1) {
      history[index] = newSession;
      ref.read(chatHistoryProvider.notifier).state = [...history];
    } else {
      ref.read(chatHistoryProvider.notifier).state = [newSession, ...history];
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = presetText ?? _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'text': text, 'isUser': true, 'time': DateTime.now()});
      _isLoading = true;
      if (presetText == null) _controller.clear();
    });
    _scrollToBottom();

    try {
      final aiService = ref.read(aiServiceProvider);
      final result = await aiService.analyzeConcern(text);
      
      setState(() {
        _messages.add({'text': result['suggestedSolution'] ?? 'I could not process that request.', 'isUser': false, 'time': DateTime.now()});
        _isLoading = false;
      });
      _saveCurrentSession();
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add({'text': 'I encountered an error. Please try again.', 'isUser': false, 'time': DateTime.now()});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final history = ref.watch(chatHistoryProvider);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isDark),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. RECENT CONVERSATIONS (LEFT)
                  Expanded(flex: 1, child: _buildRecentList(isDark, history)),
                  const SizedBox(width: 24),
                  
                  // 2. ACTIVE CHAT (CENTER)
                  Expanded(flex: 2, child: _buildChatArea(isDark)),
                  const SizedBox(width: 24),
                  
                  // 3. SUGGESTED QUESTIONS (RIGHT)
                  Expanded(flex: 1, child: _buildRightSidebar(isDark)),
                ],
              ),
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
        Text('AI Assistant', 
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        Text('Ask questions and get instant answers about school services, policies, and procedures.', 
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildRecentList(bool isDark, List<ChatSession> history) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _startNewChat,
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('New Chat', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF5F5),
                foregroundColor: Colors.red,
                elevation: 0,
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Recent Conversations', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: history.isEmpty 
              ? const Center(child: Text('No history yet', style: TextStyle(fontSize: 11, color: Colors.grey)))
              : ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final session = history[index];
                    return _recentItem(
                      session.title, 
                      DateFormat('hh:mm a').format(session.lastUpdated), 
                      isDark,
                      isSelected: session.id == _currentSessionId,
                      onTap: () => _loadSession(session),
                    );
                  },
                ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _recentItem(String title, String date, bool isDark, {bool isSelected = false, VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      selected: isSelected,
      selectedTileColor: Colors.red.withOpacity(0.05),
      leading: Icon(Icons.chat_bubble_outline, size: 16, color: isSelected ? Colors.red : Colors.grey),
      title: Text(title, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.red : (isDark ? Colors.white70 : Colors.black87)), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(date, style: const TextStyle(fontSize: 9, color: Colors.grey)),
      dense: true,
    );
  }

  Widget _buildChatArea(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(24),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final m = _messages[index];
                return _ChatBubble(m: m, isDark: isDark);
              },
            ),
          ),
          if (_isLoading) 
             const Padding(
               padding: EdgeInsets.all(8.0),
               child: LinearProgressIndicator(color: Colors.red, minHeight: 1),
             ),
          _buildInput(isDark),
        ],
      ),
    );
  }

  Widget _buildInput(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.keyboard_voice_rounded, color: Colors.grey)),
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _sendMessage(),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Type your message here...',
                border: InputBorder.none,
                hintStyle: TextStyle(fontSize: 13, color: isDark ? Colors.white24 : Colors.grey),
              ),
            ),
          ),
          CircleAvatar(
            backgroundColor: Colors.red,
            child: IconButton(
              onPressed: () => _sendMessage(),
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightSidebar(bool isDark) {
    return Column(
      children: [
        _sidebarCard('Suggested Questions', [
          _suggestedBtn('How to request TOR?', isDark),
          _suggestedBtn('What are the enrollment requirements?', isDark),
          _suggestedBtn('How to pay my tuition?', isDark),
          _suggestedBtn('Where can I get my form 137?', isDark),
          _suggestedBtn('How to apply for scholarship?', isDark),
        ], isDark),
        const SizedBox(height: 24),
        _buildSidebarCardHelp(isDark),
      ],
    );
  }

  Widget _sidebarCard(String title, List<Widget> items, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline, size: 16, color: Colors.amber),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 16),
          ...items,
        ],
      ),
    );
  }

  Widget _suggestedBtn(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        onPressed: () => _sendMessage(text),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          side: BorderSide(color: Colors.grey.withOpacity(0.2)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        child: Text(text, style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : Colors.black87), textAlign: TextAlign.left),
      ),
    );
  }

  Widget _buildSidebarCardHelp(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Need more help?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const Text('Our support team is ready to assist you.', style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text('Chat with Support', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF5F5),
                foregroundColor: Colors.red,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final Map<String, dynamic> m;
  final bool isDark;

  const _ChatBubble({required this.m, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final isUser = m['isUser'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) 
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.red.withOpacity(0.1),
              child: const Icon(Icons.smart_toy_outlined, color: Colors.red, size: 18),
            ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser ? const Color(0xFFFFF5F5) : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                      bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                    ),
                  ),
                  child: Text(m['text'], style: TextStyle(fontSize: 13, color: isUser ? Colors.red : (isDark ? Colors.white70 : Colors.black87))),
                ),
                const SizedBox(height: 4),
                Text(DateFormat('hh:mm a').format(m['time']), style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 12),
            const Icon(Icons.done_all, size: 14, color: Colors.redAccent),
          ]
        ],
      ),
    );
  }
}
