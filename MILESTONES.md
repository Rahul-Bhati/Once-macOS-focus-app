# MILESTONES — "Once"

Execution plan for the MVP. Each milestone is a self-contained, testable slice. You give the go-ahead, I build that milestone, you test it, we tick the box and move to the next. Order is dependency-driven — don't skip ahead.

Legend: ☐ todo · ◐ in progress · ☑ done & verified by you

---

## M0 — Project scaffold + menu-bar presence
**Build:** Create the Xcode project (`Once`, macOS 14+, App Sandbox ON), `OnceApp.swift` with `MenuBarExtra`, a placeholder popover. Folder structure from CLAUDE.md (`Core/`, `UI/`, `Services/`).
**You test:** `xcodebuild -scheme Once ... build` succeeds; run it → icon shows in menu bar; click → placeholder popover opens.
**Needs from you:** confirm App Sandbox ON is fine (it's the CLAUDE.md default — I'll proceed unless you say otherwise).
Status: ☑ done — menu-bar icon + popover verified. Target lowered to macOS 13 (your machine is Ventura).

## M1 — Single-task input + Start (popover + state machine)
**Build:** `MenuBarPopover` with one text field + Start button. `FocusSessionManager` (@Observable) state machine `idle → active`. `TaskStore` (in-memory for now). Active state shows task + Complete/Abandon.
**You test:** type a task, hit Start → popover shows "focusing"; Complete/Abandon return to idle. (No overlay yet.)
Status: ☑ done — verified.

## M2 — Focus session timer
**Build:** Timer logic in `FocusSessionManager`. Open-ended count-up, or pick 25/50/90 min count-down. Live time shown in popover.
**You test:** start open-ended → counts up; start with a duration → counts down and fires "completed" at zero.
Status: ☑ done — verified. (DEBUG builds expose a 10s option for fast count-down testing.)

## M3 — Focus overlay (single display)
**Build:** `OverlayWindowController` (AppKit `NSWindow`, high window level) + `OverlayView` (SwiftUI: task text, timer, Complete button). Shows only while `active`, on the main display.
**You test:** Start → full-screen overlay covers main screen with task + timer; Complete dismisses it.
Status: ☑ done — verified.

## M4 — Overlay multi-display + full-screen spaces
**Build:** One window per `NSScreen`; `collectionBehavior` = `.canJoinAllSpaces` + `.fullScreenAuxiliary`; observe `didChangeScreenParametersNotification` for monitor hotplug.
**You test:** with 2 monitors overlay covers both; overlay appears over a full-screen app (e.g. full-screen Safari).
Status: ☑ done — verified.

## M5 — Persistence (UserDefaults)
**Build:** `TaskStore` + `SettingsStore` persist last task, default duration, lifetime completion count.
**You test:** complete a session, quit + relaunch → last task and completion count survive.
Status: ☑ done — verified.

## M6 — Notification nudges + drift detection
**Build:** `NotificationService` (request `UNUserNotificationCenter` auth on first session). `ActivityMonitor` wraps `NSWorkspace.didActivateApplicationNotification` → fires a subtle "You're focusing on: X" nudge when you switch away during a session.
**You test:** start a session, switch to another app → get the drift nudge; first run prompts for notification permission.
Status: ☑ done — verified.

## M7 — Global hotkey
**Build:** Add the `KeyboardShortcuts` package (the one pre-approved dependency). Bind a default (⌥Space) to start/stop focus from anywhere.
**You test:** hotkey toggles a focus session even when the app isn't focused.
**Needs from you:** confirm before I add the SPM dependency.
Status: ☑ done — verified. (KeyboardShortcuts 2.0.1; default hotkey ⌥Space.)

## M8 — Onboarding + Settings + launch-at-login
**Build:** `OnboardingView` (first-run, permission asks), `SettingsView` (default duration, nudge on/off, launch-at-login toggle), `LoginItemService` via `SMAppService.mainApp`.
**You test:** fresh launch shows onboarding; settings persist; launch-at-login toggle adds/removes the login item.
Status: ☑ done — verified.

## M9 — App icon + notarized DMG
**Build:** app icon asset set; release build config; notarized DMG.
**You test:** DMG mounts, app installs and launches without Gatekeeper warnings.
**Needs from you:** an Apple Developer account + signing identity (notarization can't happen without it). We can do an unsigned local DMG first if you don't have one yet.
Status: ☑ done — DMG install verified end-to-end (mount → drag to /Applications → launch → stable). Ad-hoc signed, NOT notarized (no signing identity on this machine); Gatekeeper rejects a downloaded copy until right-click→Open. Notarization steps in RELEASE.md for when you have a Developer ID.

---

### Out of scope (Phase 2 — do not let these creep in)
Real app/website blocking, streaks/stats/charts, iCloud/iOS, calendar, ambient sounds, accounts/payments. Anything needing Network Extension / Accessibility / FamilyControls entitlements is flagged and deferred.
