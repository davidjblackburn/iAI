function Add-GrokDocumentToCollection {
    <#
    .SYNOPSIS
        Uploads a document to a Grok collection for RAG.

    .DESCRIPTION
        Adds a file (PDF, TXT, CSV, etc.) to an existing collection.
        The document will be indexed for semantic search via the collections_search tool.

        Supports common formats. Max size per file ~100MB (check current limits).

        Note: Uses Management API for upload.

    .PARAMETER CollectionId
        The ID of the target collection.

    .PARAMETER FilePath
        Path to the local document file to upload.

    .PARAMETER DocumentName
        Optional name for the document in the collection. Defaults to file name.

    .PARAMETER ApiKey
        Optional management API key.

    .EXAMPLE
        Add-GrokDocumentToCollection -CollectionId "col_abc123" -FilePath ".\policies.pdf" -DocumentName "HR Policies 2026"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$CollectionId,

        [Parameter(Mandatory = $true)]
        [string]$FilePath,

        [string]$DocumentName,

        [string]$ApiKey
    )

    if (-not (Test-Path $FilePath)) {
        throw "File not found: $FilePath"
    }

    if (-not $ApiKey) {
        $ApiKey = $env:XAI_MANAGEMENT_API_KEY
        if (-not $ApiKey) {
            $ApiKey = Get-GrokAPIKey
        }
    }

    if (-not $DocumentName) {
        $DocumentName = [System.IO.Path]::GetFileName($FilePath)
    }

    $baseUrl = "https://management-api.x.ai/v1"
    $endpoint = "$baseUrl/collections/$CollectionId/documents"

    $headers = @{
        "Authorization" = "Bearer $ApiKey"
    }

    # Use multipart form for file upload
    $boundary = [System.Guid]::NewGuid().ToString()
    $LF = "`r`n"

    $fileBytes = [System.IO.File]::ReadAllBytes($FilePath)
    $fileContentType = "application/octet-stream"  # Let server detect, or map by extension

    $bodyLines = @(
        "--$boundary",
        "Content-Disposition: form-data; name=`"name`"",
        "",
        $DocumentName,
        "--$boundary",
        "Content-Disposition: form-data; name=`"file`"; filename=`"$DocumentName`"",
        "Content-Type: $fileContentType",
        "",
        [System.Text.Encoding]::GetEncoding("ISO-8859-1").GetString($fileBytes),
        "--$boundary--"
    )

    $body = $bodyLines -join $LF

    $contentType = "multipart/form-data; boundary=$boundary"

    try {
        $response = Invoke-RestMethod -Uri $endpoint `
                                      -Method Post `
                                      -Headers $headers `
                                      -Body $body `
                                      -ContentType $contentType `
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
        throw "Failed to upload document to collection: $errorDetails"
    }
}
