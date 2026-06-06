function Get-GrokAuthorizationHeader {
    <#
    .SYNOPSIS
        Returns a ready-to-use headers hashtable containing the Authorization: Bearer header
        populated with your securely stored Grok API key.

    .DESCRIPTION
        Convenience helper that calls Get-GrokAPIKey internally and builds the standard
        headers needed for the xAI Grok API (which is OpenAI-compatible).

        This reduces the chance of accidentally leaving the raw key in a variable in your scripts.

    .EXAMPLE
        $headers = Get-GrokAuthorizationHeader
        $body = @{
            model    = "grok-3"
            messages = @(@{ role = "user"; content = "Hello" })
        } | ConvertTo-Json -Depth 5

        $response = Invoke-RestMethod -Uri "https://api.x.ai/v1/chat/completions" `
                                      -Method Post `
                                      -Headers $headers `
                                      -Body $body
    #>
    [CmdletBinding()]
    param()

    $apiKey = Get-GrokAPIKey   # Will warn if returning plain text

    return @{
        Authorization  = "Bearer $apiKey"
        'Content-Type' = 'application/json'
    }
}
