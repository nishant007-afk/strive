var fs = require('fs');

// Add Yesterday analysis + Do Less + Recovery to home dashboard
var home = fs.readFileSync('lib/features/home/home_screen.dart', 'utf8');

var quickActionsIdx = home.indexOf('// Quick Actions - minimal');
if (quickActionsIdx < 0) quickActionsIdx = home.indexOf('// Quick Actions');
if (quickActionsIdx > 0) {
  var yesterdaySection = "\n" +
    "                      // Yesterday Summary + AI Insight\n" +
    "                      if (appState.todayTasks.isNotEmpty)\n" +
    "                        Container(\n" +
    "                          margin: const EdgeInsets.only(bottom: 16),\n" +
    "                          padding: const EdgeInsets.all(16),\n" +
    "                          decoration: BoxDecoration(\n" +
    "                            color: AppThemeColors.card(context),\n" +
    "                            borderRadius: BorderRadius.circular(14),\n" +
    "                            border: Border.all(color: AppThemeColors.border(context), width: 0.5),\n" +
    "                          ),\n" +
    "                          child: Column(\n" +
    "                            crossAxisAlignment: CrossAxisAlignment.start,\n" +
    "                            children: [\n" +
    "                              Text('I noticed something', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppThemeColors.text(context))),\n" +
    "                              const SizedBox(height: 6),\n" +
    "                              Text(\n" +
    "                                appState.habitCompletionRate > 0.5\n" +
    "                                    ? 'You complete \${(appState.habitCompletionRate * 100).toStringAsFixed(0)}% of your habits. Try to push that above 70% this week.'\n" +
    "                                    : 'Your habit completion rate is \${(appState.habitCompletionRate * 100).toStringAsFixed(0)}%. Start with your easiest habit first thing each morning.',\n" +
    "                                style: GoogleFonts.poppins(fontSize: 12, color: AppThemeColors.textSecondary(context), height: 1.4),\n" +
    "                              ),\n" +
    "                            ],\n" +
    "                          ),\n" +
    "                        ),\n" +
    "\n" +
    "                      // Do Less Warning\n" +
    "                      if (appState.doLessAdvice.isNotEmpty)\n" +
    "                        Container(\n" +
    "                          margin: const EdgeInsets.only(bottom: 16),\n" +
    "                          padding: const EdgeInsets.all(14),\n" +
    "                          decoration: BoxDecoration(\n" +
    "                            color: AppColors.warning.withOpacity(0.08),\n" +
    "                            borderRadius: BorderRadius.circular(12),\n" +
    "                            border: Border.all(color: AppColors.warning.withOpacity(0.2), width: 1),\n" +
    "                          ),\n" +
    "                          child: Row(\n" +
    "                            children: [\n" +
    "                              Icon(Icons.speed_rounded, color: AppColors.warning, size: 18),\n" +
    "                              const SizedBox(width: 10),\n" +
    "                              Expanded(child: Text(appState.doLessAdvice, style: GoogleFonts.poppins(fontSize: 12, color: AppThemeColors.text(context), height: 1.4))),\n" +
    "                            ],\n" +
    "                          ),\n" +
    "                        ),\n" +
    "\n" +
    "                      // Failure Recovery Banner\n" +
    "                      if (appState.recoveryMode == 'recovery')\n" +
    "                        GestureDetector(\n" +
    "                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecoveryScreen())),\n" +
    "                          child: Container(\n" +
    "                            margin: const EdgeInsets.only(bottom: 16),\n" +
    "                            padding: const EdgeInsets.all(14),\n" +
    "                            decoration: BoxDecoration(\n" +
    "                              color: AppColors.info.withOpacity(0.08),\n" +
    "                              borderRadius: BorderRadius.circular(12),\n" +
    "                              border: Border.all(color: AppColors.info.withOpacity(0.2), width: 1),\n" +
    "                            ),\n" +
    "                            child: Row(\n" +
    "                              children: [\n" +
    "                                Icon(Icons.refresh_rounded, color: AppColors.info, size: 18),\n" +
    "                                const SizedBox(width: 10),\n" +
    "                                Expanded(child: Text('It looks like you need a fresh start. Tap for a 3-day comeback plan.', style: GoogleFonts.poppins(fontSize: 12, color: AppThemeColors.text(context)))),\n" +
    "                                Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.info),\n" +
    "                              ],\n" +
    "                            ),\n" +
    "                          ),\n" +
    "                        ),\n" +
    "\n";

  home = home.substring(0, quickActionsIdx) + yesterdaySection + home.substring(quickActionsIdx);
}

fs.writeFileSync('lib/features/home/home_screen.dart', home, 'utf8');
console.log('Added Yesterday analysis, Do Less warning, Recovery banner');
