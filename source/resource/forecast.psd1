# Made-up space weather for each launch site, for today and the two days after it. Fixed on purpose: a module that
# depends on this one can test against these values, with no network and the same answer every day.
#   SolarWind  its speed, in km/s
#   KpIndex    how disturbed the Earth's magnetic field is, from 0 to 9
@{
    'Baikonur' = @(
        @{ SolarWind = 340; KpIndex = 1 }
        @{ SolarWind = 410; KpIndex = 3 }
        @{ SolarWind = 520; KpIndex = 4 }
    )
    'Kourou' = @(
        @{ SolarWind = 700; KpIndex = 7 }
        @{ SolarWind = 610; KpIndex = 5 }
        @{ SolarWind = 430; KpIndex = 3 }
    )
    'Mahia' = @(
        @{ SolarWind = 480; KpIndex = 4 }
        @{ SolarWind = 390; KpIndex = 2 }
        @{ SolarWind = 360; KpIndex = 2 }
    )
}
