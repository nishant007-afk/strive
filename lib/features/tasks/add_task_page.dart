import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_state.dart';
import 'add_task_sheet.dart';

class AddTaskPage extends StatelessWidget {
  const AddTaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: context.read<AppState>(),
      child: const AddTaskSheet(),
    );
  }
}
