-- ===========================================
-- Lesson 2: Intermediate SQL - Practice Exercises
-- GameVerse Database
-- ===========================================

-- ===========================================
-- EXERCISE 1: JOINs
-- ===========================================

-- 1.1 List all players with their total number of achievements unlocked
-- Expected columns: username, achievements_unlocked
-- Include players with 0 achievements

-- YOUR QUERY HERE:

SELECT p.username,
       COUNT(pa.achievement_id) AS achievements_unlocked
FROM players p
LEFT JOIN player_achievements pa ON p.player_id = pa.player_id
GROUP BY p.player_id, p.username
ORDER BY achievements_unlocked DESC;


-- 1.2 Find all games that have never been played (no sessions)
-- Expected columns: game_name, release_date, genre

-- YOUR QUERY HERE:

SELECT g.game_name, g.release_date, g.genre
FROM games g
LEFT JOIN game_sessions gs ON g.game_id = gs.game_id
WHERE gs.game_id IS NULL;


-- 1.3 Show each player with their friends' usernames
-- Only show accepted friendships
-- Expected columns: player, friend

-- YOUR QUERY HERE:


WITH accepted_friendships AS 
(
    SELECT player_id, friend_id
    FROM friendships
    WHERE status = 'accepted'
)
SELECT p1.username AS player,
       p2.username AS friend
FROM accepted_friendships af
JOIN players p1 ON af.player_id = p1.player_id
JOIN players p2 ON af.friend_id = p2.player_id;


-- 1.4 List all items with the game they belong to and how many players own them
-- Expected columns: game_name, item_name, rarity, owner_count

-- YOUR QUERY HERE:


SELECT g.game_name,
       i.item_name,
       i.rarity,
       COUNT(pi.player_id) AS owner_count
FROM items i
JOIN games g ON i.game_id = g.game_id
LEFT JOIN inventory pi ON i.item_id = pi.item_id
GROUP BY g.game_id, i.item_id, i.rarity
ORDER BY owner_count DESC;



-- 1.5 Find players who are in multiple guilds
-- Expected columns: username, guild_count

-- YOUR QUERY HERE:


SELECT p.username,
       COUNT(gm.guild_id) AS guild_count
FROM players p
JOIN guild_members gm ON p.player_id = gm.player_id
GROUP BY p.player_id, p.username
HAVING COUNT(gm.guild_id) > 1
ORDER BY guild_count DESC;


-- ===========================================
-- EXERCISE 2: Aggregate Functions
-- ===========================================

-- 2.1 Calculate total revenue per subscription tier
-- Expected columns: subscription_tier, player_count, transaction_count, total_revenue

-- YOUR QUERY HERE:

select p.subscription_tier,
       count(distinct t.player_id) as player_count,
       count(t.player_id) as transaction_count,
       SUM(t.amount) as total_revenue
from transactions t 
RIGHT  join players p 
on t.player_id = p.player_id
group by p.subscription_tier
order by p.subscription_tier;



-- 2.2 Find the top 5 games by average session duration
-- Expected columns: game_name, avg_duration, session_count

-- YOUR QUERY HERE:

select g.game_name,
       avg(gs.duration_minutes) as avg_duration,
       count(gs.session_id) as session_count
from mvugar_db.games g
join mvugar_db.game_sessions gs
on g.game_id = gs.game_id 
group by g.game_id, g.game_name
order by avg_duration desc
limit 5;


-- 2.3 Calculate achievement statistics by rarity
-- Expected columns: rarity, achievement_count, avg_points, total_unlocks

-- YOUR QUERY HERE:

select a.rarity,
       COUNT(DISTINCT a.achievement_id) as achievement_count,
       AVG(a.points) as avg_points,
       COUNT(pa.unlocked_at) as total_unlocks
from mvugar_db.achievements a
left join mvugar_db.player_achievements pa
ON a.achievement_id  = pa.achievement_id 
group by a.rarity;





-- 2.4 Find total inventory value per player (sum of item base_value * quantity)
-- Expected columns: username, total_items, total_value
-- Order by total_value descending

-- YOUR QUERY HERE:

select  p.username,
        COUNT(DISTINCT i.item_id) AS total_items,
        SUM(it.base_value * i.quantity) as total_value
from mvugar_db.players p
left join mvugar_db.inventory i
on p.player_id = i.player_id 
JOIN  mvugar_db.items it 
on i.item_id = it.item_id
group by p.username
order by total_value desc;


-- ===========================================
-- EXERCISE 3: GROUP BY and HAVING
-- ===========================================

-- 3.1 Find games with more than 3 unique players
-- Expected columns: game_name, unique_players, total_sessions

-- YOUR QUERY HERE:

select
    g.game_name,
    count(distinct gs.player_id) as unique_players,
    count(gs.session_id) as total_sessions
from mvugar_db.games g
join mvugar_db.game_sessions gs
on g.game_id = gs.game_id
group by g.game_id, g.game_name
having count(distinct gs.player_id) > 3;

-- 3.2 Find countries with average playtime above 5000 minutes
-- Expected columns: country_code, player_count, avg_playtime

-- YOUR QUERY HERE:

select * from players p 

SELECT
    country_code,
    COUNT(player_id) AS player_count,
    AVG(total_playtime_minutes)   AS avg_playtime
FROM players
GROUP BY country_code
HAVING AVG(total_playtime_minutes) > 5000
ORDER BY avg_playtime DESC;

-- 3.3 List guilds where the average member playtime exceeds 4000 minutes
-- Expected columns: guild_name, member_count, avg_member_playtime

-- YOUR QUERY HERE:

SELECT
    g.guild_name,
    COUNT(p.player_id) AS member_count,
    AVG(p.total_playtime_minutes) AS avg_member_playtime
