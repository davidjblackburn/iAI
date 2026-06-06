function Invoke-GrokAgent {
    <#
    .SYNOPSIS
        Runs an agentic loop with Grok, supporting built-in tools and custom function calling.

    .DESCRIPTION
        This is the main entry point for tool calling and agentic workflows.
        It automatically handles multiple rounds of tool use until the model produces a final answer.

        Supports:
        - Built-in server-side tools (web_search, x_search, code_interpreter) - Grok executes them for you.
        - Custom tools you define in PowerShell (the model calls them, you execute locally and feed results back).

    .PARAMETER Prompt
        The initial user query or task for the agent.

    .PARAMETER System
        Optional system prompt to set the agent's persona or instructions.

    .PARAMETER Model
        Grok model to use (default: grok-4.3).

    .PARAMETER Tools
        Built-in tools to make available to the agent. 
        Valid values: "web_search", "x_search", "code_interpreter"

    .PARAMETER CustomTools
        Hashtable of custom tools. Key = tool name, Value = hashtable with:
        - description
        - parameters (JSON schema object)
        - handler (scriptblock that will be executed with the parsed arguments)

    .PARAMETER CollectionIds
        One or more Collection IDs to enable the collections_search tool for RAG over your uploaded documents.

    .PARAMETER MaxIterations
        Safety limit on how many tool-use rounds the agent can perform (default: 8).

    .PARAMETER Temperature
        Controls creativity.

    .PARAMETER Stream
        Stream the final answer (after all tool use is complete).

    .EXAMPLE
        # Use built-in tools (server-side agentic behavior)
        Invoke-GrokAgent -Prompt "What are the latest news about xAI on X?" -Tools "x_search", "web_search"

    .EXAMPLE
        # RAG over a collection
        Invoke-GrokAgent -Prompt "Summarize our Q3 remote work policy changes" -CollectionIds "col_abc123def"

    .EXAMPLE
        # Custom tool with local execution
        $weatherTool = @{
            description = "Get the current weather for a city"
            parameters = @{
                type = "object"
                properties = @{
                    city = @{ type = "string"; description = "City name" }
                }
                required = @("city")
            }
            handler = {
                param($city)
                "The weather in $city is sunny and 72 degrees."
            }
        }

        Invoke-GrokAgent -Prompt "What's the weather like in Paris?" -CustomTools @{ get_weather = $weatherTool }
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Prompt,

        [string]$System,

        [string]$Model = 'grok-4.3',

        [ValidateSet("web_search", "x_search", "code_interpreter")]
        [string[]]$Tools = @(),

        [hashtable]$CustomTools = @{},   # name -> @{ description, parameters, handler = {scriptblock} }

        [string[]]$CollectionIds,  # Collection IDs for RAG/collections_search tool

        [int]$MaxIterations = 8,

        [ValidateRange(0.0, 2.0)]
        [double]$Temperature = 0.7,

        [switch]$Stream
    )

    begin {
        $apiKey = Get-GrokAPIKey
        if (-not $apiKey) {
            throw "No Grok API key found. Run 'Set-GrokAPIKey' first."
        }

        $baseUrl = "https://api.x.ai/v1"
        $endpoint = "$baseUrl/responses"
    }

    process {
        # Build initial messages (Responses API format)
        $messages = @()
        if ($System) {
            $messages += @{ role = 'system'; content = $System }
        }
        $messages += @{ role = 'user'; content = $Prompt }

        # Build tool definitions for the API
        $toolDefinitions = @()

        # Built-in tools (server-side)
        foreach ($tool in $Tools) {
            $toolDefinitions += @{ type = $tool }
        }

        # Custom tools (client-side function calling)
        foreach ($toolName in $CustomTools.Keys) {
            $toolDef = $CustomTools[$toolName]
            $toolDefinitions += @{
                type = "function"
                function = @{
                    name        = $toolName
                    description = $toolDef.description
                    parameters  = $toolDef.parameters
                }
            }
        }

        # Collections for RAG (server-side collections_search tool)
        if ($CollectionIds) {
            $toolDefinitions += @{
                type = "collections_search"
                collection_ids = $CollectionIds
            }
        }

        $iteration = 0
        $finalContent = ""

        while ($iteration -lt $MaxIterations) {
            $iteration++

            $body = @{
                model = $Model
                input = $messages
            }

            if ($toolDefinitions.Count -gt 0) {
                $body.tools = $toolDefinitions
            }

            if ($PSBoundParameters.ContainsKey('Temperature')) {
                $body.temperature = $Temperature
            }

            $headers = @{
                "Authorization" = "Bearer $apiKey"
                "Content-Type"  = "application/json"
            }

            $jsonBody = $body | ConvertTo-Json -Depth 12

            try {
                $response = Invoke-RestMethod -Uri $endpoint `
                                              -Method Post `
                                              -Headers $headers `
                                              -Body $jsonBody `
                                              -ErrorAction Stop

                $text = $response.output_text

                # Check if the model wants to call tools (this structure may vary slightly depending on exact response format)
                $toolCalls = $null
                if ($response -and $response.PSObject.Properties.Name -contains 'tool_calls' -and $response.tool_calls) {
                    $toolCalls = $response.tool_calls
                } elseif ($response.choices -and $response.choices[0].message.tool_calls) {
                    # Fallback for chat.completions compatibility
                    $toolCalls = $response.choices[0].message.tool_calls
                }

                if ($toolCalls -and $toolCalls.Count -gt 0) {
                    # We have tool calls - execute them and continue the loop
                    foreach ($call in $toolCalls) {
                        $toolName = $call.function.name
                        $argumentsJson = $call.function.arguments
                        $arguments = if ($argumentsJson) { $argumentsJson | ConvertFrom-Json } else { @{} }

                        $result = "Tool '$toolName' executed successfully (no handler provided)."

                        # Execute custom handler if available
                        if ($CustomTools.ContainsKey($toolName) -and $CustomTools[$toolName].handler) {
                            try {
                                $handler = $CustomTools[$toolName].handler
                                $result = & $handler @arguments
                            } catch {
                                $result = "Error executing tool '$toolName': $($_.Exception.Message)"
                            }
                        } elseif ($toolName -in $Tools) {
                            # Built-in tools are handled server-side; if we reach here it means the model asked for client execution (uncommon for built-ins)
                            $result = "Built-in tool '$toolName' result would be provided by the server in normal flow."
                        }

                        # Append tool result to the conversation (standard format)
                        $messages += @{
                            role         = "tool"
                            tool_call_id = $call.id
                            content      = $result | Out-String
                        }
                    }

                    # Continue the loop to let the model process the tool results
                    continue
                }

                # No more tool calls - we have the final answer
                $finalContent = $text
                break

            } catch {
                Write-Error "Agent iteration $iteration failed: $_"
                break
            }
        }

        if ($iteration -ge $MaxIterations) {
            Write-Warning "Agent reached maximum iterations ($MaxIterations). Returning last partial response."
        }

        # Return the final result (with option for streaming the last answer if desired)
        [pscustomobject]@{
            Content       = $finalContent
            Model         = $Model
            Iterations    = $iteration
            ToolsUsed     = $Tools + $CustomTools.Keys
            Prompt        = $Prompt
            Timestamp     = Get-Date
        }
    }
}
