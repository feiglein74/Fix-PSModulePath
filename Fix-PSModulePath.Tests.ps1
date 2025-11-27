#Requires -Modules Pester
# Pester Tests für Fix-PSModulePath
BeforeAll {
    . $PSScriptRoot\Fix-PSModulePath.ps1
}

Describe "PSScriptAnalyzer" {
    It "Keine Fehler oder Warnungen (außer Write-Host)" {
        $results = Invoke-ScriptAnalyzer -Path $PSScriptRoot\Fix-PSModulePath.ps1 -ExcludeRule PSAvoidUsingWriteHost
        $results | Should -BeNullOrEmpty
    }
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

Describe "Get-NewModulePath" {
    It "Gibt Hashtable mit zwei Einträgen zurück" {
        $paths = Get-NewModulePath
        $paths | Should -BeOfType [hashtable]
        $paths.Count | Should -Be 2
    }

    It "Enthält PowerShell-Pfad in LocalAppData" {
        $paths = Get-NewModulePath
        $paths["PowerShell"] | Should -BeLike "*\AppData\Local\PowerShell\Modules"
    }

    It "Enthält WindowsPowerShell-Pfad in LocalAppData" {
        $paths = Get-NewModulePath
        $paths["WindowsPowerShell"] | Should -BeLike "*\AppData\Local\WindowsPowerShell\Modules"
    }
}

Describe "Get-CleanedModulePath" {
    BeforeAll {
        $script:testNewPaths = @{
            "PowerShell" = "C:\Test\PowerShell\Modules"
            "WindowsPowerShell" = "C:\Test\WindowsPowerShell\Modules"
        }
    }

    Context "Filtert OneDrive-Pfade" {
        It "Entfernt OneDrive-Pfade aus dem Ergebnis" {
            $inputPath = "C:\Users\Test\OneDrive\Documents\PowerShell\Modules;C:\Program Files\PowerShell\Modules"
            $result = Get-CleanedModulePath -CurrentPath $inputPath -NewPaths $testNewPaths

            $result.FinalPaths | Should -Not -Contain "C:\Users\Test\OneDrive\Documents\PowerShell\Modules"
            $result.FinalPaths | Should -Contain "C:\Program Files\PowerShell\Modules"
        }

        It "Behält alle Nicht-OneDrive-Pfade" {
            $inputPath = "C:\Path1;C:\Users\Test\OneDrive\Docs;C:\Path2"
            $result = Get-CleanedModulePath -CurrentPath $inputPath -NewPaths $testNewPaths

            $result.FinalPaths | Should -Contain "C:\Path1"
            $result.FinalPaths | Should -Contain "C:\Path2"
        }
    }

    Context "Fügt neue Pfade hinzu" {
        It "Fügt neue Pfade am Anfang hinzu" {
            $inputPath = "C:\ExistingPath"
            $result = Get-CleanedModulePath -CurrentPath $inputPath -NewPaths $testNewPaths

            $result.FinalPaths[0] | Should -BeIn $testNewPaths.Values
            $result.FinalPaths[-1] | Should -Be "C:\ExistingPath"
        }

        It "Fügt bereits vorhandene Pfade nicht doppelt hinzu" {
            $inputPath = "C:\Test\PowerShell\Modules;C:\Other"
            $result = Get-CleanedModulePath -CurrentPath $inputPath -NewPaths $testNewPaths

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
            $inputPath = "C:\Path1;C:\Path2"
            $result = Get-CleanedModulePath -CurrentPath $inputPath -NewPaths $testNewPaths

            $result.NewUserPath | Should -Match ";"
            $result.NewUserPath.Split(';').Count | Should -Be 4
        }
    }
}
