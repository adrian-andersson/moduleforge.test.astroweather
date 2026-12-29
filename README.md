# AstroWeather

Space weather for launch planning, in PowerShell: a solar forecast for each launch site, and whether a launch window is clear.

This is a test module for [ModuleForge](https://github.com/adrian-andersson/ModuleForge). It's an ordinary project, built, tested and released as ModuleForge sets one up, and something small for other test modules to depend on. The forecast is made up, and fixed, so it's the same every day and needs no network.

## Commands

| Command | Does |
| --- | --- |
| `Get-AWForecast` | Gives the solar wind, Kp index and conditions for one or more launch sites, today and the two days after |
| `Test-AWLaunchWindow` | Says whether a site's window is clear, for the highest Kp index a launch can accept |

```powershell
Get-AWForecast -Site Kourou
Test-AWLaunchWindow -Site Mahia -DaysAhead 1
```

The launch sites are Baikonur, Kourou and Mahia.

## Working on it

See [CONVENTIONS.md](CONVENTIONS.md).
