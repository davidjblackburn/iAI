function Search-GrokCollection {
    <#
    .SYNOPSIS
        Searches a Grok collection (or multiple) for relevant documents.

    .DESCRIPTION
        Performs semantic, keyword, or hybrid search over uploaded collections.
        Returns relevant passages with scores and citations for RAG use.

        Can be used directly or the results fed into chat/agent prompts.

        For agentic use (recommended for most cases), use -CollectionIds with Invoke-GrokAgent instead of this direct search.

    .PARAMETER Query
        The search query (natural language).

    .PARAMETER CollectionIds
        One or more collection IDs to search.

    .PARAMETER RetrievalMode
        'semantic', 'keyword', or 'hybrid' (default).

    .PARAMETER TopK
        Maximum number of results to return (default: 5).

    .PARAMETER ApiKey
        Optional (uses inference key for search).

    .EXAMPLE
        Search-GrokCollection -Query "What is our remote work policy?" -CollectionIds "col_abc123" -TopK 3
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Query,

        [Parameter(Mandatory = $true)]
        [string[]]$CollectionIds,

        [ValidateSet('semantic', 'keyword', 'hybrid')]
        [string]$RetrievalMode = 'hybrid',

        [int]$TopK = 5,

        [string]$ApiKey
    )

    if (-not $ApiKey) {
        $ApiKey = Get-GrokAPIKey
    }

    $baseUrl = "https://api.x.ai/v1"
    $endpoint = "$baseUrl/documents/search"

    $headers = @{
        "Authorization" = "Bearer $ApiKey"
        "Content-Type"  = "application/json"
    }

    $body = @{
        query = $Query
        source = @{
            collection_ids = $CollectionIds
        }
        retrieval_mode = @{
            type = $RetrievalMode
        }
        top_k = $TopK
    }

    try {
        $response = Invoke-RestMethod -Uri $endpoint `
                                      -Method Post `
                                      -Headers $headers `
                                      -Body ($body | ConvertTo-Json -Depth 5) `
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
        throw "Collection search failed: $errorDetails"
    }
}
