const fs = require('fs');
const basePath = 'C:/xampp/htdocs/strive/lib';

// ============================================================
// 1. Fix task_card.dart - Replace all gradients with solid colors
// ============================================================
let tc = fs.readFileSync(`${basePath}/features/tasks/widgets/task_card.dart`, 'utf8');

// Card background: replace gradient with solid color
tc = tc.replace(
  /gradient: widget\.task\.isCompleted\n\s*\?\s*LinearGradient\([\s\S]*?\)\s*: isOverdue\n\s*\?\s*LinearGradient\([\s\S]*?\)\s*: LinearGradient\([\s\S]*?\),/,
  "color: widget.task.isCompleted\n                ? AppColors.mintEmerald.withOpacity(0.08)\n                : isOverdue\n                    ? AppColors.danger.withOpacity(0.08)\n                    : AppThemeColors.card(context),"
);

// Checkbox gradient
tc = tc.replace(
  /gradient: widget\.task\.isCompleted\n\s*\?\s*const LinearGradient\([\s\S]*?\)\s*: LinearGradient\(\n\s*colors: \[\n\s*Colors\.white\.withOpacity\([\s\S]*?\)\n\s*\],\n\s*begin:[\s\S]*?\),/,
  "color: widget.task.isCompleted\n                        ? AppColors.mintEmerald\n                        : AppThemeColors.surface(context),"
);

// Priority badge gradient
tc = tc.replace(
  /gradient: LinearGradient\(\n\s*colors: \[\n\s*priorityColor,\n\s*priorityColor\.withOpacity\(0\.7\),\n\s*\],\n\s*begin:[\s\S]*?\),\n\s*borderRadius:\s*BorderRadius\.circular\(8\),\n\s*boxShadow: \[\n\s*BoxShadow\(\n\s*color: priorityColor\.withOpacity\(0\.3\),\n\s*blurRadius: 6,[\s\S]*?\),\n\s*\],/,
  "color: priorityColor,\n                            borderRadius: BorderRadius.circular(8),"
);

// Category badge gradient
tc = tc.replace(
  /gradient: LinearGradient\(\n\s*colors: \[\n\s*categoryColor,\n\s*categoryColor\.withOpacity\(0\.7\),\n\s*\],\n\s*begin:[\s\S]*?\),\n\s*borderRadius:\s*BorderRadius\.circular\(8\),\n\s*boxShadow: \[\n\s*BoxShadow\(\n\s*color: categoryColor\.withOpacity\(0\.3\),\n\s*blurRadius: 6,[\s\S]*?\),\n\s*\],/,
  "color: categoryColor,\n                            borderRadius: BorderRadius.circular(8),"
);

// XP reward gradient
tc = tc.replace(
  /gradient: const LinearGradient\(\n\s*colors: \[AppColors\.electricIndigo, AppColors\.vividViolet\],\n\s*begin:[\s\S]*?\),\n\s*borderRadius:\s*BorderRadius\.circular\(8\),\n\s*boxShadow: \[\n\s*BoxShadow\(\n\s*color: AppColors\.electricIndigoGlowColor,\n\s*blurRadius: 8,[\s\S]*?\),\n\s*\],/,
  "color: AppColors.primary,\n                            borderRadius: BorderRadius.circular(8),"
);

// Remove box shadow on outer container
tc = tc.replace(
  /boxShadow: \[\n\s*BoxShadow\(\n\s*color: widget\.task\.isCompleted[\s\S]*?spreadRadius: -2,\n\s*\),\n\s*\],/,
  "boxShadow: [],"
);

fs.writeFileSync(`${basePath}/features/tasks/widgets/task_card.dart`, tc);
console.log('Fixed task_card.dart');

// ============================================================
// 2. Fix tasks_screen.dart - Replace all gradients
// ============================================================
let ts = fs.readFileSync(`${basePath}/features/tasks/tasks_screen.dart`, 'utf8');

