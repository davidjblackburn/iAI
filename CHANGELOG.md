# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.1.0] - 2026-06-06

### Added
- Initial iAI module structure (`Modules/iAI/iAI.psd1`, `iAI.psm1`).
- Grok (xAI) API key management functions **moved from iUtils** into this dedicated module:
  - `Set-GrokAPIKey` — Securely stores your Grok API key using DPAPI (now at `$HOME\.iAI\GrokAPIKey.xml`).
  - `Get-GrokAPIKey` — Retrieves the stored key. Prefers the `GROK_API_KEY` environment variable.
  - `Get-GrokAuthorizationHeader` — Returns a ready-to-use headers hashtable for the xAI API.
  - `Remove-GrokAPIKey` — Deletes the locally stored key file.
- Updated all storage paths and documentation from `.iUtils` to `.iAI`.
- Basic module manifest with appropriate tags (`Grok`, `xAI`, `AI`, `Credentials`).
- This README and initial CHANGELOG.

### Notes
- These functions were previously part of iUtils (added in the Unreleased section of that project).
- Existing users of the functions in iUtils should switch to importing `iAI`.
- The encrypted key file location changed. Re-run `Set-GrokAPIKey` after importing iAI, or manually rename/move the XML file from `.iUtils` to `.iAI` if you wish to preserve the stored key.
