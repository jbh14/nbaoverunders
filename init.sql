-- Create a new UTF-8 `nbaoverunders` database.
-- CREATE DATABASE nbaoverunders CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS nbaoverunders CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- Switch to using the `nbaoverunders` database.
USE nbaoverunders;

-- Create an `entries` table.
CREATE TABLE entries (
	id INTEGER NOT NULL PRIMARY KEY AUTO_INCREMENT,
	playername VARCHAR(100) NOT NULL,
	year INTEGER NOT NULL,
    points DECIMAL(6,2) NOT NULL,
    venmo_received BOOLEAN,
	created DATETIME NOT NULL
);
-- Add an index on the created column.
CREATE INDEX idx_entries_created ON entries(created);

-- Add some dummy records
INSERT INTO entries (playername, year, points, created, venmo_received) VALUES (
	'Brendan Heinz',
	2026,
	20.50,
	UTC_TIMESTAMP(),
	FALSE
);
INSERT INTO entries (playername, year, points, created, venmo_received) VALUES (
	'Thomas Bruch',
	2026,
	17.00,
	UTC_TIMESTAMP(),
	FALSE
);
INSERT INTO entries (playername, year, points, created, venmo_received) VALUES (
	'Andy Heinz',
	2026,
	23.50,
	UTC_TIMESTAMP(),
	FALSE
);

-- create a "teams" table with an entry for each team
CREATE TABLE teams (
    id INTEGER NOT NULL PRIMARY KEY AUTO_INCREMENT,
    teamname VARCHAR(100) NOT NULL UNIQUE
);

-- create a "team seasons" table with an entry for each team for each year
CREATE TABLE teamseasons (
    id INTEGER NOT NULL PRIMARY KEY AUTO_INCREMENT,
    team_id INTEGER NOT NULL,
    season_start_year INTEGER NOT NULL,
	wins_actual INTEGER,
	losses_actual INTEGER,
	wins_line DECIMAL(4,2),
	losses_line DECIMAL(4,2),
	wins_projected DECIMAL(4,2),
	losses_projected DECIMAL(4,2),
	projected_over BOOLEAN,
	confirmed_over BOOLEAN,
    FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE
);

-- create team records and team seasons for all teams for 2026-27 season
INSERT INTO teams (teamname) VALUES
    ('Atlanta Hawks'),
    ('Boston Celtics'),
    ('Brooklyn Nets'),
    ('Charlotte Hornets'),
    ('Chicago Bulls'),
    ('Cleveland Cavaliers'),
    ('Dallas Mavericks'),
    ('Denver Nuggets'),
    ('Detroit Pistons'),
    ('Golden State Warriors'),
    ('Houston Rockets'),
    ('Indiana Pacers'),
    ('Los Angeles Clippers'),
    ('Los Angeles Lakers'),
    ('Memphis Grizzlies'),
    ('Miami Heat'),
    ('Milwaukee Bucks'),
    ('Minnesota Timberwolves'),
    ('New Orleans Pelicans'),
    ('New York Knicks'),
    ('Oklahoma City Thunder'),
    ('Orlando Magic'),
    ('Philadelphia 76ers'),
    ('Phoenix Suns'),
    ('Portland Trail Blazers'),
    ('Sacramento Kings'),
    ('San Antonio Spurs'),
    ('Toronto Raptors'),
    ('Utah Jazz'),
    ('Washington Wizards');

-- Insert team seasons for the 2026-27 season
INSERT INTO teamseasons (team_id, season_start_year)
SELECT id, 2026 FROM teams;

-- update Hawks season with wins and losses
UPDATE teamseasons
SET wins_actual = 36, losses_actual = 40, wins_line = 43.50, wins_projected = 38.50, losses_projected = 43.50
WHERE season_start_year = 2026
AND team_id = (SELECT ID FROM teams WHERE teamname = 'Atlanta Hawks');

-- update Cavs season with wins and losses
UPDATE teamseasons
SET wins_actual = 61, losses_actual = 15, wins_line = 48.50, wins_projected = 55.50, losses_projected = 26.50
WHERE season_start_year = 2026
AND team_id = (SELECT ID FROM teams WHERE teamname = 'Cleveland Cavaliers');

-- update Clippers season with wins and losses
UPDATE teamseasons
SET wins_actual = 44, losses_actual = 32, wins_line = 27.50, wins_projected = 40.50, losses_projected = 41.50
WHERE season_start_year = 2026
AND team_id = (SELECT ID FROM teams WHERE teamname = 'Los Angeles Clippers');

-- update Pacers season with wins and losses
UPDATE teamseasons
SET wins_actual = 45, losses_actual = 31, wins_line = 44.50, wins_projected = 47.50, losses_projected = 34.50
WHERE season_start_year = 2026
AND team_id = (SELECT ID FROM teams WHERE teamname = 'Indiana Pacers');


-- create "picks" table
CREATE TABLE picks (
	id INTEGER NOT NULL PRIMARY KEY AUTO_INCREMENT,
	entry INTEGER NOT NULL,
	teamseason_id INTEGER NOT NULL,
	over_selected BOOLEAN,
	lock_selected BOOLEAN,
    nosweat_lock_selected BOOLEAN,
    hot_take_selected BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (teamseason_id) REFERENCES teamseasons(id) ON DELETE CASCADE,
	FOREIGN KEY (entry) REFERENCES entries(id) ON DELETE CASCADE
);

-- create a few "picks" entries here, but most will be added by the user
-- Brendan over on the Hawks
INSERT INTO picks (entry, teamseason_id, over_selected, lock_selected, nosweat_lock_selected)
SELECT 
    e.id, 
    ts.id, 
    TRUE, 
    FALSE,
    FALSE
FROM entries e
JOIN teamseasons ts ON ts.team_id = (SELECT id FROM teams WHERE teamname = 'Atlanta Hawks') 
    AND ts.season_start_year = 2026
WHERE e.playername = 'Brendan Heinz' AND e.year = 2026;

-- Brendan nosweat lock + hot take over on the Cavs
INSERT INTO picks (entry, teamseason_id, over_selected, lock_selected, nosweat_lock_selected, hot_take_selected)
SELECT 
    e.id, 
    ts.id, 
    TRUE, 
    FALSE,
    TRUE,
    TRUE
FROM entries e
JOIN teamseasons ts ON ts.team_id = (SELECT id FROM teams WHERE teamname = 'Cleveland Cavaliers') 
    AND ts.season_start_year = 2026
WHERE e.playername = 'Brendan Heinz' AND e.year = 2026;

-- Brendan under on the Clippers
INSERT INTO picks (entry, teamseason_id, over_selected, lock_selected, nosweat_lock_selected)
SELECT 
    e.id, 
    ts.id, 
    FALSE, 
    FALSE,
    FALSE
FROM entries e
JOIN teamseasons ts ON ts.team_id = (SELECT id FROM teams WHERE teamname = 'Los Angeles Clippers') 
    AND ts.season_start_year = 2026
WHERE e.playername = 'Brendan Heinz' AND e.year = 2026;

-- Brendan lock over on the Pacers
INSERT INTO picks (entry, teamseason_id, over_selected, lock_selected, nosweat_lock_selected)
SELECT 
    e.id, 
    ts.id, 
    TRUE, 
    TRUE,
    TRUE
FROM entries e
JOIN teamseasons ts ON ts.team_id = (SELECT id FROM teams WHERE teamname = 'Indiana Pacers') 
    AND ts.season_start_year = 2026
WHERE e.playername = 'Brendan Heinz' AND e.year = 2026;