# Strive 🚀

**Your AI-powered self-improvement companion**

A premium Android application focused on self-development, habit building, discipline, productivity, mental growth, and life improvement.

## ✨ Features

### 🏠 Dashboard
- Daily progress tracking
- Streak counter
- XP bar and level system
- Quick actions
- AI insights
- Daily quotes

### ✅ Task System
- Create, edit, delete tasks
- Priority levels (Low, Medium, High)
- Categories (Health, Fitness, Study, Career, etc.)
- Difficulty levels with XP rewards
- Deadline tracking
- Swipe gestures for actions

### 🔥 Habit Tracker
- Daily, weekly, monthly habits
- Streak tracking
- Completion toggle
- XP rewards per habit
- Consistency rate

### 📝 Daily Journal
- Morning/night reflections
- Mood tracking (1-5)
- Energy and stress levels
- Gratitude lists
- Wins and lessons learned

### 🧠 AI Coach
- Personalized insights
- Productivity analysis
- Habit patterns
- Motivational advice
- Chat interface

### 🎮 Gamification
- XP system (10-60 XP per action)
- Levels 1-100+
- Coins and diamonds
- Badges and achievements
- Streak bonuses

### 📊 Analytics
- Weekly productivity charts
- Habit consistency pie chart
- Life areas score
- Key metrics dashboard

### 📅 Calendar
- Monthly view
- Task and habit events
- Daily planner

### ⏱️ Focus Mode
- Pomodoro timer (15-90 min)
- Deep work timer
- Break tracking
- Session statistics

### 👤 Profile
- User stats
- Level progress
- Achievements
- Customization

### ⚙️ Settings
- Theme (Dark/Light/AMOLED)
- Notification settings
- AI preferences
- Data management

## 🎨 Design

- **Material Design 3** with premium custom styling
- **Dark Mode** (default) with AMOLED option
- **Glassmorphism** effects
- **Smooth animations** with flutter_animate
- **Google Sans / Poppins** typography
- **Custom color palette:**
  - Primary: `#5B5CFF`
  - Secondary: `#8B5CF6`
  - Accent: `#00E5A8`

## 🛠️ Tech Stack

- **Framework:** Flutter
- **State Management:** Provider
- **Local Storage:** Hive
- **Charts:** fl_chart
- **Calendar:** table_calendar
- **Animations:** flutter_animate
- **Icons:** iconsax

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Android Studio / VS Code
- Android SDK

### Installation

1. Clone the repository:
```bash
git clone https://github.com/nishant007-afk/strive.git
cd strive
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate Hive adapters:
```bash
dart run build_runner build
```

4. Run the app:
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   └── theme/
│       ├── app_colors.dart
│       └── app_theme.dart
├── data/
│   ├── models/
│   │   ├── task_model.dart
│   │   ├── habit_model.dart
│   │   ├── journal_model.dart
│   │   └── user_model.dart
│   └── providers/
│       └── app_state.dart
├── features/
│   ├── onboarding/
│   ├── home/
│   ├── tasks/
│   ├── habits/
│   ├── journal/
│   ├── ai_coach/
│   ├── analytics/
│   ├── calendar/
│   ├── focus/
│   ├── profile/
│   └── settings/
└── widgets/
```

## 📝 License

MIT License

---

Built with ❤️ for self-improvement enthusiasts
