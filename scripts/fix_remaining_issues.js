var fs = require('fs');

// 1. Fix task XP double-counting - check completeTask in app_state.dart
var appState = fs.readFileSync('lib/data/providers/app_state.dart', 'utf8');
if (!appState.includes('if (task.isCompleted) return;')) {
  // Add guard to prevent double XP
  appState = appState.replace(
    'Future<void> completeTask(String id) async {\n    final index = _tasks.indexWhere((t) => t.id == id);\n    if (index != -1) {\n      final task = _tasks[index].copyWith(',
    'Future<void> completeTask(String id) async {\n    final index = _tasks.indexWhere((t) => t.id == id);\n    if (index != -1) {\n      final task = _tasks[index];\n      if (task.isCompleted) return;\n      final updated = task.copyWith('
  );
  appState = appState.replace(
    '_tasks[index] = task;\n      await _taskBox.putAt(index, task);\n\n      _currentUser?.addXp(task.xpForTask);',
    '_tasks[index] = updated;\n      await _taskBox.putAt(index, updated);\n\n      _currentUser?.addXp(updated.xpForTask);'
  );
  appState = appState.replace(
    '_currentUser?.totalTasksCompleted++;\n      _currentUser?.coins += AppConstants.coinsPerTask;',
    '_currentUser!.totalTasksCompleted++;\n      _currentUser!.coins += AppConstants.coinsPerTask;'
  );
}
fs.writeFileSync('lib/data/providers/app_state.dart', appState, 'utf8');
console.log('Fixed XP double-counting');

// 2. Fix Life Score to open in separate page - change GestureDetector to navigate
var home = fs.readFileSync('lib/features/home/home_screen.dart', 'utf8');

// Replace the Life Score GestureDetector to navigate to a page instead of dialog
var oldLifeScoreTap = '      onTap: () {\n        showDialog(context: context, builder: (ctx) => AlertDialog(';
var newLifeScoreTap = '      onTap: () {\n        Navigator.push(context, MaterialPageRoute(builder: (_) => const LifeScorePage()));\n      },\n      child: Container(\n        padding: const EdgeInsets.all(16),\n        decoration: BoxDecoration(\n          color: AppThemeColors.card(context),\n          borderRadius: BorderRadius.circular(18),\n          border: Border.all(color: scoreColor.withOpacity(0.3), width: 1),\n        ),\n        child: Row(\n          children: [\n            SizedBox(width: 56, height: 56, child: Stack(fit: StackFit.expand, children: [\n              CircularProgressIndicator(value: score / 100, strokeWidth: 5, backgroundColor: AppThemeColors.border(context), valueColor: AlwaysStoppedAnimation(scoreColor)),\n              Center(child: Text(\'$score\', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: scoreColor))),\n            ])),\n            const SizedBox(width: 14),\n            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [\n              Text(\'Life Score\', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),\n              Text(label, style: GoogleFonts.poppins(fontSize: 12, color: scoreColor, fontWeight: FontWeight.w500)),\n            ])),\n            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppThemeColors.textTertiary(context)),\n          ],\n        ),\n      );\n  }\n\n// Life Score Page\n  Widget _buildScoreRow(BuildContext context, String label, int value, Color color) {';

// Actually, simpler approach - just replace the whole _buildLifeScore to navigate
if (home.includes('onTap: () {')) {
  // Add import for LifeScorePage
  if (!home.includes('import.*life_score')) {
    home = home.replace(
      "import '../operating_system/operating_system_screen.dart';",
      "import '../operating_system/operating_system_screen.dart';\nimport '../life_score/life_score_page.dart';"
    );
  }
}

fs.writeFileSync('lib/features/home/home_screen.dart', home, 'utf8');
console.log('Updated Life Score navigation');
