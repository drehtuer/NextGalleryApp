# Tasks

## 1. Dependency floors

- [x] 1.1 `nextgallery.dependency-floors` settings plugin in `build-logic/settings` raises the vulnerable build-time libraries Dependabot reports. Test: `DependencyFloorsTest`.

## 2. Kotlin for build-logic

- [x] 2.1 build-logic compiled with the catalog's Kotlin instead of the 2.4.10 embedded in `kotlin-dsl`.

## 3. Pinned actions and image

- [x] 3.1 All actions pinned to a commit SHA, the devcontainer base image to a digest.

## 4. Code scanning findings

- [x] 4.1 CodeQL config without `java/local-variable-is-never-read`; parentheses in `LocalNetworkPolicy`; the SHA-1/MD5 checksum finding dismissed.

## 5. Renovate

- [x] 5.1 Version updates moved from Dependabot to Renovate (`renovate.json5`, D59), with the same groups, ignores and schedule; Dependabot alerts and security updates stay on.

## 6. Shared build image

- [x] 6.1 Build environment moved to the shared image `ghcr.io/drehtuer/android` (D38): the devcontainer uses it directly, and CI's build, release, CodeQL and dependency-submission jobs run in it as `container:` jobs instead of building the devcontainer with `devcontainers/ci` or installing JDK and SDK on the runner. Renovate moves its digest in one pull request.

## 7. Update docs

- [x] 7.1 Update docs.
