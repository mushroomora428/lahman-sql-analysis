MLB Player & Salary Analysis — Advanced SQL
Analysis of the Lahman Baseball Database using advanced SQL querying techniques: CTEs, window functions (DENSE_RANK, NTILE, LAG, cumulative sums), multi-condition self-joins, and conditional aggregation.

Tools: MySQL, MySQL Workbench Data source: Lahman Baseball Database (via Maven Analytics Advanced SQL course) Full queries: http://analysis.sql 

Project Overview
Acting as a data analyst for MLB, I explored decades of historical player data to answer four business questions:

What schools do MLB players come from?
How much do teams spend on player salaries?
What does each player's career look like?
How do player attributes compare?


Part I: School Analysis
Approach: Joined schools with school_details, grouped by decade, and used DENSE_RANK() in a CTE to rank schools within each decade (accounting for ties).

Key findings:

The top 5 schools producing MLB players are : University of Texas at Austin, University of Southern California, Arizona State University, Stanford University, University of Michigan
The number of player-producing schools peaked in the 1990s with 494 schools.
One interesting observation, Stanford ranking #1 or #2 through the 1990s–2000s 

Part II: Salary Analysis
Approach: Aggregated team spending per year in a CTE, then used NTILE(5) to isolate the top 20% of teams by average annual spend, and a cumulative SUM() OVER (PARTITION BY team ORDER BY year) to track spending over time.

Key findings:

The top 20% biggest-spending teams: SFG in $143.5M average annual spend, LAA in $118.5M average annual spend, NYA in $109.4M average annual spend, BOS in $81.1M average annual spend, LAN in $74.6M average annual spend, WAS in $71.5M average annual spend, ARI in $71.2M average annual spend, PHI in $66.1M average annual spend. 
The first team to surpass $1 billion in cumulative spending was NYA in 2003.
Cumulative spending curves steepen sharply from the late 1990s, reflecting league-wide salary inflation.

Part III: Player Career Analysis
Approach: Calculated debut age, final-game age, and career length for 18,589 players. Used a double join to the salaries table to identify each player's starting and ending team.

Key findings:

The longest career in the dataset was 35 years (Nick Altrock).
19 players played over a decade and started and ended on the same team—examples: Ronald Joseph, Barry Louis, Thomas Michael.
Data note: salary records begin in 1985, so start/end team analysis covers the modern era only.

Part IV: Player Comparison Analysis
Approach: Used GROUP_CONCAT to find players sharing a birthday (1980–1990), conditional aggregation (CASE WHEN inside SUM) to build a batting-hand summary per team, and LAG() to compute decade-over-decade changes in average height and weight.

Key findings:

60% of players bat right on average; team Chicago White Sox had the highest share of left-handed batters at 33.5%.
Average player weight increased steadily by  2–6 lbs/decade through the 20th century, accelerating to +6 lbs in the 1990s and +12 lbs in the 2000s; height gains held ~0.4"/decade through the 1960s, then dropped below 0.2 inches.



Skills Demonstrated

Common Table Expressions (CTEs), including multi-CTE pipelines

Window functions: DENSE_RANK, NTILE, LAG, cumulative SUM ... OVER

Self-joins with compound join conditions

Conditional aggregation with CASE WHEN

Date handling and data-quality awareness (documented dataset limitations)
# lahman-sql-analysis
