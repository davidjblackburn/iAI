function New-GrokVideo {
    <#
    .SYNOPSIS
        Generates videos using the Grok Imagine Video API (xAI).

    .DESCRIPTION
        Creates videos from text prompts or images using Grok's video generation models.
        Supports text-to-video, image-to-video, and basic configuration for duration, aspect ratio, and resolution.

        Video generation is asynchronous. This function submits the request, polls for completion,
        and returns the result (optionally downloading the video file).

        This is part of the iAI module for Grok/xAI integration.

    .PARAMETER Prompt
        The text description for the video. Required for text-to-video and image-to-video.

    .PARAMETER Image
        Optional image (local path or URL) to use as the starting frame for image-to-video generation.

    .PARAMETER Duration
        Length of the video in seconds (1-15). Default: 10.

    .PARAMETER AspectRatio
        Aspect ratio of the output video.
        Common values: '16:9' (default), '9:16', '1:1', '4:3', '3:4'.

    .PARAMETER Resolution
        Output resolution: '480p' (default, faster) or '720p'.

    .PARAMETER Model
        The video model to use. Default: 'grok-imagine-video'

    .PARAMETER SaveTo
        Directory where the generated video should be saved.
        The file will be named with a timestamp (e.g. grok-video-20260606-123456.mp4).

    .EXAMPLE
        # Basic text-to-video
        New-GrokVideo -Prompt "A glowing crystal-powered rocket launching from the red dunes of Mars" `
                      -SaveTo "C:\Users\Public\Videos"

    .EXAMPLE
        # Image-to-video from a local image
        New-GrokVideo -Prompt "The astronaut slowly walks across the lunar surface" `
                      -Image "C:\Users\Public\moon.jpg" `
                      -Duration 8 `
                      -AspectRatio "16:9" `
                      -Resolution "720p" `
                      -SaveTo "C:\Users\Public\Videos"

    .EXAMPLE
        # Get the video URL without downloading
        $video = New-GrokVideo -Prompt "Timelapse of a flower blooming" -Duration 5
        $video.VideoUrl
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Prompt,

        [string]$Image,

        [ValidateRange(1, 15)]
        [int]$Duration = 10,

        [ValidateSet('1:1', '16:9', '9:16', '4:3', '3:4')]
        [string]$AspectRatio = '16:9',

        [ValidateSet('480p', '720p')]
        [string]$Resolution = '480p',

        [string]$Model = 'grok-imagine-video',

        [string]$SaveTo
    )

    begin {
        $apiKey = Get-GrokAPIKey
        if (-not $apiKey) {
            throw "No Grok API key found. Run 'Set-GrokAPIKey' first (or set the GROK_API_KEY environment variable)."
        }

        $baseUrl = "https://api.x.ai/v1"
        $generateEndpoint = "$baseUrl/videos/generations"
        $pollEndpointBase = "$baseUrl/videos"

        $headers = @{
            "Authorization" = "Bearer $apiKey"
            "Content-Type"  = "application/json"
        }
    }

    process {
        $body = @{
            model        = $Model
            prompt       = $Prompt
            duration     = $Duration
            aspect_ratio = $AspectRatio
            resolution   = $Resolution
        }

        # Handle image-to-video
        if ($Image) {
            if ($Image -match '^https?://') {
                # For now, pass URL directly. Some APIs expect it under a different key.
                # Adjust if xAI requires a specific structure for image-to-video.
                $body.image = $Image
            } else {
                if (-not (Test-Path $Image)) {
                    throw "Image file not found: $Image"
                }
                $ext = [System.IO.Path]::GetExtension($Image).ToLower()
                $mimeType = switch ($ext) {
                    '.jpg'  { 'image/jpeg' }
                    '.jpeg' { 'image/jpeg' }
                    '.png'  { 'image/png' }
                    '.gif'  { 'image/gif' }
                    '.webp' { 'image/webp' }
                    default { 'image/jpeg' }
                }
                $bytes = [System.IO.File]::ReadAllBytes($Image)
                $base64 = [Convert]::ToBase64String($bytes)
                $body.image = "data:$mimeType;base64,$base64"
            }
        }

        Write-Verbose "Submitting video generation request..."

        try {
            $startResponse = Invoke-RestMethod -Uri $generateEndpoint `
                                               -Method Post `
                                               -Headers $headers `
                                               -Body ($body | ConvertTo-Json -Depth 5) `
                                               -ErrorAction Stop

            $requestId = $startResponse.request_id
            if (-not $requestId) {
                throw "Failed to get request_id from video generation response."
            }

            Write-Verbose "Video generation started. Request ID: $requestId"
            Write-Host "Generating video... (this can take 1-5+ minutes)" -ForegroundColor Yellow

            # Poll for completion
            $pollUrl = "$pollEndpointBase/$requestId"
            $maxWaitSeconds = 600  # 10 minutes
            $pollInterval = 5
            $elapsed = 0
            $finalResult = $null

            while ($elapsed -lt $maxWaitSeconds) {
                Start-Sleep -Seconds $pollInterval
                $elapsed += $pollInterval

                $pollResponse = Invoke-RestMethod -Uri $pollUrl `
                                                  -Method Get `
                                                  -Headers $headers `
                                                  -ErrorAction Stop

                $status = $pollResponse.status

                if ($status -eq 'done') {
                    $finalResult = $pollResponse
                    break
                }
                elseif ($status -eq 'failed') {
                    throw "Video generation failed: $($pollResponse | ConvertTo-Json -Depth 3)"
                }
                elseif ($status -eq 'expired') {
                    throw "Video generation request expired."
                }

                Write-Verbose "Status: $status (elapsed: $elapsed s)"
            }

            if (-not $finalResult) {
                throw "Video generation timed out after $maxWaitSeconds seconds."
            }

            $videoUrl = $finalResult.video.url
            $duration = $finalResult.video.duration
            $modelUsed = $finalResult.model

            $result = [PSCustomObject]@{
                Prompt      = $Prompt
                Model       = $modelUsed
                Duration    = $duration
                VideoUrl    = $videoUrl
                LocalPath   = $null
                RequestId   = $requestId
                Timestamp   = Get-Date
            }

            # Optional save
            if ($SaveTo -and $videoUrl) {
                if (-not (Test-Path $SaveTo)) {
                    New-Item -ItemType Directory -Path $SaveTo -Force | Out-Null
                }

                $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
                $fileName = "grok-video-$timestamp.mp4"
                $fullPath = Join-Path $SaveTo $fileName

                Write-Host "Downloading video to $fullPath..." -ForegroundColor Cyan
                try {
                    Invoke-WebRequest -Uri $videoUrl -OutFile $fullPath -ErrorAction Stop
                    $result.LocalPath = $fullPath
                    Write-Host "Video saved successfully." -ForegroundColor Green
                } catch {
                    Write-Warning "Failed to download video: $_"
                }
            }

            return $result

        } catch {
            $errorDetails = $_.Exception.Message
            if ($_.Exception.Response) {
                try {
                    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                    $errorBody = $reader.ReadToEnd()
                    $errorDetails += " | Body: $errorBody"
                } catch {}
            }
            throw "Video generation failed: $errorDetails"
        }
    }
}