// Global gradient replacements for this file
const taskGradReplacements = [
  // Tab indicator gradient -> solid
  { from: /indicator: BoxDecoration\(\n\s*gradient: const LinearGradient\(\n\s*colors: \[AppColors\.electricIndigo, AppColors\.vividViolet\],[\s\S]*?\),\n\s*borderRadius: BorderRadius\.circular\(10\),\n\s*boxShadow: \[[\s\S]*?\],/, 
    to: "indicator: BoxDecoration(\n                      color: AppColors.primary,\n                      borderRadius: BorderRadius.circular(10)," },
  
  // Tab container gradient -> solid
  { from: /gradient: LinearGradient\(\n\s*colors: \[\n\s*Colors\.white\.withOpacity\(isDark \? 0\.05 : 0\.6\),\n\s*Colors\.white\.withOpacity\(isDark \? 0\.02 : 0\.3\),[\s\S]*?\),\n\s*border: Border\.all\(\n\s*color: Colors\.white\.withOpacity\(isDark \? 0\.1 : 0\.15\),[\s\S]*?\),\n\s*\),\n\s*child: TabBar\(/,
    to: "color: AppThemeColors.card(context),\n                    border: Border.all(\n                      color: AppThemeColors.border(context),\n                      width: 1,\n                    ),),child: TabBar(" },
  
  // Empty state icon container gradient -> solid
  { from: /gradient: LinearGradient\(\n\s*colors: \[\n\s*Colors\.white\.withOpacity\(isDark \? 0\.06 : 0\.5\),\n\s*Colors\.white\.withOpacity\(isDark \? 0\.03 : 0\.3\),[\s\S]*?\),\n\s*borderRadius: BorderRadius\.circular\(24\),\n\s*border: Border\.all\(\n\s*color: Colors\.white\.withOpacity\(isDark \? 0\.1 : 0\.15\),[\s\S]*?\),\n\s*\),\n\s*child: Icon\(Icons\.task_alt_rounded,/,
    to: "color: AppThemeColors.card(context),\n                borderRadius: BorderRadius.circular(24),),child: Icon(Icons.task_alt_rounded," },
];

for (const r of taskGradReplacements) {
  if (r.from.test(ts)) {
    ts = ts.replace(r.from, r.to);
    console.log('  Replaced gradient in tasks_screen');
  }
}

// Simple string replacements for specific gradients
ts = ts.replaceAll(
  "gradient: const LinearGradient(\n                              colors: [AppColors.electricIndigo, AppColors.vividViolet],\n                              begin: Alignment.topLeft,\n                              end: Alignment.bottomRight,\n                            ),\n                            borderRadius: BorderRadius.circular(20),\n                            boxShadow: [\n                              BoxShadow(\n                                color: AppColors.electricIndigoGlowColor,\n                                blurRadius: 10,\n                                offset: const Offset(0, 2),\n                              ),\n                            ],",
  "color: AppColors.primary,\n                            borderRadius: BorderRadius.circular(20),"
);

ts = ts.replaceAll(
  "gradient: const LinearGradient(\n                              colors: [AppColors.electricIndigo, AppColors.vividViolet],\n                              begin: Alignment.topLeft,\n                              end: Alignment.bottomRight,\n                            ),\n                            borderRadius: BorderRadius.circular(12),\n                            boxShadow: [\n                              BoxShadow(\n                                color: AppColors.electricIndigoGlowColor,\n                                blurRadius: 12,\n                                offset: const Offset(0, 2),\n                              ),\n                            ],",
  "color: AppColors.primary,\n                            borderRadius: BorderRadius.circular(12),"
);

// Replace category chip gradient
ts = ts.replaceAll(
  "gradient: isSelected\n                                ? const LinearGradient(\n                                    colors: [AppColors.electricIndigo, AppColors.vividViolet],\n                                    begin: Alignment.topLeft,\n                                    end: Alignment.bottomRight,\n                                  )\n                                : LinearGradient(\n                                    colors: [\n                                      Colors.white.withOpacity(isDark ? 0.06 : 0.5),\n                                      Colors.white.withOpacity(isDark ? 0.03 : 0.2),\n                                    ],\n                                    begin: Alignment.topLeft,\n                                    end: Alignment.bottomRight,\n                                  ),",
  "color: isSelected ? AppColors.primary : AppThemeColors.card(context),"
);

// Replace category chip border
ts = ts.replaceAll(
  "border: Border.all(\n                              color: isSelected\n                                  ? AppColors.electricIndigo.withOpacity(0.5)\n                                  : Colors.white.withOpacity(isDark ? 0.1 : 0.15),\n                              width: 1,\n                            ),\n                            boxShadow: isSelected\n                                ? [\n                                    BoxShadow(\n                                      color: AppColors.electricIndigoGlowColor,\n                                      blurRadius: 8,\n                                      offset: const Offset(0, 2),\n                                    ),\n                                  ]\n                                : [],",
  "border: Border.all(\n                              color: isSelected ? AppColors.primary : AppThemeColors.border(context),\n                              width: 1,\n                            ),"
);

// Replace empty state button gradient
ts = ts.replaceAll(
  "gradient: const LinearGradient(\n                        colors: [AppColors.electricIndigo, AppColors.vividViolet],\n                        begin: Alignment.topLeft,\n                        end: Alignment.bottomRight,\n                      ),\n                      borderRadius: BorderRadius.circular(14),\n                      boxShadow: [\n                        BoxShadow(\n                          color: AppColors.electricIndigoGlowColor,\n                          blurRadius: 14,\n                          offset: const Offset(0, 4),\n                        ),\n                      ],",
  "color: AppColors.primary,\n                      borderRadius: BorderRadius.circular(14),"
);

// Replace SnackBar with AnimatedOverlay
ts = ts.replace(
  /ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content: Text\('Quest postponed to \$\{DateFormat\('MMM d'\)\.format\(newDeadline\)\}',\s*softWrap: true\),\s*backgroundColor: AppThemeColors\.cardElevated\(context\),\s*\),\s*\);/,
  "AnimatedOverlay.showInfo(context, 'Quest postponed');"
);

ts = ts.replace(
  /ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content: const Text\('Quest deleted'\),\s*backgroundColor: AppColors\.danger,[\s\S]*?onPressed: \(\) => appState\.addTask\(task\),\s*\),\s*\),\s*\);/,
  "AnimatedOverlay.showError(context, 'Quest deleted');"
);

