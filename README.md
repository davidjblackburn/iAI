# iAI

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg)](https://github.com/PowerShell/PowerShell)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub Actions](https://github.com/davidjblackburn/iAI/actions/workflows/ci.yml/badge.svg)](https://github.com/davidjblackburn/iAI/actions/workflows/ci.yml)

**iAI** — Grok (xAI) and AI utilities for PowerShell.

This module is the dedicated home for AI-related tools in the `i*` family (alongside [iUtils](https://github.com/davidjblackburn/iUtils)).

## Features

- **Credential Management** — Secure storage of Grok API keys using DPAPI (Windows), environment variable support (`GROK_API_KEY`), and helpers for building Authorization headers.
- **Core Chat + Streaming** — `Invoke-GrokChat` for multi-turn conversations, reasoning, structured outputs, and real-time streaming responses.
- **Vision** — Image understanding via `Invoke-GrokVision` or the `-Image` parameter on `Invoke-GrokChat` (local files auto-converted to base64 or public URLs).
- **Tool Calling & Agents** — `Invoke-GrokAgent` with built-in tools (web search, X search, code execution) and easy support for custom tools + full agentic loops.
- **RAG / Collections** — Persistent document collections for retrieval-augmented generation (`New-GrokCollection`, `Add-GrokDocumentToCollection`, `Search-GrokCollection`).
- **Image Generation** — `New-GrokImage` (text-to-image, batch, aspect ratio, resolution, base64/URL output, optional save).
- **Video Generation** — `New-GrokVideo` (text-to-video, image-to-video, async with polling, optional download).
- **Voice** — `ConvertTo-GrokSpeech` (TTS) and `ConvertFrom-GrokSpeech` (STT batch).
- Emphasis on security, OpenAI-compatible patterns, and the same Public/Private layout as iUtils.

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

# Simple chat
Invoke-GrokChat "Explain quantum computing in simple terms" -System "You are a helpful teacher."

# Streaming chat (live output)
$result = Invoke-GrokChat "Write a short story about PowerShell" -Stream
$result.Content

# Vision
Invoke-GrokVision -Image "C:\Users\Public\photo.jpg" -Prompt "Describe this image in detail."

# Agent with tools
Invoke-GrokAgent -Prompt "What are the latest updates from xAI on X?" -Tools "x_search", "web_search"

# RAG over a collection
Invoke-GrokAgent -Prompt "Summarize our remote work policy" -CollectionIds "col_abc123"

# Image generation
New-GrokImage -Prompt "A cyberpunk samurai on a neon rooftop" -SaveTo "C:\Users\Public\Images"

# Video generation
New-GrokVideo -Prompt "A glowing rocket launching from Mars" -Duration 10 -SaveTo "C:\Users\Public\Videos"

# Text to Speech
ConvertTo-GrokSpeech -Text "Hello from the iAI module." -Voice "eve" -OutFile "C:\temp\greeting.mp3"

# Speech to Text
ConvertFrom-GrokSpeech -AudioFile "C:\temp\meeting.wav"
```

See individual `Get-Help` pages for full parameter details (e.g., `Get-Help Invoke-GrokChat -Full`).

## Key Cmdlets

### Credential Management
- `Set-GrokAPIKey` / `Get-GrokAPIKey` / `Remove-GrokAPIKey`
- `Get-GrokAuthorizationHeader`

### Chat & Multimodal
- `Invoke-GrokChat` — Core chat with optional `-Stream`, `-Image` (vision), `-System`, `-AdditionalMessages`, `-Tools`, etc.

### Agents & Tools
- `Invoke-GrokAgent` — Full agent loop with built-in tools (`-Tools`), custom tools (`-CustomTools`), and RAG collections (`-CollectionIds`).

### Vision
- `Invoke-GrokVision` — Dedicated image analysis wrapper.

### RAG / Collections
- `New-GrokCollection`
- `Get-GrokCollections`
- `Add-GrokDocumentToCollection`
- `Search-GrokCollection`

### Media Generation
- `New-GrokImage` — Text-to-image (and basic editing support)
- `New-GrokVideo` — Text-to-video and image-to-video (async with polling)

### Voice
- `ConvertTo-GrokSpeech` — Text-to-Speech (TTS)
- `ConvertFrom-GrokSpeech` — Speech-to-Text (STT batch)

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
│       │       ├── ConvertFrom-GrokSpeech.ps1
│       │       ├── ConvertTo-GrokSpeech.ps1
│       │       ├── Get-GrokAPIKey.ps1
│       │       ├── Get-GrokAuthorizationHeader.ps1
│       │       ├── Get-GrokCollections.ps1
│       │       ├── Invoke-GrokAgent.ps1
│       │       ├── Invoke-GrokChat.ps1
│       │       ├── Invoke-GrokVision.ps1
│       │       ├── New-GrokCollection.ps1
│       │       ├── New-GrokImage.ps1
│       │       ├── New-GrokVideo.ps1
│       │       ├── Remove-GrokAPIKey.ps1
│       │       ├── Search-GrokCollection.ps1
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

- Voice Agent (real-time WebSocket) helpers
- Expanded tool ecosystems and agent memory
- More RAG utilities (chunking helpers, hybrid search options)
- Structured outputs and reasoning trace helpers
- Expanded test coverage and examples
- Publishing to the PowerShell Gallery

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Functions originally developed as part of [iUtils](https://github.com/davidjblackburn/iUtils) and moved here for better focus.
- Inspired by secure credential handling patterns from the PowerShell community.
- Built on the excellent xAI Grok API documentation and capabilities.