Uni Task Schedule – offline Mac app
===================================

Install (one time):
  1. Open Terminal (Spotlight: Cmd+Space, type "Terminal").
  2. Run:   bash ~/Projects/"Uni Task Schedule"/build.sh
     (the source folder lives in ~/Projects/Uni Task Schedule)
  3. If macOS asks to install "command line developer tools", click Install,
     wait until it finishes, then run the command from step 2 again.

The app is installed as  ~/Applications/Uni Task Schedule.app  and opens by itself.
Find it later with Spotlight or in Launchpad. Right-click its Dock icon,
Options, Keep in Dock to keep it there.

Your data
  Saved only on this Mac, no internet needed:
    ~/Library/Application Support/Uni Task Schedule/data.json
  One backup per day (last 30) in the "Backups" folder next to it.
  Menu: Uni Task Schedule > Show Data in Finder.

Move your existing data over (one time)
  1. In the online version: Setup > Backup > "Show and copy backup".
  2. In the Mac app: Setup > Backup, paste into the box,
     click "Replace all data with pasted backup…" twice.

Updating
  Edit index.html (and fonts/ if needed) in this folder and run build.sh again.
  Your data is kept.

Keyboard
  Cmd+1..4  Week / Overview / Insights / Setup
  Cmd+[ / Cmd+]  previous / next week     Cmd+T  this week
  Cmd+N  new task today
