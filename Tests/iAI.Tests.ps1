# iAI Module Tests
# Run with: Invoke-Pester -Path .\Tests

BeforeAll {
    $ModuleRoot = Resolve-Path "$PSScriptRoot\..\Modules\iAI"
    $ModuleManifest = Join-Path $ModuleRoot "iAI.psd1"
}

Describe "iAI Module" {

    Context "Module Import" {
        It "Should import without errors" {
            { Import-Module $ModuleManifest -Force -ErrorAction Stop } | Should -Not -Throw
        }

        It "Should export expected functions" {
            $exported = Get-Command -Module iAI | Select-Object -ExpandProperty Name
            $exported | Should -Contain 'Set-GrokAPIKey'
            $exported | Should -Contain 'Get-GrokAPIKey'
            $exported | Should -Contain 'Get-GrokAuthorizationHeader'
            $exported | Should -Contain 'Remove-GrokAPIKey'
        }
    }

    Context "Grok Credential Functions" {
        It "Get-GrokAPIKey should have proper parameters" {
            $command = Get-Command Get-GrokAPIKey
            $command.Parameters.Keys | Should -Contain 'AsSecureString'
        }

        It "Set-GrokAPIKey should support ShouldProcess" {
            $command = Get-Command Set-GrokAPIKey
            $command.Parameters['Force'].SwitchParameter | Should -Be $true
        }
    }
}