// Add AnimatedOverlay import
if (!ts.includes("import '../../widgets/animated_overlay.dart'")) {
  ts = ts.replace(
    "import '../../widgets/action_feedback.dart';",
    "import '../../widgets/action_feedback.dart';\nimport '../../widgets/animated_overlay.dart';"
  );
}

fs.writeFileSync(`${basePath}/features/tasks/tasks_screen.dart`, ts);
console.log('Fixed tasks_screen.dart');

// ============================================================
// 3. Fix habits_screen.dart - Replace all gradients
// ============================================================
let hs = fs.readFileSync(`${basePath}/features/habits/habits_screen.dart`, 'utf8');

// Delete button gradient
hs = hs.replace(
  "gradient: const LinearGradient(\n                                colors: [AppColors.danger, Color(0xFFF97316)],\n                                begin: Alignment.topLeft,\n                                end: Alignment.bottomRight,\n                              ),\n                              borderRadius: BorderRadius.circular(12),\n                              boxShadow: [\n                                BoxShadow(\n                                  color: AppColors.danger.withOpacity(0.3),\n                                  blurRadius: 10,\n                                  offset: const Offset(0, 2),\n                                ),\n                              ],",
  "color: AppColors.danger,\n                              borderRadius: BorderRadius.circular(12),"
);

// Add button gradient
hs = hs.replace(
  "gradient: const LinearGradient(\n                                colors: [AppColors.electricIndigo, AppColors.vividViolet],\n                                begin: Alignment.topLeft,\n                                end: Alignment.bottomRight,\n                              ),\n                              borderRadius: BorderRadius.circular(12),\n                              boxShadow: [\n                                BoxShadow(\n                                  color: AppColors.electricIndigoGlowColor,\n                                  blurRadius: 12,\n                                  offset: const Offset(0, 2),\n                                ),\n                              ],",
  "color: AppColors.primary,\n                              borderRadius: BorderRadius.circular(12),"
);

// Tab container gradient
hs = hs.replace(
  "gradient: LinearGradient(\n                    colors: [\n                      Colors.white.withOpacity(isDark ? 0.05 : 0.6),\n                      Colors.white.withOpacity(isDark ? 0.02 : 0.3),\n                    ],\n                    begin: Alignment.topLeft,\n                    end: Alignment.bottomRight,\n                  ),\n                  border: Border.all(\n                    color: Colors.white.withOpacity(isDark ? 0.1 : 0.15),\n                    width: 1,\n                  ),",
  "color: AppThemeColors.card(context),\n                  border: Border.all(\n                    color: AppThemeColors.border(context),\n                    width: 1,\n                  ),"
);

// Tab indicator gradient
hs = hs.replace(
  "indicator: BoxDecoration(\n                      gradient: const LinearGradient(\n                        colors: [AppColors.electricIndigo, AppColors.vividViolet],\n                        begin: Alignment.topLeft,\n                        end: Alignment.bottomRight,\n                      ),\n                      borderRadius: BorderRadius.circular(10),\n                      boxShadow: [\n                        BoxShadow(\n                          color: AppColors.electricIndigoGlowColor,\n                          blurRadius: 10,\n                          offset: const Offset(0, 2),\n                        ),\n                      ],",
  "indicator: BoxDecoration(\n                      color: AppColors.primary,\n                      borderRadius: BorderRadius.circular(10),"
);

