# Pester Tests für Fix-PSModulePath
BeforeAll {
    . $PSScriptRoot\Fix-PSModulePath.ps1
}

Describe "Test-OneDrivePath" {
    Context "Erkennt OneDrive-Pfade" {
        It "Erkennt persönliches OneDrive" {
            Test-OneDrivePath "C:\Users\Test\OneDrive\Documents" | Should -Be $true
        }

        It "Erkennt Business OneDrive mit Firmennamen" {
            Test-OneDrivePath "C:\Users\Test\OneDrive - Firma AG\Dokumente" | Should -Be $true
        }

        It "Erkennt OneDrive mit Leerzeichen im Firmennamen" {
            Test-OneDrivePath "C:\Users\Test\OneDrive - Meine Firma GmbH\PowerShell\Modules" | Should -Be $true
        }

        It "Ist case-insensitive" {
            Test-OneDrivePath "C:\Users\Test\ONEDRIVE\Documents" | Should -Be $true
            Test-OneDrivePath "C:\Users\Test\onedrive\Documents" | Should -Be $true
        }
    }

    Context "Erkennt Nicht-OneDrive-Pfade" {
        It "Erkennt lokalen AppData-Pfad als nicht-OneDrive" {
            Test-OneDrivePath "C:\Users\Test\AppData\Local\PowerShell\Modules" | Should -Be $false
        }

        It "Erkennt Program Files als nicht-OneDrive" {
            Test-OneDrivePath "C:\Program Files\PowerShell\Modules" | Should -Be $false
        }

        It "Erkennt OneDriveTemp nicht als OneDrive" {
            Test-OneDrivePath "C:\Users\Test\OneDriveTemp\Modules" | Should -Be $false
        }

        It "Erkennt leeren String als nicht-OneDrive" {
            Test-OneDrivePath "" | Should -Be $false
        }
    }
}

Describe "Get-NewModulePaths" {
    It "Gibt Hashtable mit zwei Einträgen zurück" {
        $paths = Get-NewModulePaths
        $paths | Should -BeOfType [hashtable]
        $paths.Count | Should -Be 2
    }

    It "Enthält PowerShell-Pfad in LocalAppData" {
        $paths = Get-NewModulePaths
        $paths["PowerShell"] | Should -BeLike "*\AppData\Local\PowerShell\Modules"
    }

    It "Enthält WindowsPowerShell-Pfad in LocalAppData" {
        $paths = Get-NewModulePaths
        $paths["WindowsPowerShell"] | Should -BeLike "*\AppData\Local\WindowsPowerShell\Modules"
    }
}

Describe "Get-CleanedModulePath" {
    BeforeAll {
        $testNewPaths = @{
            "PowerShell" = "C:\Test\PowerShell\Modules"
            "WindowsPowerShell" = "C:\Test\WindowsPowerShell\Modules"
        }
    }

    Context "Filtert OneDrive-Pfade" {
        It "Entfernt OneDrive-Pfade aus dem Ergebnis" {
            $input = "C:\Users\Test\OneDrive\Documents\PowerShell\Modules;C:\Program Files\PowerShell\Modules"
            $result = Get-CleanedModulePath -CurrentPath $input -NewPaths $testNewPaths

            $result.FinalPaths | Should -Not -Contain "C:\Users\Test\OneDrive\Documents\PowerShell\Modules"
            $result.FinalPaths | Should -Contain "C:\Program Files\PowerShell\Modules"
        }

        It "Behält alle Nicht-OneDrive-Pfade" {
            $input = "C:\Path1;C:\Users\Test\OneDrive\Docs;C:\Path2"
            $result = Get-CleanedModulePath -CurrentPath $input -NewPaths $testNewPaths

            $result.FinalPaths | Should -Contain "C:\Path1"
            $result.FinalPaths | Should -Contain "C:\Path2"
        }
    }

    Context "Fügt neue Pfade hinzu" {
        It "Fügt neue Pfade am Anfang hinzu" {
            $input = "C:\ExistingPath"
            $result = Get-CleanedModulePath -CurrentPath $input -NewPaths $testNewPaths

            $result.FinalPaths[0] | Should -BeIn $testNewPaths.Values
            $result.FinalPaths[-1] | Should -Be "C:\ExistingPath"
        }

        It "Fügt bereits vorhandene Pfade nicht doppelt hinzu" {
            $input = "C:\Test\PowerShell\Modules;C:\Other"
            $result = Get-CleanedModulePath -CurrentPath $input -NewPaths $testNewPaths

            $count = ($result.FinalPaths | Where-Object { $_ -eq "C:\Test\PowerShell\Modules" }).Count
            $count | Should -Be 1
        }
    }

    Context "Behandelt Randfälle" {
        It "Behandelt leeren Input" {
            $result = Get-CleanedModulePath -CurrentPath "" -NewPaths $testNewPaths

            $result.CurrentPaths.Count | Should -Be 0
            $result.FinalPaths.Count | Should -Be 2
        }

        It "Behandelt null Input" {
            $result = Get-CleanedModulePath -CurrentPath $null -NewPaths $testNewPaths

            $result.CurrentPaths.Count | Should -Be 0
            $result.FinalPaths.Count | Should -Be 2
        }

        It "Erzeugt korrekten NewUserPath String" {
            $input = "C:\Path1;C:\Path2"
            $result = Get-CleanedModulePath -CurrentPath $input -NewPaths $testNewPaths

            $result.NewUserPath | Should -Match ";"
            $result.NewUserPath.Split(';').Count | Should -Be 4
        }
    }
}
