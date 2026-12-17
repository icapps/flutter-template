---
type: pr-description
title: "OSS-381: Client-side Sentry event filtering"
status: active
summary: Rule-based client-side Sentry beforeSend event filter wired into all four flavor entrypoints with per-flavor minimum levels.
tags: [sentry, observability, flutter, pr-description]
created: 2026-12-17
updated: 2026-12-17
source: pr-description
ticket: OSS-381
---

<!--
Compact PR template (icapps SDLC — Flutter mobile preset)
1. Pick your risk size first (section 1). It decides how much evidence you provide.
2. Replace every TODO. Not applicable? Write "n/a — <short reason>".
3. Do not remove these comment blocks; they are invisible in the rendered PR.
-->

## 1. Risk: L

<!--
L: at least one of
   - auth, sessions, secure storage or tokens
   - payments or personal data
   - API or event contract
   - database schema or migration (lib/database)
   - navigation, routes or deeplinks (lib/navigator)
   - new or upgraded dependency in pubspec, or new permission (Info.plist, AndroidManifest)
   - shared core: lib/styles, lib/widget, lib/di, lib/webservice
   - flavors, signing, CI/pipeline or fastlane
M: new behaviour or a new flow inside one feature, or platform-specific behaviour
S: copy, styling, internal refactor with existing tests, small bugfix with a regression test
The reviewer may raise the size, never lower it.
-->

**Why this size?** Matches **L** criteria: registers `SentryEventFilter` in shared core (`lib/di/injectable.config.dart`), wires `beforeSend` into all four flavor entrypoints (`lib/main*.dart`), and modifies `lib/navigator/main_navigator.navigator.dart`.

<!-- Author notes preserved from earlier draft:
The Sentry filter is wired into all four flavor entrypoints (`main`, `main_alpha`, `main_beta`, `main_prod`). The `SentryEventFilter` is registered in `lib/di`, and it decides which events reach Sentry in production.
Therefore specific filter events are created. So we can determine if a background or foreground event is triggered. If an event matches one of the rules we can drop it so it doesn't reach Sentry.
-->

**Where should the reviewer look, and what am I unsure about?**

Most important files are in `lib/util/sentry/`.
This was tested in Blue-bike and was shown successful.

<!-- hint: focus on the per-flavor wiring in lib/main*.dart (prod has no minimumLevelToKeep, so a broad drop rule drops fatal crashes too). This branch also includes unrelated changes: PR template/hook/skill setup, 8 regenerated *.mocks.dart files, lib/navigator/main_navigator.navigator.dart reorder, and .gitignore EOL — consider splitting the tooling PR from OSS-381. -->

## 2. What changed and why

**Jira:** OSS-381 — https://github.com/icapps/flutter-template/issues/381

**ADR (L, or new dependency / architecture choice):** [.ai/artifacts/decisions/0001-sentry-event-filtering.md](../../decisions/0001-sentry-event-filtering.md)

Sentry is cluttered with a lot of events that we do not need. Therefore we created a filter.

## 3. Evidence: Flow / Proof of Delivery

<!--
One row per acceptance criterion from the ticket. "Evidence" is a link, test name, or artifact path — not a claim.
Minimum evidence per size:
  S: a test or screenshot per criterion
  M: S + a screen recording or Maestro flow of the main flow + the key edge cases
  L: M + tested on both iOS and Android (device/emulator + OS version) + ADR when a design choice was made
-->

| Acceptance criterion | Evidence (test / screenshot / recording / Maestro) | Covered? |
|---|---|---|
| Filter noisy Sentry events via `beforeSend` rule engine (general & background lifecycle rules) | `test/util/sentry/sentry_event_filter_test.dart`, `combined_sentry_event_filter_test.dart`, `background_sentry_event_filter_test.dart`, `general_sentry_event_filter_test.dart`, `test/util/lifecycle/lifecycle_util_test.dart` | Yes |
| Drop matched events in `prod` flavor before sending to Sentry (`debug_test_exception` rule) | `test/util/sentry/general_sentry_event_filter_test.dart` (`debug_test_exception rule`), `sentry_event_filter_test.dart` (`SentryEventFilter minimumLevelToKeep`), plus runtime log below (`Skipping event due to filter rule: debug_test_exception`) | Yes |

**Runtime log (`prod` flavor — force crash dropped by `debug_test_exception`):**

```text
flutter: Using environment: prod
flutter:  11:09:43.033 🐛 Starting transaction: Splash Complete
flutter:  11:09:43.584 🐛 Finishing transaction: Splash Complete
flutter:  11:09:51.008 ⛔ Uncaught platform error
flutter: 11:09:51.008 Bad state: This is a test exception
flutter: 11:09:51.008 #0   DebugViewModel.onForceCrashTapped (package:flutter_template/viewmodel/debug/debug_viewmodel.dart:57:5)
...
flutter:  11:09:51.098 🐛 Skipping event due to filter rule: debug_test_exception
```

**Edge cases tested (M and L):** Tested scenario with and without the filter.

**Tested on (M and L):** Simulator: iOS 26.2 — iPhone 18 Pro (Android not yet verified).

**Does anything deviate from the ticket?** No

<!-- Ready for review when every field is filled in. Validated by local hook and CI. -->
