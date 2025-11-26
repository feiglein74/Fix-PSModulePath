# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

PowerShell utility script to fix PSModulePath issues on Windows. Removes OneDrive-related module paths and redirects them to stable local locations in `$env:LOCALAPPDATA`.

## Script Overview

`Fix-PSModulePath.ps1` - Single-file utility with two modes:

1. **Simulation mode** (default): Previews changes without applying them
2. **Apply mode** (`-Apply`): Modifies User-level PSModulePath and optionally cleans up OneDrive folders (`-Cleanup`)

### New Module Paths

The script redirects modules to:
- `$env:LOCALAPPDATA\PowerShell\Modules`
- `$env:LOCALAPPDATA\WindowsPowerShell\Modules`

### Key Features

- Sets `PSModulePath` at **User level** using `[System.Environment]::SetEnvironmentVariable()`
- OneDrive detection via regex pattern `(?i)\\OneDrive( - [^\\]+)?(\\|$)`
- Multi-language support: English ("Documents") and German ("Dokumente")
- Interactive cleanup with confirmation prompts

## Usage

```powershell
# Simulation (default - no changes)
.\Fix-PSModulePath.ps1

# Apply changes to PSModulePath
.\Fix-PSModulePath.ps1 -Apply

# Apply changes and delete OneDrive module folders (with confirmation)
.\Fix-PSModulePath.ps1 -Apply -Cleanup
```

Restart PowerShell after execution for changes to take effect.
