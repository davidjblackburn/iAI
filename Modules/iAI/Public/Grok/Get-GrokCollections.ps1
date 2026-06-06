function Get-GrokCollections {
    <#
    .SYNOPSIS
        Lists or retrieves Grok document collections.

    .DESCRIPTION
        Retrieves collections for RAG. Use -CollectionId to get a specific one, or omit for all.

        Note: Uses Management API. Provide management key via env XAI_MANAGEMENT_API_KEY or -ApiKey if different from inference key.

    .PARAMETER CollectionId
        Optional ID of a specific collection to retrieve.

    .PARAMETER ApiKey
        Optional. Defaults to env or Get-GrokAPIKey.

    .EXAMPLE
        Get-GrokCollections | Select-Object collection_id, name, description
    #>
    [CmdletBinding()]
    param(
        [string]$CollectionId,

        [string]$ApiKey
    )

    if (-not $ApiKey) {
        $ApiKey = $env:XAI_MANAGEMENT_API_KEY
        if (-not $ApiKey) {
            $ApiKey = Get-GrokAPIKey
        }
    }

    $baseUrl = "https://management-api.x.ai/v1"
    if ($CollectionId) {
        $endpoint = "$baseUrl/collections/$CollectionId"
    } else {
        $endpoint = "$baseUrl/collections"
    }

    $headers = @{
        "Authorization" = "Bearer $ApiKey"
        "Content-Type"  = "application/json"
    }

    try {
        $response = Invoke-RestMethod -Uri $endpoint `
                                      -Method Get `
                                      -Headers $headers `
                                      -ErrorAction Stop

        if ($CollectionId) {
            return $response
        } else {
            return $response.collections  # Adjust if API returns differently
        }
    }
    catch {
        $errorDetails = $_.Exception.Message
        if ($_.Exception.Response) {
            try {
                $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                $errorBody = $reader.ReadToEnd()
                $errorDetails += " | $errorBody"
            } catch {}
        }
        throw "Failed to get collections: $errorDetails"
    }
}
