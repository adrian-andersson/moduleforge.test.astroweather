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
    $functionName = 'Get-AWForecast'
    $dependencies = & (Join-Path -Path $projectRoot -ChildPath 'scripts' -AdditionalChildPath 'Get-MFTestDependency.ps1') -SourcePath $sourcePath -Name @(
        'Get-AWForecastTable.ps1'
        "$functionName.ps1"
    )
    $dependencies.ForEach{ . $_ }
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Get-AWForecast' {
    Context 'With its own table' {
        BeforeAll{
            Mock Get-AWForecastTable {
                @{
                    'Alpha' = @( @{ SolarWind = 300; KpIndex = 3 }, @{ SolarWind = 400; KpIndex = 4 }, @{ SolarWind = 500; KpIndex = 5 } )
                    'Beta' = @( @{ SolarWind = 310; KpIndex = 0 }, @{ SolarWind = 320; KpIndex = 0 }, @{ SolarWind = 330; KpIndex = 9 } )
                }
            }
        }

        It 'Gives every site and day, in order, when neither is given' {
            $result = Get-AWForecast
            $result.ForEach{ "$($_.Site) $($_.DaysAhead)" } | Should -Be @('Alpha 0', 'Alpha 1', 'Alpha 2', 'Beta 0', 'Beta 1', 'Beta 2')
        }

        It 'Gives <Condition> for a Kp index of <Kp>' -ForEach @(
            @{ Kp = 3; Day = 0; Condition = 'Quiet' }
            @{ Kp = 4; Day = 1; Condition = 'Unsettled' }
            @{ Kp = 5; Day = 2; Condition = 'Storm' }
        ) {
            $result = Get-AWForecast -Site 'Alpha' -DaysAhead $Day
            $result.KpIndex | Should -Be $Kp
            $result.Condition | Should -Be $Condition
        }

        It 'Takes sites from the pipeline, and gives their names as the table spells them' {
            $result = 'beta', 'ALPHA' | Get-AWForecast -DaysAhead 0
            $result.Site | Should -BeExactly @('Beta', 'Alpha')
        }

        It 'Names the sites it has when one is unknown, and still gives the others' {
            $result = Get-AWForecast -Site 'Nowhere', 'Beta' -DaysAhead 0 -ErrorVariable problem -ErrorAction SilentlyContinue
            $result.Site | Should -Be 'Beta'
            $problem[0].Exception.Message | Should -BeLike "*'Nowhere'*Alpha, Beta*"
        }
    }

    It 'Gives the fixed forecast other modules test against' {
        $result = Get-AWForecast -Site 'Kourou' -DaysAhead 0
        $result.SolarWind | Should -Be 700
        $result.KpIndex | Should -Be 7
        $result.Condition | Should -Be 'Storm'
    }
}
