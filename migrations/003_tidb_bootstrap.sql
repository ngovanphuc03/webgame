-- Migration 003: Idempotent TiDB Cloud Starter / MySQL 8+ bootstrap schema
-- Paste and run in TiDB Cloud -> SQL Editor (after selecting your target database).

CREATE TABLE IF NOT EXISTS wallet (
    id INT AUTO_INCREMENT PRIMARY KEY,
    guild_id VARCHAR(64) NOT NULL,
    user_id VARCHAR(64) NOT NULL,
    balance BIGINT NOT NULL DEFAULT 0,
    username VARCHAR(128) DEFAULT '',
    avatar VARCHAR(512) DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_guild_user (guild_id, user_id),
    INDEX idx_user_id (user_id),
    INDEX idx_guild_id (guild_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Shared table with Discord Bot (adjust column types if your bot creates it first)
CREATE TABLE IF NOT EXISTS leveling (
    guild_id VARCHAR(64) NOT NULL,
    user_id VARCHAR(64) NOT NULL,
    xp BIGINT NOT NULL DEFAULT 0,
    level INT NOT NULL DEFAULT 0,
    last_message_ts DOUBLE DEFAULT 0,
    last_voice_ts DOUBLE DEFAULT 0,
    PRIMARY KEY (guild_id, user_id),
    INDEX idx_leveling_rank (guild_id, level DESC, xp DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS transactions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL,
    guild_id VARCHAR(64) NOT NULL,
    type VARCHAR(32) NOT NULL COMMENT 'mines_bet, mines_win, mines_lose, flappy_reward, daily_reward, poker_win, poker_lose, taixiu_bet, taixiu_win',
    amount BIGINT NOT NULL COMMENT 'positive=credit, negative=debit',
    balance_before BIGINT NOT NULL,
    balance_after BIGINT NOT NULL,
    details JSON DEFAULT NULL COMMENT 'game-specific metadata',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_guild (user_id, guild_id),
    INDEX idx_type (type),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS mines_games (
    user_id VARCHAR(64) NOT NULL,
    guild_id VARCHAR(64) NOT NULL,
    bet BIGINT NOT NULL,
    mine_count INT NOT NULL,
    mines JSON NOT NULL,
    revealed JSON NOT NULL,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, guild_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS achievements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    guild_id VARCHAR(64) NOT NULL,
    user_id VARCHAR(64) NOT NULL,
    badge_key VARCHAR(64) NOT NULL,
    unlocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_badge (guild_id, user_id, badge_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS mini_game_scores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    guild_id VARCHAR(64) NOT NULL,
    user_id VARCHAR(64) NOT NULL,
    game_id VARCHAR(32) NOT NULL,
    score INT NOT NULL,
    metadata JSON DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_guild_user_game (guild_id, user_id, game_id),
    INDEX idx_game_score (game_id, score DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS daily_rewards (
    user_id VARCHAR(64) NOT NULL,
    guild_id VARCHAR(64) NOT NULL,
    last_claim DATETIME NOT NULL,
    streak INT DEFAULT 1,
    PRIMARY KEY (user_id, guild_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cinema_watch_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(128) NOT NULL,
    movie_slug VARCHAR(128) NOT NULL,
    movie_name VARCHAR(255) NOT NULL,
    poster_url TEXT,
    server_index INT DEFAULT 0,
    server_name VARCHAR(64) DEFAULT '',
    episode_index INT DEFAULT 0,
    episode_name VARCHAR(64) DEFAULT '',
    `current_time` DOUBLE DEFAULT 0,
    duration DOUBLE DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_movie (user_id, movie_slug),
    INDEX idx_user_history (user_id, updated_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cinema_favorites (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(128) NOT NULL,
    movie_slug VARCHAR(128) NOT NULL,
    movie_name VARCHAR(255) NOT NULL,
    poster_url VARCHAR(500) DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_fav (user_id, movie_slug),
    INDEX idx_user_fav (user_id, created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cinema_user_sync (
    user_id VARCHAR(128) PRIMARY KEY,
    watched_episodes_json LONGTEXT,
    preferences_json TEXT,
    recent_searches_json TEXT,
    reactions_json TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
