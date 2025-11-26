# Design-Prinzipien für Fix-PSModulePath

## Leitprinzipien

### 1. Simulation als Default

**Grundregel**: Keine Änderungen ohne explizite Bestätigung.

```powershell
# ❌ FALSCH - Sofort ändern
.\Fix-PSModulePath.ps1  # Ändert direkt die Umgebungsvariable

# ✅ RICHTIG - Erst zeigen, dann ändern
.\Fix-PSModulePath.ps1         # Zeigt nur, was passieren würde
.\Fix-PSModulePath.ps1 -Apply  # Führt Änderungen aus
```

**Warum?**
- Umgebungsvariablen-Änderungen sind weitreichend
- User soll verstehen, was passiert, bevor es passiert
- Principle of Least Surprise

### 2. User-Level statt Machine-Level

**Grundregel**: Minimale Berechtigungen, maximale Kontrolle.

```powershell
# ❌ FALSCH - Machine-Level (benötigt Admin)
[System.Environment]::SetEnvironmentVariable("PSModulePath", $path, "Machine")

# ✅ RICHTIG - User-Level (keine Admin-Rechte nötig)
[System.Environment]::SetEnvironmentVariable("PSModulePath", $path, "User")
```

**Warum?**
- Kein Admin-Prompt nötig
- Betrifft nur den aktuellen User
- Einfacher rückgängig zu machen

### 3. Interaktive Bestätigung für destruktive Operationen

**Grundregel**: Löschen nur mit expliziter Bestätigung.

```powershell
# ❌ FALSCH - Stillschweigend löschen
Remove-Item $oneDriveFolder -Recurse -Force

# ✅ RICHTIG - Mit Bestätigung
$confirm = Read-Host "Löschen: $folder ? (ja/nein)"
if ($confirm -match '^(ja|j|yes|y)$') {
    Remove-Item $folder -Recurse -Force
}
```

**Warum?**
- Module können wichtig sein
- Keine versehentlichen Datenverluste
- User behält Kontrolle

### 4. Transparenz durch Farbcodierung

**Grundregel**: Visuelles Feedback zeigt Änderungen klar an.

- **Rot**: OneDrive-Pfade (werden entfernt)
- **Grün**: Neue/sichere Pfade
- **Gelb**: Warnungen, Hinweise
- **Cyan**: Überschriften

**Warum?**
- Sofortige visuelle Erfassung
- Kein Durchlesen langer Listen nötig
- Fehler fallen sofort auf

## Projekt-spezifische Entscheidungen

### Feste Zielpfade statt Konfiguration

```powershell
# ❌ VERWORFEN - Konfigurierbarer Pfad
param([string]$NewModulePath = "C:\PowerShell\Modules")

# ✅ GEWÄHLT - Feste, sinnvolle Pfade
$newPaths = @{
    "PowerShell"       = Join-Path $env:LOCALAPPDATA "PowerShell\Modules"
    "WindowsPowerShell" = Join-Path $env:LOCALAPPDATA "WindowsPowerShell\Modules"
}
```

**Begründung**: `$env:LOCALAPPDATA` ist der Standard-Ort für User-spezifische Daten. Konfigurierbarkeit würde nur Komplexität ohne Nutzen bringen.

### Cleanup nur mit Apply

```powershell
# ❌ FALSCH - Cleanup allein möglich
.\Fix-PSModulePath.ps1 -Cleanup  # Löscht ohne PSModulePath zu ändern

# ✅ RICHTIG - Cleanup erfordert Apply
.\Fix-PSModulePath.ps1 -Apply -Cleanup  # Beides zusammen
```

**Begründung**: Es macht keinen Sinn, OneDrive-Ordner zu löschen, ohne gleichzeitig die PSModulePath zu korrigieren.

## Merksatz

> **"Zeigen vor Ändern, Fragen vor Löschen."**
