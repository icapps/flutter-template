# Flutter Template

[![Test](https://github.com/icapps/flutter-template/actions/workflows/test.yml/badge.svg?branch=master)](https://github.com/icapps/flutter-template/actions/workflows/test.yml)
[![Coverage Status](https://coveralls.io/repos/github/icapps/flutter-template/badge.svg)](https://coveralls.io/github/icapps/flutter-template)
[![MIT license](https://img.shields.io/badge/License-MIT-blue.svg)](https://lbesson.mit-license.org/)

The starting point for a new Flutter project at icapps. It contains:

- dependency injection (injectable, get_it), view models (provider) and generated navigation
- networking (dio, retrofit), with [Niddler](https://github.com/icapps/niddler) to follow the calls in Android Studio
- a database (drift) and secure storage
- translations (icapps_translations), themes and a Widgetbook
- four flavors: dev, alpha, beta and production
- Firebase Analytics and Crashlytics, and Sentry
- unit, golden, accessibility and end-to-end tests
- CI on Jenkins

## Start a new project

1. Copy this template to a new repository, and commit it.
2. Install Flutter and the packages: `./tool/install_fvm.sh`
3. Run the setup: `./tool/setup/setup.sh`

   It asks for the names, the app id and the Jenkins details. Then it renames the project, removes the example code, creates the Android keystores, and removes itself. It also asks whether to keep the tests and whether to replace this README.
4. Fill in what the setup can't know:

   - [ ] **Firebase**: create a project with 8 apps, one per flavor for Android and iOS.
     - iOS: save each `GoogleService-Info.plist` as `ios/Configuration/GoogleService/GoogleService-Info-<flavor>.plist`. The build copies the right one.
     - Android: download `google-services.json` after adding the last app, so it holds all four. Save it as `android/app/google-services.json` and remove the one in `android/app/src/dev/`.
   - [ ] **iOS signing**: set `DEVELOPMENT_TEAM` in `ios/Configuration/Shared.xcconfig`, and add the provisioning profiles to `ios/provisioning/`. Their names are in `ios/Configuration/<flavor>.xcconfig`.
   - [ ] **Uploads**: fill in the configuration at the top of `fastlane/Fastfile`, and add the service accounts to 1Password.
   - [ ] **Sentry**: fill in the DSN per flavor.
   - [ ] **Translations**: set the `api_key` and `project_id` in `pubspec.yaml`, and the languages in Xcode.
   - [ ] **Icons**: replace `assets_launcher_icons/` and run `./tool/generate_icons.sh`.
   - [ ] **Jenkins**: create a job for each file in `jenkins/`, and enable Pipelines in Bitbucket. Fill in the placeholders between `{ }` if the setup left any.

## Run the app

The Flutter version is in `.fvmrc`. This installs it, together with the packages:

```sh
./tool/install_fvm.sh
```

| Flavor | Command |
|---|---|
| Dev | `fvm flutter run --flavor dev -t lib/main.dart` |
| Dev with dummy data | `fvm flutter run --flavor dev -t lib/main_dummy.dart` |
| Alpha | `fvm flutter run --flavor alpha -t lib/main_alpha.dart` |
| Beta | `fvm flutter run --flavor beta -t lib/main_beta.dart` |
| Production | `fvm flutter run --flavor prod -t lib/main_prod.dart` |

Add `--release` on a real device for the real performance. iOS simulators only run debug builds.

"No flavor provided" means that your run configuration has no flavor, see [this issue](https://github.com/icapps/flutter-template/issues/3).

## Generate code

| Command | Use it after |
|---|---|
| `./tool/build_runner_build.sh` | changing a model, web service, database table, injectable or route |
| `./tool/model_generator.sh` | changing `model_generator/config.yaml` |
| `./tool/translations.sh` | changing the translations. Set the `api_key` and `project_id` of your project under `icapps_translations` in `pubspec.yaml` first |
| `./tool/save_database_schema.sh` | raising the version of the database |
| `./tool/generate_icons.sh` | replacing the icons in `assets_launcher_icons/`. The background color is in `flutter_launcher_icons-<flavor>.yaml` |

## Check your code

```sh
./tool/format.sh
fvm flutter analyze
fvm flutter test
```

- **Goldens**: the images in the tests are made on macOS. Another system, or another major version of macOS, draws text slightly differently, so CI needs the same version. Update them with `fvm flutter test --update-goldens`, and look at the changed images before you commit them.
- **Coverage**: at least 80% of the changed lines must be tested. Screens and widgets don't count, because the goldens cover them. The list is in `coverage/test_coverage_filter.dart`.
- **Accessibility**: the screen tests check the size of tap targets, labels and contrast.
- **End-to-end tests**: see [maestro/README.md](maestro/README.md).

To check the coverage of your branch yourself:

```sh
fvm dart run coverage/test_coverage_create_helper.dart
fvm flutter test --coverage
fvm dart run coverage/test_coverage_filter.dart
./coverage/diff_coverage.sh origin/master
```

## CI

| File | What it does |
|---|---|
| `jenkins/pr/Jenkinsfile` | Checks every pull request: format, analyze, tests and coverage |
| `jenkins/build/Jenkinsfile` | Builds alpha, beta and production for Android and iOS |
| `jenkins/e2e/Jenkinsfile` | Runs the Maestro flows on an iOS simulator |
| `bitbucket-pipelines.yml` | Scans the packages for known vulnerabilities |

Jenkins runs the lanes of `fastlane/Fastfile`. Release builds are obfuscated. Jenkins keeps the symbols, and `./tool/deobfuscate.sh <stack trace> <symbols file>` makes a stack trace readable again.

The files in `jenkins/` are for new projects, with placeholders that the setup fills in. The template itself is tested by GitHub Actions, which also runs the setup with and without tests.

To run the template itself on Android, create the keystores first with `./tool/setup/android_keystore_generator.sh`. Don't commit the change it makes in `android/app/build.gradle`.

## Update the published Widgetbook

`./tool/deploy_widget_book.sh` builds it into `widgetbook/`. Commit the result.

## Questions?

For question contact William Verhaeghe
