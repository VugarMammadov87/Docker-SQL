-- mvugar_init/postgres/init.sql

-- ===========================================
-- GameVerse Database Schema - PostgreSQL
-- SQL Learning Curriculum for Data Engineers
-- ===========================================

DROP TABLE IF EXISTS daily_player_stats CASCADE;
DROP TABLE IF EXISTS event_logs CASCADE;
DROP TABLE IF EXISTS guild_members CASCADE;
DROP TABLE IF EXISTS guilds CASCADE;
DROP TABLE IF EXISTS friendships CASCADE;
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS items CASCADE;
DROP TABLE IF EXISTS player_achievements CASCADE;
DROP TABLE IF EXISTS achievements CASCADE;
DROP TABLE IF EXISTS scores CASCADE;
DROP TABLE IF EXISTS game_sessions CASCADE;
DROP TABLE IF EXISTS games CASCADE;
DROP TABLE IF EXISTS players CASCADE;

CREATE TABLE players (
    player_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100),
    country_code CHAR(2),
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    account_status VARCHAR(20) DEFAULT 'active',
    subscription_tier VARCHAR(20) DEFAULT 'free',
    total_playtime_minutes INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE games (
    game_id SERIAL PRIMARY KEY,
    game_name VARCHAR(100) NOT NULL,
    genre VARCHAR(50),
    release_date DATE,
    developer VARCHAR(100),
    publisher VARCHAR(100),
    base_price DECIMAL(10,2),
    is_multiplayer BOOLEAN DEFAULT FALSE,
    max_players INT DEFAULT 1,
    rating DECIMAL(3,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE game_sessions (
    session_id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    game_id INT REFERENCES games(game_id) ON DELETE CASCADE,
    session_start TIMESTAMP NOT NULL,
    session_end TIMESTAMP,
    duration_minutes INT,
    server_region VARCHAR(20),
    device_type VARCHAR(30),
    session_status VARCHAR(20) DEFAULT 'completed'
);

CREATE TABLE scores (
    score_id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    game_id INT REFERENCES games(game_id) ON DELETE CASCADE,
    session_id INT REFERENCES game_sessions(session_id) ON DELETE SET NULL,
    score_value BIGINT NOT NULL,
    level_reached INT,
    difficulty VARCHAR(20),
    is_highscore BOOLEAN DEFAULT FALSE,
    achieved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE achievements (
    achievement_id SERIAL PRIMARY KEY,
    game_id INT REFERENCES games(game_id) ON DELETE CASCADE,
    achievement_name VARCHAR(100) NOT NULL,
    description TEXT,
    points INT DEFAULT 10,
    rarity VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE player_achievements (
    id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    achievement_id INT REFERENCES achievements(achievement_id) ON DELETE CASCADE,
    unlocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    progress_percentage INT DEFAULT 100,
    UNIQUE(player_id, achievement_id)
);

CREATE TABLE items (
    item_id SERIAL PRIMARY KEY,
    game_id INT REFERENCES games(game_id) ON DELETE CASCADE,
    item_name VARCHAR(100) NOT NULL,
    item_type VARCHAR(50),
    rarity VARCHAR(20),
    base_value DECIMAL(10,2),
    is_tradeable BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE inventory (
    inventory_id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    item_id INT REFERENCES items(item_id) ON DELETE CASCADE,
    quantity INT DEFAULT 1,
    acquired_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    acquired_method VARCHAR(50)
);

CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    transaction_type VARCHAR(50),
    amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    item_id INT REFERENCES items(item_id) ON DELETE SET NULL,
    game_id INT REFERENCES games(game_id) ON DELETE SET NULL,
    payment_method VARCHAR(50),
    status VARCHAR(20) DEFAULT 'completed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE friendships (
    friendship_id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    friend_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    accepted_at TIMESTAMP,
    UNIQUE(player_id, friend_id)
);

CREATE TABLE guilds (
    guild_id SERIAL PRIMARY KEY,
    guild_name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    leader_id INT REFERENCES players(player_id) ON DELETE SET NULL,
    game_id INT REFERENCES games(game_id) ON DELETE CASCADE,
    member_count INT DEFAULT 1,
    max_members INT DEFAULT 50,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE guild_members (
    id SERIAL PRIMARY KEY,
    guild_id INT REFERENCES guilds(guild_id) ON DELETE CASCADE,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    role VARCHAR(30) DEFAULT 'member',
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(guild_id, player_id)
);

CREATE TABLE event_logs (
    log_id BIGSERIAL PRIMARY KEY,
    event_type VARCHAR(50) NOT NULL,
    player_id INT,
    game_id INT,
    event_data JSONB,
    client_ip INET,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP,
    is_processed BOOLEAN DEFAULT FALSE
);

CREATE TABLE daily_player_stats (
    id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(player_id) ON DELETE CASCADE,
    stat_date DATE NOT NULL,
    total_sessions INT DEFAULT 0,
    total_playtime_minutes INT DEFAULT 0,
    total_score BIGINT DEFAULT 0,
    achievements_unlocked INT DEFAULT 0,
    items_acquired INT DEFAULT 0,
    money_spent DECIMAL(10,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(player_id, stat_date)
);

CREATE INDEX idx_players_country ON players(country_code);
CREATE INDEX idx_players_subscription ON players(subscription_tier);
CREATE INDEX idx_players_status ON players(account_status);
CREATE INDEX idx_sessions_player ON game_sessions(player_id);
CREATE INDEX idx_sessions_game ON game_sessions(game_id);
CREATE INDEX idx_sessions_start ON game_sessions(session_start);
CREATE INDEX idx_scores_player ON scores(player_id);
CREATE INDEX idx_scores_game ON scores(game_id);
CREATE INDEX idx_transactions_player ON transactions(player_id);
CREATE INDEX idx_transactions_date ON transactions(created_at);
CREATE INDEX idx_event_logs_type ON event_logs(event_type);
CREATE INDEX idx_event_logs_processed ON event_logs(is_processed);

INSERT INTO games (game_name, genre, release_date, developer, publisher, base_price, is_multiplayer, max_players, rating) VALUES
('Dragon Quest Online', 'RPG', '2023-03-15', 'Epic Studios', 'GameCorp', 59.99, TRUE, 100, 4.75),
('Speed Racers', 'Racing', '2023-06-20', 'Velocity Games', 'GameCorp', 49.99, TRUE, 12, 4.50),
('Puzzle Kingdom', 'Puzzle', '2023-01-10', 'Brain Works', 'Indie Pub', 19.99, FALSE, 1, 4.25),
('Battle Royale Arena', 'Action', '2022-11-05', 'Combat Studios', 'MegaGames', 0.00, TRUE, 100, 4.60),
('Space Explorers', 'Strategy', '2023-08-12', 'Stellar Dev', 'Cosmic Pub', 39.99, TRUE, 8, 4.35),
('Fantasy Warriors', 'RPG', '2022-05-22', 'Legend Games', 'MegaGames', 54.99, TRUE, 50, 4.80),
('City Builder Pro', 'Simulation', '2023-04-01', 'Urban Studios', 'SimWorld', 29.99, FALSE, 1, 4.40),
('Zombie Survival', 'Action', '2023-07-15', 'Horror Games', 'DarkSide Pub', 34.99, TRUE, 4, 4.15),
('Tennis Champions', 'Sports', '2023-02-28', 'Sports Interactive', 'GameCorp', 44.99, TRUE, 4, 4.30),
('Mystery Detective', 'Adventure', '2023-09-05', 'Story Masters', 'Narrative Inc', 24.99, FALSE, 1, 4.55);