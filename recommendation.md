# NYC Bike Share: Where the Morning Commute Strands Bikes

## Question
During the weekday morning commute (7 to 10am), which Citi Bike stations lose bikes, which fill up, and how concentrated is the problem?

## Data and method
Citi Bike trip data for July 2026: 4,993,137 rides. After dropping 869 rides that started before July 1 and 16,699 rides missing a start or end station name, 4,975,569 rides remain. Analysis is in SQLite (see queries.sql).

For each station, net imbalance = arrivals minus departures on weekdays between 7:00 and 9:59am. The weekday is taken from the date the ride started. Stations are identified by name. The data has 23 weekdays, including Friday July 3 (the observed July 4 holiday) and Monday July 6, which had unusually low ridership.

## Findings
**Size of the imbalance.** 344 of 2,302 stations (about 15%) had a net morning imbalance of 300 or more trips over the month, which is about 13 or more per weekday morning. 177 stations lose bikes and 167 gain them. The 300 cutoff is my own choice. The largest single stations are 9 Ave & W 33 St (+2,905 over the month, about 126 per weekday morning) and W 43 St & 10 Ave (-1,541, about 67 per weekday morning).

**Where.** The most-drained stations are mostly in the East Village, Hell's Kitchen, and the Upper West Side (likely residential areas). The most-filled stations are mostly in Midtown, Tribeca, and the Flatiron area (likely job centers). These area labels come from station names and general knowledge of NYC, not from land-use data.

**Concentration.** Roughly 10% of stations on each side account for half of that side's imbalance.

| Share of imbalance | Filled (832 stations) | Drained (1,447 stations) |
|---|---|---|
| 25% | 29 (3.5%) | 56 (3.9%) |
| 50% | 79 (9.5%) | 164 (11.3%) |
| 75% | 173 (20.8%) | 372 (25.7%) |

**Evening.** All 8 of the most-drained stations see more arrivals than departures from 4 to 7pm. For 7 of the 8 the evening gain is smaller than the morning loss (for example W 59 St & 10 Ave: -1,352 in the morning, +521 in the evening). At FDR Drive & E 35 St it is larger (-1,240 and +1,538). The evening window covers different trips, so this is not a count of bikes returning.

**Scale.** Across the 177 drained and 167 filled stations that pass the cutoff, about 4,100 net departures and about 5,300 net arrivals per weekday morning, averaged over all 23 weekdays. Excluding the July 3 holiday and the unusually quiet July 6, the averages are about 4,400 and about 5,700.

## Recommendation
Rank stations by morning imbalance and work down the list. The top 29 filled and top 56 drained stations cover a quarter of each side's imbalance, and about 240 stations (79 filled plus 164 drained) cover half. Possible levers are restocking top drained stations before the rush, clearing docks at top filled stations, and rider incentives for returning bikes to drained stations. These are suggestions only. This analysis does not measure cost, truck capacity, or whether incentives would work.

## Limitations
- Measures net trip flow, not actual bike inventory or unmet demand.
- One month of data, and July is peak season.
- A ride counts as a departure at its start and an arrival at its end, so a ride that starts inside the window and ends after it counts only as a departure. Across the whole system the window has 660,352 departures and 645,569 arrivals, which accounts for the gap (about 14,800) between the drained total (180,253) and the filled total (165,462).
- The averages per morning include July 3 (holiday) and July 6 (unusually low ridership).
- Station names are used as identifiers, and area labels are inferred.
