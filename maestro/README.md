# End-to-end tests

These flows drive a dev build of the app with [Maestro](https://docs.maestro.dev). They need no test account, because the login accepts any text.

## Run them

You need Maestro, and a booted simulator or emulator with the device language set to English. Run everything from the root of the project.

iOS offers to save the password after a login, in a dialog that Maestro can't see. Turn that off once per simulator with `maestro/disable_password_saving.sh <udid>`.

```sh
# iOS
fvm flutter build ios --simulator --debug --flavor dev -t lib/main.dart
xcrun simctl install <udid> build/ios/iphonesimulator/Runner.app
maestro --device <udid> test maestro -e APP_ID=com.icapps.fluttertemplate.dev

# Android
fvm flutter build apk --debug --flavor dev -t lib/main.dart
adb -s <serial> install -r build/app/outputs/flutter-apk/app-dev-debug.apk
maestro --device <serial> test maestro -e APP_ID=com.icapps.fluttertemplate.debug
```

- One flow: replace `maestro` by the path of the flow.
- Only the most important flows: add `--include-tags smoke`.
- The screenshots and logs are in `maestro/output/tests/`.

`jenkins/e2e/Jenkinsfile` runs the flows on an iOS simulator. It uses the scripts of the `maestro_tools` repository.

## Add a flow

- Put it in `flows/<feature>/<name>_flow.yaml`: one with the normal use, and one with the edge cases.
- Close the keyboard with `subflows/common/hide_keyboard.yaml`. `hideKeyboard` fails when it is already closed.
- Start with a subflow from `subflows/launch/` or with `subflows/auth/ensure_authenticated_home.yaml`. Both clear the app, so a flow never depends on another flow.
- Find elements by the text on the screen, from `assets/locale/en.json`. Add an identifier only when text can't work.
- Wait for something on the screen with `extendedWaitUntil`, never for a fixed time.
- End every subflow with a check of the screen it leads to.
- Once the project has a backend, pass a real account with `-e EMAIL=... -e PASSWORD=...`. Never commit it.
