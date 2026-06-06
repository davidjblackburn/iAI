function New-GrokCollection {
    <#
    .SYNOPSIS
        Creates a new persistent document collection for RAG with Grok.

    .DESCRIPTION
        Creates a collection in xAI's Collections system for storing and searching documents.
        This enables RAG (Retrieval-Augmented Generation) by allowing Grok to search your uploaded knowledge base using the collections_search tool.

        Note: Collection management uses the Management API. You may need a Management API key (set XAI_MANAGEMENT_API_KEY env var or pass -ApiKey).
        Use Add-GrokDocumentToCollection to upload files.

    .PARAMETER Name
        The name of the collection.

    .PARAMETER Description
        Optional description of the collection.

    .PARAMETER ApiKey
        Optional API key. Defaults to Get-GrokAPIKey() or XAI_MANAGEMENT_API_KEY env var.

    .EXAMPLE
        $collection = New-GrokCollection -Name "Company Policies" -Description "Internal docs and handbooks"
        $collection.collection_id
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,

        [string]$Description,

        [string]$ApiKey
    )

    if (-not $ApiKey) {
        $ApiKey = $env:XAI_MANAGEMENT_API_KEY
        if (-not $ApiKey) {
            $ApiKey = Get-GrokAPIKey
        }
    }

    $baseUrl = "https://management-api.x.ai/v1"
    $endpoint = "$baseUrl/collections"

    $headers = @{
        "Authorization" = "Bearer $ApiKey"
        "Content-Type"  = "application/json"
    }

    $body = @{
        name = $Name
    }
    if ($Description) {
        $body.description = $Description
    }

    try {
        $response = Invoke-RestMethod -Uri $endpoint `
                                      -Method Post `
                                      -Headers $headers `
                                      -Body ($body | ConvertTo-Json -Depth 3) `
                                      -ErrorAction Stop

        return $response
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
        throw "Failed to create collection: $errorDetails"
    }
}
