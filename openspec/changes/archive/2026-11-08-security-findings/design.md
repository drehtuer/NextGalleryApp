# Design: Security findings (D62)

## Context

Dependabot, CodeQL, the dependency review and OpenSSF Scorecard were added for the release build (TODO 10.4); D59 and D60 describe them as they stand today, after this change. Their first reports concerned the build rather than the app: AGP, lint and ktlint bring libraries with known advisories even in their newest releases, and those only run at build time on the project's own sources. The fixes therefore stay in build-logic, the workflows and the build image, and the APK does not change.

## Decisions

### D59: Dependency updates

**Gap:** Not specified

**Decision:** Dependabot alerts and security updates are on. Version updates come from Renovate (`renovate.json5`, the hosted Renovate app), early on Mondays (Europe/Berlin), for Gradle (version catalog, build-logic, wrapper), the GitHub Actions, the npm packages of the documentation site (D58) and the digest of the build image (D38), whose places in the devcontainer and the workflows move in one pull request; Renovate replaced Dependabot's version updates because it also rewrites the Gradle wrapper files, groups across managers and keeps a dependency dashboard issue. Minor and patch updates are grouped into one pull request per ecosystem; major updates come one by one, as they usually need code changes. The JDK and the Android SDK packages come with the build image and are chosen in BuildContainers. `.github/workflows/claude-review.yml` is left out, because ansible-github writes it. Gradle dependencies reach the dependency graph through `gradle/actions/dependency-submission`, as GitHub cannot read them from the build files.

### D60: Security scanning

**Gap:** Not specified

**Decision:** `.github/workflows/security.yml` runs CodeQL (`security-and-quality` queries) on the Kotlin code and on the workflows for pushes to `main`, pull requests and weekly. The Kotlin build for CodeQL runs in the build image like every other build (D38); it uses `assembleDebug` without the build cache, configuration cache and Kotlin daemon, so every file is compiled. Pull requests also get a dependency review that fails on vulnerabilities of moderate severity or higher and on licences GPL-3.0 cannot take (D27). Only dependencies that ship in the app count for it: the submitted graph scopes the `releaseRuntimeClasspath` of the Android modules and the `runtimeClasspath` of the JVM modules as `runtime` (not `:benchmark` or build-logic), and everything else (AGP, lint, detekt, test libraries) as `development`. Dependabot still alerts on development dependencies, but they do not block a pull request: AGP brings libraries with known advisories (for example Bouncy Castle 1.80.2), even in its newest release, and they only run at build time on our own sources; D62 raises them. All actions, GitHub's own included, are pinned to a commit SHA with the version as a comment, and the build image to a digest, as CodeQL and Scorecard ask; Renovate updates both (D59). `.github/workflows/scorecard.yml` runs OpenSSF Scorecard and publishes its results for the README badge. Code scanning uses this workflow (advanced setup); GitHub's default setup must stay off, or the uploads conflict. Vulnerabilities are reported through GitHub's private vulnerability reporting (SECURITY.md). Secret scanning with push protection is on.

### D62: Vulnerable build dependencies and code scanning findings

**Gap:** Not specified

**Decision:** The build tools pull in libraries with known vulnerabilities (Bouncy Castle, Guava, jose4j, jdom2, commons-lang3, httpclient, Wire, Logback), and `kotlin-dsl` compiles build-logic with the Kotlin embedded in Gradle (2.4.10, GHSA-r937-wjx7-w2jp). None of them ships in the APK. The settings plugin `nextgallery.dependency-floors` (`build-logic/settings`) raises each of them, wherever it is resolved, to the first fixed version; newer versions are left alone, and modules that must match (bcprov, bcpkix and bcutil; logback-core and logback-classic) share one floor. build-logic uses `org.jetbrains.kotlin.jvm` from the version catalog with the SAM-with-receiver plugin instead of `kotlin-dsl`. Code scanning: CodeQL's `java/local-variable-is-never-read` is excluded in `.github/codeql/codeql-config.yml`, because all its hits are in the `equals()` the Kotlin compiler generates for data objects. The SHA-1/MD5 finding in `ChecksumCalculator` is dismissed: those are the algorithms the server reports in `oc:checksums`, used only to tell whether two copies of the user's own file are the same. Scorecard findings about the repository rather than the code (branch protection, code review, project age, fuzzing, the OpenSSF badge, the Gradle wrapper jar, which `wrapper-validation` checks) are left open.

## Risks / Trade-offs

- The Android Gradle plugin, lint and ktlint bring libraries with known advisories (Bouncy Castle 1.80.2, Guava 33.4.0, jose4j 0.9.5, jdom2 2.0.6, commons-lang3 3.16.0, httpclient 4.5.6, wire-runtime 6.4.0, logback 1.3.16). They run only at build time and are not in the APK. `nextgallery.dependency-floors` raises them to fixed versions (D62); remove an entry from `DependencyFloors` once the tools require the fixed version themselves, and check with each AGP update.
