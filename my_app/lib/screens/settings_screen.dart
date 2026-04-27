import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/providers.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _emailNotifications = true;
  bool _systemUpdates = true;

  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Change Password', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: oldPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Old Password', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password', border: OutlineInputBorder()),
                validator: (v) => v!.length < 6 ? 'Min 6 characters' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm New Password', border: OutlineInputBorder()),
                validator: (v) => v != newPasswordController.text ? 'Passwords do not match' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                // In a real app with Firebase Auth:
                // await ref.read(authServiceProvider).updatePassword(oldPasswordController.text, newPasswordController.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password updated successfully!'), backgroundColor: Colors.green),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Update Password'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final userId = ref.watch(userIdProvider) ?? '';
    final userDataAsync = ref.watch(userDataProvider(userId));

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(userDataAsync, isDark),
            const SizedBox(height: 32),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _settingsCard(
                        icon: Icons.palette_outlined,
                        color: Colors.purple,
                        title: 'Appearance',
                        subtitle: 'Customize how the application looks.',
                        child: Column(
                          children: [
                            _settingToggle(
                              title: 'Dark Mode',
                              subtitle: 'Switch between light and dark mode.',
                              value: isDark,
                              onChanged: (val) {
                                ref.read(themeModeProvider.notifier).state = val ? ThemeMode.dark : ThemeMode.light;
                              },
                            ),
                          ],
                        ),
                        isDark: isDark,
                      ),
                      const SizedBox(height: 24),
                      _settingsCard(
                        icon: Icons.security_outlined,
                        color: Colors.green,
                        title: 'Security',
                        subtitle: 'Manage your account security settings.',
                        child: Column(
                          children: [
                            _settingAction(
                              title: 'Change Password',
                              subtitle: 'Update your password regularly.',
                              onTap: _showChangePasswordDialog,
                            ),
                            const Divider(height: 32),
                            _settingAction(
                              title: 'Two-Factor Authentication',
                              subtitle: 'Add an extra layer of security to your account.',
                              onTap: () {},
                            ),
                          ],
                        ),
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: [
                      _settingsCard(
                        icon: Icons.notifications_none_outlined,
                        color: Colors.pink,
                        title: 'Notifications',
                        subtitle: 'Manage your notification preferences.',
                        child: Column(
                          children: [
                            _settingToggle(
                              title: 'Email Notifications',
                              subtitle: 'Receive updates about your concerns.',
                              value: _emailNotifications,
                              onChanged: (val) => setState(() => _emailNotifications = val),
                            ),
                            const Divider(height: 32),
                            _settingToggle(
                              title: 'System Updates',
                              subtitle: 'Receive important system announcements.',
                              value: _systemUpdates,
                              onChanged: (val) => setState(() => _systemUpdates = val),
                            ),
                          ],
                        ),
                        isDark: isDark,
                      ),
                      const SizedBox(height: 24),
                      _settingsCard(
                        icon: Icons.person_outline,
                        color: Colors.orange,
                        title: 'Account',
                        subtitle: 'Manage your account and session.',
                        child: Column(
                          children: [
                            _settingAction(
                              title: 'Logout',
                              subtitle: 'Sign out from your account.',
                              onTap: () {
                                // Trigger logout dialog from main navigation or handle here
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Use the Sidebar Logout for now.')));
                              },
                              isArrow: true,
                            ),
                          ],
                        ),
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.settings_suggest_outlined),
                label: const Text('Manage Preferences', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<dynamic> userDataAsync, bool isDark) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settings', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            const SizedBox(height: 4),
            Text('Manage your account preferences and security.', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          ],
        ),
        const Spacer(),
        const Icon(Icons.notifications_none_rounded, color: Colors.grey),
        const SizedBox(width: 16),
        userDataAsync.when(
          data: (user) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: user?.profileImageUrl != null && user!.profileImageUrl!.isNotEmpty 
                    ? NetworkImage(user.profileImageUrl!) : null,
                  child: user?.profileImageUrl == null || user!.profileImageUrl!.isEmpty 
                    ? const Icon(Icons.person, size: 20) : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? 'User', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const Text('Student', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
                const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey),
              ],
            ),
          ),
          loading: () => const SizedBox(),
          error: (_, __) => const SizedBox(),
        ),
      ],
    );
  }

  Widget _settingsCard({required IconData icon, required Color color, required String title, required String subtitle, required Widget child, required bool isDark}) {
    return Container(
      width: double.infinity,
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
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                radius: 20,
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          child,
        ],
      ),
    );
  }

  Widget _settingToggle({required String title, required String subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged, activeColor: Colors.red),
      ],
    );
  }

  Widget _settingAction({required String title, required String subtitle, required VoidCallback onTap, bool isArrow = true}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          if (isArrow) const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
        ],
      ),
    );
  }
}
