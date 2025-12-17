import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/timetable_provider.dart';
import '../widgets/timetable_grid.dart';
import '../widgets/loading_indicator.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TimetableProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: LoadingIndicator());
        }

        if (provider.error != null) {
          return Center(
            child: Text(provider.error!, style: AppTheme.bodyMedium),
          );
        }

        if (provider.timetable.isEmpty) {
          return const Center(child: Text('No timetable available'));
        }

        return const TimetableGrid();
      },
    );
  }
}
