# iAI

**iAI** — AI utilities and Grok/xAI integration tools for PowerShell.

This is a new module in the `i*` family (alongside [iUtils](../iUtils) and the deprecated [iCodeSign](../iCodeSign)).

## Goals
- Provide convenient cmdlets for working with AI models (starting with Grok)
- Reusable helpers for API keys, prompts, responses, tool calling, etc.
- Follow the same patterns, structure, and quality bar as iUtils

## Current Status
Git project initialized. Module scaffolding and implementation to follow.

## Planned Structure

```
iAI/
├── Modules/
│   └── iAI/
│       ├── iAI.psd1
│       ├── iAI.psm1
│       ├── Public/
│       └── Private/
├── README.md
├── .gitignore
└── CHANGELOG.md
```

## Usage (future)

```powershell
Import-Module iAI

# Example (to be implemented)
Get-GrokCompletion -Prompt "Explain quantum computing in one paragraph"
```

## Development

To load during development:

```powershell
Import-Module .\Modules\iAI\iAI.psd1 -Force
```

## Contributing / Next Steps
- Define public API surface
- Implement core Grok client functions (building on the Grok/ helpers already in iUtils)
- Add tests and documentation
