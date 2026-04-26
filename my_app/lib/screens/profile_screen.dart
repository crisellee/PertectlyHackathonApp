import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../services/providers.dart';
import '../services/user_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _profileLinkController = TextEditingController();

  bool _isSaving = false;
  bool _isEditing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _profileLinkController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(AppUser user) async {
    setState(() => _isSaving = true);
    try {
      final updatedUser = user.copyWith(
        name: _nameController.text.trim(),
        profileImageUrl: _profileLinkController.text.trim(),
      );
      await ref.read(userServiceProvider).updateProfile(updatedUser);
      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(userIdProvider) ?? '';
    final userDataAsync = ref.watch(userDataProvider(userId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent, // Important: let the navigation background show
      body: userDataAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('User not found'));
          
          if (!_isEditing) {
            _nameController.text = user.name;
            _profileLinkController.text = user.profileImageUrl ?? '';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                _buildProfileHero(user, isDark),
                const SizedBox(height: 40),
                _buildInfoSection(isDark, user),
                const SizedBox(height: 48),
                _buildActions(user),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.red)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('My Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
        Text('View and manage your personal information.', style: TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }

  Widget _buildProfileHero(AppUser user, bool isDark) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                ),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey.shade100,
                  backgroundImage: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty 
                    ? NetworkImage(user.profileImageUrl!) : null,
                  child: user.profileImageUrl == null || user.profileImageUrl!.isEmpty 
                    ? const Icon(Icons.person, size: 60, color: Colors.grey) : null,
                ),
              ),
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 4,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(user.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: const Text('Student', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          Text('ID: ${user.id}', style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoSection(bool isDark, AppUser user) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _profileItem(Icons.person_outline_rounded, 'Full Name', _nameController, isDark, _isEditing),
          const Divider(height: 1, indent: 64),
          _profileItem(Icons.account_circle_outlined, 'Username', TextEditingController(text: user.id), isDark, false),
          const Divider(height: 1, indent: 64),
          _profileItem(Icons.email_outlined, 'Email', TextEditingController(text: user.email), isDark, false),
          const Divider(height: 1, indent: 64),
          _profileItem(Icons.image_outlined, 'Profile Image URL', _profileLinkController, isDark, _isEditing),
        ],
      ),
    );
  }

  Widget _profileItem(IconData icon, String label, TextEditingController controller, bool isDark, bool editable) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.red.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.redAccent, size: 20),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.blueGrey, letterSpacing: 1)),
                const SizedBox(height: 4),
                if (editable)
                  TextField(
                    controller: controller,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                else
                  Text(controller.text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
              ],
            ),
          ),
          if (editable)
            const Icon(Icons.edit_note, size: 20, color: Colors.grey)
          else
            const Icon(Icons.lock_outline, size: 16, color: Color(0xFFE2E8F0)),
        ],
      ),
    );
  }

  Widget _buildActions(AppUser user) {
    return Center(
      child: _isEditing 
      ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _isEditing = false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: const Text('CANCEL', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : () => _saveProfile(user),
                icon: _isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('SAVE CHANGES', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        )
      : SizedBox(
          width: 220,
          child: ElevatedButton.icon(
            onPressed: () => setState(() => _isEditing = true),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text('EDIT PROFILE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
    );
  }
}
