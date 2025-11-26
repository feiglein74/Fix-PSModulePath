# Changelog

Alle wichtigen Änderungen an diesem Projekt werden hier dokumentiert.

Format basiert auf [Keep a Changelog](https://keepachangelog.com/de/1.0.0/),
Versionierung folgt [Semantic Versioning](https://semver.org/lang/de/).

## [1.2.0] - 2025-11-26

### Hinzugefügt
- PSScriptAnalyzer-Test (prüft Best Practices)

### Geändert
- Funktionsnamen auf Singular: `Get-NewModulePath`, `Get-OneDriveModulePath` (PSScriptAnalyzer-Konvention)
- Script mit UTF-8 BOM gespeichert (für Umlaute)

## [1.1.0] - 2025-11-26

### Hinzugefügt
- Pester Tests (18 Tests für alle Kernfunktionen)
- Script ist jetzt testbar (Funktionen via dot-sourcing ladbar)
- Neue Funktionen: `Get-NewModulePath`, `Get-CleanedModulePath`, `Invoke-PSModulePathFix`
- Funktion `Is-OneDrivePath` umbenannt zu `Test-OneDrivePath` (PowerShell-Konvention)

## [1.0.0] - 2025-11-26

### Geändert
- Komplette Überarbeitung: User-Level statt Machine-Level PSModulePath
- Neuer Zielpfad: `$env:LOCALAPPDATA` statt `C:\PowerShell\Modules`
- Vereinfachte Parameter: nur noch `-Apply` und `-Cleanup`

### Entfernt
- `-NewModulePath` Parameter (feste Pfade reichen aus)
- `-Simulate` Parameter (ist jetzt Default)
- Logging nach `$env:ProgramData` (nicht mehr nötig)
- Alte Script-Versionen (v1, v2, v3)

## [0.x] - Frühere Versionen

Experimentelle Versionen mit Machine-Level Änderungen - verworfen.
