function ConvertFrom-GrokSpeech {
    <#
    .SYNOPSIS
        Transcribes audio to text using the Grok Speech-to-Text (STT) API (batch mode).

    .DESCRIPTION
        Uses xAI's Grok STT to transcribe audio files to text.
        Supports batch processing of audio files (local paths or URLs).
        Returns the transcript, language, duration, and optional segments (for speaker diarization or timestamps).

        For real-time/streaming transcription, use the WebSocket endpoint (more advanced; see notes).

        This is a standalone audio API.

    .PARAMETER AudioFile
        Path to a local audio file to transcribe (supported formats: wav, mp3, flac, etc. Check xAI docs for latest).
        Alternatively, a public audio URL.

    .PARAMETER Model
        The STT model. Default: grok-stt

    .PARAMETER Language
        Optional language code (e.g. 'en', 'es'). If omitted, auto-detect.

    .PARAMETER Diarize
        If true, attempt speaker diarization (identify who spoke when).

    .EXAMPLE
        # Basic transcription of a local file
        $transcript = ConvertFrom-GrokSpeech -AudioFile "C:\Users\Public\meeting.wav"
        $transcript.Text

    .EXAMPLE
        # Transcribe from URL with diarization
        ConvertFrom-GrokSpeech -AudioFile "https://example.com/podcast.mp3" -Diarize

    .EXAMPLE
        # Get detailed segments
        $result = ConvertFrom-GrokSpeech -AudioFile "interview.flac" -Language "en"
        $result.Segments | Format-Table Start, End, Speaker, Text
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$AudioFile,

        [string]$Model = 'grok-stt',

        [string]$Language,

        [switch]$Diarize
    )

    process {
        $apiKey = Get-GrokAPIKey
        if (-not $apiKey) {
            throw "No Grok API key found. Run 'Set-GrokAPIKey' first (or set the GROK_API_KEY environment variable)."
        }

        $endpoint = "https://api.x.ai/v1/stt"

        $headers = @{
            "Authorization" = "Bearer $apiKey"
        }

        $isUrl = $AudioFile -match '^https?://'

        if ($isUrl) {
            # Send as JSON with URL
            $headers["Content-Type"] = "application/json"
            $body = @{
                model = $Model
                audio_url = $AudioFile
            }
            if ($Language) { $body.language = $Language }
            if ($Diarize) { $body.diarize = $true }

            $jsonBody = $body | ConvertTo-Json -Depth 5 -Compress

            try {
                $response = Invoke-RestMethod -Uri $endpoint `
                                              -Method Post `
                                              -Headers $headers `
                                              -Body $jsonBody `
                                              -ErrorAction Stop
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
                throw "STT request failed: $errorDetails"
            }
        }
        else {
            # Local file - use multipart/form-data
            if (-not (Test-Path $AudioFile)) {
                throw "Audio file not found: $AudioFile"
            }

            $fileName = [System.IO.Path]::GetFileName($AudioFile)
            $fileBytes = [System.IO.File]::ReadAllBytes($AudioFile)
            $fileContentType = "audio/wav"  # Adjust based on extension if needed; server often detects

            $boundary = [System.Guid]::NewGuid().ToString()
            $LF = "`r`n"

            $bodyLines = @(
                "--$boundary",
                "Content-Disposition: form-data; name=`"model`"",
                "",
                $Model,
                "--$boundary",
                "Content-Disposition: form-data; name=`"file`"; filename=`"$fileName`"",
                "Content-Type: $fileContentType",
                "",
                [System.Text.Encoding]::GetEncoding("ISO-8859-1").GetString($fileBytes)
            )

            if ($Language) {
                $bodyLines += @(
                    "--$boundary",
                    "Content-Disposition: form-data; name=`"language`"",
                    "",
                    $Language
                )
            }

            if ($Diarize) {
                $bodyLines += @(
                    "--$boundary",
                    "Content-Disposition: form-data; name=`"diarize`"",
                    "",
                    "true"
                )
            }

            $bodyLines += "--$boundary--"

            $body = $bodyLines -join $LF

            $contentType = "multipart/form-data; boundary=$boundary"

            try {
                $response = Invoke-RestMethod -Uri $endpoint `
                                              -Method Post `
                                              -Headers $headers `
                                              -Body $body `
                                              -ContentType $contentType `
                                              -ErrorAction Stop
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
                throw "STT request failed: $errorDetails"
            }
        }

        # Normalize response (may vary; assume common structure)
        $result = [PSCustomObject]@{
            Text       = $response.text
            Language   = $response.language
            Duration   = $response.duration
            Segments   = $response.segments  # if diarization or timestamps provided
            Model      = $Model
            AudioFile  = $AudioFile
            Timestamp  = Get-Date
            Raw        = $response
        }

        return $result
    }
}
