# Code Signing Policy

Free code signing provided by [SignPath.io](https://signpath.io/), certificate by [SignPath Foundation](https://signpath.org/).

This policy covers Windows release binaries published on the official [Project Shinbun GitHub Releases](https://github.com/cobjams/project-shinbun/releases) page.

## Scope

- **Signed binaries:** Windows release executables (`Project-Shinbun-*-windows-x64.exe`) built and published from tagged commits (`v*`) after SignPath Foundation onboarding is active.
- **Unsigned binaries:**
  - Releases published prior to SignPath Foundation onboarding remain unsigned.
  - macOS and Linux release artifacts are not covered by this Windows Authenticode certificate.
  - Third-party tools that users install separately (such as Godot 4 or FFmpeg) are not signed by this project.

## Build Provenance & Security

To preserve supply-chain integrity:

1. **Automated CI builds only:** Release binaries are built exclusively on GitHub-hosted runners from the public repository (`cobjams/project-shinbun`) via [`.github/workflows/release.yml`](../.github/workflows/release.yml). Local developer builds are never signed.
2. **Origin verification:** SignPath.io verifies that each signing request originates from this repository's GitHub Actions workflow before applying a signature.
3. **Hardware-backed keys:** The signing key is stored inside a Hardware Security Module (HSM) managed by the SignPath Foundation and is never exported or accessible to maintainers.
4. **Release approval:** Every release signing request is reviewed and approved before the signed artifact is attached to a GitHub Release.

## Team Roles

Project Shinbun is currently maintained by a solo maintainer with multi-factor authentication (MFA) enabled on both GitHub and SignPath:

- **Committers & Reviewers:** [`@cobjams`](https://github.com/cobjams) — maintains source code, reviews pull requests, and manages releases.
- **Approvers:** [`@cobjams`](https://github.com/cobjams) — reviews and approves SignPath release signing requests.

## Privacy Statement

- **Local-first operation:** Project Shinbun runs locally on your machine. It does **not** collect or transmit telemetry, analytics, crash reports, ROM disc images, `.mcr` memory cards, or generated game projects to the maintainer or any third party.
- **Optional update check:** On startup, the Desktop GUI Launcher makes a read-only HTTPS request to the GitHub Releases API (`https://api.github.com/repos/cobjams/project-shinbun/releases/latest`) to check whether a newer release is available. You can disable this check in the launcher settings.
- **Third-party services:** Interactions with GitHub (downloads, issues, API update checks) are governed by the [GitHub Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-privacy-statement). Signing request metadata processed during CI builds is governed by the [SignPath Privacy Policy](https://signpath.io/privacy).

## Verifying a Signature on Windows

1. Right-click the downloaded `Project-Shinbun-*-windows-x64.exe` file and select **Properties**.
2. Open the **Digital Signatures** tab.
3. Select the signature and click **Details** to confirm that it is valid and issued to **SignPath Foundation**.
