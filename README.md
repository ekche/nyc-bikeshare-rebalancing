# NYC Bike Share: Where the Morning Commute Strands Bikes

Analysis of Citi Bike trip data (July 2026, about 4.98 million rides) to find which stations lose or gain the most bikes during the weekday morning commute (7 to 10am), and what the operator should do about it.

## Headline findings
- About 15% of stations (344 of 2,302) had a net morning imbalance of 300+ trips.
- Filled stations are concentrated: 79 of 832 stations account for half of all pile-up.
- Drained stations are spread out: it takes 164 of 1,447 stations to reach half of the shortfall.
- The pattern flips in the evening at all 8 of the most-drained stations.

Full write-up: [recommendation.md](recommendation.md)

## Files
- `recommendation.md`: problem, findings, recommendation, limitations
- `queries.sql`: all SQL used (SQLite)
- `station_flow.csv`, `pareto.csv`: results used for the dashboard

## Tools
SQLite, Tableau Public

## Limitations
Measures net trip flow, not actual bike inventory. One month of data (July, peak season).

## Data
Citi Bike System Data, July 2026 trip files. Not included here because of file size.
