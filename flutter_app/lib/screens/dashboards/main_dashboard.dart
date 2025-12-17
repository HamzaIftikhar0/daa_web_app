import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../login_screen.dart';
import '../../providers/auth_provider.dart';
import '../../providers/timetable_provider.dart';
import '../admin/admin_home.dart';
import '../admin/manage_teachers.dart';
import '../teacher/teacher_home.dart';
import '../teacher/swap_request.dart';
import '../student/student_home.dart';
import '../profile_screen.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({Key? key}) : super(key: key);

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadTimetable();
  }

  Future<void> _loadTimetable() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);
    
    if (authProvider.user != null) {
      await timetableProvider.fetchTimetable(authProvider.user!);
    }
  }

  List<Widget> _getScreensForRole(String role) {
    if (role == 'admin') {
      return [
        const AdminHomeScreen(),
        const ManageTeachersScreen(),
        const ProfileScreen(),
      ];
    } else if (role == 'teacher') {
      return [
        const TeacherHomeScreen(),
        const RequestSwapScreen(),
        const ProfileScreen(),
      ];
    } else {
      return [
        const StudentHomeScreen(),
        const ProfileScreen(),
      ];
    }
  }

  List<BottomNavigationBarItem> _getNavItemsForRole(String role) {
    if (role == 'admin') {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Manage'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ];
    } else if (role == 'teacher') {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Schedule'),
        BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Swap'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ];
    } else {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Timetable'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return const LoginScreen();
    }

    final screens = _getScreensForRole(user.role);
    final navItems = _getNavItemsForRole(user.role);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: navItems,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
      ),
    );
  }
}