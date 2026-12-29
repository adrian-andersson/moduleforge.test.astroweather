<#
    Build test: calls the installed module's commands the way another module would. AstroControlTower depends on the
    fixed values checked here, so a change to one is a breaking change.
#>
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    Import-Module AstroWeather -Force -ErrorAction Stop
}

AfterAll{
    Remove-Module AstroWeather -Force -ErrorAction Ignore
}

Describe 'AstroWeather, installed' {
    It 'Reads the forecast that ships in the package' {
        $result = AstroWeather\Get-AWForecast -Site 'Kourou' -DaysAhead 0
        $result.SolarWind | Should -Be 700
        $result.KpIndex | Should -Be 7
        $result.Condition | Should -Be 'Storm'
    }

    It 'Says which launch windows are clear' {
        AstroWeather\Test-AWLaunchWindow -Site 'Baikonur' | Should -BeExactly $true
        AstroWeather\Test-AWLaunchWindow -Site 'Kourou' | Should -BeExactly $false
    }
}
