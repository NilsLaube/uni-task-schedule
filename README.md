# Uni Task Schedule

An offline study planner for the Mac. It plans your week around lectures and exercise classes, keeps track of self-study and home exercises, and shows where your time actually went over the semester.

The whole app is one HTML page (`index.html`) inside a small native macOS window (`main.swift`). No account and no internet connection are needed. Your data stays in a single JSON file on your Mac.

![Week view](docs/screenshots/week.png)

## Features

**Week view**
- Lectures and exercise classes per weekday. They can run every week or only in A or B weeks, and single sessions can be cancelled or added.
- Self-study tasks with a planned duration, a deadline and the week's material they cover. Longer tasks can be split into parts.
- Fill a new week from weekly templates in one click, and bring unfinished tasks over from last week.
- Checks for each week: work planned on its deadline day, on the same day as the lecture, or over your maximum hours for that day.
- Drag tasks between days. Double-click an empty spot to add a task.
- Titles autocomplete from earlier tasks, copying their course, type, duration and deadline. Enter saves any dialog.
- Optional recap suggestions when the retention estimate says a week's material is fading.
- Log time spent and sleep per night. Lectures and exercise classes that end early can get their actual length for that week.

**Overview:** every task of the semester by course and week: done, open, overdue, or still to come from templates.

![Overview](docs/screenshots/overview.png)

**Insights**
- How you spent your time: this week, last week, the last 4 weeks, any single week, a custom range of weeks, or the whole semester so far.
- Actual time compared with your estimates, per course and task type.
- Whether sleeping on an exercise before doing it helps you.
- An estimate of how much of each week's material you still remember.

![Insights](docs/screenshots/insights.png)

**Setup**
- Several semesters, each with its own start date, length, courses, sessions, topics and templates.
- Other task categories (household, sport, …) that don't belong to any semester.
- Lectures and exercise classes stop showing after the semester's last week.
- Backup and restore as JSON.

## Install

You need macOS 12 or later and Apple's command line tools. `build.sh` offers to install the tools if they are missing.

```bash
git clone https://github.com/NilsLaube/uni-task-schedule.git
cd uni-task-schedule
bash build.sh
```

`build.sh` compiles the app and installs it as `~/Applications/Uni Task Schedule.app`, then opens it. Run it again after any change. Quit the app first so the new version launches. Your data is kept.

You can also open `index.html` directly in a browser. It then saves to that browser's local storage instead of a file.

## Your data

| | |
|---|---|
| Data file | `~/Library/Application Support/Uni Task Schedule/data.json` |
| Backups | One per day in `Backups/` next to it. The last 30 are kept. |
| In the app | Menu **Uni Task Schedule → Show Data in Finder** |

To move data from the browser or online version: in the old version, go to **Setup → Backup → Show and copy backup**. In the Mac app, paste it under **Setup → Backup** and click **Replace all data with pasted backup…** twice.

## Keyboard shortcuts

| Keys | Action |
|---|---|
| ⌘1 to ⌘4 | Week, Overview, Insights, Setup |
| ⌘[ and ⌘] | Previous and next week |
| ← and → | Previous and next week (in the week view) |
| ⌘T | This week |
| ⌘N | New task today |
| Enter | Save the open dialog |

## Project layout

| File | Contents |
|---|---|
| `index.html` | The complete app: markup, styles and script |
| `main.swift` | macOS window (WKWebView), file saving, daily backups, menus |
| `build.sh` | Builds, signs locally and installs the app |
| `Info.plist`, `icon-1024.png` | App bundle metadata and icon |
| `fonts/` | Inter and Inter Tight (SIL Open Font License, see `fonts/OFL.txt`) |
| `docs/screenshots/` | Screenshots made with demo data |

## License

[MIT](LICENSE). The bundled Inter fonts are under the SIL Open Font License (`fonts/OFL.txt`).
