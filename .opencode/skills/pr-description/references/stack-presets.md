# Stack Presets

Use these presets during the **Configure** branch to populate `.ai/config/pr-description.json`, adapt the Risk **L** guidance comment in the PR template, and recognize test files during **Draft**. Every preset extends the kit's universal risk list: authentication or authorisation, personal data, API or event contract, database schema or migration, payment, shared infrastructure or pipeline configuration, and added or upgraded dependencies.

## Mobile presets (primary)

### Flutter (`stack: "flutter"`)

- **Detection:** `pubspec.yaml` present.
- **Default `riskTriggers.L`:**
  - `lib/database/**` (local storage / schema / migrations)
  - `lib/navigator/**` (navigation, routes, deeplinks)
  - `pubspec.yaml` (dependencies)
  - `ios/**/Info.plist`, `android/**/AndroidManifest.xml` (permissions, universal links)
  - `lib/styles/**`, `lib/widget/**`, `lib/di/**`, `lib/webservice/**` (shared core)
  - `fastlane/**`, `android/app/build.gradle*`, `ios/Runner.xcodeproj/**` (flavors, signing, build)
- **Test file & symbol patterns:** `test/**/*_test.dart`, `integration_test/**/*_test.dart`; symbols `test(`, `testWidgets(`, `group(`.
- **E2E evidence tool:** Maestro (`maestro/`, `.maestro/`) or Flutter `integration_test/`.
- **Evidence rules:**
  - **S:** unit/widget test or screenshot per criterion
  - **M:** S + screen recording or Maestro flow of the main flow + key edge cases
  - **L:** M + tested on **both iOS and Android** (device/emulator + OS version) + ADR when a new dependency or architectural choice is introduced

### iOS (`stack: "ios"`)

- **Detection:** `*.xcodeproj`, `*.xcworkspace`, or `Package.swift` without `pubspec.yaml`.
- **Default `riskTriggers.L`:**
  - `**/Info.plist`, `**/*.entitlements`, `**/PrivacyInfo.xcprivacy` (permissions, capabilities, privacy manifest)
  - `Package.swift`, `Package.resolved`, `Podfile`, `Podfile.lock` (dependencies)
  - `**/*CoreData*/**`, `**/*.xcdatamodeld/**`, `**/Migrations/**`, `**/Database/**` (schema / persistence)
  - `**/Navigation/**`, `**/Router/**`, `**/DeepLink*/**` (navigation, universal links)
  - `**/Keychain/**`, `**/Auth/**`, `**/Networking/**`, `**/DesignSystem/**` (shared core)
  - `fastlane/**`, `**/*.xcconfig` (signing, schemes, build)
- **Test file & symbol patterns:** `*Tests/**/*.swift`, `*UITests/**/*.swift`; symbols `func test`, `@Test(`.
- **E2E evidence tool:** Maestro (`maestro/`, `.maestro/`) or `XCUITest`.
- **Evidence rules:**
  - **S:** XCTest / Swift Testing test or screenshot per criterion
  - **M:** S + screen recording or Maestro/XCUITest flow + key edge cases
  - **L:** M + tested on a physical iOS device and/or minimum + latest supported iOS version + ADR when an architectural choice is introduced

### Android (`stack: "android"`)

- **Detection:** `settings.gradle`, `settings.gradle.kts`, or `app/build.gradle*` without `pubspec.yaml`.
- **Default `riskTriggers.L`:**
  - `**/AndroidManifest.xml`, `**/network_security_config.xml` (permissions, deep links, security config)
  - `gradle/libs.versions.toml`, `**/build.gradle*` (dependencies, flavors, signing)
  - `**/database/**`, `**/room/**`, `**/migrations/**`, `**/schemas/**` (Room schema / migrations)
  - `**/navigation/**`, `**/deeplink/**` (navigation graph, App Links)
  - `**/di/**`, `**/network/**`, `**/auth/**`, `**/designsystem/**`, `**/core/**` (shared core)
  - `fastlane/**`, `**/proguard-rules.pro` (signing, R8/ProGuard, release)
- **Test file & symbol patterns:** `**/src/test/**/*Test.kt`, `**/src/androidTest/**/*Test.kt`; symbols `@Test`, `fun `.
- **E2E evidence tool:** Maestro (`maestro/`, `.maestro/`) or Compose UI / Espresso tests.
- **Evidence rules:**
  - **S:** JUnit/unit test or screenshot per criterion
  - **M:** S + screen recording or Maestro/Compose UI flow + key edge cases
  - **L:** M + tested on emulator/device across minimum + latest target Android API level + ADR when an architectural choice is introduced

## Extensible presets (Web & Backend)

### Web (`stack: "web"`)

- **Detection:** `package.json` with `react`, `next`, `vue`, `nuxt`, `angular`, or `vite` (and no mobile manifest).
- **Default `riskTriggers.L`:** `package.json`, lockfile, auth/session middleware, routing/guards, shared design-system components, API client layer, CI/deploy configs.
- **Test file & symbol patterns:** `**/*.test.{ts,tsx,js,jsx}`, `**/*.spec.{ts,tsx,js,jsx}`; symbols `test(`, `it(`, `describe(`.
- **E2E evidence tool:** Playwright (`playwright.config.*`, `e2e/`).
- **Evidence rules:**
  - **S:** unit/component test or screenshot per criterion
  - **M:** S + Playwright journey or recording + key edge cases
  - **L:** M + desktop and mobile viewports verified (via `visual-review` or recording) + ADR when an architectural choice is introduced

### Backend (`stack: "backend"`)

- **Detection:** API/service manifest (`package.json` with NestJS/Express/Fastify, `composer.json`, `pyproject.toml`, `go.mod`, `pom.xml`, etc.).
- **Default `riskTriggers.L`:** database migrations/schemas, auth/RBAC guards, OpenAPI/AsyncAPI specs, payment/billing modules, queue/event contracts, dependency manifests, Docker/K8s/CI configs.
- **Test file & symbol patterns:** stack test files (`*.spec.ts`, `*Test.php`, `test_*.py`, `*_test.go`).
- **E2E evidence tool:** API / contract / integration tests (via `e2e-test-generation`).
- **Evidence rules:**
  - **S:** unit or integration test per criterion
  - **M:** S + integration/contract test of the main endpoint/event + error & edge cases
  - **L:** M + migration/rollback verification + contract compatibility check + ADR when an architectural choice is introduced
