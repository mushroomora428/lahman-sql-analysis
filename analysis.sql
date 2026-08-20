-- PART I: SCHOOL ANALYSIS
-- 1. View the schools and school details tables
USE maven_advanced_sql;

-- 2. In each decade, how many schools were there that produced players?
SELECT * FROM school_details;

SELECT * FROM schools;

SELECT FLOOR(yearID/10) * 10 AS decade, COUNT(DISTINCT schoolID) AS num_schools
FROM schools
GROUP BY decade
ORDER BY decade;

-- 3. What are the names of the top 5 schools that produced the most players?
SELECT sd.name_full, COUNT(DISTINCT s.playerID) AS num_players
FROM schools s LEFT JOIN school_details sd
ON s.schoolID = sd. schoolID
GROUP BY s.schoolID, sd.name_full
ORDER BY num_players DESC
LIMIT 5;


-- 4. For each decade, what were the names of the top 3 schools that produced the most players?
WITH ds AS (SELECT	 FLOOR(s.yearID / 10) * 10 AS decade, sd.name_full, COUNT(DISTINCT s.playerID) AS num_players
			FROM	 schools s LEFT JOIN school_details sd
					 ON s.schoolID = sd.schoolID
			GROUP BY decade, s.schoolID),
            
	 dn AS (SELECT	decade, name_full, num_players,
					DENSE_RANK() OVER (PARTITION BY decade ORDER BY num_players DESC) AS dense_num
			FROM	ds)
            
SELECT	decade, name_full, num_players, dense_num
FROM	dn
WHERE	dense_num <= 3
ORDER BY decade DESC, dense_num;


-- PART II: SALARY ANALYSIS
-- 1. View the salaries table
SELECT * FROM salaries;

-- 2. Return the top 20% of teams in terms of average annual spending
WITH ts AS (SELECT teamID,  yearID, SUM(salary) AS total_spend 
            FROM salaries
            GROUP BY teamID, yearID
			ORDER BY teamID, yearID),

     sp AS(SELECT teamID, AVG(total_spend) AS avg_spend, 
				NTILE(5)OVER(ORDER BY AVG(total_spend) DESC) As spent_pct
           FROM ts
           GROUP BY teamID)
SELECT teamID, ROUND(avg_spend / 1000000, 1) AS avg_spend_millions
FROM sp
WHERE spent_pct=1;


-- 3. For each team, show the cumulative sum of spending over the years
WITH ts AS (SELECT teamID, yearID, SUM(salary) AS total_spend
            FROM salaries
            GROUP BY teamID, yearID)
            SELECT teamID, yearID,
            ROUND(SUM(total_spend)OVER(PARTITION BY teamID ORDER BY yearID)/1000000,1) As cumulative_sum_millions
FROM ts;

-- 4. Return the first year that each team's cumulative spending surpassed 1 billion
WITH ts AS (SELECT teamID, yearID, SUM(salary) AS total_spend
            FROM salaries
            GROUP BY teamID, yearID),
      cs AS (SELECT teamID, yearID,
            ROUND(SUM(total_spend)OVER(PARTITION BY teamID ORDER BY yearID)/1000000000,2) As cumulative_sum_billions
			FROM ts)
SELECT teamID, MIN(yearID)
FROM cs
WHERE cumulative_sum_billions>1.00
GROUP BY teamID;


-- PART III: PLAYER CAREER ANALYSIS
-- 1. View the players table and find the number of players in the table
SELECT * FROM players;

SELECT COUNT(DISTINCT playerID) 
FROM players; 
-- 18589 players

-- 2. For each player, calculate their age at their first game, their last game, and their career length (all in years). Sort from longest career to shortest career.
SELECT 	nameFirst, nameLast, nameGiven,
        TIMESTAMPDIFF(YEAR, CAST(CONCAT(birthYear, '-', birthMonth, '-', birthDay) AS DATE), debut)
			AS starting_age,
		TIMESTAMPDIFF(YEAR, CAST(CONCAT(birthYear, '-', birthMonth, '-', birthDay) AS DATE), finalGame)
			AS ending_age,
		TIMESTAMPDIFF(YEAR, debut, finalGame) AS career_length
FROM	players
ORDER BY career_length DESC;

-- 3. What team did each player play on for their starting and ending years?
-- Note: salary records only begin in 1985, so this INNER JOIN excludes
-- players whose careers started or ended before then.

SELECT p.playerID, 
	   s.yearID AS start_year,s.teamID AS start_team, e.yearID AS end_year,e.teamID  AS end_team

FROM players p INNER JOIN salaries s
                       ON p.playerID=s.playerID 
                       AND YEAR(p.debut) = s.yearID
				INNER JOIN salaries e
                       ON p.playerID=e.playerID 
                       AND YEAR(p.finalGame)=e.yearID;

-- 4. How many players started and ended on the same team and also played for over a decade?
SELECT p.playerID, p.nameGiven,
	   s.yearID AS start_year,s.teamID AS start_team, e.yearID AS end_year,e.teamID  AS end_team

FROM players p INNER JOIN salaries s
                       ON p.playerID=s.playerID 
                       AND YEAR(p.debut) = s.yearID
				INNER JOIN salaries e
                       ON p.playerID=e.playerID 
                       AND YEAR(p.finalGame)=e.yearID
WHERE s.teamID=e.teamID AND e.yearID-s.yearID >10;

-- PART IV: PLAYER COMPARISON ANALYSIS
-- 1. View the players table
SELECT * FROM players;

-- 2. Which players have the same birthday?
WITH bn AS (SELECT	CAST(CONCAT(birthYear, '-', birthMonth, '-', birthDay) AS DATE) AS birthdate,
					nameGiven
			FROM	players)
            
SELECT	birthdate, GROUP_CONCAT(nameGiven SEPARATOR ', ') AS players
FROM	bn
WHERE	YEAR(birthdate) BETWEEN 1980 AND 1990
GROUP BY birthdate
ORDER BY birthdate;
            
					
-- 3. Create a summary table that shows for each team, what percent of players bat right, left and both
SELECT s.teamID,
ROUND(SUM(CASE WHEN p.bats="R" THEN 1 ELSE 0 END)/ COUNT(s.playerID)*100,1) As bats_right,
ROUND(SUM(CASE WHEN p.bats="L" THEN 1 ELSE 0 END)/ COUNT(s.playerID) *100,1) As bats_left,
ROUND(SUM(CASE WHEN p.bats="B" THEN 1 ELSE 0 END)/ COUNT(s.playerID) *100,1) As bats_both
FROM salaries s LEFT JOIN players p
ON s.playerID=p.playerID
GROUP BY s.teamID;

-- 4. How have average height and weight at debut game changed over the years, and what's the decade-over-decade difference?
WITH hw AS (SELECT FLOOR(YEAR(debut)/10)*10 AS decade, AVG(weight)AS avg_weight, AVG(height)AS avg_height
FROM players
GROUP BY decade)
SELECT decade, 
avg_weight - LAG (avg_weight)OVER(ORDER BY decade)as weight_differ,
avg_height - LAG (avg_height)OVER(ORDER BY decade)as height_differ
from hw
WHERE decade IS NOT NULL;

