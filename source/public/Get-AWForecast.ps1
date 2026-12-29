function Get-AWForecast
{
    <#
        .SYNOPSIS
            Gets the space weather forecast for one or more launch sites.

        .DESCRIPTION
            Gives the solar wind speed, the Kp index and the conditions they add up to, for today and the two days after
            it. The forecast is made up, and fixed: it ships with the module, so it's the same every day and needs no
            network.

            The conditions come from the Kp index: Quiet below 4, Unsettled at 4, and Storm from 5.

        .EXAMPLE
            Get-AWForecast

            #### DESCRIPTION
            Gets every launch site's forecast, for all three days.

            #### OUTPUT
            An object for each site and day, with Site, DaysAhead, SolarWind, KpIndex and Condition.

        .EXAMPLE
            Get-AWForecast -Site Kourou -DaysAhead 0

            #### DESCRIPTION
            Gets today's forecast for one site.

            #### OUTPUT
            One object: Kourou, with a Kp index of 7, so a Condition of Storm.

        .NOTES
            Author: Adrian.Andersson
    #>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    PARAM(
        #The launch sites to get. Every site when not given
        [Parameter(ValueFromPipeline)]
        [string[]]$Site,
        #How many days from now: 0 for today, up to 2. Every day when not given
        [Parameter()]
        [ValidateRange(0, 2)]
        [int[]]$DaysAhead = @(0, 1, 2)
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
        $table = Get-AWForecastTable
    }
    process{
        $names = if($Site){ $Site }else{ $table.Keys | Sort-Object }
        foreach($name in $names)
        {
            #The table's own spelling, so the output is the same however the name was typed
            $known = $table.Keys | Where-Object { $_ -eq $name }
            if(!$known)
            {
                Write-Error -Message "No forecast for '$name'. The launch sites are: $(($table.Keys | Sort-Object) -join ', ')" -Category ObjectNotFound -TargetObject $name
                continue
            }
            foreach($day in $DaysAhead)
            {
                $reading = $table[$known][$day]
                [PSCustomObject]@{
                    PSTypeName = 'AstroWeather.Forecast'
                    Site = $known
                    DaysAhead = $day
                    SolarWind = $reading.SolarWind
                    KpIndex = $reading.KpIndex
                    Condition = if($reading.KpIndex -ge 5){ 'Storm' }elseif($reading.KpIndex -eq 4){ 'Unsettled' }else{ 'Quiet' }
                }
            }
        }
    }
}
