# Tasks

## 1. Gradle basics (TODO 0.1)

- [x] 1.1 Add Gradle wrapper (`gradlew`, `gradlew.bat`, the files in `gradle/wrapper/`), pin a current stable Gradle.
- [x] 1.2 `settings.gradle.kts`: `pluginManagement` (`includeBuild("build-logic")`), `dependencyResolutionManagement` (google, mavenCentral; `FAIL_ON_PROJECT_REPOS`), `rootProject.name`, enable `TYPESAFE_PROJECT_ACCESSORS`.
- [x] 1.3 Root `build.gradle.kts` declaring plugins with `apply false`.
- [x] 1.4 `gradle.properties`: `org.gradle.jvmargs` (6 GB heap), `kotlin.daemon.jvmargs` (3 GB), `org.gradle.caching=true`, `org.gradle.configuration-cache=true`, `android.useAndroidX=true`, `android.nonTransitiveRClass=true`, `kotlin.code.style=official`.
- [x] 1.5 `.gitignore` for Android/Gradle/IDE files; `local.properties` excluded.

## 2. Version catalog `gradle/libs.versions.toml` (TODO 0.2)

- [x] 2.1 Versions/libraries: AGP, Kotlin, KSP, Compose BOM, Material 3, Activity Compose, Lifecycle (runtime/viewmodel compose), Navigation Compose, kotlinx.serialization, kotlinx.coroutines, Hilt (+ hilt-navigation-compose, hilt-work), Room (+ room-paging), Paging 3 (+ paging-compose), DataStore, WorkManager, Coil 3 (+ coil-network-okhttp), Telephoto `zoomable-image-coil`, ExifInterface, osmdroid, OkHttp, Tink, Browser (Custom Tabs).
  * Note: The browser library was dropped with D54: the login opens with a plain `ACTION_VIEW`.
- [x] 2.2 Test libraries: JUnit 4, MockK, Turbine, kotlinx-coroutines-test, Robolectric, androidx.test (core, ext-junit, runner), room-testing, work-testing, MockWebServer, compose-ui-test-junit4, compose-ui-test-manifest.
- [x] 2.3 Plugin aliases: android-application, android-library, kotlin-android, kotlin-serialization, compose-compiler, ksp, hilt, room, detekt, ktlint, baselineprofile.
  * Note: Done; `kotlin-android` is not needed with AGP 9 built-in Kotlin, and `baselineprofile` is declared for Phase 10.

## 3. Convention plugins in `build-logic/convention` (TODO 0.3)

- [x] 3.1 `build-logic/settings.gradle.kts` reusing the version catalog.
- [x] 3.2 `AndroidApplicationConventionPlugin` (`nextgallery.android.application`): minSdk/compileSdk/targetSdk 37 (Android 17), JVM toolchain 21.
- [x] 3.3 `AndroidLibraryConventionPlugin` (`nextgallery.android.library`).
- [x] 3.4 `AndroidComposeConventionPlugin` (`nextgallery.android.compose`): Compose compiler plugin, BOM, tooling.
  * Note: Plugin id is `nextgallery.android.compose`.
- [x] 3.5 `AndroidHiltConventionPlugin` (`nextgallery.android.hilt`): Hilt + KSP.
- [x] 3.6 `AndroidRoomConventionPlugin` (`nextgallery.android.room`): Room plugin, KSP, `schemaDirectory("$projectDir/schemas")`.
- [x] 3.7 `AndroidFeatureConventionPlugin` (`nextgallery.android.feature`): library + compose + hilt + deps on `:core:ui`, `:core:model`, `:core:common`, `:core:data`.
- [x] 3.8 `JvmLibraryConventionPlugin` (`nextgallery.jvm.library`) for the pure Kotlin/JVM modules (`:core:model`, `:core:common`, `:core:data`, `:core:nextcloud`): `kotlin("jvm")`, toolchain 21, `javax.inject`, JVM test libraries.
- [x] 3.9 `AndroidTestConventionPlugin` / shared test config: add the standard test libraries, `testOptions.unitTests.isIncludeAndroidResources = true` for Robolectric 4.17+ (first release with SDK 37), Robolectric `--add-opens` JVM flags in `unitTests.all { jvmArgs(...) }`, `testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"` for on-device tests (ARCHITECTURE.adoc §13.1). Placeholder Robolectric test and placeholder instrumented test both pass (`test` on CI, `connectedDebugAndroidTest` locally on an API 37 emulator or the Pixel 10a).
  * Note: Robolectric check: `NextGalleryThemeTest` (`:core:ui`) passes on SDK 37. Instrumented check: `MainActivityTest` (`:app`) passes on the Pixel 10a.
