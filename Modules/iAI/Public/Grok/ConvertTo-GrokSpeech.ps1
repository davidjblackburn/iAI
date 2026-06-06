function ConvertTo-GrokSpeech {
    <#
    .SYNOPSIS
        Converts text to speech audio using the Grok Text-to-Speech (TTS) API.

    .DESCRIPTION
        Uses xAI's Grok TTS to generate natural, expressive speech from text.
        Supports multiple voices, speech tags for prosody (e.g. [laugh], <pause>, <emphasis>),
        and various output formats (mp3, wav, etc.).

        Output can be saved to a file or returned as bytes/base64.

        This is a standalone audio API (not part of the main chat/responses).

    .PARAMETER Text
        The text to convert to speech. Supports inline speech tags for natural delivery.

    .PARAMETER Voice
        The voice to use. Common voices: ara (warm female), eve (energetic), rex (confident male), sal, leo.
        Default: ara

    .PARAMETER Model
        The TTS model. Default: grok-tts (or grok-voice-tts as per some references).

    .PARAMETER ResponseFormat
        Audio format: mp3, wav, pcm, etc. Default: mp3

    .PARAMETER Speed
        Speaking speed (0.25 to 4.0). Default: 1.0

    .PARAMETER Language
        Language code for multilingual support (e.g. en, es, fr). Optional.

    .PARAMETER OutFile
        Path to save the audio file (e.g. "output.mp3"). If omitted, returns the raw bytes.

    .EXAMPLE
        # Basic TTS and save to file
        ConvertTo-GrokSpeech -Text "Hello from Grok. This is a test of the voice API." `
                             -Voice "eve" `
                             -OutFile "C:\temp\grok-hello.mp3"

    .EXAMPLE
        # Use speech tags for expressiveness
        ConvertTo-GrokSpeech -Text "I am so excited [laugh] about this new feature!" `
                             -Voice "ara" `
                             -OutFile "excited.mp3"

    .EXAMPLE
        # Get bytes for further processing (e.g. play with System.Media.SoundPlayer)
        $audioBytes = ConvertTo-GrokSpeech -Text "Welcome to the iAI module." -Voice "rex"
        [System.IO.File]::WriteAllBytes("welcome.wav", $audioBytes)
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string]$Text,

        [string]$Voice = 'ara',

        [string]$Model = 'grok-tts',

        [string]$ResponseFormat = 'mp3',

        [double]$Speed = 1.0,

        [string]$Language,

        [string]$OutFile
    )

    process {
        $apiKey = Get-GrokAPIKey
        if (-not $apiKey) {
            throw "No Grok API key found. Run 'Set-GrokAPIKey' first (or set the GROK_API_KEY environment variable)."
        }

        $endpoint = "https://api.x.ai/v1/tts"

        $headers = @{
            "Authorization" = "Bearer $apiKey"
            "Content-Type"  = "application/json"
        }

        $body = @{
            model           = $Model
            input           = $Text
            voice           = $Voice
            response_format = $ResponseFormat
            speed           = $Speed
        }

        if ($Language) {
            $body.language = $Language
        }

        $jsonBody = $body | ConvertTo-Json -Depth 5 -Compress

        try {
            # TTS returns binary audio, so use HttpClient or download as bytes
            $response = Invoke-WebRequest -Uri $endpoint `
                                          -Method Post `
                                          -Headers $headers `
                                          -Body $jsonBody `
                                          -ErrorAction Stop

            $audioBytes = $response.Content

            if ($OutFile) {
                # Ensure directory exists
                $outDir = Split-Path -Path $OutFile -Parent
                if ($outDir -and -not (Test-Path $outDir)) {
                    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
                }

                [System.IO.File]::WriteAllBytes($OutFile, $audioBytes)
                Write-Host "Audio saved to $OutFile" -ForegroundColor Green

                return [PSCustomObject]@{
                    Text          = $Text
                    Voice         = $Voice
                    Model         = $Model
                    ResponseFormat= $ResponseFormat
                    OutFile       = $OutFile
                    SizeBytes     = $audioBytes.Length
                    Timestamp     = Get-Date
                }
            } else {
                # Return the bytes for further use (e.g. playback, embedding)
                return [PSCustomObject]@{
                    Text          = $Text
                    Voice         = $Voice
                    Model         = $Model
                    ResponseFormat= $ResponseFormat
                    AudioBytes    = $audioBytes
                    SizeBytes     = $audioBytes.Length
                    Timestamp     = Get-Date
                }
            }
        }
        catch {
            $errorDetails = $_.Exception.Message
            if ($_.Exception.Response) {
                try {
                    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                    $errorBody = $reader.ReadToEnd()
                    $errorDetails += " | Body: $errorBody"
                } catch {}
            }
            throw "TTS request failed: $errorDetails"
        }
    }
}
