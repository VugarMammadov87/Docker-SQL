-- ===========================================
-- Lesson 1: SQL Fundamentals - Practice Exercises
-- GameVerse Database
-- ===========================================

-- ===========================================
-- EXERCISE 1: Basic SELECT Queries
-- ===========================================

-- 1.1 Select all games in the 'Action' genre
-- Expected columns: game_name, genre, rating

-- YOUR QUERY HERE:

SELECT game_name, genre, rating
FROM games
WHERE genre = 'Action';




-- 1.2 List all players registered in the last 90 days
-- Expected columns: username, registration_date
-- Hint: Use CURRENT_TIMESTAMP - INTERVAL '90 days'

-- YOUR QUERY HERE:


SELECT username, registration_date
FROM players
WHERE registration_date > CURRENT_TIMESTAMP - INTERVAL '90 days';

-- 1.3 Find all items with rarity 'legendary' that are tradeable
-- Expected columns: item_name, rarity, base_value, is_tradeable

-- YOUR QUERY HERE:

SELECT item_name, rarity, base_value, is_tradeable
FROM items
WHERE rarity = 'legendary'
AND is_tradeable = 1;


-- 1.4 Display games with their prices in Euros (assume 1 USD = 0.92 EUR)
-- Expected columns: game_name, base_price (as usd_price), euro_price

-- YOUR QUERY HERE:

SELECT game_name,
       base_price AS usd_price,
       ROUND(base_price * 0.92, 2) AS euro_price
FROM games;


-- 1.5 Find unique genres in the games table
-- Expected: List of distinct genres

-- YOUR QUERY HERE:

SELECT DISTINCT genre
FROM games;


-- ===========================================
-- EXERCISE 2: WHERE Clause and Filtering
-- ===========================================

-- 2.1 Find the top 20 players by total playtime who are from 'US' or 'GB'
-- Expected columns: username, country_code, total_playtime_minutes
-- Sort by playtime descending

select username, country_code, total_playtime_minutes
from mvugar_db.players
where country_code in ('US' or 'GB')
order by total_playtime_minutes desc
limit 20;

-- YOUR QUERY HERE:


-- 2.2 List all games released in 2023 with rating >= 4.0
-- Expected columns: game_name, release_date, rating
-- Sort by rating descending

-- YOUR QUERY HERE:

select * from mvugar_db.games
where  release_date >= '2023-01-01' and release_date < '2024-12-31'
and rating > 4.0
order by rating desc;

-- 2.3 Find all premium or vip players who have played more than 5000 minutes
-- Expected columns: username, subscription_tier, total_playtime_minutes

-- YOUR QUERY HERE:

select * from mvugar_db.players
where subscription_tier in ('premium','vip')
and total_playtime_minutes > 5000


-- 2.4 Find games that are free (base_price = 0) OR cost more than $50
-- Expected columns: game_name, base_price, is_multiplayer

-- YOUR QUERY HERE:

SELECT game_name, base_price, is_multiplayer
FROM games
WHERE base_price = 0
   OR base_price > 50;

-- 2.5 Find players whose username contains 'Dragon' or 'Warrior'
-- Expected columns: username, email, registration_date

-- YOUR QUERY HERE:

SELECT username, email, registration_date
FROM players
WHERE username LIKE '%Dragon%'
   OR username LIKE '%Warrior%';


-- 2.6 Find all players who have never logged in (NULL last_login)
-- Expected columns: username, registration_date, last_login

-- YOUR QUERY HERE:

SELECT username, registration_date, last_login
FROM players
WHERE last_login IS NULL;

-- ===========================================
-- EXERCISE 3: ORDER BY and LIMIT
-- ===========================================

-- 3.1 Find the 5 highest-rated games
-- Expected columns: game_name, genre, rating

-- YOUR QUERY HERE:

SELECT game_name, genre, rating
FROM games
ORDER BY rating DESC
LIMIT 5;

-- 3.2 Find the 10 most recently registered players
-- Expected columns: username, registration_date, country_code

-- YOUR QUERY HERE:


SELECT username, registration_date, country_code
FROM players
ORDER BY registration_date DESC
LIMIT 10;

-- 3.3 Get page 3 of players (items 21-30) ordered by username alphabetically
-- Expected columns: username, email

-- YOUR QUERY HERE:


SELECT username, email
FROM players
ORDER BY username ASC
LIMIT 10 OFFSET 20;

-- 3.4 Find the 5 most expensive items
-- Expected columns: item_name, item_type, rarity, base_value

-- YOUR QUERY HERE:

SELECT item_name, item_type, rarity, base_value
FROM items
ORDER BY base_value DESC
LIMIT 5;

-- ===========================================
-- EXERCISE 4: Data Manipulation
-- ===========================================

-- 4.1 Insert a new game into the games table
-- Game: "Adventure Quest", Genre: "Adventure", Release: 2024-02-15
-- Multiplayer: TRUE, Max Players: 4, Rating: 4.3, Price: 29.99

-- YOUR QUERY HERE:

INSERT INTO games (game_name, genre, release_date, is_multiplayer, max_players, rating, base_price)
VALUES ('Adventure Quest', 'Adventure', '2024-02-15', TRUE, 4, 4.3, 29.99);

commit;

select * from games
where game_id = 11;


-- 4.2 Update all players from 'MX' to have subscription_tier 'premium'
-- (Note: This is for practice only - be careful with bulk updates!)

-- YOUR QUERY HERE:

UPDATE players
SET subscription_tier = 'premium'
WHERE country_code = 'MX';

commit;

select * from players p 
where p.country_code ='MX';

-- 4.3 Delete all scores where score_value is 0
-- First write a SELECT to see what would be deleted, then write the DELETE

-- Preview query:
SELECT *
FROM scores
WHERE score_value = 0;


-- Delete query:

DELETE FROM scores
WHERE score_value = 0;


-- ===========================================
-- EXERCISE 5: Combined Challenges
-- ===========================================

-- 5.1 Find VIP players from Asia-Pacific countries (JP, KR, AU)
-- who have more than 6000 minutes of playtime
-- Order by playtime descending, limit to 5

-- YOUR QUERY HERE:

SELECT username, country_code, total_playtime_minutes, subscription_tier
FROM players
WHERE country_code IN ('JP', 'KR', 'AU')
  AND subscription_tier = 'vip'
  AND total_playtime_minutes > 6000
ORDER BY total_playtime_minutes DESC
LIMIT 5;


-- 5.2 Find all multiplayer RPG games with ratings above 4.5
-- that can have more than 20 players

-- YOUR QUERY HERE:

SELECT game_name, genre, rating, max_players, is_multiplayer
FROM games
WHERE genre = 'RPG'
  AND is_multiplayer = 1
  AND rating > 4.5
  AND max_players > 20;

-- 5.3 Find achievements for Game ID 1 that are 'rare' or rarer
-- (rare, epic, legendary) ordered by points descending

-- YOUR QUERY HERE:

SELECT achievement_name, rarity, points
FROM achievements
WHERE game_id = 1
  AND rarity IN ('rare', 'epic', 'legendary')
ORDER BY points DESC;