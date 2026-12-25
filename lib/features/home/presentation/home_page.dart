import 'package:flutter/material.dart';
import 'package:video/core/theme/app_colors.dart';
import 'package:video/features/auth/data/auth_service.dart';
import 'package:video/features/auth/presentation/login_page.dart';
import 'package:video/features/recording/presentation/recording_guide_page.dart';
import 'package:video/features/videos/presentation/video_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const int _videosTab = 0;
  static const int _logoutTab = 1;

  int _selectedTab = _videosTab;

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ulgamdan çykmak'),
        content: const Text('Hakykatdanam ulgamdan çykmak isleýärsiňizmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bes et'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ulgamdan çykmak'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _logout();
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  void _onTabTapped(int index) {
    if (index == _logoutTab) {
      _confirmLogout();
      return;
    }
    setState(() => _selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        sizing: StackFit.expand,
        index: _selectedTab == _videosTab ? 0 : 1,
        children: [
          VideoListPage(onLoginRequired: _logout),
          const RecordingGuidePage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTab,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        onTap: _onTabTapped,
        backgroundColor: AppColors.primary,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library),
            label: 'Videolar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: 'Ulgamdan çykmak',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.videocam),
            label: 'Video almak',
          ),
        ],
      ),
    );
  }
}
