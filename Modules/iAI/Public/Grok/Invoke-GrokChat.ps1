function Invoke-GrokChat {
    <#
    .SYNOPSIS
        Sends a prompt to Grok and returns the response (core chat capability).

    .DESCRIPTION
        Uses the xAI Responses API (OpenAI-compatible) for text generation.
        Supports system prompts, multi-turn via AdditionalMessages, temperature, and streaming.

        Streaming uses Server-Sent Events and prints chunks live to the console while accumulating the full response.

    .PARAMETER Prompt
        The user prompt or question.

    .PARAMETER System
        Optional system prompt / persona.

    .PARAMETER Model
        The Grok model to use (default: grok-4.3).

    .PARAMETER Temperature
        Controls randomness (0.0 - 2.0). Higher = more creative.

    .PARAMETER MaxTokens
        Maximum number of tokens to generate in the response.

    .PARAMETER Stream
        If specified, streams the response in real-time (prints chunks live).

    .PARAMETER AdditionalMessages
        Array of previous messages for multi-turn conversations.
        Each item should be a hashtable with 'role' and 'content'.

    .PARAMETER Tools
        Tools to make available (for tool calling / agents).
        Can be strings like "web_search", "x_search", "code_interpreter"
        or full tool definition hashtables.

    .PARAMETER Image
        One or more images for vision capabilities.
        Accepts local file paths (jpg, png, etc. - will be converted to base64 data URLs)
        or public image URLs.

    .EXAMPLE
        # Simple chat
        Invoke-GrokChat "Explain how PowerShell works" -System "You are a concise technical instructor."

    .EXAMPLE
        # Streaming (live output)
        $result = Invoke-GrokChat "Write a haiku about Grok" -Stream
        $result.Content   # Full text is also returned

    .EXAMPLE
        # Multi-turn conversation
        $history = @(
            @{ role = 'user';     content = 'What is 2+2?' },
            @{ role = 'assistant'; content = '4' }
        )
        Invoke-GrokChat "What about 3+3?" -AdditionalMessages $history

    .EXAMPLE
        # Vision: analyze a local image
        Invoke-GrokChat "What is in this image?" -Image "C:\Users\Public\photo.jpg" -System "You are a helpful image analyst."

    .EXAMPLE
        # Vision with URL
        Invoke-GrokChat "Describe this meme" -Image "https://example.com/meme.png"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, Position = 0)]
        [string]$Prompt,

        [string]$System,

        [string]$Model = 'grok-4.3',

        [ValidateRange(0.0, 2.0)]
        [double]$Temperature = 0.7,

        [int]$MaxTokens,

        [switch]$Stream,

        [hashtable[]]$AdditionalMessages,

        [object[]]$Tools,

        [string[]]$Image
    )

    begin {
        $apiKey = Get-GrokAPIKey
        if (-not $apiKey) {
            throw "No Grok API key found. Run 'Set-GrokAPIKey' first (or set the GROK_API_KEY environment variable)."
        }

        $baseUrl = "https://api.x.ai/v1"
        $endpoint = "$baseUrl/responses"
    }

    process {
        # Build the input messages array (Responses API format)
        $inputMessages = @()

        if ($System) {
            $inputMessages += @{ role = 'system'; content = $System }
        }

        if ($AdditionalMessages) {
            $inputMessages += $AdditionalMessages
        }

        # Build user content (support vision / images)
        $userContent = $Prompt
        if ($Image) {
            $userContent = @()
            if ($Prompt) {
                $userContent += @{ type = 'text'; text = $Prompt }
            }
            foreach ($imgPath in $Image) {
                if ($imgPath -match '^https?://') {
                    # URL
                    $userContent += @{
                        type = 'image_url'
                        image_url = @{ url = $imgPath }
                    }
                } else {
                    # Local file -> base64 data URL
                    if (-not (Test-Path $imgPath)) {
                        throw "Image file not found: $imgPath"
                    }
                    $ext = [System.IO.Path]::GetExtension($imgPath).ToLower()
                    $mimeType = switch ($ext) {
                        '.jpg'  { 'image/jpeg' }
                        '.jpeg' { 'image/jpeg' }
                        '.png'  { 'image/png' }
                        '.gif'  { 'image/gif' }
                        '.webp' { 'image/webp' }
                        default { 'image/jpeg' }
                    }
                    $bytes = [System.IO.File]::ReadAllBytes($imgPath)
                    $base64 = [Convert]::ToBase64String($bytes)
                    $dataUrl = "data:$mimeType;base64,$base64"
                    $userContent += @{
                        type = 'image_url'
                        image_url = @{ url = $dataUrl }
                    }
                }
            }
        }

        $inputMessages += @{ role = 'user'; content = $userContent }

        $body = @{
            model = $Model
            input = $inputMessages
        }

        if ($Tools) {
            $body.tools = @()
            foreach ($tool in $Tools) {
                if ($tool -is [string]) {
                    $body.tools += @{ type = $tool }
                } else {
                    $body.tools += $tool  # full tool definition hashtable
                }
            }
        }

        if ($PSBoundParameters.ContainsKey('Temperature')) {
            $body.temperature = $Temperature
        }

        if ($MaxTokens) {
            $body.max_output_tokens = $MaxTokens
        }

        $headers = @{
            "Authorization" = "Bearer $apiKey"
            "Content-Type"  = "application/json"
        }

        if ($Stream) {
            $body.stream = $true

            $fullContent = ""
            $httpClient = $null
            $reader = $null
            $stream = $null

            try {
                $httpClient = [System.Net.Http.HttpClient]::new()
                # Generous timeout for reasoning / long responses
                $httpClient.Timeout = [TimeSpan]::FromMinutes(15)

                $jsonBody = $body | ConvertTo-Json -Depth 10 -Compress
                $httpContent = [System.Net.Http.StringContent]::new(
                    $jsonBody,
                    [System.Text.Encoding]::UTF8,
                    "application/json"
                )

                $request = [System.Net.Http.HttpRequestMessage]::new(
                    [System.Net.Http.HttpMethod]::Post,
                    $endpoint
                )
                $request.Content = $httpContent
                $request.Headers.Authorization = [System.Net.Http.Headers.AuthenticationHeaderValue]::new("Bearer", $apiKey)

                # Send and get headers only first (for streaming)
                $response = $httpClient.SendAsync(
                    $request,
                    [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead
                ).GetAwaiter().GetResult()

                if (-not $response.IsSuccessStatusCode) {
                    $errorBody = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
                    throw "Grok API error ($($response.StatusCode)): $errorBody"
                }

                $stream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
                $reader = [System.IO.StreamReader]::new($stream)

                while (-not $reader.EndOfStream) {
                    $line = $reader.ReadLine()

                    if ($line -match '^data:\s*(.+)$') {
                        $data = $matches[1].Trim()

                        if ($data -eq '[DONE]') {
                            break
                        }

                        try {
                            $event = $data | ConvertFrom-Json -ErrorAction Stop

                            if ($event.type -eq 'response.output_text.delta' -and $event.delta) {
                                $chunk = $event.delta
                                $fullContent += $chunk
                                Write-Host $chunk -NoNewline
                            }

                            # Future: handle other event types (citations, usage, tool calls, etc.)
                        }
                        catch {
                            # Non-JSON lines or partial data - ignore silently
                        }
                    }
                }

                Write-Host ""   # Ensure newline after streaming finishes

                [pscustomobject]@{
                    Content   = $fullContent
                    Model     = $Model
                    Prompt    = $Prompt
                    Streamed  = $true
                    Timestamp = Get-Date
                }
            }
            catch {
                Write-Error "Streaming request failed: $_"
            }
            finally {
                if ($reader)   { $reader.Dispose() }
                if ($stream)   { $stream.Dispose() }
                if ($httpClient) { $httpClient.Dispose() }
            }
        }
        else {
            # Non-streaming request (simpler and faster for most cases)
            $jsonBody = $body | ConvertTo-Json -Depth 10

            try {
                $response = Invoke-RestMethod -Uri $endpoint `
                                              -Method Post `
                                              -Headers $headers `
                                              -Body $jsonBody `
                                              -ErrorAction Stop

                [pscustomobject]@{
                    Content   = $response.output_text
                    Model     = $Model
                    Prompt    = $Prompt
                    Raw       = $response
                    Timestamp = Get-Date
                }
            }
            catch {
                $errorDetails = $_.Exception.Message
                if ($_.Exception.Response) {
                    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                    $errorBody = $reader.ReadToEnd()
                    $errorDetails += " | Body: $errorBody"
                }
                throw "Grok API call failed: $errorDetails"
            }
        }
    }
}
