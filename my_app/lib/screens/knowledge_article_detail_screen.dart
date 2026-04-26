import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class KnowledgeArticleDetailScreen extends StatefulWidget {
  final String title;
  final String tag;
  
  const KnowledgeArticleDetailScreen({super.key, required this.title, required this.tag});

  @override
  State<KnowledgeArticleDetailScreen> createState() => _KnowledgeArticleDetailScreenState();
}

class _KnowledgeArticleDetailScreenState extends State<KnowledgeArticleDetailScreen> {
  bool _feedbackSubmitted = false;
  bool _isHelpful = false;

  void _submitFeedback(bool helpful) {
    setState(() {
      _feedbackSubmitted = true;
      _isHelpful = helpful;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: const Text('Back to Knowledge Base'),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _buildMainContent(isDark)),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _buildArticleSidebar(isDark)),
                  ],
                ),
              ],
            ),
          ),
          if (_feedbackSubmitted) _buildFeedbackDialog(context, isDark),
        ],
      ),
    );
  }

  Widget _buildFeedbackDialog(BuildContext context, bool isDark) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => setState(() => _feedbackSubmitted = false),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ),
              CircleAvatar(
                radius: 40,
                backgroundColor: (_isHelpful ? Colors.green : Colors.red).withOpacity(0.1),
                child: Icon(
                  _isHelpful ? Icons.check_circle_outline_rounded : Icons.sentiment_dissatisfied_rounded,
                  color: _isHelpful ? Colors.green : Colors.red,
                  size: 48,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _isHelpful ? 'Thank you!' : 'We are sorry!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                _isHelpful 
                  ? 'We\'re glad this article was helpful.' 
                  : 'We\'ll work on improving this article to better assist you.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                'Your feedback helps us improve our knowledge base.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => setState(() => _feedbackSubmitted = false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isHelpful ? Colors.green : Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Got it', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.blue.withOpacity(0.1),
                child: const Icon(Icons.description_outlined, color: Colors.blue, size: 30),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _tag(widget.tag, Colors.blue),
                        const SizedBox(width: 12),
                        const Text('Updated May 20, 2024', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(width: 12),
                        const Icon(Icons.remove_red_eye_outlined, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        const Text('1.2k views', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.bookmark_border)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined)),
            ],
          ),
          const SizedBox(height: 32),
          const Text('A Transcript of Records (TOR) is an official document that contains the courses you have taken and the grades you received. It is often required for employment, further studies, or other academic purposes.',
            style: TextStyle(fontSize: 14, height: 1.6, color: Colors.grey)),
          
          const SizedBox(height: 40),
          _sectionTitle('Steps'),
          _stepItem('1', 'Go to the Registrar Office', 'Visit the Registrar Office during office hours.'),
          _stepItem('2', 'Fill out the TOR Request Form', 'Get and accomplish the TOR request form. Make sure all information is correct.'),
          _stepItem('3', 'Submit the required documents', 'Submit the accomplished form along with the required documents.'),
          _stepItem('4', 'Pay the processing fee', 'Pay the corresponding fee at the cashier.'),
          _stepItem('5', 'Wait for processing', 'Processing takes 3 to 5 working days. You will be notified once your TOR is ready.'),

          const SizedBox(height: 40),
          _sectionTitle('Requirements'),
          _requirementItem('Valid School ID'),
          _requirementItem('Cleared Accountabilities / Clearance Form'),
          _requirementItem('Official Receipt of Payment'),

          const SizedBox(height: 40),
          _buildImportantNote(isDark),

          const SizedBox(height: 40),
          const Divider(),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text('Was this article helpful?', style: TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              _feedbackButton(Icons.thumb_up_alt_outlined, 'Yes, helpful', Colors.green, () => _submitFeedback(true)),
              const SizedBox(width: 12),
              _feedbackButton(Icons.thumb_down_alt_outlined, 'No, not helpful', Colors.red, () => _submitFeedback(false)),
            ],
          )
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _stepItem(String num, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 12, backgroundColor: Colors.blue.withOpacity(0.1), child: Text(num, style: const TextStyle(fontSize: 12, color: Colors.blue, fontWeight: FontWeight.bold))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _requirementItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.blue, size: 18),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildImportantNote(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.2)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 20),
          const SizedBox(width: 16),
          Expanded(child: Text('Note: Processing may take longer during enrollment period. Make sure your clearance is complete to avoid delays.', 
            style: TextStyle(fontSize: 13, height: 1.5))),
        ],
      ),
    );
  }

  Widget _feedbackButton(IconData icon, String label, Color color, VoidCallback onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
      style: OutlinedButton.styleFrom(side: BorderSide(color: color.withOpacity(0.3))),
    );
  }

  Widget _buildArticleSidebar(bool isDark) {
    return Column(
      children: [
        _sidebarSection('On this page', [
          _sidebarLink('Overview', true),
          _sidebarLink('Steps', false),
          _sidebarLink('Requirements', false),
          _sidebarLink('Important Notes', false),
          _sidebarLink('Need more help?', false),
        ], isDark),
        const SizedBox(height: 24),
        _sidebarSection('Related Articles', [
          _relatedItem('Enrollment requirements', 'ACADEMIC'),
          _relatedItem('Payment options and deadlines', 'FINANCIAL'),
          _relatedItem('Scholarship application process', 'ACADEMIC'),
        ], isDark),
      ],
    );
  }

  Widget _sidebarSection(String title, List<Widget> children, bool isDark) {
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
          ...children,
        ],
      ),
    );
  }

  Widget _sidebarLink(String text, bool active) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (active) Container(width: 2, height: 14, color: Colors.red, margin: const EdgeInsets.only(right: 8)),
          Text(text, style: TextStyle(fontSize: 12, color: active ? Colors.red : Colors.grey, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _relatedItem(String text, String tag) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Icon(Icons.article_outlined, size: 16, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text(tag, style: const TextStyle(fontSize: 9, color: Colors.blue, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 14, color: Colors.grey),
        ],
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
}