// Stats container gradient
hs = hs.replaceAll(
  "gradient: LinearGradient(\n            colors: [\n              Colors.white.withOpacity(isDark ? 0.06 : 0.8),\n              Colors.white.withOpacity(isDark ? 0.03 : 0.5),\n            ],\n            begin: Alignment.topLeft,\n            end: Alignment.bottomRight,\n          ),\n          border: Border.all(\n            color: Colors.white.withOpacity(isDark ? 0.1 : 0.15),\n            width: 1,\n          ),\n          boxShadow: [\n            BoxShadow(\n              color: color.withOpacity(0.15),\n              blurRadius: 12,\n              offset: const Offset(0, 2),\n            ),\n          ],",
  "color: AppThemeColors.card(context),\n          border: Border.all(\n            color: AppThemeColors.border(context),\n            width: 1,\n          ),"
);

// Stats icon gradient
hs = hs.replace(
  "gradient: LinearGradient(\n              colors: [color, color.withOpacity(0.7)],\n              begin: Alignment.topLeft,\n              end: Alignment.bottomRight,\n            ),\n            borderRadius: BorderRadius.circular(10),\n            boxShadow: [\n              BoxShadow(\n                color: color.withOpacity(0.3),\n                blurRadius: 8,\n                offset: const Offset(0, 2),\n              ),\n            ],",
  "color: color,\n                      borderRadius: BorderRadius.circular(10),"
);

// Empty state icon container gradient
hs = hs.replace(
  "gradient: LinearGradient(\n              colors: [\n                Colors.white.withOpacity(isDark ? 0.06 : 0.5),\n                Colors.white.withOpacity(isDark ? 0.03 : 0.3),\n              ],\n              begin: Alignment.topLeft,\n              end: Alignment.bottomRight,\n            ),\n            borderRadius: BorderRadius.circular(24),\n            border: Border.all(\n              color: Colors.white.withOpacity(isDark ? 0.1 : 0.15),\n              width: 1,\n            ),",
  "color: AppThemeColors.card(context),\n            borderRadius: BorderRadius.circular(24),"
);

// Empty state button gradient
hs = hs.replace(
  "gradient: const LinearGradient(\n                        colors: [AppColors.electricIndigo, AppColors.vividViolet],\n                        begin: Alignment.topLeft,\n                        end: Alignment.bottomRight,\n                      ),\n                      borderRadius: BorderRadius.circular(14),\n                      boxShadow: [\n                        BoxShadow(\n                          color: AppColors.electricIndigoGlowColor,\n                          blurRadius: 14,\n                          offset: const Offset(0, 4),\n                        ),\n                      ],",
  "color: AppColors.primary,\n                      borderRadius: BorderRadius.circular(14),"
);

fs.writeFileSync(`${basePath}/features/habits/habits_screen.dart`, hs);
console.log('Fixed habits_screen.dart');

// ============================================================
// 4. Fix home_screen.dart - Light mode for floating dock
// ============================================================
let hs2 = fs.readFileSync(`${basePath}/features/home/home_screen.dart`, 'utf8');

hs2 = hs2.replace(
  "color: const Color(0xF017171F),",
  "color: AppThemeColors.isDark(context) ? const Color(0xF017171F) : Colors.white,"
);

hs2 = hs2.replace(
  "color: Colors.white.withOpacity(0.06),",
  "color: AppThemeColors.isDark(context) ? Colors.white.withOpacity(0.06) : AppThemeColors.border(context),"
);

hs2 = hs2.replace(
  "color: Colors.black.withOpacity(0.45),",
  "color: AppThemeColors.isDark(context) ? Colors.black.withOpacity(0.45) : Colors.black.withOpacity(0.08),"
);

fs.writeFileSync(`${basePath}/features/home/home_screen.dart`, hs2);
console.log('Fixed home_screen.dart light mode');

// ============================================================
// 5. Verify task completion guard
// ============================================================
let as = fs.readFileSync(`${basePath}/data/providers/app_state.dart`, 'utf8');
if (as.includes('if (existingTask.isCompleted) return;')) {
  console.log('XP double-count guard already exists');
} else {
  console.log('WARNING: XP double-count guard NOT found');
}

console.log('\nAll gradient and light mode fixes applied!');
