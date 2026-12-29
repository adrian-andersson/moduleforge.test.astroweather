function Test-AWLaunchWindow
{
    <#
        .SYNOPSIS
            Tests whether space weather leaves a launch window clear.

        .DESCRIPTION
            Compares the forecast for a launch site and day with the highest Kp index the launch can accept, and returns
            true when the window is clear.

        .EXAMPLE
            Test-AWLaunchWindow -Site Baikonur

            #### DESCRIPTION
            Tests today's window at Baikonur.

            #### OUTPUT
            True, as its Kp index is 1.

        .EXAMPLE
            Test-AWLaunchWindow -Site Mahia -MaximumKpIndex 3

            #### DESCRIPTION
            Tests today's window at Mahia for a launch that needs calmer weather than usual.

            #### OUTPUT
            False, as its Kp index is 4.

        .NOTES
            Author: Adrian.Andersson
    #>

    [CmdletBinding()]
    [OutputType([bool])]
    PARAM(
        #The launch site
        [Parameter(Mandatory)]
        [string]$Site,
        #How many days from now: 0, the default, for today, up to 2
        [Parameter()]
        [ValidateRange(0, 2)]
        [int]$DaysAhead = 0,
        #The highest Kp index the launch can accept. 4 by default, the highest that isn't a storm
        [Parameter()]
        [ValidateRange(0, 9)]
        [int]$MaximumKpIndex = 4
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
    }
    process{
        #A site with no forecast stops here: neither true nor false would be an honest answer
        $forecast = Get-AWForecast -Site $Site -DaysAhead $DaysAhead -ErrorAction Stop
        write-verbose "$($forecast.Site) has a Kp index of $($forecast.KpIndex), and the launch accepts up to $MaximumKpIndex"
        $forecast.KpIndex -le $MaximumKpIndex
    }
}