- [x] 3.10 `DetektConventionPlugin` and `KtlintConventionPlugin` applied to every module.

## 4. Module skeletons (TODO 0.4)

Each with `build.gradle.kts`, namespace `net.drehtuer.nextgallery.<module>` (D26), application ID `net.drehtuer.nextgallery`, empty `src/main`, a placeholder test so the test task runs.

Note: Instead of placeholder tests, `failOnNoDiscoveredTests` is disabled so empty modules pass.

- [x] 4.1 `:app` (`MainActivity`, `NextGalleryApplication` with `@HiltAndroidApp`, empty Compose `NextGalleryTheme` call).
- [x] 4.2 JVM: `:core:model`, `:core:common`, `:core:data`, `:core:nextcloud`.
- [x] 4.3 Android: `:core:database`, `:core:media`, `:core:platform`, `:core:ui`.
- [x] 4.4 `:feature:folders`, `:feature:timeline`, `:feature:map`, `:feature:viewer`, `:feature:editor`, `:feature:remote`, `:feature:settings`.
- [x] 4.5 Add a module-graph check (e.g. a Gradle task or detekt rule) that fails if a feature module depends on another feature module.
  * Note: `AndroidFeatureConventionPlugin` throws on a feature → feature module dependency; rule unit-tested in `FeatureDependencyRuleTest` and verified manually.
- [x] 4.6 `./gradlew assembleDebug` succeeds and installs an empty-screen app.
  * Note: Builds in the devcontainer and installs on the Pixel 10a.

## 5. Static analysis (TODO 0.5)

- [x] 5.1 `.editorconfig` with ktlint rules (`ktlint_code_style = android_studio`, Compose function naming allowed).
- [x] 5.2 `config/detekt/detekt.yml` (baseline from defaults, Compose rule set if used), `detekt-baseline.xml` empty.
  * Note: detekt 2.0 alpha (see D18); no Compose rule set yet.
- [x] 5.3 Android Lint config `lint.xml`, `warningsAsErrors` for new code; `abortOnError = true`.
  * Note: `config/lint/lint.xml`, `warningsAsErrors` for all code.

## 6. Platform behaviour review (TODO 0.5a)

- [x] 6.1 Go through the Android 15–17 behaviour changes for apps targeting SDK 37 (edge-to-edge, predictive back, package visibility for the Nextcloud app hand-off, media permission changes) and record anything that changes the plan in DESIGN_DECISIONS.adoc.
  * Note: Recorded as D39 (local network permission) and D40; follow-up tasks added to Phases 7, 8 and 10.

## 7. CI `.github/workflows/ci.yml` (TODO 0.6)

- [x] 7.1 Trigger on push and pull_request; JDK 21 (Temurin); `gradle/actions/setup-gradle` for caching.
  * Note: Builds inside the devcontainer image via `devcontainers/ci` (D38), so no separate JDK or Gradle cache setup; triggers on every branch push (incl. merges into `main`) and on pull requests; a newer push cancels the running job for the same branch/PR.
- [x] 7.2 Jobs/steps: `ktlintCheck`, `detekt`, `lint`, `test` (JVM modules + Android local unit tests incl. Robolectric), `assembleDebug`. No emulator job; instrumented tests run locally.
  * Note: Also compiles the instrumented tests (`assembleDebugAndroidTest`) and runs the build-logic tests.
- [x] 7.3 Upload test and lint reports as artifacts on failure.
- [x] 7.4 Gradle wrapper validation action.

## 8. Repo hygiene (TODO 0.7)

- [x] 8.1 `LICENSE` with the full GNU GPL v3 text (D27); license header note in README. Check every dependency in the version catalog is GPL-3.0-compatible.
  * Note: All runtime dependencies are Apache-2.0 or similarly permissive and GPL-3.0-compatible; JUnit 4 (EPL-1.0) is test-only and not distributed.
- [x] 8.2 `CONTRIBUTING.md` section or README note on running `./gradlew ktlintFormat detekt testDebugUnitTest`.
  * Note: README "Building" section, which gives the full command.
- [x] 8.3 PR template with checklist "tests added for every new function", "docs updated".

## 9. Update docs (TODO 0.8)

- [x] 9.1 ARCHITECTURE.adoc module list and README "Building" section match the actual build.

## Definition of done

CI is green on an empty multi-module project; all 16 modules exist; the four JVM modules build without the Android plugin; lint/detekt/ktlint run on every module; a feature→feature dependency fails the build.
