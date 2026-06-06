function New-GrokImage {
    <#
    .SYNOPSIS
        Generates images using the Grok Imagine API (xAI).

    .DESCRIPTION
        Creates one or more images from a text prompt using Grok's image generation models.
        Supports aspect ratio control, resolution selection, and output as URL or base64.
        Optionally saves the generated image(s) to disk.

        This is part of the iAI module for Grok/xAI integration.

    .PARAMETER Prompt
        The text description of the image to generate. Be descriptive for best results.

    .PARAMETER Count
        Number of images to generate (default: 1). Maps to the 'n' parameter.

    .PARAMETER Model
        The image model to use. Default: 'grok-imagine-image-quality'

    .PARAMETER AspectRatio
        Desired aspect ratio of the output image(s).
        Common values: '1:1', '16:9', '9:16', '4:3', '3:4', 'auto' (model decides).
        Default: '16:9'

    .PARAMETER Resolution
        Output resolution: '1k' or '2k'. Default: '1k'

    .PARAMETER ResponseFormat
        'url' (default) or 'b64_json' for base64-encoded image data.

    .PARAMETER SaveTo
        Directory path where generated images should be saved.
        Files will be named with a timestamp and index (e.g., grok-image-20260606-123456-1.png).
        If not specified, images are not saved locally (you get URLs or base64).

    .EXAMPLE
        # Generate a single image and save it
        New-GrokImage -Prompt "A serene Japanese garden at sunrise with cherry blossoms" `
                      -SaveTo "C:\Users\Public\Images"

    .EXAMPLE
        # Generate 4 variations in 16:9 at 2K resolution
        $images = New-GrokImage -Prompt "Futuristic cyberpunk city at night" `
                                -Count 4 `
                                -AspectRatio "16:9" `
                                -Resolution "2k"

        $images | ForEach-Object { $_.Url }

    .EXAMPLE
        # Get base64 and save manually
        $img = New-GrokImage -Prompt "A majestic dragon flying over mountains" `
                             -ResponseFormat "b64_json"

        $bytes = [Convert]::FromBase64String($img.Base64)
        [IO.File]::WriteAllBytes("dragon.png", $bytes)

    .NOTES
        Requires a valid Grok API key (Set-GrokAPIKey or GROK_API_KEY env var).
        Generated image URLs from the API are temporary — save them promptly if needed.
        Image generation is billed separately (see xAI pricing for Imagine API).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Prompt,

        [ValidateRange(1, 10)]
        [int]$Count = 1,

        [string]$Model = 'grok-imagine-image-quality',

        [ValidateSet('1:1', '16:9', '9:16', '4:3', '3:4', '3:2', '2:3', '2:1', '1:2', '19.5:9', '9:19.5', '20:9', '9:20', 'auto')]
        [string]$AspectRatio = '16:9',

        [ValidateSet('1k', '2k')]
        [string]$Resolution = '1k',

        [ValidateSet('url', 'b64_json')]
        [string]$ResponseFormat = 'url',

        [string]$SaveTo
    )

    begin {
        $apiKey = Get-GrokAPIKey
        if (-not $apiKey) {
            throw "No Grok API key found. Run 'Set-GrokAPIKey' first (or set the GROK_API_KEY environment variable)."
        }

        $baseUrl = "https://api.x.ai/v1"
        $endpoint = "$baseUrl/images/generations"

        $headers = @{
            "Authorization" = "Bearer $apiKey"
            "Content-Type"  = "application/json"
        }
    }

    process {
        $body = @{
            model          = $Model
            prompt         = $Prompt
            n              = $Count
            aspect_ratio   = $AspectRatio
            resolution     = $Resolution
            response_format = $ResponseFormat
        }

        $jsonBody = $body | ConvertTo-Json -Depth 5 -Compress

        try {
            $response = Invoke-RestMethod -Uri $endpoint `
                                          -Method Post `
                                          -Headers $headers `
                                          -Body $jsonBody `
                                          -ErrorAction Stop

            $results = @()

            for ($i = 0; $i -lt $response.data.Count; $i++) {
                $item = $response.data[$i]
                $result = [PSCustomObject]@{
                    Prompt         = $Prompt
                    Model          = $Model
                    AspectRatio    = $AspectRatio
                    Resolution     = $Resolution
                    Url            = $null
                    Base64         = $null
                    LocalPath      = $null
                    Index          = $i + 1
                    Timestamp      = Get-Date
                }

                if ($ResponseFormat -eq 'url' -and $item.url) {
                    $result.Url = $item.url

                    if ($SaveTo) {
                        if (-not (Test-Path $SaveTo)) {
                            New-Item -ItemType Directory -Path $SaveTo -Force | Out-Null
                        }

                        $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
                        $extension = if ($item.url -match '\.(\w+)(\?|$)' ) { $matches[1] } else { 'png' }
                        $fileName = "grok-image-$timestamp-$($i+1).$extension"
                        $fullPath = Join-Path $SaveTo $fileName

                        try {
                            Invoke-WebRequest -Uri $item.url -OutFile $fullPath -ErrorAction Stop
                            $result.LocalPath = $fullPath
                        } catch {
                            Write-Warning "Failed to download image $($i+1): $_"
                        }
                    }
                }
                elseif ($ResponseFormat -eq 'b64_json' -and $item.b64_json) {
                    $result.Base64 = $item.b64_json

                    if ($SaveTo) {
                        if (-not (Test-Path $SaveTo)) {
                            New-Item -ItemType Directory -Path $SaveTo -Force | Out-Null
                        }

                        $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
                        $fileName = "grok-image-$timestamp-$($i+1).png"
                        $fullPath = Join-Path $SaveTo $fileName

                        try {
                            $bytes = [Convert]::FromBase64String($item.b64_json)
                            [IO.File]::WriteAllBytes($fullPath, $bytes)
                            $result.LocalPath = $fullPath
                        } catch {
                            Write-Warning "Failed to save base64 image $($i+1): $_"
                        }
                    }
                }

                $results += $result
            }

            return $results

        } catch {
            $errorDetails = $_.Exception.Message
            if ($_.Exception.Response) {
                try {
                    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                    $errorBody = $reader.ReadToEnd()
                    $errorDetails += " | Response: $errorBody"
                } catch {}
            }
            throw "Image generation failed: $errorDetails"
        }
    }
}
