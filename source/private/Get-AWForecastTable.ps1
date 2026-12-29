function Get-AWForecastTable
{
    <#
        .SYNOPSIS
            Reads the fixed forecast that ships with the module.

        .DESCRIPTION
            Reads forecast.psd1 from the module's resource folder, and returns its table: each launch site's name, with
            its solar wind speed and Kp index for today and the two days after it.

        .EXAMPLE
            Get-AWForecastTable

            #### DESCRIPTION
            Reads the whole table.

            #### OUTPUT
            A hashtable with a key for each launch site.

        .NOTES
            Author: Adrian.Andersson
    #>

    [CmdletBinding()]
    [OutputType([hashtable])]
    PARAM()
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
    }
    process{
        #A test loads this from source/private, so it says where the resource folder is
        $resourceFolder = if($mockPsScriptRoot){ Join-Path -Path $mockPsScriptRoot -ChildPath 'resource' }else{ Join-Path -Path $PSScriptRoot -ChildPath 'resource' }
        Import-PowerShellDataFile -LiteralPath (Join-Path -Path $resourceFolder -ChildPath 'forecast.psd1') -ErrorAction Stop
    }
}