FROM guilds g
JOIN guild_members gm ON gm.guild_id = g.guild_id
JOIN players p ON p.player_id = gm.player_id
GROUP BY g.guild_id, g.guild_name
HAVING AVG(p.total_playtime_minutes) > 4000
ORDER BY avg_member_playtime DESC;


-- 3.4 Find item types with total base_value exceeding 500
-- Expected columns: item_type, item_count, total_value, avg_value

-- YOUR QUERY HERE:
SELECT
    item_type,
    COUNT(item_id) AS item_count,
    SUM(base_value) AS total_value,
    AVG(base_value) AS avg_value
FROM items
GROUP BY item_type
HAVING SUM(base_value) > 500
ORDER BY total_value DESC;



-- ===========================================
-- EXERCISE 4: Subqueries
-- ===========================================

-- 4.1 Find players who have spent more than the overall average spending
-- Expected columns: username, total_spent

-- YOUR QUERY HERE:

WITH player_spending AS 
(
    SELECT
        p.username,
        SUM(t.amount) AS total_spent
    FROM players p
    JOIN transactions t ON t.player_id = p.player_id
    GROUP BY p.player_id, p.username
)
SELECT username, total_spent
FROM player_spending
WHERE total_spent > (SELECT AVG(total_spent) FROM player_spending)
ORDER BY total_spent DESC;


-- 4.2 List games with above-average ratings
-- Expected columns: game_name, genre, rating

-- YOUR QUERY HERE:

SELECT
    game_name,
    genre,
    rating
FROM games
WHERE rating > (SELECT AVG(rating) FROM games)
ORDER BY rating DESC;


-- 4.3 Find players who own items from more than 2 different games
-- Use a subquery approach
-- Expected columns: username, games_with_items

-- YOUR QUERY HERE:

SELECT username, games_with_items
FROM (
    SELECT
        p.username,
        COUNT(DISTINCT i.game_id) AS games_with_items
    FROM players p
    JOIN inventory pi ON pi.player_id = p.player_id
    JOIN items i      ON i.item_id = pi.item_id
    GROUP BY p.player_id, p.username
) ranked
WHERE games_with_items > 2
ORDER BY games_with_items DESC;


-- 4.4 Find achievements that NO player has unlocked yet
-- Expected columns: achievement_name, game_name, rarity

-- YOUR QUERY HERE:

SELECT
    a.achievement_name,
    g.game_name,
    a.rarity
FROM achievements a
JOIN games g ON g.game_id = a.game_id
WHERE a.achievement_id NOT IN 
(
    SELECT achievement_id
    FROM player_achievements
)
ORDER BY a.rarity;


-- ===========================================
-- EXERCISE 5: Complex Challenges
-- ===========================================

-- 5.1 Player Engagement Report
-- For each player, show their total sessions, total playtime,
-- unique games played, and achievements earned
-- Only include players with at least 1 session
-- Expected columns: username, subscription_tier, session_count,
--                   total_playtime, games_played, achievements_earned

-- YOUR QUERY HERE:

SELECT
    p.username,
    p.subscription_tier,
    COUNT(DISTINCT gs.session_id)  AS session_count,
    SUM(gs.duration_minutes) AS total_playtime,
    COUNT(DISTINCT gs.game_id) AS games_played,
    COUNT(DISTINCT pa.achievement_id) AS achievements_earned
FROM players p
JOIN game_sessions gs ON gs.player_id = p.player_id
LEFT JOIN player_achievements pa ON pa.player_id = p.player_id
GROUP BY p.player_id, p.username, p.subscription_tier
HAVING COUNT(DISTINCT gs.session_id) >= 1
ORDER BY total_playtime DESC;


-- 5.2 Revenue Analysis by Game and Payment Method
-- Show total revenue breakdown by game and payment method
-- Only include completed transactions
-- Expected columns: game_name, payment_method, transaction_count, total_revenue

-- YOUR QUERY HERE:
SELECT
    g.game_name,
    t.payment_method,
    COUNT(t.transaction_id)  AS transaction_count,
    SUM(t.amount) AS total_revenue
FROM transactions t
JOIN games g ON g.game_id = t.game_id
WHERE t.status = 'completed'
GROUP BY g.game_id, g.game_name, t.payment_method
ORDER BY g.game_name, total_revenue DESC;

-- 5.3 Find the "Most Valuable Players" - players who:
-- - Have subscription tier 'vip' or 'premium'
-- - Have spent more than the average for their tier
-- - Have more than 2000 minutes of playtime
-- Expected columns: username, subscription_tier, total_spent, total_playtime

-- YOUR QUERY HERE:

WITH player_stats AS 
(
    SELECT
        p.player_id,
        p.username,
        p.subscription_tier,
        p.total_playtime_minutes AS total_playtime,
        SUM(t.amount) AS total_spent
    FROM players p
    JOIN transactions t ON t.player_id = p.player_id
    WHERE p.subscription_tier IN ('vip', 'premium')
      AND t.status = 'completed'
    GROUP BY p.player_id, p.username, p.subscription_tier, p.total_playtime_minutes
),
tier_avg AS 
(
    SELECT
        subscription_tier,
        AVG(total_spent) AS avg_spent
    FROM player_stats
    GROUP BY subscription_tier
)
SELECT
    ps.username,
    ps.subscription_tier,
    ps.total_spent,
    ps.total_playtime
FROM player_stats ps
JOIN tier_avg ta ON ta.subscription_tier = ps.subscription_tier
WHERE ps.total_spent    > ta.avg_spent
AND ps.total_playtime > 2000
ORDER BY ps.total_spent DESC;


