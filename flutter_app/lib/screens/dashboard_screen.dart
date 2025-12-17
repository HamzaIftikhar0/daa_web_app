import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/timetable_provider.dart';
import 'timetable_screen.dart';
import 'admin/admin_home.dart';
import 'teacher/teacher_home.dart';
import 'student/student_home.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    await timetableProvider.initialize();

    if (authProvider.user?.isStudent ?? false) {
      await timetableProvider.loadTimetable(
        sectionId: authProvider.user?.sectionId,
      );
    } else if (authProvider.user?.isTeacher ?? false) {
      await timetableProvider.loadTimetable(
        teacherId: authProvider.user?.teacherId,
      );
    }

    await timetableProvider.loadNextClass();
  }

  Widget _getBody() {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.user?.isAdmin ?? false) {
      return _adminPages[_selectedIndex];
    } else if (authProvider.user?.isTeacher ?? false) {
      return _teacherPages[_selectedIndex];
    } else {
      return _studentPages[_selectedIndex];
    }
  }

  final List<Widget> _adminPages = [
    const AdminDashboard(),
    const TimetableScreen(),
    const AdminDashboard(),
  ];

  final List<Widget> _teacherPages = [
    const TeacherDashboard(),
    const TimetableScreen(),
  ];

  final List<Widget> _studentPages = [
    const StudentDashboard(),
    const TimetableScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeData,
          ),
          PopupMenuButton(
            onSelected: (value) async {
              if (value == 'logout') {
                await authProvider.logout();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: _getBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: _getNavItems(),
        selectedItemColor: AppTheme.primaryColor,
      ),
    );
  }

  String _getTitle() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user?.isAdmin ?? false) {
      return ['Dashboard', 'Timetable', 'Manage'][_selectedIndex];
    }
    return ['Dashboard', 'Timetable'][_selectedIndex];
  }

  List<BottomNavigationBarItem> _getNavItems() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user?.isAdmin ?? false) {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Timetable'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Manage'),
      ];
    }
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Timetable'),
    ];
  }
}
