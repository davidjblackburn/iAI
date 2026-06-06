#
# Module manifest for module 'iAI'
#

@{
# Script module or binary module file associated with this manifest.
RootModule = 'iAI.psm1'

# Version number of the module.
ModuleVersion = '0.2.0'

# ID used to uniquely identify this module
GUID = '01898b31-05c4-407c-a28c-4eee652ba856'

# Author of this module
Author = 'David J. Blackburn'

# Company or vendor of this module
CompanyName = 'Blackburn'

# Copyright statement for this module
Copyright = '(c) 2026 dblackburn. All rights reserved.'

# Description of the functionality provided by this module
Description = 'Grok (xAI) integration for PowerShell: chat, agents with tool calling, vision, image/video generation, RAG via collections, voice (TTS/STT), and secure credential management.'

# Minimum version of the Windows PowerShell engine required by this module
# PowerShellVersion = '5.1'

# Name of the Windows PowerShell host required by this module
# PowerShellHostName = ''

# Minimum version of the Windows PowerShell host required by this module
# PowerShellHostVersion = ''

# Minimum version of Microsoft .NET Framework required by this module
# DotNetFrameworkVersion = ''

# Minimum version of the common language runtime (CLR) required by this module
# CLRVersion = ''

# Processor architecture (None, X86, Amd, Amd64) required by this module
# ProcessorArchitecture = ''

# Modules that must be imported into the global environment prior to importing this module
# RequiredModules = @()

# Assemblies that must be loaded prior to importing this module
# RequiredAssemblies = @()

# Script files (.ps1) that are run in the caller's environment prior to importing this module.
# ScriptsToProcess = @()

# Type files (.ps1xml) to be loaded when importing this module
# TypesToProcess = @()

# Format files (.ps1xml) to be loaded when importing this module
# FormatsToProcess = @()

# Functions to export from this module
FunctionsToExport = '*'

# Cmdlets to export from this module
CmdletsToExport = '*'

# Variables to export from this module
VariablesToExport = '*'

# Aliases to export from this module
AliasesToExport = '*'

# List of all modules packaged with this module
# ModuleList = @()

# List of all files packaged with this module
# FileList = @()

# Private data to pass to the module specified in RootModule/ModuleToProcess
PrivateData = @{

    PSData = @{

        # Tags applied to this module. These help with module discovery.
        Tags = @('Grok', 'xAI', 'AI', 'API', 'Credentials', 'OpenAI', 'PowerShell')

        # A URL to the license for this module.
        LicenseUri = 'https://github.com/davidjblackburn/iAI/blob/main/LICENSE'

        # A URL to the main website for this project.
        ProjectUri = 'https://github.com/davidjblackburn/iAI'

        # ReleaseNotes of this module
        ReleaseNotes = 'See CHANGELOG.md for full release notes.'

        # Prerelease string
        # Prerelease = 'alpha'

        # Icon URI
        # IconUri = ''

    } # End of PSData hashtable

} # End of PrivateData hashtable

# HelpInfo URI of this module
# HelpInfoURI = ''

# Default prefix for commands exported from this module. Override the default prefix using Import-Module -Prefix.
# DefaultCommandPrefix = ''

}
