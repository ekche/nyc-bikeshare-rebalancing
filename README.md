# NYC Bike Share: Where the Morning Commute Strands Bikes

Which Citi Bike stations lose or gain the most bikes during the weekday morning commute (7 to 10am), and how concentrated is the problem? Analysis of July 2026 trip data (about 4.98 million rides) in SQLite.

## Headline findings
- 344 of 2,302 stations (about 15%) had a net morning imbalance of 300+ trips over the month: 177 lose bikes, 167 gain bikes. The 300 cutoff is my choice.
- Roughly 10% of stations on each side account for half of that side's imbalance (79 of 832 filled stations, 164 of 1,447 drained stations).
- All 8 of the most-drained stations see more arrivals than departures in the evening (4 to 7pm), though the gain is usually smaller than the morning loss.

Interactive dashboard: [Tableau Public](https://public.tableau.com/app/profile/eric.che7474/viz/NYCBikeShareRebalancing/Dashboard1)

Full write-up: [recommendation.md](recommendation.md)

## Files
- `recommendation.md`: question, method, findings, recommendation, limitations
- `queries.sql`: all SQL, including the CSV exports
- `station_flow.csv`, `pareto.csv`: results

## Reproduce
1. Download https://s3.amazonaws.com/tripdata/202607-citibike-tripdata.zip and unzip it into a folder named `data/`.
2. Run `sqlite3 bikeshare.db < queries.sql` (SQLite 3.39 or newer).

## Limitations
Measures net trip flow, not actual bike inventory. One month of data (July, peak season).

## Data
Citi Bike System Data, July 2026 trip files, used under Citi Bike's data use policy. Not included here because of file size.
