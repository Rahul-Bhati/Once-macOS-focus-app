# CLAUDE.md

Project context for Claude Code. Read this before making changes. Keep it updated as the app evolves.

---

## Project: "Once" (macOS focus app)

A native macOS menu-bar utility that enforces **single-tasking**. The user commits to ONE task, a full-screen overlay clears distraction, and it stays until the task is marked done. The constraint is the product — resist adding features that let users juggle multiple tasks.

Full product spec lives in `PRD.md`. This file is about *how to build it*.

---

## Non-negotiables (read first)

- **Native only.** Swift + SwiftUI + AppKit. No Electron, no web views, no cross-platform frameworks.
- **One task at a time.** Any feature that introduces lists, multiple active tasks, or project hierarchy is out of scope unless explicitly requested.
- **Don't add dependencies without asking.** The only pre-approved third-party package is `KeyboardShortcuts` (Sindre Sorhus) for the global hotkey. Anything else: propose it first, explain why, prefer a system API.
- **No backend, no accounts, no network calls** in the MVP. Everything is local.
- **Ask before touching entitlements / sandbox / Info.plist capabilities.** These have non-obvious App Store / notarization consequences.

---

## Architecture

SwiftUI app, MVVM-lite. Single source of truth for session state in an observable manager that views subscribe to.

```
OnceApp.swift            // @main, MenuBarExtra, app lifecycle
Core/
  FocusSessionManager    // @Observable. Owns session state machine: idle → active → completed/abandoned. Timer logic lives here.
  TaskStore              // current/last task, completion count. Persists via UserDefaults (MVP).
  SettingsStore          // default duration, launch-at-login, nudge on/off.
  ActivityMonitor        // wraps NSWorkspace app-activation notifications → emits "user drifted" events.
UI/
  MenuBarPopover         // the small popover: task field + Start button + state.
  OverlayWindowController // AppKit NSWindow management; one window per NSScreen; high window level.
  OverlayView            // SwiftUI content shown inside the overlay (task text, timer, Complete button).
  OnboardingView
  SettingsView
Services/
  NotificationService    // app's own UNUserNotificationCenter nudges.
  LoginItemService       // SMAppService launch-at-login.
```

### Session state machine
`idle → active → (completed | abandoned) → idle`
- `active` is the only state where the overlay shows and nudges fire.
- Completing increments the lifetime session counter (the marketing/vanity metric).

---

## Conventions

- SwiftUI-first; reach for AppKit only for: the status item / menu bar, the overlay `NSWindow` (SwiftUI can't set window levels properly), and `NSWorkspace` observers.
- **Deployment target is macOS 13.0** (dev machine runs Ventura 13.7), not 14. Because of this, use `ObservableObject` + `@Published`, NOT the `@Observable` macro (macOS 14+). Revisit if the target moves to 14.
- **No force unwraps** (`!`) in non-test code. No `try!`. Handle the optional or fail loudly with a logged error.
- Prefer `async/await` over completion handlers.
- Keep view bodies small; push logic into the managers.
- Comments explain *why*, not *what*. Don't narrate obvious code.
- File-per-type. Keep files under ~200 lines; split when they grow.

---

## Build & run

- Open in Xcode 16. Scheme: `Once`. Target: macOS 14+.
- Command-line build/check: `xcodebuild -scheme Once -destination 'platform=macOS' build`
- After changes, build before declaring done. If the build fails, fix it before moving on — don't leave it broken.

---

## Permissions / entitlements (MVP)

- **Notifications** — request `UNUserNotificationCenter` authorization on first session, used only for the app's own nudges.
- **Launch at login** — `SMAppService.mainApp`.
- Overlay and app-activation monitoring need **no special entitlement** in the MVP.
- App Sandbox: keep ON for Setapp/App Store viability. Verify the overlay window levels and `NSWorkspace` observers still work under sandbox (they should).
- **Do NOT** add Network Extension, Accessibility, or FamilyControls/Screen Time entitlements — those are Phase 2 (real blocking) and require Apple approval. Flag it if a task seems to need them.

---

## Known constraints (so you don't waste time)

- No public API to toggle system Focus / Do Not Disturb. The MVP suppresses distraction **visually** (overlay) and via **its own** notification nudges + drift detection. Don't attempt to programmatically enable system DND.
- Overlay must appear over full-screen apps and on every display: set `NSWindow.collectionBehavior` to include `.canJoinAllSpaces` and `.fullScreenAuxiliary`, create one window per `NSScreen`, observe `NSApplication.didChangeScreenParametersNotification` for monitor changes.

---

## Current status

- [x] Menu-bar item + popover
- [x] Single-task input + Start
- [x] Focus session state machine + timer
- [x] Overlay window (single display)
- [x] Overlay multi-display
- [x] Notification suppression / nudges
- [x] Drift detection
- [x] Persistence (UserDefaults)
- [x] Global hotkey
- [x] Onboarding + settings + launch-at-login
- [x] App icon + DMG (ad-hoc signed; notarization pending a Developer ID — see RELEASE.md)

Update the checkboxes as you go.
