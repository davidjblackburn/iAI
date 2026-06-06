function Get-GrokAPIKey {
    <#
    .SYNOPSIS
        Retrieves the Grok (xAI) API key that was stored with Set-GrokAPIKey.

    .DESCRIPTION
        Returns the API key for use in scripts or API calls.

        Retrieval priority:
        1. GROK_API_KEY environment variable (if set)
        2. Securely stored file at $HOME\.iAI\GrokAPIKey.xml (DPAPI protected)

        By default this returns the key as plain text (required for most API calls)
        and emits a warning because the value is sensitive.

        Use -AsSecureString when you want to avoid having the plain key in memory longer than necessary.

    .EXAMPLE
        $headers = @{
            Authorization = "Bearer $(Get-GrokAPIKey)"
            'Content-Type' = 'application/json'
        }
        Invoke-RestMethod -Uri "https://api.x.ai/v1/chat/completions" -Headers $headers -Body $body

    .EXAMPLE
        $secureKey = Get-GrokAPIKey -AsSecureString
        # Use $secureKey only inside limited scope
    #>
    [CmdletBinding()]
    param(
        [switch] $AsSecureString
    )

    # Environment variable takes highest priority (common for CI, containers, quick testing)
    if ($env:GROK_API_KEY) {
        Write-Verbose "Using Grok API key from environment variable GROK_API_KEY."

        if ($AsSecureString) {
            return ConvertTo-SecureString -String $env:GROK_API_KEY -AsPlainText -Force
        }

        Write-Warning "Returning Grok API key from environment variable as plain text. Avoid logging or persisting this value."
        return $env:GROK_API_KEY
    }

    $secretPath = Join-Path $HOME ".iAI\GrokAPIKey.xml"

    if (-not (Test-Path $secretPath)) {
        throw "No Grok API key found. Run Set-GrokAPIKey first, or set the GROK_API_KEY environment variable."
    }

    $cred = Import-Clixml -Path $secretPath -ErrorAction Stop
    $secureKey = $cred.Password

    if ($AsSecureString) {
        return $secureKey
    }

    $plainKey = $cred.GetNetworkCredential().Password

    Write-Warning "Returning Grok API key as plain text. Do not store this value in variables that may be logged, serialized, or left in the console history."
    return $plainKey
}
