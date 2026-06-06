# iAI

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg)](https://github.com/PowerShell/PowerShell)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub Actions](https://github.com/davidjblackburn/iAI/actions/workflows/ci.yml/badge.svg)](https://github.com/davidjblackburn/iAI/actions/workflows/ci.yml)

**iAI** — Grok (xAI) and AI utilities for PowerShell.

This module is the dedicated home for AI-related tools in the `i*` family (alongside [iUtils](https://github.com/davidjblackburn/iUtils)).

## Features

- Secure Grok (xAI) API key management using DPAPI (Windows)
- Convenience helpers for building Authorization headers compatible with the OpenAI-style xAI API
- Environment variable support (`GROK_API_KEY`)
- Emphasis on security (warnings for plain-text keys, SecureString support)
- Follows the same Public/Private module layout as iUtils

## Installation

### Development (from source)

```powershell
# Clone the repo
git clone https://github.com/davidjblackburn/iAI.git
cd iAI

# Import the module
Import-Module .\Modules\iAI\iAI.psd1 -Force
```

### From PowerShell Gallery (once published)

```powershell
Install-Module -Name iAI -Scope CurrentUser
Import-Module iAI
```

## Quick Start

```powershell
# Store your Grok API key securely (recommended)
Set-GrokAPIKey

# Get a ready-to-use header hashtable
$headers = Get-GrokAuthorizationHeader

# Example API call
$body = @{
    model    = "grok-3"
    messages = @(@{ role = "user"; content = "Hello from iAI!" })
} | ConvertTo-Json -Depth 5

$response = Invoke-RestMethod -Uri "https://api.x.ai/v1/chat/completions" `
                              -Method Post `
                              -Headers $headers `
                              -Body $body

$response.choices[0].message.content
```

See `Get-Help Set-GrokAPIKey -Full` and other function help for more details and the `-AsSecureString` parameter.

## Module Structure

```
iAI/
├── .github/
│   ├── workflows/ci.yml
│   └── ISSUE_TEMPLATE/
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
│       ├── Private/
│       └── en-US/
├── Tests/
│   └── iAI.Tests.ps1
├── build.ps1
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── CODE_OF_CONDUCT.md
├── SECURITY.md
├── LICENSE
└── .gitignore
```

## Development

```powershell
# Run linting and tests
.\build.ps1 -All

# Or individually
.\build.ps1 -Analyze
.\build.ps1 -Test
```

The module follows the same development patterns as iUtils for consistency across the `i*` toolset.

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md) before submitting a pull request.

## Roadmap

- Additional Grok / xAI helpers (chat completions, tool calling, streaming support)
- Support for other AI providers
- Configuration and profile management
- Expanded test coverage
- Publishing to the PowerShell Gallery

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Functions originally developed as part of [iUtils](https://github.com/davidjblackburn/iUtils) and moved here for better focus.
- Inspired by secure credential handling patterns from the PowerShell community.
