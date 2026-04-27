import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/concern.dart';
import '../services/concern_service.dart';
import '../services/providers.dart';
import '../services/ai_service.dart';
import '../main.dart'; // Import to use MainNavigation state or generic pop

class StudentForm extends ConsumerStatefulWidget {
  const StudentForm({super.key});

  @override
  ConsumerState<StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends ConsumerState<StudentForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(); 
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _linkController = TextEditingController();
  final _aiChatController = TextEditingController(); 
  
  String? _selectedDept;
  bool _isAnonymous = false;
  List<String> _attachmentLinks = []; 
  bool _isSubmitting = false;
  bool _showAiPanel = false; 

  ConcernCategory? _predictedCategory;
  String? _predictedOffice;
  bool _isAnalyzingRealtime = false;

  final List<String> _departments = ['CCS', 'COA', 'COE', 'CBAE'];

  @override
  void initState() {
    super.initState();
    _descController.addListener(_onDescriptionChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _linkController.dispose();
    _aiChatController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged() {
    final text = _descController.text.trim();
    if (text.length > 5) {
      _debounceAnalysis(text);
    }
  }

  DateTime? _lastAnalysisTime;
  void _debounceAnalysis(String text) async {
    final now = DateTime.now();
    _lastAnalysisTime = now;
    await Future.delayed(const Duration(milliseconds: 800));
    if (_lastAnalysisTime != now) return;

    if (mounted) {
      setState(() => _isAnalyzingRealtime = true);
      try {
        final result = await ref.read(aiServiceProvider).analyzeConcern(text);
        if (mounted && _lastAnalysisTime == now) {
          setState(() {
            _predictedCategory = result['category'];
            _predictedOffice = result['department'];
            _isAnalyzingRealtime = false;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _isAnalyzingRealtime = false);
      }
    }
  }

  void _showAddLinkDialog() {
    _linkController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Image/File Link'),
        content: TextField(
          controller: _linkController,
          decoration: const InputDecoration(
            hintText: 'Paste image URL here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () {
              if (_linkController.text.isNotEmpty) {
                setState(() => _attachmentLinks.add(_linkController.text.trim()));
                Navigator.pop(context);
              }
            },
            child: const Text('ADD LINK'),
          ),
        ],
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDept == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select your department')));
        return;
      }

      setState(() => _isSubmitting = true);

      try {
        final currentStudentId = ref.read(userIdProvider) ?? 'anonymous';
        final aiResult = await ref.read(aiServiceProvider).analyzeConcern(_descController.text);
        
        final concernId = const Uuid().v4();
        final concern = Concern(
          id: concernId,
          studentId: currentStudentId, 
          studentName: _isAnonymous ? 'Anonymous' : (_nameController.text.isEmpty ? 'Student' : _nameController.text.trim()),
          program: _selectedDept!,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: aiResult['category'] as ConcernCategory,
          department: _selectedDept!,
          status: ConcernStatus.submitted,
          createdAt: DateTime.now(),
          isAnonymous: _isAnonymous,
          attachments: _attachmentLinks, 
          assignedTo: aiResult['department'] as String,
        );

        await ref.read(concernServiceProvider).submitConcern(concern);
        if (mounted) _showFormalSuccessDialog(concernId);
      } catch (e) {
        if (mounted) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  void _showFormalSuccessDialog(String id) {
    final refId = '#CT-${DateTime.now().year}-${id.substring(0, 5).toUpperCase()}';
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Section
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: const BoxDecoration(
                color: Color(0xFFF0FDF4),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.check_rounded, color: Colors.white, size: 48),
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  const Text('Concern Submitted Successfully!', 
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF1E293B)), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  const Text('Your concern has been received and is now being reviewed by our administrative staff.', 
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.5), textAlign: TextAlign.center),
                  
                  const SizedBox(height: 32),
                  
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        const Text('🆔 REFERENCE ID', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 1)),
                        const SizedBox(height: 4),
                        Text(refId, style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.indigo, fontSize: 16, letterSpacing: 1)),
                      ],
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                  ),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('📍 What happens next?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF1E293B))),
                        const SizedBox(height: 16),
                        _buildNextStep('Your concern will be reviewed by the office'),
                        _buildNextStep('You’ll receive updates in "My Concerns"'),
                        _buildNextStep('You can track status anytime'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Pop dialog
                          // Since StudentDashboard, StudentForm, and MyConcernsScreen are children of MainNavigation
                          // we should navigate back to MainNavigation and trigger the index change.
                          // A quick way for this hackathon structure:
                          Navigator.pushAndRemoveUntil(
                            context, 
                            MaterialPageRoute(builder: (context) => const MainNavigation()), 
                            (route) => false
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('VIEW MY CONCERNS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5))
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextStep(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 6, color: Colors.redAccent,),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Row(
        children: [
          // MAIN FORM AREA
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPageHeader(isDark),
                    const SizedBox(height: 32),
                    
                    // 1. INFORMATION SECTION
                    _buildSectionCard(
                      icon: Icons.person_outline_rounded,
                      title: '1. Your Information',
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Your College / Section', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      value: _selectedDept,
                                      dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                      decoration: InputDecoration(
                                        hintText: 'Select your college or section',
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                                      onChanged: (val) => setState(() => _selectedDept = val),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              if (!_isAnonymous)
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Full Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _nameController,
                                        decoration: InputDecoration(
                                          hintText: 'Enter your full name',
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              const Icon(Icons.visibility_off_outlined, color: Colors.grey, size: 18),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Submit anonymously', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                    Text('Your name will not be shown in this concern.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _isAnonymous, 
                                onChanged: (v) => setState(() => _isAnonymous = v),
                                activeColor: Colors.red,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionCard(
                      icon: Icons.edit_note_rounded,
                      title: 'Concern Details',
                      isDark: isDark,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Subject *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _titleController,
                            decoration: InputDecoration(
                              hintText: 'Enter a short subject for your concern',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            validator: (v) => v == null || v.isEmpty ? 'Subject required' : null,
                          ),
                          const SizedBox(height: 20),
                          const Text('Detailed Description *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _descController,
                            maxLines: 5,
                            decoration: InputDecoration(
                              hintText: 'Please provide as much detail as possible about your concern...',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              counterText: '0 / 2000',
                            ),
                            validator: (v) => v == null || v.isEmpty ? 'Description required' : null,
                          ),
                          if (_isAnalyzingRealtime || _predictedCategory != null) 
                             _buildAIInsightCard(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // NEED HELP CARD
                    _buildAIHelpCard(isDark),

                    const SizedBox(height: 24),
                    _buildSectionCard(
                      icon: Icons.attach_file_rounded,
                      title: 'Attachments (Optional)',
                      isDark: isDark,
                      child: _buildLinkPickerSection(isDark),
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Cancel', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _submitForm,
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Submit Concern', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),

          // AI ASSISTANT SIDE PANEL
          if (_showAiPanel)
            Container(
              width: 380,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                border: const Border(left: BorderSide(color: Colors.black12)),
              ),
              child: Column(
                children: [
                  _buildAiPanelHeader(isDark),
                  Expanded(child: _buildAiPanelChat(isDark)),
                  _buildAiPanelInput(isDark),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Submit New Concern', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        const SizedBox(height: 4),
        const Text('Fill out the form below to submit your concern. Our team will review it and get back to you.', style: TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSectionCard({required IconData icon, required String title, required Widget child, required bool isDark}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
              Icon(icon, color: Colors.redAccent, size: 20),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }

  Widget _buildAIHelpCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B).withOpacity(0.5) : const Color(0xFFF9FAFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.indigo.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_outlined, color: Colors.indigo, size: 24),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Need help writing your concern?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text('Our AI Assistant can help you phrase it better.', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => setState(() => _showAiPanel = !_showAiPanel),
            icon: const Icon(Icons.psychology_outlined, size: 16),
            label: Text(_showAiPanel ? 'Close AI' : 'Ask AI Assistant', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildAiPanelHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black12))),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.redAccent, size: 20),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Assistant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('I\'m here to help you write your concern.', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.history, size: 20), onPressed: () {}),
          IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => setState(() => _showAiPanel = false)),
        ],
      ),
    );
  }

  Widget _buildAiPanelChat(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // OPTION TILES
        _aiOptionTile('I need help writing my concern', 'Get suggestions on how to phrase it.'),
        const SizedBox(height: 12),
        _aiOptionTile('Improve my current draft', 'Make your concern clearer and complete.'),
        const SizedBox(height: 12),
        _aiOptionTile('Check if I missed important details', 'Ensure your concern has all necessary info.'),
        
        const SizedBox(height: 32),
        const Row(
          children: [
            Icon(Icons.lightbulb_outline, color: Colors.grey, size: 14),
            SizedBox(width: 8),
            Expanded(child: Text('Your conversation is private and won\'t be shared with anyone.', style: TextStyle(fontSize: 10, color: Colors.grey))),
          ],
        ),
        
        const SizedBox(height: 40),
        
        // REFINEMENT PREVIEW (Simulation for now)
        if (_descController.text.length > 5) ...[
          _aiPanelBubble(_descController.text, true, isDark),
          const SizedBox(height: 24),
          _aiPanelBubble('Here\'s a more professional version:\n\n"I would like to respectfully report an issue. [Formal Content Here...]" \n\nWould you like to use this?', false, isDark),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                   _descController.text = "I would like to respectfully report an issue regarding the school facilities...";
                   setState(() => _showAiPanel = false);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                child: const Text('Use this', style: TextStyle(fontSize: 11)),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Edit further', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _aiOptionTile(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.edit_note, color: Colors.indigo, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiPanelBubble(String text, bool isUser, bool isDark) {
    return Column(
      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUser ? const Color(0xFFF5F5FF) : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF9F9F9)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(text, style: const TextStyle(fontSize: 12, height: 1.5)),
        ),
        const SizedBox(height: 4),
        const Text('10:30 AM', style: TextStyle(fontSize: 9, color: Colors.grey)),
      ],
    );
  }

  Widget _buildAiPanelInput(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.black12))),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _aiChatController,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(hintText: 'Type your message here...', border: InputBorder.none),
            ),
          ),
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.red,
            child: IconButton(icon: const Icon(Icons.send, size: 16, color: Colors.white), onPressed: () {}),
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightCard() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.orange.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        if (_isAnalyzingRealtime) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange)) else const Icon(Icons.auto_awesome, color: Colors.orange, size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text('AI LIVE INSIGHT: Routing to ${_predictedOffice ?? "Analyzing..."}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange))),
      ]),
    );
  }

  Widget _buildLinkPickerSection(bool isDark) {
    return Column(
      children: [
        InkWell(
          onTap: _showAddLinkDialog,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A).withOpacity(0.3) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.2), style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                Icon(Icons.cloud_upload_outlined, color: Colors.grey[400], size: 32),
                const SizedBox(height: 12),
                const Text('Drag and drop files here or click to add link', style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
        ),
        if (_attachmentLinks.isNotEmpty) ...[
          const SizedBox(height: 16),
          ..._attachmentLinks.asMap().entries.map((entry) => ListTile(
            leading: const Icon(Icons.link, color: Colors.red, size: 18),
            title: Text(entry.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
            trailing: IconButton(icon: const Icon(Icons.close, size: 16), onPressed: () => setState(() => _attachmentLinks.removeAt(entry.key))),
          )),
        ],
      ],
    );
  }
}

extension on Widget {
  Widget paddingOnly({double top = 0}) => Padding(padding: EdgeInsets.only(top: top), child: this);
}
