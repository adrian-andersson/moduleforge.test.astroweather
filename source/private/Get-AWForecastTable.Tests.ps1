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
    $functionName = 'Get-AWForecastTable'
    $dependencies = & (Join-Path -Path $projectRoot -ChildPath 'scripts' -AdditionalChildPath 'Get-MFTestDependency.ps1') -SourcePath $sourcePath -Name @(
        "$functionName.ps1"
    )
    $dependencies.ForEach{ . $_ }
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Get-AWForecastTable' {
    It 'Has three days of readings for every launch site' {
        $table = Get-AWForecastTable
        $table.Keys | Sort-Object | Should -Be @('Baikonur', 'Kourou', 'Mahia')
        foreach($site in $table.Keys)
        {
            $table[$site].Count | Should -Be 3 -Because "$site needs today and the two days after it"
            $table[$site].KpIndex | ForEach-Object { $_ | Should -BeIn (0..9) }
            $table[$site].SolarWind | Should -Not -Contain $null
        }
    }

    It 'Fails when the forecast file is missing, rather than giving an empty forecast' {
        $mockPsScriptRoot = (New-Item -ItemType Directory -Path (Join-Path -Path $TestDrive -ChildPath 'no resource')).FullName
        { Get-AWForecastTable } | Should -Throw '*forecast.psd1*'
    }
}
