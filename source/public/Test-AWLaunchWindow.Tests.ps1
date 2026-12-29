[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    #Walk up from this test to the project root, so it runs the same from any working directory, wherever the test is
    $projectRoot = $PSScriptRoot
    while(!(Test-Path (Join-Path -Path $projectRoot -ChildPath 'moduleForgeConfig.xml'))){ $projectRoot = Split-Path -Path $projectRoot -Parent; if(!$projectRoot){ throw 'Unable to find moduleForgeConfig.xml above this test' } }
    $sourcePath = Join-Path -Path $projectRoot -ChildPath 'source'
    #Functions that read source/resource use this in place of the built module's folder
    $mockPsScriptRoot = $sourcePath

    #The function under test, and anything it needs, by file name anywhere under source/, loaded in this order.
    #Put the files it depends on before it. Throws if a name is missing or found more than once
    $functionName = 'Test-AWLaunchWindow'
    $dependencies = & (Join-Path -Path $projectRoot -ChildPath 'scripts' -AdditionalChildPath 'Get-MFTestDependency.ps1') -SourcePath $sourcePath -Name @(
        'Get-AWForecastTable.ps1'
        'Get-AWForecast.ps1'
        "$functionName.ps1"
    )
    $dependencies.ForEach{ . $_ }
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Test-AWLaunchWindow' {
    BeforeAll{
        Mock Get-AWForecastTable {
            @{ 'Alpha' = @( @{ SolarWind = 400; KpIndex = 4 }, @{ SolarWind = 500; KpIndex = 5 }, @{ SolarWind = 300; KpIndex = 1 } ) }
        }
    }

    It 'Is clear up to the highest Kp index that is not a storm, and not above it' {
        Test-AWLaunchWindow -Site 'Alpha' | Should -BeExactly $true
        Test-AWLaunchWindow -Site 'Alpha' -DaysAhead 1 | Should -BeExactly $false
    }

    It 'Uses the limit it is given' {
        Test-AWLaunchWindow -Site 'Alpha' -MaximumKpIndex 3 | Should -BeExactly $false
        Test-AWLaunchWindow -Site 'Alpha' -DaysAhead 1 -MaximumKpIndex 5 | Should -BeExactly $true
    }

    It 'Fails for a site with no forecast, rather than calling its window clear or not' {
        { Test-AWLaunchWindow -Site 'Nowhere' } | Should -Throw "*'Nowhere'*"
    }
}
