function Invoke-GrokVision {
    <#
    .SYNOPSIS
        Analyzes one or more images using Grok's vision capabilities.

    .DESCRIPTION
        A convenient wrapper around Invoke-GrokChat specifically for image understanding (vision).
        Supports local image files (automatically converted to base64 data URLs) and public image URLs.

        This enables Grok to "see" and describe images, answer questions about them, extract text (OCR), identify objects, etc.

    .PARAMETER Image
        One or more images to analyze.
        - Local file paths (supported formats: .jpg, .jpeg, .png, .gif, .webp)
        - Publicly accessible image URLs (http/https)

    .PARAMETER Prompt
        The question or instruction for analyzing the image(s).
        Default: "Describe this image in detail. Be accurate and detailed."

    .PARAMETER System
        Optional system prompt to set context or persona for the analysis.

    .PARAMETER Model
        The Grok model to use. Most recent Grok models support vision (default: grok-4.3).

    .PARAMETER Stream
        Stream the response in real time.

    .EXAMPLE
        # Basic image description from local file
        Invoke-GrokVision -Image "C:\Users\Public\vacation.jpg"

    .EXAMPLE
        # Ask a specific question about an image from URL
        Invoke-GrokVision -Image "https://example.com/screenshot.png" `
                          -Prompt "What error message is shown in this screenshot?"

    .EXAMPLE
        # Analyze multiple images with custom system prompt
        $images = @("photo1.jpg", "photo2.jpg")
        Invoke-GrokVision -Image $images `
                          -Prompt "Compare these two photos and tell me the differences." `
                          -System "You are a professional photographer and image analyst."

    .EXAMPLE
        # Streaming vision response
        Invoke-GrokVision -Image "diagram.png" -Prompt "Explain this diagram step by step." -Stream

    .NOTES
        Requires a valid Grok API key (use Set-GrokAPIKey).
        Images are sent inline (base64 for local files, URL for remote).
        Large images may increase token usage significantly.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string[]]$Image,

        [string]$Prompt = "Describe this image in detail. Be accurate and detailed.",

        [string]$System,

        [string]$Model = 'grok-4.3',

        [switch]$Stream
    )

    Invoke-GrokChat -Prompt $Prompt `
                    -System $System `
                    -Model $Model `
                    -Image $Image `
                    -Stream:$Stream
}
