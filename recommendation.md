# NYC Bike Share: Where the Morning Commute Strands Bikes

## Problem
In July 2026, weekday morning rides (7 to 10am) left Citi Bike stations badly lopsided. About 15% of stations (344 of 2,302) had a net imbalance of 300+ trips. Stations in the East Village, Upper West Side, and Hell's Kitchen (likely residential areas) lose bikes, while Midtown, Tribeca, and Penn Station-area stations (likely job centers) fill up.

## Key finding
The two sides behave differently.

- **Filled stations are concentrated.** 79 of 832 stations account for half of all pile-up, and 29 account for a quarter.
- **Drained stations are spread out.** It takes 164 of 1,447 stations to reach half of the shortfall, and 56 to reach a quarter.
- The pattern also reverses in the evening at all 8 of the most-drained stations, though not fully (W 59 St & 10 Ave loses 1,352 in the morning and regains 521).

## Recommendation
Start with the 29 filled stations and the 56 drained stations that each cover the first quarter of their side. Clearing docks at a few dozen hotspots like 9 Ave & W 33 St is cheap and high-impact. Reaching half of the drained shortfall takes about 164 stations, so a fixed route-based truck plan isn't enough there. Consider pairing trucks with rider incentives (such as rewards for returning bikes to drained stations) to cover the long tail. The incentive idea is a suggestion and was not tested in this data.

## Scale
About 5,300 bikes pile up per weekday morning at the 167 filled stations with a 300+ imbalance, and about 4,100 go missing from the 177 drained stations with a 300+ imbalance.

## Limitations
This measures net trip flow, not actual bike inventory. It covers one month, and July is peak season. The drained and filled totals may not match exactly because some trips end outside the 7 to 10am window or have a missing station. Residential and job-center labels are inferred from station locations, not from land-use data.

## Data and method
Citi Bike trip data for July 2026 (about 4.98 million rides after removing rides with missing stations), analyzed in SQLite. Net imbalance = arrivals minus departures at each station, weekdays 7 to 10am.
