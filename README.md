# iAI

**iAI** — Grok (xAI) and AI utilities for PowerShell.

This module is the dedicated home for AI-related tools in the `i*` family (alongside [iUtils](../iUtils)).

## Status
Active development. Currently focused on Grok/xAI API credential management.

## Installation (development)

```powershell
# From the iAI root
Import-Module .\Modules\iAI\iAI.psd1 -Force
```

Once published/installed in a standard module path:

```powershell
Import-Module iAI
```

## Included Functions

All functions are exported from the `Public` folder.

### Grok API Key Management (moved from iUtils)

| Function                    | Purpose |
|-----------------------------|---------|
| `Set-GrokAPIKey`            | Securely store your xAI Grok API key (DPAPI protected) |
| `Get-GrokAPIKey`            | Retrieve the key (prefers `$env:GROK_API_KEY`, falls back to encrypted file) |
| `Get-GrokAuthorizationHeader` | Returns a ready-to-use `@{ Authorization = "Bearer ..."; 'Content-Type' = 'application/json' }` hashtable |
| `Remove-GrokAPIKey`         | Delete the locally stored encrypted key file |

**Storage location:** `$HOME\.iAI\GrokAPIKey.xml` (updated from the previous `.iUtils` location during the move).

**Quick start:**

```powershell
# Store your key (will prompt securely)
Set-GrokAPIKey

# Use it
$headers = Get-GrokAuthorizationHeader
Invoke-RestMethod -Uri "https://api.x.ai/v1/chat/completions" -Headers $headers -Body $body
```

See the individual function help (`Get-Help Set-GrokAPIKey -Full`) for more examples and `-AsSecureString` support.

## Module Structure

```
iAI/
├── Modules/
│   └── iAI/
│       ├── iAI.psd1
│       ├── iAI.psm1
│       ├── Public/
│       │   └── Grok/
│       │       ├── Get-GrokAPIKey.ps1
│       │       ├── Get-GrokAuthorizationHeader.ps1
│       │       ├── Remove-GrokAPIKey.ps1
│       │       └── Set-GrokAPIKey.ps1
│       └── Private/
├── README.md
├── CHANGELOG.md
└── .gitignore
```

## Next Steps / Roadmap
- Additional Grok / xAI helpers (chat completions, tool calling, streaming, etc.)
- Support for other AI providers
- Configuration and profile management
- Tests

## Development Notes
- Follows the same Public/Private layout and auto-loading pattern as iUtils.
- Private functions (when added) are for internal use only.
- All Grok credential helpers emphasize secure handling (SecureString, warnings on plain text, DPAPI).

Contributions and feedback welcome.
