function Remove-GrokAPIKey {
    <#
    .SYNOPSIS
        Removes the securely stored Grok API key from the local machine.

    .DESCRIPTION
        Deletes the DPAPI-protected file at $HOME\.iAI\GrokAPIKey.xml.
        Does not affect the GROK_API_KEY environment variable.

    .EXAMPLE
        Remove-GrokAPIKey
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [switch] $Force
    )

    $secretPath = Join-Path $HOME ".iAI\GrokAPIKey.xml"

    if (-not (Test-Path $secretPath)) {
        Write-Host "No stored Grok API key file found at $secretPath" -ForegroundColor Yellow
        return
    }

    if ($Force -or $PSCmdlet.ShouldProcess($secretPath, "Delete stored Grok API key file")) {
        Remove-Item -Path $secretPath -Force
        Write-Host "Grok API key file removed: $secretPath" -ForegroundColor Green
    }
}
