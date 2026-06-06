function Set-GrokAPIKey {
    <#
    .SYNOPSIS
        Stores a Grok (xAI) API key securely for the current user.

    .DESCRIPTION
        Saves the API key using Windows DPAPI encryption (tied to the current user account).
        The encrypted key is stored at $HOME\.iAI\GrokAPIKey.xml.

        This is the recommended way to persist a Grok API key for interactive and scheduled
        use on a Windows machine.

        As a less secure but convenient alternative, you can also set the GROK_API_KEY
        environment variable. Get-GrokAPIKey will prefer the environment variable when present.

    .EXAMPLE
        Set-GrokAPIKey
        # Prompts securely for the key (recommended)

    .EXAMPLE
        $key = Read-Host "Paste Grok API key" -AsSecureString
        Set-GrokAPIKey -APIKey $key
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        $APIKey,

        [switch] $Force
    )

    process {
        if (-not $APIKey) {
            $APIKey = Read-Host -Prompt "Enter your xAI Grok API key" -AsSecureString
        }
        elseif ($APIKey -is [string]) {
            $APIKey = ConvertTo-SecureString -String $APIKey -AsPlainText -Force
        }
        elseif ($APIKey -isnot [SecureString]) {
            throw "APIKey must be a [string] or [SecureString]."
        }

        $secretDir  = Join-Path $HOME ".iAI"
        $secretPath = Join-Path $secretDir "GrokAPIKey.xml"

        if (-not (Test-Path $secretDir)) {
            New-Item -ItemType Directory -Path $secretDir -Force | Out-Null
        }

        $action = "Store Grok API key securely (DPAPI)"
        if ($Force -or $PSCmdlet.ShouldProcess($secretPath, $action)) {
            $cred = [System.Management.Automation.PSCredential]::new("GrokAPI", $APIKey)
            $cred | Export-Clixml -Path $secretPath -Force

            Write-Host "Grok API key stored securely." -ForegroundColor Green
            Write-Host "Location: $secretPath" -ForegroundColor DarkGray
            Write-Host "You can now use Get-GrokAPIKey or Get-GrokAuthorizationHeader." -ForegroundColor DarkGray
        }
    }
}
