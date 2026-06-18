# 🎯 GoalFlow v2

A modern, premium Flutter application designed for seamless daily productivity, personal development, and challenge-based habit tracking. Built with beautiful aesthetics, smooth micro-animations, and full mobile layout responsiveness.

---

## 🚀 Key Features

### 1. 🎯 Daily Challenges & Habit Tracking
*   **Progressive Check-Ins:** Check in daily to build consistency streaks (current streak vs. longest streak).
*   **Challenge Customization:** Create challenges with predefined (1 day, 1 week, 15 days, 30 days) or custom durations, names, and description cards. Easily edit challenge properties at any time.
*   **Gmail-style Selection Mode:** Long-press to select multiple challenges to delete them simultaneously.
*   **Daily Experience Diary:** Save detailed text entries describing your progress for any challenge day. 
    *   Supports adding **multiple separate experiences** on the exact same day.
    *   Lists experiences chronologically (newest first).
    *   Interact with experiences: tap to read full details, edit notes, delete individual items, or long-press to enter multi-select mode and delete multiple entries together.

### 2. ⏱️ Enhanced Stopwatch & Countdown Timer
*   **Autoscaling Display:** The time display adapts dynamically to any screen width using responsive scaling, preventing clipping/overflow layout issues on narrow mobile screens.
*   **Three-Button Controls:** Premium, circular button designs for **Start**, **Pause**, and **Restart** actions.
*   **Quick Presets:** Select preset timer values (30s, 1m, 5m, 10m) to display the time and start the countdown reversely with a single click of the Start button.
*   **Flexible Custom Timer:** Input combinations of hours, minutes, and seconds, then click **Start Timer** to begin a custom countdown immediately.

### 3. ⏰ Alarms & Daily Reminders
*   **Dynamic Alarm Engine:** Configure single or recurring alarms.
*   **Calendar Reminders:** Map out weekly or monthly goals, reminders, and daily task notifications.

### 4. 📝 Daily Notes & Note Editor
*   Create, view, search, and edit daily logs, thoughts, and memos.

---

## 🛠️ Technology Stack

*   **Framework:** Flutter (Dart SDK `^3.11.4`)
*   **State Management:** `Provider` (`^6.1.0`)
*   **Local Databases:** `Hive` & `Hive Flutter` (highly performant local storage)
*   **Local Notifications:** `flutter_local_notifications`
*   **Unique Identifiers:** `uuid`
*   **Utilities:** `intl`, `timezone`, `confetti`

---

## 📂 Codebase Structure

```text
lib/
├── config/             # Routes and application configurations
├── models/             # Hive-annotated data models (e.g. ChallengeModel, UserModel)
├── providers/          # ChangeNotifiers for state handling (e.g. ChallengeProvider)
├── screens/            # UI Screens
│   ├── auth/           # Login, profile setup screens
│   ├── challenges/     # Habit lists and detail screen (experience manager)
│   └── home/           # Alarms, Notes, Stopwatch, Reminders dashboard
├── services/           # Local storage services and notifications
└── widgets/            # Reusable UI components (e.g. TimerDisplay, ProgressCard)
```

---

## 🏁 Getting Started

### 📋 Prerequisites
Make sure you have Flutter installed and configured on your system.

### ⚙️ Installation & Running

1.  **Get Dependencies:**
    ```bash
    flutter pub get
    ```

2.  **Generate Local Storage Adapters (build_runner):**
    If you make any changes to the models (e.g., adding annotations), run:
    ```bash
    flutter pub run build_runner build --delete-conflicting-outputs
    ```

3.  **Run the App:**
    ```bash
    flutter run
    ```

4.  **Run Tests:**
    ```bash
    flutter test
    ```
