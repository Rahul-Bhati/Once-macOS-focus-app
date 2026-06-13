# PRD — "Once" (working name: `Focus.app`)

> A native macOS menu-bar app that enforces **single-tasking**. You declare ONE task, the screen clears of distraction, and it stays that way until you mark it done.

---

## 1. What we're building

A tiny, opinionated Mac utility with one job: get you to do **one thing at a time**.

The user flow is deliberately minimal:

1. Click the menu-bar icon (or hit a global hotkey).
2. Type the single task you're committing to right now.
3. Hit **Start**.
4. A focus overlay takes over the screen — your task front and center, everything else dimmed/hidden, notifications suppressed.
5. You work. When done, you mark it complete. The overlay lifts.

That's the entire core loop. No projects, no boards, no tags, no AI chat. The constraint *is* the feature.

---

## 2. Problem statement

Knowledge workers on Mac live in a state of permanent partial attention: 30 browser tabs, Slack pinging, Notification Center stacking up, three half-finished tasks. The cost isn't laziness — it's **context-switching tax**. Every switch reloads working memory and bleeds 10–20 minutes of real focus.

Existing tools don't solve the core problem:

- **Pomodoro timers** track time but don't remove the distraction or enforce one task.
- **Website blockers** (Freedom, Cold Turkey) block *sites* but let you keep 12 tabs and 4 apps open — you just doom-scroll a different app.
- **To-do apps** (Things, Todoist) help you *list* work but actively encourage juggling many items.

None of them force the single constraint that actually drives deep work: **one task, nothing else, until it's done.**

---

## 3. Why this is worth building

- **Audience pays.** Mac users skew founders, devs, designers, consultants, writers — people on the machine 8–12 hrs/day who already pay for tools that protect their attention.
- **Narrow = fast + marketable.** A one-job utility is buildable in days and explainable in one sentence, which makes it shareable.
- **Low competition in native Mac utilities.** Most indie AI builders chase crowded web SaaS / Chrome extensions. Native Mac is comparatively underbuilt.
- **AI collapses build cost.** Claude Code writing Swift makes a polished native app a weekend project instead of a month.

Honest caveat: the moat is thin (the concept is copyable), so the real game is **distribution + craft**, not the idea. Build accordingly.

---

## 4. Who it's for

Primary: solo knowledge workers on macOS who *already know* they have a focus problem and have tried other tools. Founders, indie devs, designers, writers, consultants, students in heavy study mode.

Not for: teams (no collaboration), people wanting analytics dashboards, anyone wanting a full task manager.

---

## 5. User stories / examples

- *As a developer*, I want to commit to "ship the auth bug fix" and have Slack + Twitter visually gone, so I stop checking them mid-debug.
- *As a writer*, I want a clean overlay showing only my task and a timer, so the blank-page anxiety has nowhere to hide.
- *As a founder*, I want a global hotkey (`⌥Space`) to drop into focus in under 2 seconds, before the urge to "just check email" wins.
- *As a consultant*, I want the app to gently nudge me when I switch away from my focus task, so I notice the drift.

---

## 6. Core MVP scope (the 2-day build)

**In scope:**

1. **Menu-bar presence** — `NSStatusItem`, click to open a small popover.
2. **Single-task input** — one text field; no lists.
3. **Focus session** — Start / Complete / Abandon states.
4. **Focus overlay** — full-screen `NSWindow` at high window level showing the task + optional timer, dimming/covering the rest of the desktop. Covers all displays.
5. **Optional timer** — open-ended or a set duration (e.g. 25 / 50 / 90 min). Just a count-up or count-down; no rigid Pomodoro.
6. **Notification suppression during a session** — request the system not to interrupt (see Tech §7 for the honest limits here).
7. **Drift nudge (lightweight)** — if the user switches to another app, show a subtle "You're focusing on: X" reminder. (Detection via `NSWorkspace.didActivateApplicationNotification` — no special entitlement needed.)
8. **Persistence** — last task, session length pref, completion count. `UserDefaults` (or `SwiftData` if time allows).
9. **Global hotkey** — start/stop focus from anywhere.
10. **Basic onboarding + settings** — permissions ask, default session length, launch-at-login.

**Explicitly OUT of scope for MVP (do not let scope creep eat the 2 days):**

- Real app/website *blocking* (entitlement-heavy — Phase 2).
- Streaks, stats, charts.
- iCloud sync / iOS companion.
- Calendar integration.
- Sounds / ambient audio.
- Accounts / login / payments (add Setapp or Paddle *after* the app works).

---

## 7. Tech & tools

**Language / UI**
- Swift 5.9+, **SwiftUI-first**, drop to **AppKit** where SwiftUI can't (menu-bar item, overlay window levels, app activation observers).
- Min target: macOS 14 (Sonoma). Reasonable install base, modern APIs.

**Key system pieces**
- `NSStatusItem` + `NSPopover` (or `MenuBarExtra` in SwiftUI) for the menu bar.
- `NSWindow` with `.level = .screenSaver` (or `.popUpMenu`), `collectionBehavior` set to appear over full-screen spaces, one window per `NSScreen` for multi-monitor.
- `NSWorkspace.shared.notificationCenter` → `didActivateApplicationNotification` for drift detection.
- `UserNotifications` for the app's own nudges.
- Launch at login: `SMAppService` (macOS 13+).
- Global hotkey: [`KeyboardShortcuts`](https://github.com/sindresorhus/KeyboardShortcuts) by Sindre Sorhus (well-maintained, sandbox-safe).
- Persistence: `UserDefaults` for MVP (swap to `SwiftData` in Phase 2 when stats arrive).

**Honest note on "blocking" / Do Not Disturb:**
There is **no public API** to programmatically toggle macOS Focus / Do Not Disturb. Real app or website blocking requires one of: Accessibility permissions + window hacks, a `NEFilterDataProvider` Network Extension (special entitlement), or the Screen Time `FamilyControls` API (requires an Apple-granted entitlement + review). All are Phase 2. The MVP's "blocking" is **visual** (the overlay) + **the app's own notification suppression** + **drift nudges**. Set this expectation in your own head before you start so you don't burn day 2 fighting entitlements.

**Build / tooling**
- Xcode 16, Claude Code desktop driving the Swift edits.
- Distribution MVP: notarized DMG (direct download) and/or **Setapp** submission for built-in paying audience + billing/licensing/tax handled for you.

---

## 8. Success metrics (first 30 days post-launch)

- Activation: % of installs that complete ≥1 focus session.
- Retention: % running ≥1 session on day 7.
- The one vanity metric worth watching: total focus sessions completed (your marketing number).

---

## 9. Phase 2 — features, ordered by genuine Mac-user need

See chat for the reasoning behind the ranking. Summary:

1. **Real app + website blocking** — the #1 expectation users have; the MVP's visual-only approach is the weakest link.
2. **Global hotkey + Shortcuts/Automation hooks** — speed of entry determines whether focus actually starts.
3. **Focus stats + streaks** — retention and the share-worthy "you focused X hours" moment.
4. **Scheduled focus blocks + Calendar integration** — auto-start focus for booked deep-work time.
5. **Custom timers / Pomodoro mode** — for users who want structure, opt-in only.
6. **Ambient sounds** — low effort, surprisingly sticky.
7. **Multi-monitor polish + per-app allow-list** — let one tool (e.g. the IDE) stay visible during a session.
8. **iCloud sync + iOS companion** — phone is the biggest distraction; blocking it closes the loop.
9. **Break reminders / posture nudges** — health angle, broadens appeal.
