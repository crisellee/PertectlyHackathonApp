import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'firebase_options.dart';
import 'screens/student_form.dart';
import 'screens/student_dashboard.dart';
import 'screens/my_concerns_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/admin_concern_list.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/public_knowledge_base_screen.dart';
import 'screens/logout_success_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/settings_screen.dart';
import 'services/providers.dart';
import 'services/user_service.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  runApp(const ProviderScope(child: ConcernTrackApp()));
  FlutterNativeSplash.remove();
}

class ConcernTrackApp extends ConsumerWidget {
  const ConcernTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'ConcernTrack',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, primary: Colors.red),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Color(0xFF1E293B), elevation: 0),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData && snapshot.data != null) {
            // User is logged in, initialize providers
            _initializeSession(ref, snapshot.data!);
            return const MainNavigation();
          }
          return const LoginScreen();
        },
      ),
    );
  }

  void _initializeSession(WidgetRef ref, User firebaseUser) async {
    // Set userId immediately
    Future.microtask(() {
      if (ref.read(userIdProvider) == null) {
        ref.read(userIdProvider.notifier).state = firebaseUser.uid;
        // Fetch role from Firestore
        ref.read(authServiceProvider).refreshUserRole(firebaseUser.uid).then((role) {
          if (role != null) {
            ref.read(userRoleProvider.notifier).state = role;
          }
        });
      }
    });
  }
}

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _selectedIndex = 0;

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.05), shape: BoxShape.circle),
              child: const Icon(Icons.logout_rounded, color: Colors.red, size: 32),
            ),
            const SizedBox(height: 20),
            const Text('Confirm Logout', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF1E293B))),
            const SizedBox(height: 8),
            const Text('Are you sure you want to logout?', style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context); // Close confirm dialog
                        await FirebaseAuth.instance.signOut();
                        ref.read(userIdProvider.notifier).state = null;
                        ref.read(userRoleProvider.notifier).state = null;
                        if (mounted) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (context) => const LogoutSuccessScreen()),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Yes, Logout', style: TextStyle(fontWeight: FontWeight.w900)),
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

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(userRoleProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    // Loading state while role is being fetched
    if (role == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<Widget> studentScreens = [
      const StudentDashboard(),      
      const StudentForm(),           
      const MyConcernsScreen(),      
      const PublicKnowledgeBaseScreen(), 
      const AIChatScreen(),          
    ];

    final List<Widget> adminScreens = [
      const AdminDashboard(),        
      const AdminConcernList(),      
      const PublicKnowledgeBaseScreen(), 
      const AIChatScreen(),          
    ];

    Widget currentBody;
    if (_selectedIndex == 99) {
      currentBody = const ProfileScreen();
    } else if (_selectedIndex == 98) {
      currentBody = const SettingsScreen();
    } else if (_selectedIndex == 96) {
      currentBody = const NotificationsScreen();
    } else {
      currentBody = role == 'student' 
        ? studentScreens[_selectedIndex < studentScreens.length ? _selectedIndex : 0]
        : adminScreens[_selectedIndex < adminScreens.length ? _selectedIndex : 0];
    }

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(role, isDark),
          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 20), 
                Expanded(
                  child: Container(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    child: currentBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(String? role, bool isDark) {
    return Container(
      width: 260,
      height: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
            child: Row(
              children: [
                const Icon(Icons.school, color: Colors.red, size: 32),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ConcernTrack', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                    Text('Global Reciprocal Colleges', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (role == 'student') ...[
                  _sidebarItem(0, Icons.home_rounded, 'Dashboard', isDark),
                  _sidebarItem(1, Icons.edit_document, 'Submit New Concern', isDark),
                  _sidebarItem(2, Icons.assignment_rounded, 'My Concerns', isDark),
                  _sidebarItem(3, Icons.library_books_rounded, 'Knowledge Base', isDark),
                  _sidebarItem(4, Icons.auto_awesome_rounded, 'AI Assistant', isDark),
                ] else ...[
                  _sidebarItem(0, Icons.dashboard_rounded, 'Staff Dashboard', isDark),
                  _sidebarItem(1, Icons.list_alt_rounded, 'Concerns Registry', isDark),
                  _sidebarItem(2, Icons.public_rounded, 'Knowledge Base', isDark),
                  _sidebarItem(3, Icons.psychology_rounded, 'AI Assistant', isDark),
                ],
                const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(height: 1)),
                _sidebarItem(96, Icons.notifications_none_rounded, 'Notifications', isDark),
                _sidebarItem(99, Icons.person_outline_rounded, 'My Profile', isDark),
                _sidebarItem(98, Icons.settings_outlined, 'Settings', isDark),
                _sidebarItem(97, Icons.logout_rounded, 'Logout', isDark, isLogout: true, onTap: _showLogoutDialog),
              ],
            ),
          ),
          _buildHelpCard(isDark),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, String label, bool isDark, {bool isLogout = false, VoidCallback? onTap}) {
    bool isSelected = _selectedIndex == index;
    Color activeColor = Colors.red;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? activeColor.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap ?? () => setState(() => _selectedIndex = index),
        dense: true,
        visualDensity: VisualDensity.compact,
        leading: Icon(icon, color: isSelected ? activeColor : (isLogout ? Colors.redAccent : Colors.grey.shade600), size: 20),
        title: Text(label, style: TextStyle(
          color: isSelected ? activeColor : (isDark ? Colors.white : Colors.black87),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          fontSize: 13,
        )),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildHelpCard(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Need help?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const Text('Chat with our support', style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _selectedIndex = 4),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.red,
                elevation: 0,
                side: const BorderSide(color: Colors.redAccent, width: 0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Contact Support', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}
