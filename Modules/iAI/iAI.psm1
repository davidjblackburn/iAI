# iAI Module
# Grok (xAI) and other AI utilities for PowerShell.

# Load every .ps1 file under Public (recursively)
Get-ChildItem -Path $PSScriptRoot\Public -Filter *.ps1 -Recurse | 
    ForEach-Object { 
        try { 
            . $_.FullName 
        } catch { 
            Write-Warning "Failed to load $($_.Name): $_" 
        } 
    }

# Export everything that was loaded from Public
Export-ModuleMember -Function * -Alias * -Variable *
