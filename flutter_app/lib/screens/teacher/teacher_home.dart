import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/timetable_provider.dart';
import '../../widgets/timetable_grid.dart';
import '../login_screen.dart';

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final timetableProvider = Provider.of<TimetableProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (authProvider.user != null) {
                timetableProvider.fetchTimetable(authProvider.user!);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: timetableProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : timetableProvider.error != null
              ? Center(child: Text('Error: ${timetableProvider.error}'))
              : TimetableGrid(slots: timetableProvider.slots),
    );
  }
}