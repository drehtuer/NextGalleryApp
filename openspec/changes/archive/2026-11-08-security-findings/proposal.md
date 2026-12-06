# Security findings (D62)

## Why

The security checks set up for the release (Dependabot alerts, CodeQL and OpenSSF Scorecard, D59 and D60) reported findings: build tools that pull in libraries with known vulnerabilities, a Kotlin version with an advisory used to compile build-logic, actions and the build image not pinned, and a few code scanning hits. Each finding is fixed, or explained and dismissed, so the alerts mean something again.

## What Changes

- A settings plugin `nextgallery.dependency-floors` in `build-logic/settings` raises the vulnerable build-time libraries to their first fixed version, wherever they are resolved.
- build-logic is compiled with the catalog's Kotlin instead of the Kotlin embedded in Gradle.
- All GitHub Actions are pinned to a commit SHA and the devcontainer base image to a digest.
- CodeQL runs with a config that excludes `java/local-variable-is-never-read`; one Kotlin finding is fixed; the SHA-1/MD5 checksum finding is dismissed.
- Version updates move from Dependabot to Renovate (`renovate.json5`), with the same groups, ignores and schedule; Dependabot alerts and security updates stay on.
- Local and CI builds move to the shared build image `ghcr.io/drehtuer/android` (D38).
- The decisions on dependency updates, security scanning and the vulnerable build dependencies (D59, D60, D62).

Nothing changes in the app: none of the affected libraries ships in the APK, so the change has no spec deltas.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Build: `build-logic/settings` (new), `build-logic` compiled with `org.jetbrains.kotlin.jvm` instead of `kotlin-dsl`.
- CI: the workflows in `.github/workflows/` with SHA-pinned actions and `container:` jobs in the build image; `.github/codeql/codeql-config.yml`; `security.yml` and `scorecard.yml`.
- Repository: `renovate.json5` replaces Dependabot's version updates; `.devcontainer/devcontainer.json` uses the shared build image by digest.
- The APK and its dependencies are unchanged.
