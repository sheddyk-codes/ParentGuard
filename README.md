# ParentGuard — Flutter frontend (prototype)

The parent app and the child companion app for the ParentGuard proposal,
built in Flutter/Dart with **mock data**. No backend is connected yet.

## Run it

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
# 1. From this folder, generate the platform folders (android/, web/).
#    Existing files such as lib/ and pubspec.yaml are kept.
flutter create --platforms=android,web .

# 2. Get packages
flutter pub get

# 3. Run
flutter run -d chrome        # no emulator needed, good for lower-spec PCs
flutter run                  # a real Android phone with USB debugging, or an emulator

# 4. Test
flutter test
```

> Tip for lower-spec machines: `flutter run -d chrome` is the lightest way to
> work on the UI. Use a real phone over USB for anything Android-specific.

## Try the whole flow on one device

The launcher screen has three entry points:

1. **Parent app** → sign in (pre-filled) → dashboard, limits, invite, settings.
2. **Child app — first-time setup** → enter the pairing code → read how
   supervision works → child home. (Use *Demo: fill in the current code*.)
3. **Child app — already paired** → straight to the child home.

Screen-share demo: in the parent app tap **Request screen share**, press the
swap icon (top right) to switch to the child app, **Approve** it, then swap
back to watch the live indicator. Both sides can end the session.

## Screens built

| Parent | Child |
| --- | --- |
| Sign in / create account (with guardian confirmation) | Welcome and pairing code |
| Dashboard: device status, screen time, location, weekly chart | Supervision explanation + permissions overview |
| Limits and bedtime schedule | Home: "Supervision is active", today's limits, family rules |
| Invite a device (single-use, 10-minute code) | Location choice (child controls it) |
| Screen-share request: waiting / live / declined / ended | Screen-share approve or decline + live indicator |
| Settings: consent history, privacy notes, delete account | "What can my parent see?" and contact parent |

Not built yet (from the proposal's screen list): safety alerts, full usage
report, website safety, help centre.

## Folder map

```
lib/
  main.dart                  app entry
  theme/app_theme.dart       all colours + Material 3 theme (blue/teal)
  state/demo_state.dart      mock "cloud" shared by parent and child screens
  widgets/common.dart        shared cards, buttons, banners, formatters
  screens/launcher_screen.dart
  parent/                    parent screens
  child/                     child screens
test/widget_test.dart        pairing, consent flow and limit logic tests
```

## Handing over to the rest of the team

- **Backend (Member 2):** `DemoState` is the stand-in for Firestore. Map it
  like this, then replace `demo.xyz` calls with streams or a repository:
  `pairingCode` → `pairingCodes`, `limits` / bedtime → `rules`,
  `limits[].usedMin` → `usageSummaries`, `locationShared` → `locationShares`,
  `shareStatus` → `screenShareSessions`, `consentLog` → audit trail.
- **Android (Member 3):** the child's approve dialog in
  `child/child_home_screen.dart` (`_approve`) is where the real
  MediaProjection permission prompt goes. The permission switches in
  `child/child_intro_screen.dart` are placeholders for usage access,
  location and notifications.
- **Security (Member 5):** hiding a button is never access control. Every
  parent action must be authorised on the server.

## Design rules baked in (from the proposal)

- The child always sees that supervision is active, and every rule.
- Screen sharing needs the child's approval, shows a visible indicator, can
  be stopped by either side, and is never recorded by default.
- No camera, microphone or private-message features, and the app says plainly
  when a device cannot enforce something.
