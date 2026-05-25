-- ============================================================
-- Complete All-in-One Database SQL
-- Project: MBTI + Zodiac Entertainment Recommendation System
-- Includes:
--   1. Full database schema
--   2. Tag system
--   3. MBTI and Zodiac preference weights
--   4. Demo users and demo content
--   5. TMDb movie data
--   6. Steam game data
--   7. Jikan / MyAnimeList anime data
--
-- IMPORTANT:
-- This script rebuilds the tag_system database from scratch.
-- Run it once from beginning to end in MySQL Workbench.
-- ============================================================


-- Complete Database Setup
-- Project: MBTI and Zodiac Entertainment Recommendation System
-- Run this file from the beginning in MySQL Workbench.

CREATE DATABASE IF NOT EXISTS tag_system DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tag_system;

SET SQL_SAFE_UPDATES = 0;

DROP PROCEDURE IF EXISTS sp_generate_recommendations;
DROP PROCEDURE IF EXISTS sp_log_user_behavior;
DROP VIEW IF EXISTS v_recommendation_candidate_scores;
DROP VIEW IF EXISTS v_group_content_behavior_score;
DROP VIEW IF EXISTS v_user_personal_tag_preference;
DROP VIEW IF EXISTS v_user_base_tag_preference;
DROP VIEW IF EXISTS v_behavior_scored;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS recommendation_detail;
DROP TABLE IF EXISTS recommendation;
DROP TABLE IF EXISTS recommendation_session_candidate;
DROP TABLE IF EXISTS recommendation_session;
DROP TABLE IF EXISTS recommendation_algorithm_config;
DROP TABLE IF EXISTS user_behavior;
DROP TABLE IF EXISTS content_tag;
DROP TABLE IF EXISTS content;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS zodiac_tag;
DROP TABLE IF EXISTS zodiac;
DROP TABLE IF EXISTS mbti_tag;
DROP TABLE IF EXISTS mbti;
DROP TABLE IF EXISTS data_source;
DROP TABLE IF EXISTS content_types;
DROP TABLE IF EXISTS tags;
DROP TABLE IF EXISTS categories;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Tag categories
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    category_name_cn VARCHAR(50),
    description TEXT
);

INSERT INTO categories (category_id, category_name, category_name_cn, description) VALUES
(1, 'Emotion', '情绪', 'Describes the emotional feeling of the content'),
(2, 'Theme', '主题', 'Describes the story topic or main theme'),
(3, 'Style', '风格', 'Describes artistic or narrative style'),
(4, 'Experience', '体验', 'Describes user experience or gameplay feeling');

-- 2. Tags
CREATE TABLE tags (
    tag_id INT PRIMARY KEY,
    tag_name VARCHAR(50) NOT NULL,
    chinese_name VARCHAR(50),
    category_id INT NOT NULL,
    description TEXT,
    CONSTRAINT fk_tags_categories FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

INSERT INTO tags (tag_id, tag_name, chinese_name, category_id, description) VALUES
(1, 'Healing', '治愈', 1, 'Relaxing and emotionally comforting content'),
(2, 'Emotional', '情感', 1, 'Content with strong emotional expression'),
(3, 'Sad', '悲伤', 1, 'Content that creates sadness or sorrow'),
(4, 'Relaxing', '轻松', 1, 'Light and stress-free content'),
(5, 'Dark', '黑暗/压抑', 1, 'Dark, depressing, or serious atmosphere'),
(6, 'Exciting', '刺激', 1, 'Fast-paced and exciting content'),
(7, 'Warm', '温馨', 1, 'Warm and comforting atmosphere'),
(8, 'Funny', '搞笑', 1, 'Humorous and entertaining content'),
(9, 'Romance', '爱情', 2, 'Love and romantic relationships'),
(10, 'Adventure', '冒险', 2, 'Journey, challenge, and adventure'),
(11, 'Growth', '成长', 2, 'Character growth and self-development'),
(12, 'Revenge', '复仇', 2, 'Revenge-centered story theme'),
(13, 'War', '战争', 2, 'War or military conflict theme'),
(14, 'Friendship', '友情', 2, 'Friendship and social bonds'),
(15, 'Family', '家庭', 2, 'Family relationship theme'),
(16, 'Survival', '生存', 2, 'Survival under difficult conditions'),
(17, 'Artistic', '文艺', 3, 'Artistic or literary style'),
(18, 'Fantasy', '魔幻', 3, 'Magic or fantasy world setting'),
(19, 'Realistic', '现实', 3, 'Realistic and close-to-life style'),
(20, 'Sci-Fi', '科幻', 3, 'Science fiction setting'),
(21, 'Mystery', '悬疑', 3, 'Mystery, suspense, or investigation'),
(22, 'Horror', '恐怖', 3, 'Fear and horror elements'),
(23, 'Cyberpunk', '赛博朋克', 3, 'Cyberpunk and futuristic technology style'),
(24, 'Historical', '历史', 3, 'Historical background or setting'),
(25, 'Open World', '开放世界', 4, 'Open-world exploration experience'),
(26, 'Exploration', '探索', 4, 'Exploration-based experience'),
(27, 'Strategy', '策略', 4, 'Planning and strategic thinking'),
(28, 'Battle', '战斗', 4, 'Combat and fighting experience'),
(29, 'Puzzle', '解谜', 4, 'Puzzle-solving experience'),
(30, 'Competitive', '竞技', 4, 'Competition-based experience'),
(31, 'Immersive', '沉浸式', 4, 'Strong immersion and world-building'),
(32, 'Freedom', '自由', 4, 'High freedom of choice');

-- 3. MBTI
CREATE TABLE mbti (
    mbti_id INT PRIMARY KEY,
    mbti_code VARCHAR(10) NOT NULL UNIQUE,
    description TEXT
);

INSERT INTO mbti (mbti_id, mbti_code, description) VALUES
(1, 'INTJ', 'Strategic, independent and analytical'),
(2, 'INTP', 'Logical, curious and theoretical'),
(3, 'ENTJ', 'Decisive, ambitious and leadership-oriented'),
(4, 'ENTP', 'Creative, debate-loving and exploratory'),
(5, 'INFJ', 'Idealistic, insightful and emotional'),
(6, 'INFP', 'Sensitive, artistic and imaginative'),
(7, 'ENFJ', 'Warm, inspiring and people-oriented'),
(8, 'ENFP', 'Energetic, imaginative and freedom-seeking'),
(9, 'ISTJ', 'Practical, organized and responsible'),
(10, 'ISFJ', 'Caring, stable and detail-oriented'),
(11, 'ESTJ', 'Structured, efficient and realistic'),
(12, 'ESFJ', 'Social, caring and harmony-oriented'),
(13, 'ISTP', 'Independent, practical and action-oriented'),
(14, 'ISFP', 'Gentle, artistic and experience-focused'),
(15, 'ESTP', 'Bold, energetic and thrill-seeking'),
(16, 'ESFP', 'Outgoing, fun-loving and spontaneous');

CREATE TABLE mbti_tag (
    mbti_id INT NOT NULL,
    tag_id INT NOT NULL,
    weight DECIMAL(3,2) NOT NULL,
    PRIMARY KEY (mbti_id, tag_id),
    CONSTRAINT fk_mbti_tag_mbti FOREIGN KEY (mbti_id) REFERENCES mbti(mbti_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_mbti_tag_tags FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE ON UPDATE CASCADE
);

INSERT INTO mbti_tag (mbti_id, tag_id, weight) VALUES
(1,21,0.90),(1,27,0.90),(1,20,0.80),(1,31,0.70),(1,5,0.60),
(2,29,0.90),(2,20,0.90),(2,21,0.80),(2,26,0.80),(2,27,0.70),
(3,27,0.90),(3,30,0.90),(3,13,0.80),(3,11,0.70),(3,28,0.70),
(4,26,0.90),(4,6,0.80),(4,20,0.80),(4,32,0.80),(4,10,0.70),
(5,2,0.90),(5,1,0.80),(5,11,0.80),(5,17,0.80),(5,21,0.60),
(6,1,0.90),(6,9,0.90),(6,17,0.80),(6,18,0.80),(6,2,0.80),
(7,7,0.90),(7,14,0.90),(7,11,0.80),(7,15,0.80),(7,2,0.70),
(8,32,0.90),(8,10,0.90),(8,4,0.80),(8,18,0.80),(8,8,0.70),
(9,19,0.90),(9,24,0.80),(9,27,0.80),(9,16,0.70),(9,13,0.60),
(10,7,0.90),(10,15,0.90),(10,1,0.80),(10,2,0.80),(10,14,0.70),
(11,30,0.90),(11,27,0.90),(11,13,0.80),(11,19,0.80),(11,28,0.70),
(12,14,0.90),(12,15,0.90),(12,4,0.80),(12,7,0.80),(12,8,0.70),
(13,28,0.90),(13,26,0.80),(13,29,0.80),(13,16,0.80),(13,6,0.70),
(14,17,0.90),(14,1,0.80),(14,31,0.80),(14,32,0.80),(14,18,0.70),
(15,6,0.90),(15,28,0.90),(15,30,0.80),(15,10,0.80),(15,32,0.70),
(16,8,0.90),(16,4,0.90),(16,9,0.80),(16,10,0.80),(16,6,0.70);

-- 4. Zodiac
CREATE TABLE zodiac (
    zodiac_id INT PRIMARY KEY,
    zodiac_name VARCHAR(30) NOT NULL UNIQUE,
    element VARCHAR(20),
    description TEXT
);

INSERT INTO zodiac (zodiac_id, zodiac_name, element, description) VALUES
(1, 'Aries', 'Fire', 'Bold, active, energetic'),
(2, 'Taurus', 'Earth', 'Stable, patient, comfort-seeking'),
(3, 'Gemini', 'Air', 'Curious, flexible, communicative'),
(4, 'Cancer', 'Water', 'Sensitive, caring, family-oriented'),
(5, 'Leo', 'Fire', 'Confident, expressive, dramatic'),
(6, 'Virgo', 'Earth', 'Analytical, practical, detail-oriented'),
(7, 'Libra', 'Air', 'Social, balanced, romantic'),
(8, 'Scorpio', 'Water', 'Intense, mysterious, deep'),
(9, 'Sagittarius', 'Fire', 'Free, adventurous, optimistic'),
(10, 'Capricorn', 'Earth', 'Ambitious, realistic, strategic'),
(11, 'Aquarius', 'Air', 'Independent, futuristic, unconventional'),
(12, 'Pisces', 'Water', 'Imaginative, emotional, romantic');

CREATE TABLE zodiac_tag (
    zodiac_id INT NOT NULL,
    tag_id INT NOT NULL,
    weight DECIMAL(3,2) NOT NULL,
    PRIMARY KEY (zodiac_id, tag_id),
    CONSTRAINT fk_zodiac_tag_zodiac FOREIGN KEY (zodiac_id) REFERENCES zodiac(zodiac_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_zodiac_tag_tags FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE ON UPDATE CASCADE
);

INSERT INTO zodiac_tag (zodiac_id, tag_id, weight) VALUES
(1,6,0.90),(1,28,0.85),(1,10,0.80),(1,30,0.75),(1,11,0.65),
(2,7,0.90),(2,4,0.85),(2,15,0.80),(2,19,0.75),(2,1,0.70),
(3,8,0.85),(3,26,0.85),(3,21,0.80),(3,20,0.75),(3,32,0.70),
(4,2,0.90),(4,15,0.90),(4,7,0.85),(4,1,0.80),(4,14,0.75),
(5,6,0.85),(5,30,0.85),(5,9,0.80),(5,18,0.75),(5,28,0.70),
(6,27,0.90),(6,29,0.85),(6,19,0.85),(6,24,0.75),(6,16,0.70),
(7,9,0.90),(7,14,0.85),(7,17,0.80),(7,7,0.75),(7,4,0.70),
(8,21,0.90),(8,5,0.85),(8,22,0.80),(8,12,0.75),(8,2,0.70),
(9,10,0.90),(9,26,0.90),(9,32,0.85),(9,25,0.80),(9,6,0.75),
(10,27,0.90),(10,30,0.85),(10,19,0.80),(10,13,0.75),(10,24,0.70),
(11,20,0.90),(11,23,0.85),(11,32,0.80),(11,26,0.75),(11,21,0.70),
(12,9,0.90),(12,2,0.90),(12,18,0.85),(12,1,0.80),(12,17,0.75);

-- 5. Users
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    mbti_id INT,
    zodiac_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_mbti FOREIGN KEY (mbti_id) REFERENCES mbti(mbti_id),
    CONSTRAINT fk_users_zodiac FOREIGN KEY (zodiac_id) REFERENCES zodiac(zodiac_id)
);

INSERT INTO users (username, email, mbti_id, zodiac_id) VALUES
('demo_infp_pisces', 'demo1@example.com', 6, 12),
('demo_estp_aries', 'demo2@example.com', 15, 1),
('demo_intj_scorpio', 'demo3@example.com', 1, 8);

-- 6. Content types and data sources
CREATE TABLE content_types (
    type_id INT PRIMARY KEY,
    type_name VARCHAR(30) NOT NULL UNIQUE
);

INSERT INTO content_types (type_id, type_name) VALUES
(1, 'Movie'),
(2, 'Anime'),
(3, 'Game');

CREATE TABLE data_source (
    source_id INT PRIMARY KEY,
    source_name VARCHAR(50) NOT NULL,
    api_url TEXT,
    description TEXT
);

INSERT INTO data_source (source_id, source_name, api_url, description) VALUES
(1, 'TMDb', 'https://developer.themoviedb.org/', 'Movie metadata source from TMDb API'),
(2, 'Steam', 'https://store.steampowered.com/', 'Game metadata source from Steam'),
(3, 'Jikan / MyAnimeList', 'https://jikan.moe/', 'Anime metadata source'),
(4, 'Manual Demo Data', NULL, 'Small manually curated demo dataset');

-- 7. Content and content-tag mapping
CREATE TABLE content (
    content_id INT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    original_title VARCHAR(255),
    type_id INT NOT NULL,
    source_id INT,
    release_date DATE,
    rating DECIMAL(3,1),
    popularity DECIMAL(10,2),
    description TEXT,
    CONSTRAINT fk_content_type FOREIGN KEY (type_id) REFERENCES content_types(type_id),
    CONSTRAINT fk_content_source FOREIGN KEY (source_id) REFERENCES data_source(source_id)
);

INSERT INTO content (content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description) VALUES
(1, 'Your Name', 'Kimi no Na wa', 2, 4, '2016-08-26', 8.9, 95.00, 'A romantic fantasy anime about two teenagers connected across time.'),
(2, 'Attack on Titan', 'Shingeki no Kyojin', 2, 4, '2013-04-07', 9.1, 98.00, 'A dark survival anime about humanity fighting giant creatures.'),
(3, 'Spirited Away', 'Sen to Chihiro no Kamikakushi', 2, 4, '2001-07-20', 9.2, 93.00, 'A fantasy adventure about a girl entering a spirit world.'),
(4, 'Inception', 'Inception', 1, 4, '2010-07-16', 8.8, 96.00, 'A sci-fi thriller about dreams, memory, and reality.'),
(5, 'Titanic', 'Titanic', 1, 4, '1997-12-19', 8.7, 90.00, 'A tragic romantic drama set during a historical disaster.'),
(6, 'Interstellar', 'Interstellar', 1, 4, '2014-11-07', 8.7, 94.00, 'A science fiction story about space exploration and family.'),
(7, 'The Legend of Zelda: Breath of the Wild', 'Breath of the Wild', 3, 4, '2017-03-03', 9.5, 99.00, 'An open-world adventure game focused on exploration and freedom.'),
(8, 'Dark Souls', 'Dark Souls', 3, 4, '2011-09-22', 9.1, 88.00, 'A challenging dark fantasy action game.'),
(9, 'Stardew Valley', 'Stardew Valley', 3, 4, '2016-02-26', 9.0, 85.00, 'A relaxing farming and life simulation game.'),
(10, 'Death Note', 'Death Note', 2, 4, '2006-10-04', 9.0, 92.00, 'A mystery anime about morality, intelligence, and psychological conflict.');

CREATE TABLE content_tag (
    content_id INT NOT NULL,
    tag_id INT NOT NULL,
    tag_weight DECIMAL(3,2) DEFAULT 1.00,
    PRIMARY KEY (content_id, tag_id),
    CONSTRAINT fk_content_tag_content FOREIGN KEY (content_id) REFERENCES content(content_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_content_tag_tags FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE ON UPDATE CASCADE
);

INSERT INTO content_tag (content_id, tag_id, tag_weight) VALUES
(1,9,1.00),(1,1,0.90),(1,2,0.90),(1,18,0.80),(1,17,0.70),
(2,28,1.00),(2,5,0.95),(2,16,0.90),(2,13,0.80),(2,11,0.80),
(3,18,1.00),(3,10,0.90),(3,1,0.85),(3,11,0.75),(3,31,0.70),
(4,20,1.00),(4,21,0.95),(4,29,0.85),(4,31,0.80),(4,5,0.60),
(5,9,1.00),(5,2,0.95),(5,3,0.90),(5,24,0.75),(5,19,0.70),
(6,20,1.00),(6,26,0.90),(6,15,0.80),(6,2,0.70),(6,31,0.75),
(7,25,1.00),(7,26,1.00),(7,10,0.95),(7,32,0.90),(7,18,0.70),
(8,5,1.00),(8,28,0.95),(8,16,0.85),(8,18,0.75),(8,6,0.70),
(9,1,1.00),(9,4,0.95),(9,7,0.90),(9,32,0.80),(9,15,0.70),
(10,21,1.00),(10,5,0.90),(10,27,0.85),(10,2,0.70),(10,12,0.65);

-- 8. Recommendation, behavior, and backend algorithm tables
CREATE TABLE recommendation_algorithm_config (
    config_key VARCHAR(50) PRIMARY KEY,
    config_value DECIMAL(6,4) NOT NULL,
    description VARCHAR(255)
);

INSERT INTO recommendation_algorithm_config (config_key, config_value, description) VALUES
('tag_match_weight', 0.5000, 'Layer 1: content tag matching weight'),
('group_behavior_weight', 0.2000, 'Layer 2: same MBTI + Zodiac group behavior weight'),
('user_behavior_weight', 0.2000, 'Layer 3: personal behavior preference weight'),
('quality_weight', 0.1000, 'Content rating quality weight'),
('random_factor_max', 0.1200, 'Small random factor used during refresh ranking');

CREATE TABLE recommendation_session (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    requested_type_id INT NULL,
    refresh_no INT NOT NULL DEFAULT 0,
    candidate_pool_size INT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_recommendation_session_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_recommendation_session_type FOREIGN KEY (requested_type_id) REFERENCES content_types(type_id)
);

CREATE TABLE recommendation_session_candidate (
    session_id INT NOT NULL,
    content_id INT NOT NULL,
    initial_score DECIMAL(8,4),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (session_id, content_id),
    CONSTRAINT fk_session_candidate_session FOREIGN KEY (session_id) REFERENCES recommendation_session(session_id) ON DELETE CASCADE,
    CONSTRAINT fk_session_candidate_content FOREIGN KEY (content_id) REFERENCES content(content_id) ON DELETE CASCADE
);

CREATE TABLE recommendation (
    recommendation_id INT PRIMARY KEY AUTO_INCREMENT,
    session_id INT NOT NULL,
    user_id INT NOT NULL,
    content_id INT NOT NULL,
    refresh_no INT NOT NULL DEFAULT 0,
    rank_no INT NOT NULL,
    final_score DECIMAL(8,4),
    tag_match_score DECIMAL(8,4),
    group_behavior_score DECIMAL(8,4),
    user_behavior_score DECIMAL(8,4),
    quality_score DECIMAL(8,4),
    random_factor DECIMAL(8,4),
    reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_recommendation_session FOREIGN KEY (session_id) REFERENCES recommendation_session(session_id) ON DELETE CASCADE,
    CONSTRAINT fk_recommendation_users FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_recommendation_content FOREIGN KEY (content_id) REFERENCES content(content_id),
    CONSTRAINT uq_recommendation_session_content UNIQUE (session_id, content_id)
);

CREATE TABLE recommendation_detail (
    detail_id INT PRIMARY KEY AUTO_INCREMENT,
    recommendation_id INT NOT NULL,
    tag_id INT NOT NULL,
    matched_weight DECIMAL(5,2),
    tag_match_contribution DECIMAL(8,4),
    CONSTRAINT fk_detail_recommendation FOREIGN KEY (recommendation_id) REFERENCES recommendation(recommendation_id) ON DELETE CASCADE,
    CONSTRAINT fk_detail_tags FOREIGN KEY (tag_id) REFERENCES tags(tag_id)
);

CREATE TABLE user_behavior (
    behavior_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content_id INT NOT NULL,
    behavior_type VARCHAR(30) NOT NULL,
    duration INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_behavior_users FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_behavior_content FOREIGN KEY (content_id) REFERENCES content(content_id),
    CONSTRAINT chk_behavior_type CHECK (behavior_type IN ('view', 'like', 'favorite'))
);

CREATE INDEX idx_content_type_source ON content(type_id, source_id);
CREATE INDEX idx_content_tag_tag ON content_tag(tag_id, content_id);
CREATE INDEX idx_behavior_user_content ON user_behavior(user_id, content_id, behavior_type, created_at);
CREATE INDEX idx_recommendation_session_rank ON recommendation(session_id, refresh_no, rank_no);

INSERT INTO user_behavior (user_id, content_id, behavior_type, duration) VALUES
(1, 1, 'view', 300),
(1, 3, 'favorite', NULL),
(2, 7, 'view', 600),
(2, 8, 'like', NULL),
(3, 4, 'favorite', NULL),
(3, 10, 'view', 400);

-- ============================================================
-- 9. Real TMDb movie data
-- Source: tmdb_content_utf8.csv and tmdb_content_tag_utf8.csv
-- ============================================================

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(1226863, 'The Super Mario Galaxy Movie', 'The Super Mario Galaxy Movie', 1, 1, '2026-04-01', 6.7, 455.6196, 'Having thwarted Bowser''s previous plot to marry Princess Peach, Mario and Luigi now face a fresh threat in Bowser Jr., who is determined to liberate his father from captivity and restore the family legacy. Alongside companions new and old, the brothers travel across the stars to stop the young heir''s crusade.'),
(1007757, 'Swapped', 'Swapped', 1, 1, '2026-05-01', 8.881, 475.4302, 'A small woodland creature and a majestic bird, two natural sworn enemies of the Valley, magically trade places and set off on an adventure of a lifetime to switch back. Their journey soon uncovers a greater threat—one that could endanger not only their species, but the entire valley they call home.'),
(1318447, 'Apex', 'Apex', 1, 1, '2026-04-24', 6.55, 356.4896, 'A grieving woman pushing her limits on a solo adventure in the Australian wild is ensnared in a twisted game with a cunning killer who thinks she''s prey.'),
(10867, 'Malena', 'Malèna', 1, 1, '2000-10-27', 7.431, 197.6598, '12-year-old Renato experiences three significant events on the same day: the beginning of the Second World War, getting a bike, and witnessing the arrival of the gorgeous Malèna. Through his eyes, we see the curse of beauty and loneliness of Malena, whose husband is presumed dead, and, through his soul, we see his love for her.'),
(1198994, 'Send Help', 'Send Help', 1, 1, '2026-01-22', 7.024, 271.4875, 'Two colleagues become stranded on a deserted island, the only survivors of a plane crash. On the island, they must overcome past grievances and work together to survive, but ultimately, it''s a battle of wills and wits to make it out alive.'),
(350, 'The Devil Wears Prada', 'The Devil Wears Prada', 1, 1, '2006-06-29', 7.397, 297.0386, 'A young woman from the Midwest gets more than she bargained for when she moves to New York to become a writer and ends up as the assistant to the tyrannical, larger-than-life editor-in-chief of a major fashion magazine.'),
(687163, 'Project Hail Mary', 'Project Hail Mary', 1, 1, '2026-03-15', 8.206, 230.3248, 'Science teacher Ryland Grace wakes up on a spaceship light years from home with no recollection of who he is or how he got there. As his memory returns, he begins to uncover his mission: solve the riddle of the mysterious substance causing the sun to die out. He must call on his scientific knowledge and unorthodox ideas to save everything on Earth from extinction.'),
(931285, 'Mortal Kombat II', 'Mortal Kombat II', 1, 1, '2026-05-06', 7.2, 224.6327, 'The fan favorite champions—now joined by Johnny Cage himself—are pitted against one another in the ultimate, no-holds barred, gory battle to defeat the dark rule of Shao Kahn that threatens the very existence of the Earthrealm and its defenders.'),
(1266127, 'Ready or Not 2: Here I Come', 'Ready or Not 2: Here I Come', 1, 1, '2026-03-19', 7.425, 198.5451, 'Moments after surviving an all-out attack from the Le Domas family, Grace discovers she’s reached the next level of the nightmarish game — and this time with her estranged sister Faith at her side. Grace has one chance to survive, keep her sister alive, and claim the High Seat of the Council that controls the world. Four rival families are hunting her for the throne, and whoever wins rules it all.'),
(1523145, 'Your Heart Will Be Broken', 'Твоё сердце будет разбито', 1, 1, '2026-03-26', 6.9, 254.1731, 'High school student Polina is saved from bullying at her new school and makes a deal with the main bully Bars: he must pretend to be her boyfriend and protect her, and she must do everything he says. During this game, the couple develops real feelings, but her family and classmates have reasons to separate the lovers.'),
(936075, 'Michael', 'Michael', 1, 1, '2026-04-22', 7.58, 182.5212, 'The story of Michael Jackson, one of the most influential artists the world has ever known, and his life beyond the music. His journey from the discovery of his extraordinary talent as the lead of the Jackson Five, to the visionary artist whose creative ambition fueled a relentless pursuit to become the biggest entertainer in the world, highlighting both his life off-stage and some of the most iconic performances from his early solo career.'),
(1327819, 'Hoppers', 'Hoppers', 1, 1, '2026-03-04', 7.874, 176.3884, 'Scientists have discovered how to ''hop'' human consciousness into lifelike robotic animals, allowing people to communicate with animals as animals. Animal lover Mabel seizes an opportunity to use the technology, uncovering mysteries within the animal world beyond anything she could have imagined.'),
(1669050, 'Tayuan 2', 'Tayuan 2', 1, 1, '2026-04-17', 3.7, 152.0087, 'A charming bus conductor drawn to both men and women who feels an unexpected spark with a shy commuter. On crowded bus rides where bodies brush, desire grows and love becomes messy.'),
(1630423, 'My Dearest Assassin', 'เลือดรัก นักฆ่า', 1, 1, '2026-05-06', 6.4, 197.476, 'Hunted for her rare blood type, a caged woman vows to fight alongside the assassin she loves to protect their future when an old enemy resurfaces.'),
(83533, 'Avatar: Fire and Ash', 'Avatar: Fire and Ash', 1, 1, '2025-12-17', 7.403, 180.0314, 'In the wake of the devastating war against the RDA and the loss of their eldest son, Jake Sully and Neytiri face a new threat on Pandora: the Ash People, a violent and power-hungry Na''vi tribe led by the ruthless Varang. Jake''s family must fight for their survival and the future of Pandora in a conflict that pushes them to their emotional and physical limits.'),
(318256, 'Hot Girls Wanted', 'Hot Girls Wanted', 1, 1, '2015-01-24', 6.085, 202.065, 'A first-ever look at the realities of the professional “amateur” porn world and the steady stream of 18-to-19-year old girls entering into it.'),
(1314481, 'The Devil Wears Prada 2', 'The Devil Wears Prada 2', 1, 1, '2026-04-29', 6.775, 129.3275, 'Andy Sachs returns to Runway as Miranda Priestly navigates a new media landscape and Runway''s position within. The duo reconnect with former assistant Emily Charlton, now the head of a luxury brand that possesses funding which could ensure Runway''s survival.'),
(1613798, 'Vengeance', 'Venganza', 1, 1, '2026-02-26', 7.067, 136.0887, 'The brutal murder of the wife of “Toro,” a military hero in the special forces, turns him into a man with a single purpose: revenge. After a stroke of fate makes him a millionaire, Carlos transforms his fortune into an arsenal and, together with his closest soldiers, sets out to hunt down those responsible.'),
(1292695, 'They Will Kill You', 'They Will Kill You', 1, 1, '2026-03-25', 6.783, 130.6048, 'A woman answers a help wanted ad to be a housekeeper in a mysterious New York City high-rise, unaware that she is entering a community that has seen a number of disappearances over the years and may be under the grip of a Satanic cult.'),
(1292415, 'Beast', 'Beast', 1, 1, '2026-04-10', 7.0, 129.9843, 'MMA legend Patton James, now a commercial fisherman, is pulled back into the cage when his brother is in danger. Reuniting with his old coach Sammy, he commits to one final fight in one championship against the brutal champion Xavier Grau.'),
(1330021, 'Remarkably Bright Creatures', 'Remarkably Bright Creatures', 1, 1, '2026-05-07', 8.0, 137.5899, 'Through unlikely bonds formed during night shifts at a local aquarium, Tova, an elderly widow, learns of a life-changing discovery that may bring her joy and wonder once again.'),
(980431, 'Avatar Aang: The Last Airbender', 'Avatar Aang: The Last Airbender', 1, 1, '2026-10-09', 0.0, 119.0764, 'Avatar Aang, the world''s last Airbender, learns of an ancient power that could save his culture from extinction. With the help of his friends, he embarks on a global quest to find it before it falls into the wrong hands and threatens to upend the peace they sacrificed everything to achieve.'),
(1325734, 'The Drama', 'The Drama', 1, 1, '2026-03-26', 7.0, 96.163, 'A happily engaged couple is put to the test when an unexpected turn sends their wedding week off the rails.'),
(1311031, 'Demon Slayer: Kimetsu no Yaiba Infinity Castle', '劇場版「鬼滅の刃」無限城編 第一章 猗窩座再来', 1, 1, '2025-07-18', 7.705, 104.1718, 'The Demon Slayer Corps are drawn into the Infinity Castle, where Tanjiro, Nezuko, and the Hashira face terrifying Upper Rank demons in a desperate fight as the final battle against Muzan Kibutsuji begins.'),
(1510745, 'Bodycam', 'Bodycam', 1, 1, '2026-03-12', 5.183, 114.1883, 'A call to a quiet suburban home unleashes unthinkable carnage when two officers mistakenly shoot a man and his infant child, spiraling the tragedy into a fierce, unrelenting fall into the unknown.'),
(1241752, 'Rita', 'Rita', 1, 1, '2024-03-22', 6.1, 114.4071, 'Rita, who finds herself alone when husband Ariel works abroad. They both find solace and sexual satisfaction in other people. When Ariel comes back, they both act like nothing happened. But will this keep their marriage from falling apart?'),
(1084242, 'Zootopia 2', 'Zootopia 2', 1, 1, '2025-11-26', 7.62, 99.1995, 'After cracking the biggest case in Zootopia''s history, rookie cops Judy Hopps and Nick Wilde find themselves on the twisting trail of a great mystery when Gary De''Snake arrives and turns the animal metropolis upside down. To crack the case, Judy and Nick must go undercover to unexpected new parts of town, where their growing partnership is tested like never before.'),
(1290821, 'Shelter', 'Shelter', 1, 1, '2026-01-28', 7.112, 112.1762, 'A man living in self-imposed exile on a remote island rescues a young girl from a violent storm, setting off a chain of events that forces him out of seclusion to protect her from enemies tied to his past.'),
(1414413, 'Brothers Under Fire', 'Brothers Under Fire', 1, 1, '2026-04-15', 6.237, 91.8866, 'Captain Jordan Wright''s squadron on leave for a wedding in Mexico encounters a murderous cartel. As Jordan tries to lead survivors to safety, war erupts between his squad and the cartel, forcing him into a battle to save his men.'),
(82023, 'Hotel Desire', 'Hotel Desire', 1, 1, '2011-12-07', 6.2, 57.5432, 'Antonia is a single mother who works as a hotel maid in Berlin. A normal hot summer day takes a dramatic turn when she crosses paths with a particular guest of the hotel, famous blind portrait painter Julius Pass.'),
(1242898, 'Predator: Badlands', 'Predator: Badlands', 1, 1, '2025-11-05', 7.697, 91.3773, 'Cast out from his clan, a young Predator finds an unlikely ally in a damaged android and embarks on a treacherous journey in search of the ultimate adversary.'),
(1173559, 'Insidious Inferno', 'Insidious Inferno', 1, 1, '2024-11-29', 6.133, 81.0175, 'A secluded cottage is plagued by gruesome murders and unbeknownst to the inhabitants something other worldly lurks within the halls. Can the couple solve the mystery of the cursed grounds in time or will they open the door to the inferno?'),
(755898, 'War of the Worlds', 'War of the Worlds', 1, 1, '2025-07-29', 4.146, 85.5186, 'Will Radford is a top analyst for Homeland Security who tracks potential threats through a mass surveillance program, until one day an attack by an unknown entity leads him to question whether the government is hiding something from him... and from the rest of the world.'),
(1171145, 'Crime 101', 'Crime 101', 1, 1, '2026-02-11', 6.959, 75.6029, 'When an elusive thief whose high-stakes heists unfold along the iconic 101 freeway in Los Angeles eyes the score of a lifetime, with hopes of this being his final job, his path collides with a disillusioned insurance broker who is facing her own crossroads. Determined to crack the case, a relentless detective closes in on the operation, raising the stakes even higher.'),
(440249, 'After Porn Ends 2', 'After Porn Ends 2', 1, 1, '2017-03-28', 5.4, 72.2206, 'After Porn Ends 2 picks up where its predecessor left off and not only turns back the clock to meet the oldest living stars in adult film''s history, but goes in depth with some of Its most current retirees and juxtaposes their experiences in a life after porn. Delving deeper into society''s ongoing stigmas of race, misogyny, and the reality of decreasing opportunities for these former VHS box cover stars. For some, their careers in adult entertainment is accepted proudly and without regret. In fact, it seems to have proven to be the pathway to their current happiness and inner peace. For others, however, a career in porn has proven to be a conduit to certain despair as they struggle to find a way to bury their past and emerge with a new career or calling.'),
(1235192, 'Wormtown', 'Wormtown', 1, 1, '2025-09-27', 5.8, 89.182, 'One year into a plague of flesh-eating, mind-altering worms, the nocturnal town of Ashland, Ohio, has embraced the parasites’ rule. Under cult-like Mayor Joshua, zealous Ranchers spread their gospel—by persuasion or by force. A trio of uninfected women cling to survival through scavenging, extreme hygiene, and evasion. But everyone breaks eventually, unleashing betrayal, sacrilege, and body horror.'),
(1426822, 'Mortal Game', 'Mortal Game', 1, 1, '2025-02-03', 7.667, 94.1974, 'A group of hunters travel to a mysterious island to track down a legendary forest creature. They soon realize their guide has set them up as bait, forcing them to confront a highly intelligent predator that terrorizes them one by one.'),
(1419406, 'The Shadow''s Edge', '捕风追影', 1, 1, '2025-08-16', 7.252, 72.7477, 'Macau Police brings the tracking expert police officer out of retirement to help catch a dangerous group of professional thieves.'),
(848116, 'Rocky Aur Rani Kii Prem Kahaani', 'रॉकी और रानी की प्रेम कहानी', 1, 1, '2023-07-28', 6.137, 54.728, 'Gym-freak brat Rocky falls in love with Rani, who comes from a well-educated Bengali family. Being from polar opposite worlds, the two decide to switch their families to adjust to each other''s cultures and backgrounds and to know if their marriage will survive. Rocky and Rani are trapped in a world where they are united by love but divided by families and the ultimate question is will they fit in?'),
(460465, 'Mortal Kombat', 'Mortal Kombat', 1, 1, '2021-04-07', 6.993, 92.2177, 'Washed-up MMA fighter Cole Young, unaware of his heritage, and hunted by Emperor Shang Tsung''s best warrior, Sub-Zero, seeks out and trains with Earth''s greatest champions as he prepares to stand against the enemies of Outworld in a high stakes battle for the universe.');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(1368166, 'The Housemaid', 'The Housemaid', 1, 1, '2025-12-18', 7.2, 69.2034, 'Trying to escape her past, Millie Calloway accepts a job as a live-in housemaid for the wealthy Nina and Andrew Winchester. But what begins as a dream job quickly unravels into something far more dangerous—a sexy, seductive game of secrets, scandal, and power.'),
(7451, 'xXx', 'xXx', 1, 1, '2002-08-09', 5.986, 68.503, 'Xander Cage is your standard adrenaline junkie with no fear and a lousy attitude. When the US Government "recruits" him to go on a mission, he''s not exactly thrilled. His mission: to gather information on an organization that may just be planning the destruction of the world, led by the nihilistic Yorgi.'),
(840464, 'Greenland 2: Migration', 'Greenland 2: Migration', 1, 1, '2026-01-07', 6.41, 71.9531, 'Having found the safety of the Greenland bunker after the comet Clarke decimated the Earth, the Garrity family must now risk everything to embark on a perilous journey across the wasteland of Europe to find a new home.'),
(1579, 'Apocalypto', 'Apocalypto', 1, 1, '2006-12-07', 7.605, 72.3479, 'Set in the Mayan civilization, when a man''s idyllic presence is brutally disrupted by a violent invading force, he is taken on a perilous journey to a world ruled by fear and oppression where a harrowing end awaits him. Through a twist of fate and spurred by the power of his love for his woman and his family he will make a desperate break to return home and to ultimately save his way of life.'),
(1207162, 'Rise of the Conqueror', 'Rise of the Conqueror', 1, 1, '2026-04-09', 5.9, 51.9978, 'In the 14th-century, as the Silk Road crumbles and rival factions tear the land apart, fearless warrior Timur emerges from exile. Stripped of everything, he fights to unite the fractured kingdoms, using strategy and sheer will to carve an empire from chaos. Undefeated in battle and widely regarded as one of history’s greatest military leaders and tacticians, not to mention one of its most brutal, Timur would found the Timurid Empire, which ruled over modern-day Afghanistan, Iran and Central Asia.'),
(157336, 'Interstellar', 'Interstellar', 1, 1, '2014-11-05', 8.471, 64.1736, 'The adventures of a group of explorers who make use of a newly discovered wormhole to surpass the limitations on human space travel and conquer the vast distances involved in an interstellar voyage.'),
(1352874, 'The Crucifix: Blood of the Exorcist', 'The Crucifix: Blood of the Exorcist', 1, 1, '2025-01-09', 5.821, 58.8422, 'A gruesome discovery in the grounds of their new home plunges a young couple into a maelstrom of spiritual possession, pagan rituals, Viking battles, and violent revenge.'),
(1159559, 'Scream 7', 'Scream 7', 1, 1, '2026-02-25', 6.062, 65.3263, 'When a new Ghostface killer emerges in the quiet town where Sidney Prescott has built a new life, her darkest fears are realized as her daughter becomes the next target. Determined to protect her family, Sidney must face the horrors of her past to put an end to the bloodshed once and for all.'),
(249397, 'Nymphomaniac: Vol. II', 'Nymphomaniac: Vol. II', 1, 1, '2013-12-25', 6.707, 67.7707, 'The continuation of Joe''s sexually dictated life delves into the darker aspects of her adult life and what led to her being in Seligman''s care.'),
(91478, 'Minnesota Clay', 'Minnesota Clay', 1, 1, '1964-11-12', 6.122, 42.0759, 'Wrongfully imprisoned for a crime he didn''t commit, Minnesota Clay seeks revenge on the man who withheld evidence at his trial. There is a problem however, he is going blind.'),
(334535, 'The Ticket', 'The Ticket', 1, 1, '2016-10-09', 5.679, 41.8164, 'A blind man who regains his vision finds himself becoming metaphorically blinded by his obsession for the superficial.'),
(609681, 'The Marvels', 'The Marvels', 1, 1, '2023-11-08', 5.941, 58.2376, 'When her duties send her to an anomalous wormhole linked to a Kree revolutionary, Carol''s powers become entangled with that of Jersey City super-fan Kamala Khan, aka Ms. Marvel, and Carol''s estranged niece, now S.A.B.E.R. astronaut Captain Monica Rambeau. Together, this unlikely trio must team up and learn to work in concert to save the universe.'),
(1301421, 'The Sheep Detectives', 'The Sheep Detectives', 1, 1, '2026-04-30', 7.8, 65.9591, 'George Hardy is a shepherd who reads detective novels to his beloved sheep every night, assuming they can''t possibly understand. But when a mysterious incident disrupts life on the farm, the sheep realize they must become the detectives. As they follow the clues and investigate human suspects, they prove that even sheep can be brilliant crime-solvers.'),
(510657, 'Wellwood', 'Wellwood', 1, 1, '2025-03-24', 5.6, 67.6454, 'Nick makes an extraterrestrial discovery that he decides will cure his wife of her terminal illness.'),
(1383731, 'Protector', 'Protector', 1, 1, '2026-02-20', 6.3, 62.8091, 'Nikki''s life is shattered when her daughter is kidnapped. Thrust into the criminal underworld while hunted by cops and military, she must fight to rescue her child.'),
(1084577, 'Balls Up', 'Balls Up', 1, 1, '2026-04-15', 5.783, 53.6207, 'Two marketing executives go "balls out" and pitch a bold full‑coverage condom sponsorship with the World Cup. After their drunken celebration in Brazil sparks a global scandal, they must outrun furious fans, criminals, and power-hungry officials to salvage their careers and make it home alive.'),
(1641319, 'Sniper: No Nation', 'Sniper: No Nation', 1, 1, '2026-04-07', 6.213, 51.1234, 'Brandon Beckett and Agent Zero lead a rescue mission in Costa Verde when their friends are taken hostage.'),
(458293, 'Michael Jackson: Searching for Neverland', 'Michael Jackson: Searching for Neverland', 1, 1, '2017-05-29', 6.541, 56.1072, 'Based on the best-selling book, Remember the Time: Protecting Michael Jackson in His Final Days, and told through the eyes of Jackson''s trusted bodyguards, Bill Whitfield and Javon Beard. The movie will reveal firsthand the devotion Michael Jackson had to his children, and the hidden drama that took place during the last two years of his life.'),
(78192, 'Michael Jackson: The Life of an Icon', 'Michael Jackson: The Life of an Icon', 1, 1, '2011-11-02', 8.0, 60.4025, 'See Michael Jackson, one of the most recognizable and popular entertainers of all time, like never before in the feature-length tribute Michael Jackson: The Life of an Icon. Known to millions of fans worldwide for his record-breaking albums, groundbreaking music videos, mesmerizing dance moves and humanitarian efforts, his true story has never really been told...until now. This unprecedented look into the King of Pop''s fascinating life includes all-new interviews with his mother Katherine Jackson as well as siblings Tito and Rebbie Jackson,  his nephew  Jaafar Jackson and niece Tahkyah brings plenty Jackson and Friends ends and music legends such as Smokey Robinson, Dionne Warwick and  his 3 children and many more.'),
(10693, 'Peter Pan', 'Peter Pan', 1, 1, '1953-02-05', 7.189, 37.5379, 'Leaving the safety of their nursery behind, Wendy, Michael and John follow Peter Pan to a magical world where childhood lasts forever. But while in Neverland, the kids must face Captain Hook and foil his attempts to get rid of Peter for good.'),
(1534530, 'The Whisper', 'El Susurro', 1, 1, '2026-01-22', 6.875, 53.3247, 'Fleeing from their violent father, siblings Lucía and Adrián take refuge in a remote mansion. With the help of a hidden micro-camera on a cat, Lucía uncovers a terrifying secret: their neighbors are part of a criminal network that kidnaps teenage girls to make snuff films, and they intend to get rid of the siblings. As Lucía fights to protect her brother, she must face a dark family curse that follows them into their newfound sanctuary.'),
(441168, 'From Straight A''s to XXX', 'From Straight A''s to XXX', 1, 1, '2017-02-11', 5.8, 51.9158, 'When a change of circumstances leaves Miriam unable to pay her college tuition, she makes a surprising decision: to start performing in adult films, using the pseudonym Belle Knox. Miriam lies to her family and her friends at school, keeping her double life a secret. But soon rumours spread and Miriam becomes the subject of vicious online attacks and unwanted attention. Miriam fights back: she talks to the media, saying her new line of work empowers her as a feminist. But her confident stand has unintended consequences. Miriam is shunned by her conservative family and her colleagues in the adult film world. One impulsive decision has quickly spiralled out of control - and Miriam''s problems are just beginning.'),
(502356, 'The Super Mario Bros. Movie', 'The Super Mario Bros. Movie', 1, 1, '2023-04-05', 7.6, 50.6966, 'While working underground to fix a water main, Brooklyn plumbers—and brothers—Mario and Luigi are transported down a mysterious pipe and wander into a magical new world. But when the brothers are separated, Mario embarks on an epic quest to find Luigi.'),
(1265609, 'War Machine', 'War Machine', 1, 1, '2026-02-12', 7.264, 53.6001, 'On one last grueling mission during Army Ranger training, a combat engineer must lead his unit in a fight against a giant otherworldly killing machine.'),
(744275, 'After We Fell', 'After We Fell', 1, 1, '2021-09-01', 7.005, 49.6277, 'Just as Tessa''s life begins to become unglued, nothing is what she thought it would be. Not her friends nor her family. The only person that she should be able to rely on is Hardin, who is furious when he discovers the massive secret that she''s been keeping. Before Tessa makes the biggest decision of her life, everything changes because of revelations about her family.'),
(278, 'The Shawshank Redemption', 'The Shawshank Redemption', 1, 1, '1994-09-23', 8.72, 48.7001, 'Imprisoned in the 1940s for the double murder of his wife and her lover, upstanding banker Andy Dufresne begins a new life at the Shawshank prison, where he puts his accounting skills to work for an amoral warden. During his long stretch in prison, Dufresne comes to be admired by the other inmates -- including an older prisoner named Red -- for his integrity and unquenchable sense of hope.'),
(73353, 'Man in the Mirror: The Michael Jackson Story', 'Man in the Mirror: The Michael Jackson Story', 1, 1, '2004-08-06', 6.3, 45.5049, 'Chronicles the rise and fall of pop king Michael Jackson.'),
(24428, 'The Avengers', 'The Avengers', 1, 1, '2012-04-25', 8.018, 49.5956, 'When an unexpected enemy emerges and threatens global safety and security, Nick Fury, director of the international peacekeeping agency known as S.H.I.E.L.D., finds himself in need of a team to pull the world back from the brink of disaster. Spanning the globe, a daring recruitment effort begins!'),
(1470130, 'The Mortuary Assistant', 'The Mortuary Assistant', 1, 1, '2026-02-13', 5.372, 46.3994, 'Rebecca Owens, a recent mortuary science graduate takes a night shift job at River Fields Mortuary. Initially, the job seems straightforward — embalming bodies, completing paperwork, and keeping things tidy. But once Rebecca starts working the night shift, things take a dark turn.'),
(1601797, '¿Quieres ser mi novia?', '¿Quieres ser mi novia?', 1, 1, '2026-02-12', 8.487, 52.7809, 'Javi and Lu''s relationship faces dangerous territory as old and new temptations emerge: a young woman reigniting Javi''s chemistry and a mature man pursuing Lu. Through humor, entanglements, and surprises, their love is tested.'),
(1087040, 'Money Shot: The Pornhub Story', 'Money Shot: The Pornhub Story', 1, 1, '2023-03-15', 5.768, 47.6071, 'Featuring interviews with performers, activists and past employees, this documentary offers a deep dive into the successes and scandals of Pornhub.'),
(12476, 'The Hidden', 'The Hidden', 1, 1, '1987-10-30', 6.899, 34.9295, 'When average, law-abiding citizens suddenly turn to a life of hedonistic behavior and violent crime, Detective Tom Beck is tasked with helping young FBI agent Lloyd Gallagher determine the cause.'),
(1317448, 'No Place to Be Single', 'Non è un paese per single', 1, 1, '2026-05-08', 6.8, 47.5325, 'A brilliant and intelligent love comedy that celebrates second chances and new horizons, starring a strong and determined woman who settles the score.'),
(1110034, 'Kraken', 'Kraken', 1, 1, '2026-02-06', 6.016, 47.3094, 'Marine biologist Johanne is doing research on a fish farm in Vangsnes, a rural community located by the fjord, when she encounters several strange occurrences. Along with the brutal deaths of two local teenagers, all signs point to the deep fjord; can there be more to the depths than the eye can see? At the bottom of the deepest fjord rests a mythical monster as large as a mountain, with a myriad of arms ready to crush and devour anything they can grab.'),
(1316092, '"Wuthering Heights"', '"Wuthering Heights"', 1, 1, '2026-02-11', 6.547, 46.5348, 'Tragedy strikes when Heathcliff falls in love with Catherine Earnshaw, a woman from a wealthy family in 18th-century England.'),
(299536, 'Avengers: Infinity War', 'Avengers: Infinity War', 1, 1, '2018-04-25', 8.234, 49.0896, 'As the Avengers and their allies have continued to protect the world from threats too large for any one hero to handle, a new danger has emerged from the cosmic shadows: Thanos. A despot of intergalactic infamy, his goal is to collect all six Infinity Stones, artifacts of unimaginable power, and use them to inflict his twisted will on all of reality. Everything the Avengers have fought for has led up to this moment - the fate of Earth and existence itself has never been more uncertain.'),
(670435, 'Female Teacher Diary: Forbidden Sex', '女教師日記 禁じられた性', 1, 1, '1995-09-08', 4.8, 45.3551, 'The film depicts the relationship between a beautiful teacher and a male teacher, popular among female students, an excellent student who tells the teacher about his feelings using an answering machine, and a high school student who bets on whether she can have a relationship with a male teacher. This is the debut full-length work by Hideo Nakata.'),
(1160946, 'Animalicious', 'Animalicious', 1, 1, '1999-01-01', 9.0, 30.4207, 'A film about fate, co-existence, vanity, justice, karma and forgiveness, ANIMALICOUS comprises six stories of people and the animals that shot them, fell on them, and generally caused mayhem of one sort or another. Filmed in Kentucky, Missouri, and England, ANIMALICOUS features a bomb-diving duck, a squirrel which thinks it’s landed on Normandy Beach, a hawk that could easily work for a hair growth pharmaceutical company, a parakeet, a turkey, a hungry snake, and one tiny little dog. It’s a funny but wry account of how animals can be a way of defining ourselves. In ANIMALICIOUS Lewis displays a genuine knack for uncovering the comic and quizzical relationships that exist between people and creatures great and small.'),
(1476740, 'Influencers', 'Influencers', 1, 1, '2025-07-26', 6.53, 41.3113, 'In the picturesque landscapes of Southern France, a young woman''s chilling fascination with murder and identity theft sends her life into a whirlwind of chaos.'),
(1368337, 'The Odyssey', 'The Odyssey', 1, 1, '2026-07-15', 0.0, 43.7762, 'Odysseus, the legendary King of Ithaca, embarks on a long and perilous journey home following the Trojan War. Throughout his voyage, he is forced to confront the whims of gods, mythological monsters, and trials that stretch both his cunning and his humanity to the breaking point.');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(1292662, 'Slaughterhouse On The Hill', 'Slaughterhouse On The Hill', 1, 1, '2024-05-03', 5.889, 39.6001, 'A night of terror ensues when a group of friends party at an abandoned slaughterhouse.'),
(1010581, 'My Fault', 'Culpa mía', 1, 1, '2023-06-08', 7.741, 41.1527, 'Noah must leave her city, boyfriend, and friends to move into William Leister''s mansion, the flashy and wealthy husband of her mother Rafaela. As a proud and independent 17 year old, Noah resists living in a mansion surrounded by luxury. However, it is there where she meets Nick, her new stepbrother, and the clash of their strong personalities becomes evident from the very beginning.'),
(10729, 'Quick Change', 'Quick Change', 1, 1, '1990-07-13', 6.691, 30.7424, 'With the aid of his girlfriend, Phyllis Potter, and best friend, Loomis, Grimm enters a Manhattan bank dressed as a clown, creates a hostage situation and executes a flawless robbery. The only thing left for the trio to do is make their getaway out of the city and to the airport. It sounds simple enough, but it seems that fate deserts them immediately after the bank heist. One mishap after another conspires to keep these robbers from reaching freedom.'),
(1177445, 'Cannibal Mukbang', 'Cannibal Mukbang', 1, 1, '2025-09-25', 4.722, 48.8213, 'Shy and looking for love, Mark quickly becomes smitten with the outgoing and mysterious Ash. But as his feelings for her intensify, so does his unexpected submersion into Ash''s biggest love: the wild world of mukbanging. And with it, lots of bloodshed.'),
(976912, 'Graphic Desires', 'Graphic Desires', 1, 1, '2023-08-31', 6.768, 49.0496, 'When reclusive Franklin cheats on his partner with a mysterious girl he meets on a dating app, it becomes the start of a deadly obsession.'),
(1234731, 'Anaconda', 'Anaconda', 1, 1, '2025-12-24', 5.876, 41.6128, 'A group of friends facing mid-life crises head to the rainforest with the intention of remaking their favorite movie from their youth, only to find themselves in a fight for their lives against natural disasters, giant snakes and violent criminals.'),
(1038918, 'Magistrate Woman Prison Collection II', '美女奉行 おんな牢秘抄II', 1, 1, '1995-09-21', 6.0, 113.3191, NULL),
(184314, 'Young & Beautiful', 'Jeune & Jolie', 1, 1, '2013-08-21', 6.506, 46.3248, 'Isabelle, a 17-year-old student, loses her virginity during a quick holiday romance. When she returns home, she begins a secret life as a prostitute for a year.'),
(17741, 'Stoned', 'Stoned', 1, 1, '2005-11-18', 5.125, 28.8248, 'A chronicle of the sordid life and suspicious death of Rolling Stones co-founder Brian Jones, who was found in the bottom of his swimming pool weeks after being let go from the band.'),
(106098, 'Egyptian Melodies', 'Egyptian Melodies', 1, 1, '1931-08-21', 6.059, 29.0688, 'A spider gets lost inside the sphinx.'),
(911430, 'F1', 'F1', 1, 1, '2025-06-25', 7.754, 43.1832, 'Racing legend Sonny Hayes is coaxed out of retirement to lead a struggling Formula 1 team—and mentor a young hotshot driver—while chasing one more chance at glory.'),
(238, 'The Godfather', 'The Godfather', 1, 1, '1972-03-14', 8.686, 38.3013, 'Spanning the years 1945 to 1955, a chronicle of the fictional Italian-American Corleone crime family. When organized crime family patriarch, Vito Corleone barely survives an attempt on his life, his youngest son, Michael steps in to take care of the would-be killers, launching a campaign of bloody revenge.'),
(1038392, 'The Conjuring: Last Rites', 'The Conjuring: Last Rites', 1, 1, '2025-09-03', 6.884, 46.0523, 'Paranormal investigators Ed and Lorraine Warren take on one last terrifying case involving mysterious entities they must confront.'),
(774444, 'Cinematographer', 'Cinematographer', 1, 1, '2020-12-04', 0.0, 27.4653, 'The life of Donald M. Morgan, one of Hollywood’s most prolific artists, is a unique, rags-to-riches story about a man who’s had a life-changing effect on the people around him, both personally and professionally. By sharing stories of his lengthy career, working with filmmakers like Robert Zemeckis, John Carpenter and Joseph Sargent, Morgan recounts pivotal moments in the art of filmmaking for over four decades, through interviews with fellow greats Owen Roizman (The Exorcist) and Jack N. Green (Unforgiven). But at the heart of the film is an emotional journey along the road to recovery in an industry that is ripe with dysfunction and addiction. Inspiring, heartbreaking, and funny, “Cinematographer” shares the story of one of the film industry''s finest human beings.'),
(1084187, 'Pretty Lethal', 'Pretty Lethal', 1, 1, '2026-03-13', 6.722, 38.7515, 'A troupe of ballerinas find themselves fighting for survival as they attempt to escape from a remote inn after their bus breaks down on the way to a dance competition.'),
(1196067, 'Worldbreaker', 'Worldbreaker', 1, 1, '2025-10-30', 5.898, 41.7628, 'Five years ago, a tear in the fabric of reality brought creatures to our world from an alternate dimension bent on our destruction. A father hides his daughter on an island to keep her safe while he prepares her for survival and the battles to come. But when the world is about to break, no place is safe.'),
(1266992, 'Balinsasayaw', 'Balinsasayaw', 1, 1, '2024-05-17', 6.833, 39.1491, 'A rich woman marries a charming womanizer who conspires with his wife’s best friend. When all the revelations are exposed, the tables suddenly turn.'),
(805681, 'Deepfrozen', 'Deepfrozen', 1, 1, '2006-09-07', 9.0, 27.6397, 'Ronnie lives in a small sleepy village and is the owner of a small company for deep-frozen goods. Daydreams, contact ads, the firemen''s brassband, the weekly visits at his shrink and his buddy Lars'' cynical remarks about air guitar and vinyl-records are the highlights of Ronnie''s life. Already, as a kid, he suffered from being under the pressure of his power- and manhood-fixed mother. Ronnie''s feelings are as deep-frozen as his goods. Until the day, a wonderful being - one of the female kind - strands in the village. The local priest hires the young girl, a groupie with the name of Zoya, as housekeeper and within days, Zoya turns the whole manship of the village mad and horny. Also Ronnie falls for Zoya and, well yes, lucky for once, marries her. However, since the presence of Zoya, strange things have happened in the village. Everybody who tries to search in Zoya''s unkown past dies, disappears. Slowly that well-known fear sneaks into Ronnie''s body: men''s fear of women.'),
(803796, 'KPop Demon Hunters', 'KPop Demon Hunters', 1, 1, '2025-06-20', 8.016, 39.0283, 'When K-pop superstars Rumi, Mira and Zoey aren''t selling out stadiums, they''re using their secret powers to protect their fans from supernatural threats.'),
(1304313, 'Lee Cronin''s The Mummy', 'Lee Cronin''s The Mummy', 1, 1, '2026-04-15', 6.712, 38.7645, 'The young daughter of a journalist disappears into the desert without a trace—eight years later, the broken family is shocked when she is returned to them, as what should be a joyful reunion turns into a living nightmare.'),
(425274, 'Now You See Me: Now You Don''t', 'Now You See Me: Now You Don''t', 1, 1, '2025-11-12', 6.512, 40.3535, 'The original Four Horsemen reunite with a new generation of illusionists to take on powerful diamond heiress Veronika Vanderberg, who leads a criminal empire built on money laundering and trafficking. The new and old magicians must overcome their differences to work together on their most ambitious heist yet.'),
(1272837, '28 Years Later: The Bone Temple', '28 Years Later: The Bone Temple', 1, 1, '2026-01-14', 7.122, 36.5045, 'Dr. Kelson finds himself in a shocking new relationship - with consequences that could change the world as they know it - and Spike''s encounter with Jimmy Crystal becomes a nightmare he can''t escape.'),
(1270125, 'Monster on a Plane', 'Monster on a Plane', 1, 1, '2024-11-07', 4.683, 33.4549, 'An exotic animal turns into a monster and becomes a deadly danger for all passengers.'),
(81774, 'Exploits of a Young Don Juan', 'Les Exploits d''un jeune Don Juan', 1, 1, '1986-11-04', 6.041, 25.6439, 'In 1914, sixteen year old Roger returned home from boarding school during vacation to find his puberty hit hard in a house filled with beautiful women. These women have previous engagements with other men who are away, and during this time, Roger impregnates them all, including his aunt and sister, then devises plans to cuckold the men.'),
(27205, 'Inception', 'Inception', 1, 1, '2010-07-15', 8.371, 38.1343, 'Cobb, a skilled thief who commits corporate espionage by infiltrating the subconscious of his targets is offered a chance to regain his old life as payment for a task considered to be impossible: "inception", the implantation of another person''s idea into a target''s subconscious.'),
(967998, 'Fatal Conspiracy', 'Conspiração Fatal', 1, 1, '2022-05-26', 7.0, 37.4907, 'Davi Martins, a commercial director of a financial institution, and Juliana Martins, a personal trainer, are a couple trying to recover from a crisis. At work, Davi ends up getting involved in the investigation of a financial scandal, putting himself in the crosshairs of dangerous people. Little by little, Juliana discovers that her new home may not be a new beginning, but the stage for a real nightmare. Some secrets may end her life.'),
(1651233, 'Son-in-Law', 'El yerno', 1, 1, '2026-04-18', 5.1, 32.6483, 'José Sánchez has big ambitions, terrible instincts, and a mustache to match. After a string of bad deals, he accidentally bluffs his way into becoming El Serpiente, a political boss feared for all the wrong reasons. Now he must pull off one final deal to stay alive — a deal far beyond anything he can fake.'),
(1688652, 'Gary', 'Gary', 1, 1, '2026-05-05', 7.083, 40.3434, 'Two friends go on a work trip and encounter unexpected challenges and local personalities as they navigate their assignment. Their efforts to adapt to unfamiliar surroundings highlights moments of humor, small-town culture and the unpredictable nature of work travel. As they troubleshoot problems, their experience leaves a lasting impression and offers new perspectives on their friendship.'),
(1115544, 'Mike & Nick & Nick & Alice', 'Mike & Nick & Nick & Alice', 1, 1, '2026-03-14', 6.779, 37.5295, 'Two gangsters and the woman they love try to survive the most dangerous night of their lives. As if that wasn’t enough, there’s one wild ingredient added to the mix: a time machine.'),
(1075175, 'How to Have Sex', 'How to Have Sex', 1, 1, '2023-11-02', 6.24, 35.7, 'Three British teenage girls go on a rites-of-passage holiday—drinking, clubbing and hooking up, in what should be the best summer of their lives.'),
(496243, 'Parasite', '기생충', 1, 1, '2019-05-30', 8.494, 34.8611, 'All unemployed, Ki-taek''s family takes peculiar interest in the wealthy and glamorous Parks for their livelihood until they get entangled in an unexpected incident.'),
(634649, 'Spider-Man: No Way Home', 'Spider-Man: No Way Home', 1, 1, '2021-12-15', 7.9, 33.5008, 'Peter Parker is unmasked and no longer able to separate his normal life from the high-stakes of being a super-hero. When he asks for help from Doctor Strange the stakes become even more dangerous, forcing him to discover what it truly means to be Spider-Man.'),
(39924, 'Exposé', 'Exposé', 1, 1, '1976-03-01', 4.951, 34.6412, 'A paranoid writer is unable to get started on his second novel. He hires a secretary and then his troubles really begin.'),
(155, 'The Dark Knight', 'The Dark Knight', 1, 1, '2008-07-16', 8.53, 34.9916, 'Batman raises the stakes in his war on crime. With the help of Lt. Jim Gordon and District Attorney Harvey Dent, Batman sets out to dismantle the remaining criminal organizations that plague the streets. The partnership proves to be effective, but they soon find themselves prey to a reign of chaos unleashed by a rising criminal mastermind known to the terrified citizens of Gotham as the Joker.'),
(662707, 'Starbright', 'Starbright', 1, 1, '2026-02-27', 6.5, 34.7242, 'A young woman becomes the guardian of a fallen star, which she must protect from dangerous forces with the help of a brave stranger.'),
(680, 'Pulp Fiction', 'Pulp Fiction', 1, 1, '1994-09-10', 8.5, 34.5313, 'A burger-loving hit man, his philosophical partner, a drug-addled gangster''s moll and a washed-up boxer converge in this sprawling, comedic crime caper. Their adventures unfurl in three stories that ingeniously trip back and forth in time.'),
(341054, 'Fool Japan: The ABCs of Tetsudon', '「フールジャパン　ABC・オブ・鉄ドン」ついに劇場公開', 1, 1, '2014-03-01', 0.0, 24.4543, '''Testudon'', one of the most famous foolish film festivals, made a foolish anthology film about ''Japan'' with 26 directors. Naturally, the directors are also foolish enough, so that you might wonder if it is really about Japan or get headache at the screening.At least, some of the 26 various works will please you. It is inevitable that the theater room will be full of laughter, hand claps, roars or booings like ''Pay back the money!''. But we won''t reimburse you!'),
(11013, 'Secretary', 'Secretary', 1, 1, '2002-09-20', 6.791, 37.2086, 'A young woman, recently released from a mental hospital, gets a job as a secretary to a demanding lawyer, where their employer-employee relationship turns into a sexual, sadomasochistic one.'),
(603, 'The Matrix', 'The Matrix', 1, 1, '1999-03-31', 8.244, 35.4441, 'Set in the 22nd century, The Matrix tells the story of a computer hacker who joins a group of underground insurgents fighting the vast and powerful computers who now rule the earth.'),
(1290417, 'Thrash', 'Thrash', 1, 1, '2026-04-10', 5.952, 33.9859, 'When a Category 5 hurricane decimates a coastal town, the storm surge brings devastation, chaos, and something far more frightening onto shore: hungry sharks.');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(1010755, 'The Strangers: Chapter 3', 'The Strangers: Chapter 3', 1, 1, '2026-02-05', 5.646, 32.5459, 'Tethered by a frightening conclusion, Maya and the Strangers are locked on an unavoidable, unforgiving collision course — a showdown that proves they’re far from strangers now.'),
(1168190, 'The Wrecking Crew', 'The Wrecking Crew', 1, 1, '2026-01-28', 6.888, 33.8957, 'Estranged half-brothers Jonny and James reunite after their father''s mysterious death. As they search for the truth, buried secrets reveal a conspiracy threatening to tear their family apart.'),
(1214361, 'Bad Men Must Bleed', 'Bad Men Must Bleed', 1, 1, '2026-03-12', 0.0, 29.9248, 'After a young girl’s family is brutally murdered by ruthless outlaw Harrison Griggs, she forms an unlikely bond with a haunted Civil War veteran turned fugitive known as ''The Butcher''. Together, they must stop Griggs and his gang before he seizes control of the town.'),
(1367642, 'Reminders of Him', 'Reminders of Him', 1, 1, '2026-03-11', 7.289, 37.2899, 'When Diem''s custodial grandparents adamantly refuse Kenna''s attempts to see her daughter, Kenna discovers unexpected compassion, and then something truer and deeper, with former NFL player and local bar owner Ledger. As their secret romance develops, so do the dangers for both of them, leading Kenna toward heartbreak and, ultimately, the hope for a second chance.'),
(299534, 'Avengers: Endgame', 'Avengers: Endgame', 1, 1, '2019-04-24', 8.234, 34.5695, 'After the devastating events of Avengers: Infinity War, the universe is in ruins due to the efforts of the Mad Titan, Thanos. With the help of remaining allies, the Avengers must assemble once more in order to undo Thanos'' actions and restore order to the universe once and for all, no matter what consequences may be in store.'),
(122, 'The Lord of the Rings: The Return of the King', 'The Lord of the Rings: The Return of the King', 1, 1, '2003-12-17', 8.497, 33.8888, 'As armies mass for a final battle that will decide the fate of the world--and powerful, ancient forces of Light and Dark compete to determine the outcome--one member of the Fellowship of the Ring is revealed as the noble heir to the throne of the Kings of Men. Yet, the sole hope for triumph over evil lies with a brave hobbit, Frodo, who, accompanied by his loyal friend Sam and the hideous, wretched Gollum, ventures deep into the very dark heart of Mordor on his seemingly impossible quest to destroy the Ring of Power.​'),
(1234821, 'Jurassic World Rebirth', 'Jurassic World Rebirth', 1, 1, '2025-07-01', 6.264, 34.1277, 'Five years after the events of Jurassic World Dominion, covert operations expert Zora Bennett is contracted to lead a skilled team on a top-secret mission to secure genetic material from the world''s three most massive dinosaurs. When Zora''s operation intersects with a civilian family whose boating expedition was capsized, they all find themselves stranded on an island where they come face-to-face with a sinister, shocking discovery that''s been hidden from the world for decades.'),
(798645, 'The Running Man', 'The Running Man', 1, 1, '2025-11-11', 6.764, 36.2691, 'Desperate to save his sick daughter, working-class Ben Richards is convinced by The Running Man''s charming but ruthless producer to enter the deadly competition game as a last resort. But Ben''s defiance, instincts, and grit turn him into an unexpected fan favorite — and a threat to the entire system. As ratings skyrocket, so does the danger, and Ben must outwit not just the Hunters, but a nation addicted to watching him fall.'),
(533535, 'Deadpool & Wolverine', 'Deadpool & Wolverine', 1, 1, '2024-07-24', 7.558, 32.3151, 'A listless Wade Wilson toils away in civilian life with his days as the morally flexible mercenary, Deadpool, behind him. But when his homeworld faces an existential threat, Wade must reluctantly suit-up again with an even more reluctant Wolverine.'),
(1446616, 'Tu Yaa Main', 'तू या मैं', 1, 1, '2026-02-11', 6.313, 30.6935, 'A wannabe rapper from the outskirts of Mumbai and an affluent influencer elope to a coastal town, only to find themselves trapped in the pool of a derelict resort fighting for survival against the wrath of a ferocious crocodile.'),
(28322, 'Madness', 'Vacanze per un massacro', 1, 1, '1980-03-20', 5.0, 27.9903, 'An escaped convicted murderer invades the cottage of a man, his wife and the wife''s sister, whereupon he proceeds to torment this already dysfunctional trio with rape and violence.'),
(80175, 'Entre sábanas', 'Entre sábanas', 1, 1, '2008-04-04', 4.7, 39.491, 'A woman takes a man she just met at a nightclub to a hotel, so they can have a one-night stand, but things start to get complicated when he asks her to spend the night with him so they can have a chance to know about each other between the sheets.'),
(1022789, 'Inside Out 2', 'Inside Out 2', 1, 1, '2024-06-11', 7.545, 29.7318, 'Teenager Riley''s mind headquarters is undergoing a sudden demolition to make room for something entirely unexpected: new Emotions! Joy, Sadness, Anger, Fear and Disgust, who’ve long been running a successful operation by all accounts, aren’t sure how to feel when Anxiety shows up. And it looks like she’s not alone.'),
(1321179, 'The King''s Warden', '왕과 사는 남자', 1, 1, '2026-02-04', 7.1, 28.7644, 'In a remote mountain village of 15th-century Joseon, humble headman Heung-do hears a rumor that any village hosting an exiled nobleman will be blessed with abundance and fortune. Hoping to bring prosperity to his impoverished community, he eagerly submits a petition to host one—unaware that his guest is none other than the fallen monarch, deposed boy-king Danjong.'),
(1539104, 'JUJUTSU KAISEN: Execution', '劇場版 呪術廻戦「渋谷事変 特別編集版」×「死滅回游 先行上映」', 1, 1, '2025-11-07', 5.975, 30.4064, 'A veil abruptly descends over the busy Shibuya area amid the bustling Halloween crowds, trapping countless civilians inside. Satoru Gojo, the strongest jujutsu sorcerer, steps into the chaos. But lying in wait are curse users and spirits scheming to seal him away. Yuji Itadori, accompanied by his classmates and other top-tier jujutsu sorcerers, enters the fray in an unprecedented clash of curses — the Shibuya Incident. In the aftermath, ten colonies across Japan are transformed into dens of curses in a plan orchestrated by Noritoshi Kamo. As the deadly Culling Game starts, Special Grade sorcerer Yuta Okkotsu is assigned to carry out Yuji''s execution for his perceived crimes. A compilation movie of Shibuya Incident including the first two episodes of the Culling Games arc.'),
(950396, 'The Gorge', 'The Gorge', 1, 1, '2025-02-13', 7.616, 32.6618, 'Two highly trained operatives grow close from a distance after being sent to guard opposite sides of a mysterious gorge. When an evil below emerges, they must work together to survive what lies within.'),
(1499885, 'The Red Book Ritual: Gates of Hell', 'The Red Book Ritual: Gates of Hell', 1, 1, '2025-09-18', 6.44, 27.7419, 'Robbie embarks on a dangerous quest to contact his deceased girlfriend through a ritual that summons the dead. He heads to an abandoned house with a group of young people to perform the "Red Book Ritual." But during the summoning, supernatural forces awaken. Now they must face ancient horrors to survive.'),
(361743, 'Top Gun: Maverick', 'Top Gun: Maverick', 1, 1, '2022-05-21', 8.154, 31.0092, 'After more than thirty years of service as one of the Navy’s top aviators, and dodging the advancement in rank that would ground him, Pete “Maverick” Mitchell finds himself training a detachment of TOP GUN graduates for a specialized mission the likes of which no living pilot has ever seen.'),
(680493, 'Return to Silent Hill', 'Return to Silent Hill', 1, 1, '2026-01-21', 5.349, 41.784, 'When James receives a mysterious letter from his lost love Mary, he is drawn to Silent Hill—a once-familiar town now consumed by darkness. As he searches for her, James faces monstrous creatures and unravels a terrifying truth that will push him to the edge of his sanity.'),
(253376, 'In Darkness We Fall', 'La cueva', 1, 1, '2014-01-24', 5.869, 19.8535, 'Three boys and two girls go backpacking from the city to a paradisiacal island. There they rent motorcycles, travel around the prettiest and most remote spots, camp out in the woods, on a coastal cliff, get drunk and swim in the sea. The following day they enter a deep, maze-like cave to explore it and get lost inside.'),
(1120368, 'Horizon: An American Saga - Chapter 2', 'Horizon: An American Saga - Chapter 2', 1, 1, '2024-09-07', 7.5, 12.0928, 'Explore the lure of the Old West and how it was won—and lost—through the blood, sweat and tears of many. Spanning 15 years before, during, and following the Civil War, from 1859 to 1874, embark on an emotional journey across a country at war with itself, experienced through the lens of families, friends and foes all attempting to discover what it truly means to be the United States of America.'),
(1306368, 'The Rip', 'The Rip', 1, 1, '2026-01-13', 7.058, 33.9913, 'Trust frays when a team of Miami cops discovers millions in cash inside a run-down stash house, calling everyone — and everything — into question.'),
(932086, 'Horizon: An American Saga - Chapter 1', 'Horizon: An American Saga - Chapter 1', 1, 1, '2024-06-26', 6.813, 12.6025, 'In 1859, families discover the lure of the Old West as they settle in territories from Wyoming to Kansas. Meanwhile, a gruff cowboy finds himself on the run with a prostitute and a young boy after killing a fellow gunman.'),
(1002398, 'Donselya', 'Donselya', 1, 1, '2024-10-29', 6.45, 29.2393, 'Iris, an 18-year old virgin marries Joaquin, a rich widower, because of money. However, when he learns that Iris is not really a virgin, their honeymoon turns to a bloodbath.'),
(120, 'The Lord of the Rings: The Fellowship of the Ring', 'The Lord of the Rings: The Fellowship of the Ring', 1, 1, '2001-12-18', 8.433, 32.0696, 'Young hobbit Frodo Baggins, after inheriting a mysterious ring from his uncle Bilbo, must leave his home in order to keep it from falling into the hands of its evil creator. Along the way, a fellowship is formed to protect the ringbearer and make sure that the ring arrives at its final destination: Mt. Doom, the only place where it can be destroyed.'),
(13, 'Forrest Gump', 'Forrest Gump', 1, 1, '1994-06-23', 8.464, 29.1364, 'A man with a low IQ has accomplished great things in his life and been present during significant historic events—in each case, far exceeding what anyone imagined he could do. But despite all he has achieved, his one true love eludes him.'),
(1336770, 'Vaazha II', 'വാഴ II', 1, 1, '2026-04-02', 7.2, 31.6472, 'Four friends – Hashir, Alan, Ajin and Vinayak – are considered losers and troublemakers by parents, family and the school management. They face immense social pressure as they reach adulthood, embarking them on an emotional journey of self discovery and acceptance, where they finally learn to take up their responsibilities and find success.'),
(214756, 'Ted 2', 'Ted 2', 1, 1, '2015-06-25', 6.317, 31.0004, 'Newlywed couple Ted and Tami-Lynn want to have a baby, but in order to qualify to be a parent, Ted will have to prove he''s a person in a court of law.'),
(1658216, 'Stepdaddy', 'Stepdaddy', 1, 1, '2026-04-04', 5.0, 29.6441, 'Emotions and intrigue run high in this titillating taboo family affair. Chloe and Nica are sisters who both find themselves in their own passionate love affairs with their stepdad Carl.'),
(567609, 'Ready or Not', 'Ready or Not', 1, 1, '2019-08-21', 7.058, 31.8097, 'A young bride''s wedding night turns into her worst nightmare when her ridiculously rich in-laws force her to play a gruesome game of hide-and-seek.'),
(597, 'Titanic', 'Titanic', 1, 1, '1997-12-18', 7.902, 27.5264, '101-year-old Rose DeWitt Bukater tells the story of her life aboard the Titanic, 84 years later. A young Rose boards the ship with her mother and fiancé. Meanwhile, Jack Dawson and Fabrizio De Rossi win third-class tickets aboard the ship. Rose tells the whole story from Titanic''s departure through to its death—on its first and last voyage—on April 15, 1912.'),
(129, 'Spirited Away', '千と千尋の神隠し', 1, 1, '2001-07-20', 8.534, 29.2492, 'A young girl, Chihiro, becomes trapped in a strange new world of spirits. When her parents undergo a mysterious transformation, she must call upon the courage she never knew she had to free her family.'),
(1011985, 'Kung Fu Panda 4', 'Kung Fu Panda 4', 1, 1, '2024-03-02', 7.0, 28.5897, 'Po is gearing up to become the spiritual leader of his Valley of Peace, but also needs someone to take his place as Dragon Warrior. As such, he will train a new kung fu practitioner for the spot and will encounter a villain called the Chameleon who conjures villains from the past.'),
(550, 'Fight Club', 'Fight Club', 1, 1, '1999-10-15', 8.437, 29.193, 'A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy. Their concept catches on, with underground "fight clubs" forming in every town, until an eccentric gets in the way and ignites an out-of-control spiral toward oblivion.'),
(769, 'GoodFellas', 'GoodFellas', 1, 1, '1990-09-12', 8.453, 28.5907, 'The true story of Henry Hill, a half-Irish, half-Sicilian Brooklyn kid who is adopted by neighbourhood gangsters at an early age and climbs the ranks of a Mafia family under the guidance of Jimmy Conway.'),
(1430077, 'Hokum', 'Hokum', 1, 1, '2026-04-29', 6.8, 29.969, 'When novelist Ohm Bauman retreats to a remote inn to scatter his parents'' ashes, he is consumed by tales of a witch haunting the honeymoon suite. Disturbing visions and a shocking disappearance forces him to confront dark corners of his past.'),
(1236153, 'Mercy', 'Mercy', 1, 1, '2026-01-20', 6.992, 28.317, 'In the near future, a detective stands on trial accused of murdering his wife. He has ninety minutes to prove his innocence to the advanced AI Judge he once championed, before it determines his fate.'),
(933720, 'Lion', 'Lion', 1, 1, '2019-09-05', 6.5, 19.0556, 'A young lonely lion crosses an arid and desert Savannah. He discovers that the only source of water is kept by a tyrannical buffalo.'),
(1246049, 'Dracula', 'Dracula', 1, 1, '2025-07-30', 7.087, 29.6745, 'In late 15th-century Eastern Europe, Prince Vlad II’s bride is brutally murdered. As a result, he renounces God and damns Heaven itself. Cursed with eternal life, Vlad is reborn as Dracula, an immortal warlord who defies fate in a blood-soaked crusade to wrench his lost love back from death.'),
(1218925, 'Chainsaw Man - The Movie: Reze Arc', '劇場版 チェンソーマン レゼ篇', 1, 1, '2025-09-19', 8.325, 23.7575, 'In a brutal war between devils, hunters, and secret enemies, a mysterious girl named Reze has stepped into Denji''s world, and he faces his deadliest battle yet, fueled by love in a world where survival knows no rules.');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(1193501, 'Whistle', 'Whistle', 1, 1, '2026-01-20', 6.272, 28.8851, 'A misfit group of unwitting high school students stumble upon a cursed object, an ancient Aztec Death Whistle. They discover that blowing the whistle and the terrifying sound it emits will summon their future deaths to hunt them down.'),
(1088434, 'Hellfire', 'Hellfire', 1, 1, '2026-02-05', 6.662, 28.9252, 'A drifter with a mysterious past arrives in a small town and finds the residents in the grip of a ruthless crime boss and realizes he has to help them.'),
(1233413, 'Sinners', 'Sinners', 1, 1, '2025-04-16', 7.474, 27.1276, 'Trying to leave their troubled lives behind, twin brothers return to their hometown to start again, only to discover that an even greater evil is waiting to welcome them back.'),
(979, 'Irreversible', 'Irréversible', 1, 1, '2002-05-22', 7.182, 28.8114, 'A woman’s lover and her ex-boyfriend take justice into their own hands after she becomes the victim of a rapist. Because some acts can’t be undone. Because man is an animal. Because the desire for vengeance is a natural impulse. Because most crimes remain unpunished.'),
(137051, 'Midnight Matinee', 'Midnight Matinee', 1, 1, '1988-10-12', 5.4, 27.1334, 'Even though a devastating murder took place during a small town''s horror film festival two years earlier, townspeople want another festival.'),
(1061474, 'Superman', 'Superman', 1, 1, '2025-07-09', 7.34, 27.478, 'Superman, a journalist in Metropolis, embarks on a journey to reconcile his Kryptonian heritage with his human upbringing as Clark Kent.'),
(1228710, 'Star Wars: The Mandalorian and Grogu', 'Star Wars: The Mandalorian and Grogu', 1, 1, '2026-05-20', 0.0, 25.9205, 'The evil Empire has fallen, and Imperial warlords remain scattered throughout the galaxy. As the fledgling New Republic works to protect everything the Rebellion fought for, they have enlisted the help of legendary Mandalorian bounty hunter Din Djarin and his young apprentice Grogu.'),
(1472638, 'Buen Camino', 'Buen Camino', 1, 1, '2025-12-25', 6.271, 25.346, 'Checco''s life is a comfortable and luxurious one, and it couldn''t be otherwise, considering he''s the only son of Eugenio Zalone, a wealthy sofa manufacturer. Stranded by the pool in his luxurious villas, with an unspecified number of Filipinos serving him, a very young Mexican model as a girlfriend, and vacationing on his yacht with friends who share his passion for not wanting to work; it seems like a truly enviable life, considering he lacks nothing, absolutely nothing. Actually, no. Something is missing. It''s his underage daughter, Cristal, named after the famous French sparkling wine, who has suddenly disappeared without a trace. Urgently summoned to Rome by his ex-wife, Linda, he finds himself facing the responsibilities of fatherhood for the first time, trying to find the girl—a very complicated task, considering he knows absolutely nothing about Cristal and her life.'),
(866398, 'The Beekeeper', 'The Beekeeper', 1, 1, '2024-01-08', 7.242, 27.0869, 'One man''s campaign for vengeance takes on national stakes after he is revealed to be a former operative of a powerful and clandestine organization known as Beekeepers.'),
(1383519, 'Wolf Beach', 'Playa de lobos', 1, 1, '2025-10-24', 5.0, 31.2351, 'Manu works at a beach bar. Klaus won''t leave the last beach chair. What seems like a clash between opposites turns suspicious when Manu doubts Klaus''s presence is coincidental. Tension builds until Klaus makes a disturbing offer.'),
(872585, 'Oppenheimer', 'Oppenheimer', 1, 1, '2023-07-19', 8.031, 25.7616, 'The story of J. Robert Oppenheimer''s role in the development of the atomic bomb during World War II.'),
(1268127, 'Humint', '휴민트', 1, 1, '2026-02-11', 7.372, 26.9196, 'A South Korean agent hunts a drug ring in Russia and goes head-to-head with a North Korean operative — pulling both into peril and tangled secrets.'),
(1659087, '180', '180', 1, 1, '2026-04-16', 5.667, 23.8804, 'When an unexpected road rage incident puts his son in critical condition, an enraged father spirals down a dark path of emotional turmoil and vengeance.'),
(278986, 'Gangor', 'গাঙ্গর', 1, 1, '2011-01-01', 5.5, 24.5118, 'An Italian film from Italo Spinelli'),
(497, 'The Green Mile', 'The Green Mile', 1, 1, '1999-12-10', 8.505, 25.4135, 'A supernatural tale set on death row in a Southern prison, where gentle giant John Coffey possesses the mysterious power to heal people''s ailments. When the cell block''s head guard, Paul Edgecomb, recognizes Coffey''s miraculous gift, he tries desperately to help stave off the condemned man''s execution.'),
(11, 'Star Wars', 'Star Wars', 1, 1, '1977-05-25', 8.204, 25.7477, 'Princess Leia is captured and held hostage by the evil Imperial forces in their effort to take over the galactic Empire. Venturesome Luke Skywalker and dashing captain Han Solo team together with the loveable robot duo R2-D2 and C-3PO to rescue the beautiful princess and restore peace and justice in the Empire.'),
(808, 'Shrek', 'Shrek', 1, 1, '2001-05-18', 7.76, 29.5318, 'It ain''t easy bein'' green -- especially if you''re a likable (albeit smelly) ogre named Shrek. On a mission to retrieve a gorgeous princess from the clutches of a fire-breathing dragon, Shrek teams up with an unlikely compatriot -- a wisecracking donkey.'),
(1515899, 'Billie Eilish - Hit Me Hard and Soft: The Tour (Live in 3D)', 'Billie Eilish - Hit Me Hard and Soft: The Tour (Live in 3D)', 1, 1, '2026-04-29', 8.1, 25.2725, 'Captured during Billie Eilish''s sold-out world tour, a concert experience from one of the most celebrated and successful artists of her generation, presented in immersive 3D.'),
(240, 'The Godfather Part II', 'The Godfather Part II', 1, 1, '1974-12-20', 8.571, 26.1937, 'In the continuing saga of the Corleone crime family, a young Vito Corleone grows up in Sicily and in 1910s New York. In the 1950s, Michael Corleone attempts to expand the family business into Las Vegas, Hollywood and Cuba.'),
(181808, 'Star Wars: The Last Jedi', 'Star Wars: The Last Jedi', 1, 1, '2017-12-13', 6.752, 25.2897, 'Rey develops her newly discovered abilities with the guidance of Luke Skywalker, who is unsettled by the strength of her powers. Meanwhile, the Resistance prepares to do battle with the First Order.'),
(671, 'Harry Potter and the Philosopher''s Stone', 'Harry Potter and the Philosopher''s Stone', 1, 1, '2001-11-16', 7.898, 25.3925, 'Harry Potter has lived under the stairs at his aunt and uncle''s house his whole life. But on his 11th birthday, he learns he''s a powerful wizard—with a place waiting for him at the Hogwarts School of Witchcraft and Wizardry. As he learns to harness his newfound powers with the help of the school''s kindly headmaster, Harry uncovers the truth about his parents'' deaths—and about the villain who''s to blame.'),
(1671548, 'Dear You', '给阿嬷的情书', 1, 1, '2026-04-30', 9.0, 24.4168, 'Grandma Ye Shurou from Chaoshan lived a simple life, enjoying her twilight years. Her grandson, Xiaowei, burdened by debt, secretly traveled to Thailand to find his rumored billionaire grandfather, Zheng Musheng. However, Xiaowei returned with shocking news: his grandfather was long gone, and the person with whom Grandma had exchanged love letters was a complete stranger. As Xiaowei investigated, a love affair hidden for half a century suddenly surfaced, striking Grandma''s heart.'),
(76600, 'Avatar: The Way of Water', 'Avatar: The Way of Water', 1, 1, '2022-12-14', 7.591, 25.1152, 'Set more than a decade after the events of the first film, learn the story of the Sully family (Jake, Neytiri, and their kids), the trouble that follows them, the lengths they go to keep each other safe, the battles they fight to stay alive, and the tragedies they endure.'),
(575265, 'Mission: Impossible - The Final Reckoning', 'Mission: Impossible - The Final Reckoning', 1, 1, '2025-05-17', 7.158, 24.2913, 'Ethan Hunt and team continue their search for the terrifying AI known as the Entity — which has infiltrated intelligence networks all over the globe — with the world''s governments and a mysterious ghost from Hunt''s past on their trail. Joined by new allies and armed with the means to shut the Entity down for good, Hunt is in a race against time to prevent the world as we know it from changing forever.'),
(980477, 'Ne Zha 2', '哪吒之魔童闹海', 1, 1, '2025-01-29', 8.128, 25.6971, 'After a catastrophic event leaves their bodies destroyed, Ne Zha and Ao Bing are granted a fragile second chance at life. As tensions rise between the dragon clans and celestial forces, the two must undergo a series of perilous trials that will test their bond, challenge their identities, and decide the fate of both mortals and immortals.'),
(807, 'Se7en', 'Se7en', 1, 1, '1995-09-22', 8.381, 30.2448, 'Two homicide detectives are on a desperate hunt for a serial killer whose crimes are based on the "seven deadly sins" in this dark and haunting film that takes viewers from the tortured remains of one victim to the next. The seasoned Det. Somerset researches each sin in an effort to get inside the killer''s mind, while his novice partner, Mills, scoffs at his efforts to unravel the case.'),
(858024, 'Hamnet', 'Hamnet', 1, 1, '2025-11-26', 7.7, 32.5973, 'The powerful story of love and loss that inspired the creation of Shakespeare''s timeless masterpiece, Hamlet.'),
(729791, 'Musume Bugyo On-na Ro Hisho', '美女奉行　おんな牢秘抄', 1, 1, '1995-03-24', 4.9, 71.5283, 'A woman calling herself Princess Oryu enters the woman''s prison. She is Kasumi, the daughter of the famous magistrate, Ooka Echizen, who slowly after hearing each of the prisoner''s stories begins to realize the mystery that lies behind what it could be a big conspiracy.'),
(1173476, 'Michael Jackson: Faking It', 'Michael Jackson: Faking It', 1, 1, '2023-09-10', 5.2, 25.2352, 'Before his death in 2009, Michael Jackson was the biggest pop star on the planet. But his private life was marred by allegations of child sex abuse. Experts in body language, speech and forensic psychology explore whether he was "faking it" on camera.'),
(424, 'Schindler''s List', 'Schindler''s List', 1, 1, '1993-12-15', 8.568, 25.3159, 'The true story of how businessman Oskar Schindler saved over a thousand Jewish lives from the Nazis while they worked as slaves in his factory during World War II.'),
(1167307, 'David', 'David', 1, 1, '2025-12-14', 8.052, 24.4879, 'From the songs of his mother’s heart to the whispers of a faithful God, David’s story begins in quiet devotion. When the giant Goliath rises to terrorize a nation, a young shepherd armed with only a sling, a few stones, and unshakable faith steps forward. Pursued by power and driven by purpose, his journey tests the limits of loyalty, love, and courage—culminating in a battle not just for a crown, but for the soul of a kingdom.'),
(438631, 'Dune', 'Dune', 1, 1, '2021-09-15', 7.78, 25.4895, 'Paul Atreides, a brilliant and gifted young man born into a great destiny beyond his understanding, must travel to the most dangerous planet in the universe to ensure the future of his family and his people. As malevolent forces explode into conflict over the planet''s exclusive supply of the most precious resource in existence-a commodity capable of unlocking humanity''s greatest potential-only those who can conquer their fear will survive.'),
(39254, 'Real Steel', 'Real Steel', 1, 1, '2011-09-28', 7.071, 21.4092, 'Charlie Kenton is a washed-up fighter who retired from the ring when robots took over the sport. After his robot is trashed, he reluctantly teams up with his estranged son to rebuild and train an unlikely contender.'),
(1156594, 'Our Fault', 'Culpa nuestra', 1, 1, '2025-10-15', 7.345, 24.4417, 'Jenna and Lion''s wedding brings about the long-awaited reunion between Noah and Nick after their breakup. Nick''s inability to forgive Noah stands as an insurmountable barrier. He, heir to his grandfather''s businesses, and she, starting her professional life, resist fueling a flame that''s still alive. But now that their paths have crossed again, will love be stronger than resentment?'),
(875828, 'Peaky Blinders: The Immortal Man', 'Peaky Blinders: The Immortal Man', 1, 1, '2026-03-05', 7.212, 24.2276, 'After his estranged son gets embroiled in a Nazi plot, self-exiled gangster Tommy Shelby must return to Birmingham to save his family — and his nation.'),
(519182, 'Despicable Me 4', 'Despicable Me 4', 1, 1, '2024-06-20', 6.987, 24.6125, 'Gru and Lucy and their girls—Margo, Edith and Agnes—welcome a new member to the Gru family, Gru Jr., who is intent on tormenting his dad. Gru also faces a new nemesis in Maxime Le Mal and his femme fatale girlfriend Valentina, forcing the family to go on the run.'),
(269955, 'Obsessed', '인간중독', 1, 1, '2014-05-14', 6.681, 25.9075, 'A secret, passionate affair happens in the summer of 1969 between Colonel Jin Pyeong, trapped in a loveless marriage with Soo Jin, and Jong Ga Heun, the Chinese-Korean wife of Captain Kyung Woo Jin.'),
(258216, 'Nymphomaniac: Vol. I', 'Nymphomaniac: Vol. I', 1, 1, '2013-12-25', 6.844, 27.1469, 'A man named Seligman finds a fainted wounded woman in an alley and he brings her home. She tells him that her name is Joe and that she is nymphomaniac. Joe tells her life and sexual experiences with hundreds of men since she was a young teenager while Seligman tells about his hobbies, such as fly fishing, reading about Fibonacci numbers or listening to organ music.'),
(14836, 'Coraline', 'Coraline', 1, 1, '2009-02-05', 7.901, 25.325, 'Wandering her rambling old house in her boring new town, 11-year-old Coraline discovers a hidden door to a strangely idealized version of her life. In order to stay in the fantasy, she must make a frighteningly real sacrifice.'),
(1239198, 'My Dearest Señorita', 'Mi querida señorita', 1, 1, '2026-04-17', 5.857, 21.3021, 'A young woman from a traditional family learns she''s intersex, sparking a journey of self-discovery, gender identity and love found in unexpected places.');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(664767, 'Mortal Kombat Legends: Scorpion''s Revenge', 'Mortal Kombat Legends: Scorpion''s Revenge', 1, 1, '2020-04-12', 8.1, 23.9869, 'After the vicious slaughter of his family by stone-cold mercenary Sub-Zero, Hanzo Hasashi is exiled to the torturous Netherrealm. There, in exchange for his servitude to the sinister Quan Chi, he’s given a chance to avenge his family – and is resurrected as Scorpion, a lost soul bent on revenge. Back on Earthrealm, Lord Raiden gathers a team of elite warriors – Shaolin monk Liu Kang, Special Forces officer Sonya Blade, and action star Johnny Cage – an unlikely band of heroes with one chance to save humanity. To do this, they must defeat Shang Tsung''s horde of Outworld gladiators and reign over the Mortal Kombat tournament.'),
(1215106, 'Ko Ga Loak Village', 'หมู่บ้านโคกะโหลก', 1, 1, '2025-11-06', 5.143, 20.4184, 'A wave of chilling serial murders emerges, marked by the gruesome decay of male victims'' secret part. As the police investigate, they confront eerie local myths and dark secrets.'),
(1408208, 'Exit 8', '８番出口', 1, 1, '2025-08-28', 6.656, 23.2935, 'A man trapped in an endless sterile subway passageway sets out to find Exit 8. The rules of his quest are simple: do not overlook anything out of the ordinary. If you discover an anomaly, turn back immediately. If you don’t, carry on. Then leave from Exit 8. But even a single oversight will send him back to the beginning. Will he ever reach his goal and escape this infinite corridor?'),
(372058, 'Your Name.', '君の名は。', 1, 1, '2016-08-26', 8.5, 26.5933, 'High schoolers Mitsuha and Taki are complete strangers living separate lives. But one night, they suddenly switch places. Mitsuha wakes up in Taki’s body, and he in hers. This bizarre occurrence continues to happen randomly, and the two must adjust their lives around each other.'),
(10138, 'Iron Man 2', 'Iron Man 2', 1, 1, '2010-04-28', 6.852, 22.9729, 'With the world now aware of his dual life as the armored superhero Iron Man, billionaire inventor Tony Stark faces pressure from the government, the press and the public to share his technology with the military. Unwilling to let go of his invention, Stark, with Pepper Potts and James ''Rhodey'' Rhodes at his side, must forge new alliances – and confront powerful enemies.'),
(696393, 'Cold Storage', 'Cold Storage', 1, 1, '2026-01-22', 6.746, 24.0469, 'When a mutating, highly contagious fungus escapes a sealed facility, two employees – joined by a grizzled bioterror operative – must survive the wildest night shift ever to save humanity from extinction.'),
(106646, 'The Wolf of Wall Street', 'The Wolf of Wall Street', 1, 1, '2013-12-25', 8.027, 21.6839, 'A New York stockbroker refuses to cooperate in a large securities fraud case involving corruption on Wall Street, corporate banking world and mob infiltration. Based on Jordan Belfort''s autobiography.'),
(1228246, 'Five Nights at Freddy''s 2', 'Five Nights at Freddy''s 2', 1, 1, '2025-12-03', 6.668, 24.2429, 'One year since the supernatural nightmare at Freddy Fazbear''s Pizza, the stories about what transpired there have been twisted into a campy local legend, inspiring the town''s first ever Fazfest. With the truth kept from her, Abby sneaks out to reconnect with Freddy, Bonnie, Chica, and Foxy, setting into motion a terrifying series of events that will reveal dark secrets about the real origin of Freddy''s, and unleash a decades-hidden horror.'),
(1049471, 'Outcome', 'Outcome', 1, 1, '2026-04-06', 5.261, 23.8984, 'Reef Hawk, Hollywood''s poster child since age six, is not okay. When he learns about an extortion plot tied to a mysterious video, Reef preemptively sets out on a redemption tour to make amends, confront his demons, and avoid getting canceled.'),
(569094, 'Spider-Man: Across the Spider-Verse', 'Spider-Man: Across the Spider-Verse', 1, 1, '2023-05-31', 8.333, 22.1853, 'After reuniting with Gwen Stacy, Brooklyn’s full-time, friendly neighborhood Spider-Man is catapulted across the Multiverse, where he encounters the Spider Society, a team of Spider-People charged with protecting the Multiverse''s very existence. But when the heroes clash on how to handle a new threat, Miles finds himself pitted against the other Spiders and must set out on his own to save those he loves most.'),
(1317288, 'Marty Supreme', 'Marty Supreme', 1, 1, '2025-12-19', 7.385, 28.3834, 'Marty Mauser, a young man with a dream no one respects, goes to hell and back in pursuit of greatness.'),
(19995, 'Avatar', 'Avatar', 1, 1, '2009-12-16', 7.603, 23.7397, 'In the 22nd century, a paraplegic Marine is dispatched to the moon Pandora on a unique mission, but becomes torn between following orders and protecting an alien civilization.'),
(1669057, 'Check-In', 'Check-In', 1, 1, '2026-05-01', 5.0, 21.9105, 'VMX hottest star Aliya Raymundo teams up with sexy siren Anya Austria as two receptionists in a cheap motel. Their quiet routine heats up with the arrival of a mysterious regular guest who begins to stir tension, desire, and conflict in their fragile relationship.'),
(1387382, 'Hunting Season', 'Hunting Season', 1, 1, '2025-12-05', 6.857, 24.2885, 'When a reclusive survivalist and his daughter rescue a mysterious, wounded woman from a river, they become entangled in a deadly web of violence and revenge, forcing them to confront a brutal criminal to survive.'),
(1339713, 'Obsession', 'Obsession', 1, 1, '2026-04-16', 6.542, 24.187, 'After breaking the mysterious "One Wish Willow" to win his crush''s heart, a hopeless romantic finds himself getting exactly what he asked for but soon discovers that some desires come at a dark, sinister price.'),
(969681, 'Spider-Man: Brand New Day', 'Spider-Man: Brand New Day', 1, 1, '2026-07-29', 0.0, 21.6206, 'Four years have passed since the events of No Way Home, and Peter is now an adult living entirely alone, having voluntarily erased himself from the lives and memories of those he loves. Crime-fighting in a New York that no longer knows his name, he''s devoted himself entirely to protecting his city — a full-time Spider-Man — but as the demands on him intensify, the pressure sparks a surprising physical evolution that threatens his existence, even as a strange new pattern of crimes gives rise to one of the most powerful threats he has ever faced.'),
(1209511, 'Love Insurance Kompany', 'லவ் இன்சூரன்ஸ் கம்பெனி', 1, 1, '2026-04-10', 5.5, 21.6435, 'In 2040, an app premised on ensuring romance for all is used widely by the population. When the voice behind the app''s AI realizes its misconception to true love, he embarks on a quest to prove that love does not come from a screen.'),
(269149, 'Zootopia', 'Zootopia', 1, 1, '2016-02-11', 7.76, 22.9663, 'Determined to prove herself, Officer Judy Hopps, the first bunny on Zootopia''s police force, jumps at the chance to crack her first case - even if it means partnering with scam-artist fox Nick Wilde to solve the mystery.'),
(1184918, 'The Wild Robot', 'The Wild Robot', 1, 1, '2024-09-12', 8.307, 23.3365, 'After a shipwreck, an intelligent robot called Roz is stranded on an uninhabited island. To survive the harsh environment, Roz bonds with the island''s animals and cares for an orphaned baby goose.'),
(1241982, 'Moana 2', 'Moana 2', 1, 1, '2024-11-21', 6.997, 22.8628, 'After receiving an unexpected call from her wayfinding ancestors, Moana journeys alongside Maui and a new crew to the far seas of Oceania and into dangerous, long-lost waters for an adventure unlike anything she''s ever faced.'),
(121, 'The Lord of the Rings: The Two Towers', 'The Lord of the Rings: The Two Towers', 1, 1, '2002-12-18', 8.417, 23.3032, 'Frodo Baggins and the other members of the Fellowship continue on their sacred quest to destroy the One Ring--but on separate paths. Their destinies lie at two towers--Orthanc Tower in Isengard, where the corrupt wizard Saruman awaits, and Sauron''s fortress at Barad-dur, deep within the dark lands of Mordor. Frodo and Sam are trekking to Mordor to destroy the One Ring of Power while Gimli, Legolas and Aragorn search for the orc-captured Merry and Pippin. All along, nefarious wizard Saruman awaits the Fellowship members at the Orthanc Tower in Isengard.'),
(991494, 'The SpongeBob Movie: Search for SquarePants', 'The SpongeBob Movie: Search for SquarePants', 1, 1, '2025-12-16', 6.817, 23.0209, 'Desperate to be a big guy, SpongeBob sets out to prove his bravery to Mr. Krabs by following The Flying Dutchman – a mysterious swashbuckling ghost pirate – on a seafaring adventure that takes him to the deepest depths of the deep sea, where no Sponge has gone before.'),
(1223601, 'Sisu: Road to Revenge', 'Sisu 2', 1, 1, '2025-10-21', 7.321, 21.5489, 'Returning to the house where his family was brutally murdered during the war, "the man who refuses to die" dismantles it, loads it on a truck, and is determined to rebuild it somewhere safe in their honor. When the commander who killed his family comes back hellbent on finishing the job, a relentless, eye-popping cross-country chase ensues.'),
(950387, 'A Minecraft Movie', 'A Minecraft Movie', 1, 1, '2025-03-31', 6.26, 22.5666, 'Four misfits find themselves struggling with ordinary problems when they are suddenly pulled through a mysterious portal into the Overworld: a bizarre, cubic wonderland that thrives on imagination. To get back home, they''ll have to master this world while embarking on a magical quest with an unexpected, expert crafter, Steve.'),
(50619, 'The Twilight Saga: Breaking Dawn - Part 1', 'The Twilight Saga: Breaking Dawn - Part 1', 1, 1, '2011-11-16', 6.188, 21.4281, 'Bella Swan and Edward Cullen''s honeymoon phase is abruptly disrupted by betrayals and unforeseen tragedies that endanger their world.'),
(1054867, 'One Battle After Another', 'One Battle After Another', 1, 1, '2025-09-23', 7.366, 22.4867, 'Washed-up revolutionary Bob exists in a state of stoned paranoia, surviving off-grid with his spirited, self-reliant daughter, Willa. When his evil nemesis resurfaces after 16 years and she goes missing, the former radical scrambles to find her, father and daughter both battling the consequences of his past.'),
(1358280, 'Taboo: Family Secrets', 'Taboo: Family Secrets', 1, 1, '2024-10-22', 5.7, 21.373, 'A family is fractured by Lukas, the patriarch, and his ongoing infidelities. When the son Tyler comes home for a visit, a taboo passion between him and his stepmother Amanda blossoms, changing the family dynamics forever. The allegiances and expectations shift radically as the truth is revealed.'),
(348, 'Alien', 'Alien', 1, 1, '1979-05-25', 8.2, 23.4967, 'During its return to the earth, commercial spaceship Nostromo intercepts a distress signal from a distant planet. When a three-member team of the crew discovers a chamber containing thousands of eggs on the planet, a creature inside one of the eggs attacks an explorer. The entire crew is unaware of the impending nightmare set to descend upon them when the alien parasite planted inside its unfortunate host is birthed.'),
(12153, 'White Chicks', 'White Chicks', 1, 1, '2004-06-23', 6.931, 21.0782, 'Two FBI agent brothers, Marcus and Kevin Copeland, accidentally foil a drug bust. To avoid being fired they accept a mission escorting a pair of socialites to the Hamptons--but when the girls are disfigured in a car accident, they refuse to go. Left without options, Marcus and Kevin decide to pose as the sisters, transforming themselves from black men into rich European-American women.'),
(617126, 'The Fantastic 4: First Steps', 'The Fantastic 4: First Steps', 1, 1, '2025-07-23', 6.954, 23.5143, 'Against the vibrant backdrop of a 1960s-inspired, retro-futuristic world, Marvel''s First Family is forced to balance their roles as heroes with the strength of their family bond, while defending Earth from a ravenous space god called Galactus and his enigmatic Herald, Silver Surfer.'),
(939243, 'Sonic the Hedgehog 3', 'Sonic the Hedgehog 3', 1, 1, '2024-12-19', 7.612, 23.0579, 'Sonic, Knuckles, and Tails reunite against a powerful new adversary, Shadow, a mysterious villain with powers unlike anything they have faced before. With their abilities outmatched in every way, Team Sonic must seek out an unlikely alliance in hopes of stopping Shadow and protecting the planet.'),
(150540, 'Inside Out', 'Inside Out', 1, 1, '2015-06-17', 7.909, 21.5065, 'When 11-year-old Riley moves to a new city, her Emotions team up to help her through the transition. Joy, Fear, Anger, Disgust and Sadness work together, but when Joy and Sadness get lost, they must journey through unfamiliar places to get back home.'),
(346698, 'Barbie', 'Barbie', 1, 1, '2023-07-19', 6.926, 21.8004, 'Barbie and Ken are having the time of their lives in the colorful and seemingly perfect world of Barbie Land. However, when they get a chance to go to the real world, they soon discover the joys and perils of living among humans.'),
(429, 'The Good, the Bad and the Ugly', 'Il buono, il brutto, il cattivo', 1, 1, '1966-12-23', 8.468, 22.2772, 'While the Civil War rages on between the Union and the Confederacy, three men – a quiet loner, a ruthless hitman, and a Mexican bandit – comb the American Southwest in search of a strongbox containing $200,000 in stolen gold.'),
(315635, 'Spider-Man: Homecoming', 'Spider-Man: Homecoming', 1, 1, '2017-07-05', 7.331, 21.2824, 'Following the events of Captain America: Civil War, Peter Parker, with the help of his mentor Tony Stark, tries to balance his life as an ordinary high school student in Queens, New York City, with fighting crime as his superhero alter ego Spider-Man as a new threat, the Vulture, emerges.'),
(1726, 'Iron Man', 'Iron Man', 1, 1, '2008-04-30', 7.657, 22.9274, 'After being held captive in an Afghan cave, billionaire engineer Tony Stark creates a unique weaponized suit of armor to fight evil.'),
(338803, 'The Treacherous', '간신', 1, 1, '2015-05-21', 6.094, 18.8323, 'The story of Joseon''s tyrant king Yeonsan who exploits the populace for his own carnal pleasures, his seemingly loyal retainer who controls him and all court dealings, and a woman who seeks vengeance.'),
(1424965, 'Ice Skater', 'Ice Skater', 1, 1, '2026-05-28', 0.0, 20.9452, 'A survival drama about an ice skater stranded on an ice floe at the Arctic Sea. When the ice floe starts to float towards south and melt, the ice skater must use all means necessary to survive.'),
(1087192, 'How to Train Your Dragon', 'How to Train Your Dragon', 1, 1, '2025-06-06', 7.926, 21.7239, 'On the rugged isle of Berk, where Vikings and dragons have been bitter enemies for generations, Hiccup stands apart, defying centuries of tradition when he befriends Toothless, a feared Night Fury dragon. Their unlikely bond reveals the true nature of dragons, challenging the very foundations of Viking society.'),
(7131, 'Van Helsing', 'Van Helsing', 1, 1, '2004-05-03', 6.404, 20.8893, 'Famed monster slayer Gabriel Van Helsing is dispatched to Transylvania to assist the last of the Valerious bloodline in defeating Count Dracula. Anna Valerious reveals that Dracula has formed an unholy alliance with Dr. Frankenstein''s monster and is hell-bent on exacting a centuries-old curse on her family.');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(272148, 'Darna and Ding', 'Darna at Ding', 1, 1, '1980-02-08', 7.0, 14.5317, 'Narda receives superhuman powers and becomes Darna. Darna and her child brother Ding start by fighting the Hawk Woman; next they face-off with the Giant, and both foes are destroyed. They meet Dr. Vontesberg a good Samaritan woman doctor, who actually plans in secret to destroy an entire village to avenge her grandfather who had been mistakenly accused of being a devil worshiper. She too has powers to summon the dead and terrorize the townspeople. Narda is captured by the evil doctor, who shows Darna how she intends to achieve her plan. Just in time, Ding arrives to rescue his helpless sister and together they stop Vontesberg''s plan. Darna and Ding flow their way to the city, but they are captured by a Sorceress, and they join a bunch of other prisoners. The sorceress Lei Ming and Darna measure their strength and powers. After losing her face, Lei Ming takes her own life.'),
(623983, 'Michael Jackson: Chase the Truth', 'Michael Jackson: Chase the Truth', 1, 1, '2019-08-13', 7.038, 19.6493, 'Taking an investigative look into the legal battles of the global superstar. Close friends, former staff and researchers paint an intimate portrait of Jackson''s complicated world and put allegations of sexual abuse under the microscope. The film defends American singer Michael Jackson against allegations of child sexual abuse made in the documentary Leaving Neverland.'),
(829487, 'Je m''appelle Agneta', 'Je m''appelle Agneta', 1, 1, '2026-04-28', 7.206, 18.9511, 'Craving a fresh start, recently unemployed Agneta accepts an au pair gig in Provence that turns into an indulgent escape — and an unexpected awakening.'),
(693134, 'Dune: Part Two', 'Dune: Part Two', 1, 1, '2024-02-27', 8.125, 20.8258, 'Follow the mythic journey of Paul Atreides as he unites with Chani and the Fremen while on a path of revenge against the conspirators who destroyed his family. Facing a choice between the love of his life and the fate of the known universe, Paul endeavors to prevent a terrible future only he can foresee.'),
(1078605, 'Weapons', 'Weapons', 1, 1, '2025-08-04', 7.251, 22.5972, 'When all but one child from the same class mysteriously vanish on the same night at exactly the same time, a community is left questioning who or what is behind their disappearance.'),
(389, '12 Angry Men', '12 Angry Men', 1, 1, '1957-04-10', 8.56, 19.9582, 'The defense and the prosecution have rested and the jury is filing into the jury room to decide if a young Spanish-American is guilty or innocent of murdering his father. What begins as an open and shut case soon becomes a mini-drama of each of the jurors'' prejudices and preconceptions about the trial, the accused, and each other.'),
(1303055, 'A Breed Apart', 'A Breed Apart', 1, 1, '2025-05-16', 5.514, 18.0741, 'When Violet accepts an invitation to a private island with some of the world''s most famous social influencers, she expects a weekend of unrivaled viral opportunity. She soon becomes part of her own horrific reality show when the guests are pitted against each other to capture the island''s legendary man-eating dogs before they become victims of the monstrous canines.'),
(1159831, 'The Bride!', 'The Bride!', 1, 1, '2026-03-04', 6.198, 29.128, 'A lonely Frankenstein travels to 1930s Chicago to ask groundbreaking scientist Dr. Euphronious to create a companion for him. The two revive a murdered young woman and The Bride is born. But what ensues is beyond what either of them imagined.'),
(1191876, 'From the Ashes', 'From the Ashes', 1, 1, '2027-06-01', 0.0, 20.791, 'Jailed for her husband''s crime, a woman discovers that her only way out is to solve riddles from her mysterious past.'),
(1317920, 'The Red Envelope', 'ซองแดงแต่งผี', 1, 1, '2025-03-20', 7.267, 22.199, 'After a supernatural marriage binds them for life, thief-turned-informant Menn and his ghost husband Titi set out to solve the mystery of Titi''s death.'),
(1480387, 'undertone', 'undertone', 1, 1, '2026-03-12', 6.4, 20.0719, 'The host of a popular paranormal podcast becomes haunted by terrifying recordings mysteriously sent her way.'),
(1511417, 'Bāhubali: The Epic', 'Bāhubali: The Epic', 1, 1, '2025-10-29', 6.095, 20.9998, 'When a mysterious child is found by a tribal couple near a roaring waterfall, they raise him as their own. As he grows, Sivudu is drawn to the world beyond the cliffs, where he discovers the ancient kingdom of Mahishmati, ruled by a cruel tyrant, haunted by rebellion, and bound to his past. What begins as a quest for love soon unravels a legacy of betrayal, sacrifice, and a forgotten prince.'),
(62177, 'Brave', 'Brave', 1, 1, '2012-06-21', 7.022, 20.9663, 'In the mystical Scottish Highlands, Merida is the princess of a kingdom ruled by King Fergus and Queen Elinor. An unruly daughter and an accomplished archer, Merida one day defies a sacred custom of the land and inadvertently brings turmoil to the kingdom. In an attempt to set things right, Merida seeks out an eccentric old Wise Woman and is granted an ill-fated wish. Also figuring into Merida''s quest — and serving as comic relief — are the kingdom''s three lords: the enormous Lord MacGuffin, the surly Lord Macintosh, and the disagreeable Lord Dingwall.'),
(99861, 'Avengers: Age of Ultron', 'Avengers: Age of Ultron', 1, 1, '2015-04-22', 7.27, 21.848, 'When Tony Stark tries to jumpstart a dormant peacekeeping program, things go awry and Earth’s Mightiest Heroes are put to the ultimate test as the fate of the planet hangs in the balance. As the villainous Ultron emerges, it is up to The Avengers to stop him from enacting his terrible plans, and soon uneasy alliances and unexpected action pave the way for an epic and unique global adventure.'),
(541671, 'Ballerina', 'Ballerina', 1, 1, '2025-06-04', 7.231, 22.5689, 'Taking place during the events of John Wick: Chapter 3 – Parabellum, Eve Macarro begins her training in the assassin traditions of the Ruska Roma.'),
(101, 'Léon: The Professional', 'Léon', 1, 1, '1994-09-14', 8.295, 20.4136, 'Léon, the top hit man in New York, has earned a rep as an effective "cleaner". But when his next-door neighbors are wiped out by a loose-cannon DEA agent, he becomes the unwilling custodian of 12-year-old Mathilda. Before long, Mathilda''s thoughts turn to revenge, and she considers following in Léon''s footsteps.'),
(22512, 'Sex, Shame & Tears', 'Sexo, pudor y lágrimas', 1, 1, '1999-06-18', 6.592, 18.7331, 'A comedic drama featuring two couples and two old friends in Mexico City. Tomas visits Carlos and Ana, while Miguel and Andrea are joined by Maria. The presence of guests triggers lust, rejection, infidelities, reconciliation and other consequences.'),
(198663, 'The Maze Runner', 'The Maze Runner', 1, 1, '2014-09-10', 7.189, 21.1189, 'A teenager with no memory of his past finds himself among a group of boys living in a walled enclosure surrounded by a massive, ever-changing maze. As he struggles to adapt to their rules and society, he begins to uncover clues that may lead to escape and the truth behind their confinement.'),
(1175942, 'The Bad Guys 2', 'The Bad Guys 2', 1, 1, '2025-07-24', 7.7, 18.7167, 'The now-reformed Bad Guys are trying (very, very hard) to be good, but instead find themselves hijacked into a high-stakes, globe-trotting heist, masterminded by a new team of criminals they never saw coming: The Bad Girls.'),
(585, 'Monsters, Inc.', 'Monsters, Inc.', 1, 1, '2001-11-01', 7.848, 19.9929, 'Lovable Sulley and his wisecracking sidekick Mike Wazowski are the top scare team at Monsters, Inc., the scream-processing factory in Monstropolis. When a little girl named Boo wanders into their world, it''s the monsters who are scared silly, and it''s up to Sulley and Mike to keep her out of sight and get her back home.'),
(1156593, 'Your Fault', 'Culpa tuya', 1, 1, '2024-12-26', 7.081, 18.7797, 'The love between Noah and Nick seems unwavering despite their parents'' attempts to separate them. But his job and her entry into college open up their lives to new relationships that will shake the foundations of both their relationship and the Leister family itself.'),
(8587, 'The Lion King', 'The Lion King', 1, 1, '1994-06-15', 8.253, 21.741, 'Young lion prince Simba, eager to one day become king of the Pride Lands, grows up under the watchful eye of his father Mufasa; all the while his villainous uncle Scar conspires to take the throne for himself. Amid betrayal and tragedy, Simba must confront his past and find his rightful place in the Circle of Life.'),
(1062722, 'Frankenstein', 'Frankenstein', 1, 1, '2025-10-17', 7.643, 21.3726, 'Dr. Victor Frankenstein, a brilliant but egotistical scientist, brings a creature to life in a monstrous experiment that ultimately leads to the undoing of both the creator and his tragic creation.'),
(402431, 'Wicked', 'Wicked', 1, 1, '2024-10-16', 6.91, 20.8815, 'In the land of Oz, ostracized and misunderstood green-skinned Elphaba is forced to share a room with the popular aristocrat Glinda at Shiz University, and the two''s unlikely friendship is tested as they begin to fulfill their respective destinies as Glinda the Good and the Wicked Witch of the West.'),
(1214931, 'Nuremberg', 'Nuremberg', 1, 1, '2025-11-06', 7.469, 33.2585, 'In postwar Germany, an American psychiatrist must determine whether Nazi prisoners are fit to go on trial for war crimes, and finds himself in a complex battle of intellect and ethics with Hermann Göring, Hitler''s right-hand man.'),
(687259, 'Ghost Stories', '镜花风月三之螺女挑情', 1, 1, '1982-01-01', 6.2, 16.2038, NULL),
(11324, 'Shutter Island', 'Shutter Island', 1, 1, '2010-02-14', 8.198, 19.3145, 'World War II soldier-turned-U.S. Marshal Teddy Daniels investigates the disappearance of a patient from a hospital for the criminally insane, but his efforts are compromised by troubling visions and a mysterious doctor.'),
(4935, 'Howl''s Moving Castle', 'ハウルの動く城', 1, 1, '2004-09-09', 8.386, 20.5968, 'Sophie, a young milliner, is turned into an elderly woman by a witch who enters her shop and curses her. She encounters a wizard named Howl and gets caught up in his resistance to fighting for the king.'),
(384527, 'Dolce... calda Lisa', 'Dolce... calda Lisa', 1, 1, '1980-03-28', 4.923, 20.5048, '80''s Italian sleaze with the luscious Claudia Rocchi, Italian porno regular Guia Lauri Filzi, and softcore actress Annj Goren.  The film is about Lisa, a young pretty wife stuck with an older husband who cannot satisfy her sexually nor in other ways.  She becomes bored with her everyday life and cheats on her husband sleeping with another older man.  Still not satisfied she hooks up with a rich man (Enzo Fisichella) who introduces her to a young stud (Mario Cutini) and his two lesbian playmates (Guia Lauri Filzi and Annj Goren). At the party Lisa is taken by the young man while the others watch. This seems to do the trick for Lisa. Her curiosity for the young man deepens and she wants to see him again. However, it turns out that he is a very rude partner instead of the gentle lover that she wanted.  Shot in Rome, Italy.'),
(744, 'Top Gun', 'Top Gun', 1, 1, '1986-05-16', 7.063, 18.4492, 'For Lieutenant Pete ''Maverick'' Mitchell and his friend and co-pilot Nick ''Goose'' Bradshaw, being accepted into an elite training school for fighter pilots is a dream come true. But a tragedy, as well as personal demons, will threaten Pete''s dreams of becoming an ace pilot.'),
(414906, 'The Batman', 'The Batman', 1, 1, '2022-03-01', 7.661, 19.7815, 'In his second year of fighting crime, Batman uncovers corruption in Gotham City that connects to his own family while facing a serial killer known as the Riddler.'),
(111, 'Scarface', 'Scarface', 1, 1, '1983-12-09', 8.156, 18.6555, 'After getting a green card in exchange for assassinating a Cuban government official, Tony Montana stakes a claim on the drug trade in Miami. Viciously murdering anyone who stands in his way, Tony eventually becomes the biggest drug lord in the state, controlling nearly all the cocaine that comes through Miami. But increased pressure from the police, wars with Colombian drug cartels and his own drug-fueled paranoia serve to fuel the flames of his eventual downfall.'),
(10681, 'WALL·E', 'WALL·E', 1, 1, '2008-06-22', 8.11, 19.7296, 'After hundreds of years doing what he was built for, WALL•E— a robot designed to clean up the earth—discovers a new purpose in life when he meets a sleek search robot named EVE. EVE comes to realize that WALL•E has inadvertently stumbled upon the key to the planet''s future, and races back to space to report to the humans. Meanwhile, WALL•E chases EVE across the galaxy and sets into motion one of the most imaginative adventures ever brought to the big screen.'),
(138843, 'The Conjuring', 'The Conjuring', 1, 1, '2013-07-18', 7.537, 18.7924, 'Paranormal investigators Ed and Lorraine Warren work to help a family terrorized by a dark presence in their farmhouse. Forced to confront a powerful entity, the Warrens find themselves caught in the most terrifying case of their lives.'),
(354912, 'Coco', 'Coco', 1, 1, '2017-10-27', 8.197, 21.4669, 'Despite his family’s baffling generations-old ban on music, Miguel dreams of becoming an accomplished musician like his idol, Ernesto de la Cruz. Desperate to prove his talent, Miguel finds himself in the stunning and colorful Land of the Dead following a mysterious chain of events. Along the way, he meets charming trickster Hector, and together, they set off on an extraordinary journey to unlock the real story behind Miguel''s family history.'),
(244786, 'Whiplash', 'Whiplash', 1, 1, '2014-10-10', 8.374, 19.397, 'Under the direction of a ruthless instructor, a talented young drummer begins to pursue perfection at any cost, even his humanity.'),
(9823, 'Mortal Kombat: Annihilation', 'Mortal Kombat: Annihilation', 1, 1, '1997-11-11', 4.528, 27.3978, 'A group of heroic warriors has only six days to save the planet in "Mortal Kombat Annihilation." To succeed they must survive the most spectacular series of challenges any human, or god, has ever encountered as they battle an evil warlord bent on taking control of Earth.'),
(324857, 'Spider-Man: Into the Spider-Verse', 'Spider-Man: Into the Spider-Verse', 1, 1, '2018-12-06', 8.393, 19.2411, 'Struggling to find his place in the world while juggling school and family, Brooklyn teenager Miles Morales is unexpectedly bitten by a radioactive spider and develops unfathomable powers just like the one and only Spider-Man. While wrestling with the implications of his new abilities, Miles discovers a super collider created by the madman Wilson "Kingpin" Fisk, causing others from across the Spider-Verse to be inadvertently transported to his dimension.'),
(1119449, 'Good Luck, Have Fun, Don''t Die', 'Good Luck, Have Fun, Don''t Die', 1, 1, '2026-02-13', 6.915, 19.0285, 'A ''Man from the Future'' arrives at an LA diner where he must recruit the precise combination of disgruntled patrons to join him on a one-night quest to save the world from the terminal threat of a rogue artificial intelligence.'),
(673, 'Harry Potter and the Prisoner of Azkaban', 'Harry Potter and the Prisoner of Azkaban', 1, 1, '2004-05-31', 8.007, 19.7811, 'Year three at Hogwarts means new fun and challenges as Harry learns the delicate art of approaching a Hippogriff, transforming shape-shifting Boggarts into hilarity and even turning back time. But the term also brings danger: soul-sucking Dementors hover over the school, an ally of the accursed He-Who-Cannot-Be-Named lurks within the castle walls, and fearsome wizard Sirius Black escapes Azkaban. And Harry will confront them all.');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(557, 'Spider-Man', 'Spider-Man', 1, 1, '2002-05-01', 7.326, 20.9195, 'After being bitten by a genetically altered spider at Oscorp, nerdy but endearing high school student Peter Parker is endowed with amazing powers to become the superhero known as Spider-Man.'),
(329505, 'Lola''s Secret', 'Il peccato di Lola', 1, 1, '1984-05-04', 7.0, 17.7355, 'Young man has his dreams come true when the sexy new maid seduces him. But she also has a secret that leads to trouble.'),
(652, 'Troy', 'Troy', 1, 1, '2004-05-13', 7.169, 19.4689, 'In year 1250 B.C. during the late Bronze age, two emerging nations begin to clash. Paris, the Trojan prince, convinces Helen, Queen of Sparta, to leave her husband Menelaus, and sail with him back to Troy. After Menelaus finds out that his wife was taken by the Trojans, he asks his brother Agamemnon to help him get her back. Agamemnon sees this as an opportunity for power. They set off with 1,000 ships holding 50,000 Greeks to Troy.'),
(385687, 'Fast X', 'Fast X', 1, 1, '2023-05-17', 6.998, 18.8265, 'Over many missions and against impossible odds, Dom Toretto and his family have outsmarted, out-nerved and outdriven every foe in their path. Now, they confront the most lethal opponent they''ve ever faced: A terrifying threat emerging from the shadows of the past who''s fueled by blood revenge, and who is determined to shatter this family and destroy everything—and everyone—that Dom loves, forever.'),
(564, 'The Mummy', 'The Mummy', 1, 1, '1999-04-16', 6.968, 19.549, 'Dashing legionnaire Rick O''Connell stumbles upon the hidden ruins of Hamunaptra while in the midst of a battle to claim the area in 1920s Egypt. It has been over three thousand years since former High Priest Imhotep suffered a fate worse than death as a punishment for a forbidden love—along with a curse that guarantees eternal doom upon the world if he is ever awoken.'),
(14160, 'Up', 'Up', 1, 1, '2009-05-28', 7.959, 18.5632, 'Carl Fredricksen spent his entire life dreaming of exploring the globe and experiencing life to its fullest. But at age 78, life seems to have passed him by, until a twist of fate (and a persistent 8-year old Wilderness Explorer named Russell) gives him a new lease on life.'),
(216015, 'Fifty Shades of Grey', 'Fifty Shades of Grey', 1, 1, '2015-02-11', 5.869, 18.4589, 'When college senior Anastasia Steele steps in for her sick roommate to interview prominent businessman Christian Grey for their campus paper, little does she realize the path her life will take. Christian, as enigmatic as he is rich and powerful, finds himself strangely drawn to Ana, and she to him. Though sexually inexperienced, Ana plunges headlong into an affair -- and learns that Christian''s true sexual proclivities push the boundaries of pain and pleasure.'),
(335984, 'Blade Runner 2049', 'Blade Runner 2049', 1, 1, '2017-10-04', 7.592, 22.3363, 'Thirty years after the events of the first film, a new blade runner, LAPD Officer K, unearths a long-buried secret that has the potential to plunge what''s left of society into chaos. K''s discovery leads him on a quest to find Rick Deckard, a former LAPD blade runner who has been missing for 30 years.'),
(862, 'Toy Story', 'Toy Story', 1, 1, '1995-11-22', 7.973, 18.1337, 'Led by Woody, Andy''s toys live happily in his room until Andy''s birthday brings Buzz Lightyear onto the scene. Afraid of losing his place in Andy''s heart, Woody plots against Buzz. But when circumstances separate Buzz and Woody from their owner, the duo eventually learns to put aside their differences.'),
(603692, 'John Wick: Chapter 4', 'John Wick: Chapter 4', 1, 1, '2023-03-21', 7.706, 18.5866, 'With the price on his head ever increasing, John Wick uncovers a path to defeating The High Table. But before he can earn his freedom, Wick must face off against a new enemy with powerful alliances across the globe and forces that turn old friends into foes.'),
(18240, 'The Proposal', 'The Proposal', 1, 1, '2009-06-02', 7.143, 19.3172, 'When she learns she''s in danger of losing her visa status and being deported, overbearing book editor Margaret Tate forces her put-upon assistant, Andrew Paxton, to marry her.'),
(12444, 'Harry Potter and the Deathly Hallows: Part 1', 'Harry Potter and the Deathly Hallows: Part 1', 1, 1, '2010-11-17', 7.734, 18.0105, 'Harry, Ron and Hermione walk away from their last year at Hogwarts to find and destroy the remaining Horcruxes, putting an end to Voldemort''s bid for immortality. But with Harry''s beloved Dumbledore dead and Voldemort''s unscrupulous Death Eaters on the loose, the world is more dangerous than ever.'),
(105, 'Back to the Future', 'Back to the Future', 1, 1, '1985-07-03', 8.326, 19.2515, 'Eighties teenager Marty McFly is accidentally sent back in time to 1955, inadvertently disrupting his parents'' first meeting and attracting his mother''s romantic interest. Marty must repair the damage to history by rekindling his parents'' romance and - with the help of his eccentric inventor friend Doc Brown - return to 1985.'),
(1643, 'Last Tango in Paris', 'Ultimo tango a Parigi', 1, 1, '1972-12-15', 6.906, 18.6546, 'A recently widowed American begins an anonymous sexual relationship with a young Parisian woman.'),
(280, 'Terminator 2: Judgment Day', 'Terminator 2: Judgment Day', 1, 1, '1991-07-03', 8.146, 17.3626, 'Ten years after the events of the original, a reprogrammed T-800 is sent back in time to protect young John Connor from the shape-shifting T-1000. Together with his mother Sarah, he fights to stop Skynet from triggering a nuclear apocalypse.'),
(346364, 'It', 'It', 1, 1, '2017-09-06', 7.24, 18.9547, 'In a small town in Maine, seven children known as The Losers Club come face to face with life problems, bullies and a monster that takes the shape of a clown called Pennywise.'),
(64641, 'Monika', 'La ragazzina', 1, 1, '1974-02-28', 4.7, 19.155, 'Monika is young, beautiful and a virgin. She is only 16 years old, and, beside getting the attention of all her classmates, she also attracts older men. She has a relationship with a boy, Leo, but she doesn''t know that he uses to pimp the girls he seduces to rich businessmen. One of Leo''s client befriends Monika and becomes so obsessed that he pays Leo to get her. But Monika turns her attention to her art professor, unknowing that he too has his secrets.'),
(9312, 'Mortal Kombat', 'Mortal Kombat', 1, 1, '1995-08-18', 5.881, 22.1322, 'For nine generations an evil sorcerer has been victorious in hand-to-hand battle against his mortal enemies. If he wins a tenth Mortal Kombat tournament, desolation and evil will reign over the multiverse forever. To save Earth, three warriors must overcome seemingly insurmountable odds, their own inner demons, and superhuman foes.');

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(1226863, 15, 1.0),
(1226863, 8, 1.0),
(1226863, 10, 1.0),
(1226863, 18, 1.0),
(1007757, 10, 1.0),
(1007757, 18, 1.0),
(1007757, 15, 1.0),
(1318447, 28, 1.0),
(1318447, 21, 1.0),
(10867, 2, 1.0),
(1198994, 22, 1.0),
(1198994, 21, 1.0),
(1198994, 8, 1.0),
(350, 2, 1.0),
(350, 8, 1.0),
(687163, 20, 1.0),
(687163, 10, 1.0),
(931285, 28, 1.0),
(931285, 18, 1.0),
(931285, 10, 1.0),
(1266127, 22, 1.0),
(1266127, 8, 1.0),
(1523145, 9, 1.0),
(1523145, 2, 1.0),
(936075, 2, 1.0),
(1327819, 10, 1.0),
(1327819, 18, 1.0),
(1327819, 8, 1.0),
(1327819, 15, 1.0),
(1327819, 20, 1.0),
(1669050, 2, 1.0),
(1630423, 28, 1.0),
(1630423, 2, 1.0),
(1630423, 9, 1.0),
(83533, 20, 1.0),
(83533, 10, 1.0),
(83533, 18, 1.0),
(1314481, 8, 1.0),
(1314481, 2, 1.0),
(1613798, 28, 1.0),
(1613798, 21, 1.0),
(1292695, 28, 1.0),
(1292695, 8, 1.0),
(1292695, 22, 1.0),
(1292415, 28, 1.0),
(1292415, 2, 1.0),
(1330021, 2, 1.0),
(1330021, 21, 1.0),
(980431, 18, 1.0),
(980431, 28, 1.0),
(980431, 10, 1.0),
(1325734, 9, 1.0),
(1325734, 8, 1.0),
(1325734, 2, 1.0),
(1311031, 18, 1.0),
(1311031, 28, 1.0),
(1510745, 22, 1.0),
(1241752, 2, 1.0),
(1084242, 10, 1.0),
(1084242, 18, 1.0),
(1084242, 8, 1.0),
(1084242, 15, 1.0),
(1084242, 21, 1.0),
(1290821, 28, 1.0),
(1290821, 5, 1.0),
(1290821, 21, 1.0),
(1414413, 28, 1.0),
(1414413, 21, 1.0),
(1414413, 2, 1.0),
(82023, 2, 1.0),
(82023, 9, 1.0),
(1242898, 28, 1.0),
(1242898, 20, 1.0),
(1242898, 10, 1.0),
(1173559, 22, 1.0),
(755898, 20, 1.0),
(755898, 21, 1.0),
(1171145, 5, 1.0),
(1171145, 21, 1.0),
(1235192, 20, 1.0),
(1235192, 22, 1.0),
(1235192, 10, 1.0),
(1426822, 22, 1.0),
(1426822, 28, 1.0),
(1419406, 28, 1.0),
(1419406, 5, 1.0),
(1419406, 2, 1.0),
(1419406, 21, 1.0),
(848116, 8, 1.0),
(848116, 2, 1.0),
(848116, 15, 1.0),
(848116, 9, 1.0),
(460465, 28, 1.0),
(460465, 18, 1.0),
(460465, 10, 1.0),
(1368166, 21, 1.0),
(7451, 28, 1.0),
(7451, 10, 1.0),
(7451, 21, 1.0),
(7451, 5, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(7451, 2, 1.0),
(840464, 10, 1.0),
(840464, 21, 1.0),
(840464, 20, 1.0),
(1579, 28, 1.0),
(1579, 2, 1.0),
(1579, 24, 1.0),
(1207162, 24, 1.0),
(1207162, 28, 1.0),
(1207162, 10, 1.0),
(1207162, 13, 1.0),
(157336, 10, 1.0),
(157336, 2, 1.0),
(157336, 20, 1.0),
(1352874, 22, 1.0),
(1159559, 22, 1.0),
(1159559, 21, 1.0),
(1159559, 5, 1.0),
(249397, 2, 1.0),
(249397, 21, 1.0),
(334535, 2, 1.0),
(609681, 20, 1.0),
(609681, 10, 1.0),
(609681, 28, 1.0),
(1301421, 8, 1.0),
(1301421, 15, 1.0),
(1301421, 21, 1.0),
(510657, 20, 1.0),
(510657, 22, 1.0),
(510657, 2, 1.0),
(510657, 21, 1.0),
(1383731, 28, 1.0),
(1383731, 21, 1.0),
(1084577, 8, 1.0),
(1084577, 28, 1.0),
(1084577, 10, 1.0),
(1641319, 28, 1.0),
(1641319, 21, 1.0),
(458293, 2, 1.0),
(10693, 18, 1.0),
(10693, 15, 1.0),
(10693, 10, 1.0),
(1534530, 22, 1.0),
(441168, 2, 1.0),
(502356, 15, 1.0),
(502356, 8, 1.0),
(502356, 10, 1.0),
(502356, 18, 1.0),
(1265609, 28, 1.0),
(1265609, 20, 1.0),
(1265609, 21, 1.0),
(744275, 2, 1.0),
(744275, 9, 1.0),
(278, 2, 1.0),
(278, 5, 1.0),
(73353, 2, 1.0),
(24428, 20, 1.0),
(24428, 28, 1.0),
(24428, 10, 1.0),
(1470130, 22, 1.0),
(1470130, 21, 1.0),
(1601797, 8, 1.0),
(1601797, 9, 1.0),
(12476, 28, 1.0),
(12476, 20, 1.0),
(12476, 22, 1.0),
(12476, 21, 1.0),
(1317448, 9, 1.0),
(1317448, 8, 1.0),
(1110034, 22, 1.0),
(1110034, 28, 1.0),
(1110034, 21, 1.0),
(1316092, 9, 1.0),
(1316092, 2, 1.0),
(299536, 10, 1.0),
(299536, 28, 1.0),
(299536, 20, 1.0),
(670435, 9, 1.0),
(670435, 2, 1.0),
(1476740, 22, 1.0),
(1476740, 21, 1.0),
(1368337, 10, 1.0),
(1368337, 28, 1.0),
(1368337, 18, 1.0),
(1292662, 22, 1.0),
(1010581, 2, 1.0),
(1010581, 9, 1.0),
(1010581, 21, 1.0),
(10729, 8, 1.0),
(10729, 5, 1.0),
(1177445, 22, 1.0),
(1177445, 8, 1.0),
(1177445, 9, 1.0),
(976912, 21, 1.0),
(976912, 5, 1.0),
(1234731, 10, 1.0),
(1234731, 8, 1.0),
(1234731, 22, 1.0),
(1038918, 2, 1.0),
(1038918, 24, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(184314, 2, 1.0),
(17741, 2, 1.0),
(106098, 18, 1.0),
(911430, 28, 1.0),
(911430, 2, 1.0),
(238, 2, 1.0),
(238, 5, 1.0),
(1038392, 22, 1.0),
(1084187, 21, 1.0),
(1084187, 28, 1.0),
(1084187, 22, 1.0),
(1196067, 20, 1.0),
(1196067, 28, 1.0),
(1196067, 22, 1.0),
(1266992, 2, 1.0),
(805681, 8, 1.0),
(803796, 18, 1.0),
(803796, 8, 1.0),
(1304313, 22, 1.0),
(1304313, 21, 1.0),
(425274, 5, 1.0),
(425274, 21, 1.0),
(1272837, 22, 1.0),
(1272837, 21, 1.0),
(1272837, 20, 1.0),
(1270125, 22, 1.0),
(1270125, 8, 1.0),
(81774, 8, 1.0),
(81774, 2, 1.0),
(27205, 28, 1.0),
(27205, 20, 1.0),
(27205, 10, 1.0),
(967998, 22, 1.0),
(1651233, 8, 1.0),
(1651233, 2, 1.0),
(1688652, 2, 1.0),
(1688652, 8, 1.0),
(1115544, 8, 1.0),
(1115544, 20, 1.0),
(1115544, 5, 1.0),
(1075175, 2, 1.0),
(496243, 8, 1.0),
(496243, 21, 1.0),
(496243, 2, 1.0),
(634649, 28, 1.0),
(634649, 10, 1.0),
(634649, 20, 1.0),
(39924, 21, 1.0),
(39924, 22, 1.0),
(155, 28, 1.0),
(155, 5, 1.0),
(155, 21, 1.0),
(662707, 10, 1.0),
(662707, 28, 1.0),
(680, 21, 1.0),
(680, 5, 1.0),
(680, 8, 1.0),
(341054, 8, 1.0),
(341054, 22, 1.0),
(341054, 18, 1.0),
(11013, 9, 1.0),
(11013, 2, 1.0),
(11013, 8, 1.0),
(603, 28, 1.0),
(603, 20, 1.0),
(1290417, 22, 1.0),
(1290417, 21, 1.0),
(1010755, 22, 1.0),
(1010755, 21, 1.0),
(1168190, 28, 1.0),
(1168190, 8, 1.0),
(1168190, 5, 1.0),
(1168190, 21, 1.0),
(1214361, 5, 1.0),
(1214361, 21, 1.0),
(1367642, 9, 1.0),
(1367642, 2, 1.0),
(299534, 10, 1.0),
(299534, 20, 1.0),
(299534, 28, 1.0),
(122, 10, 1.0),
(122, 18, 1.0),
(122, 28, 1.0),
(1234821, 20, 1.0),
(1234821, 10, 1.0),
(1234821, 28, 1.0),
(798645, 28, 1.0),
(798645, 21, 1.0),
(798645, 20, 1.0),
(533535, 28, 1.0),
(533535, 8, 1.0),
(533535, 20, 1.0),
(1446616, 21, 1.0),
(1446616, 9, 1.0),
(28322, 21, 1.0),
(28322, 28, 1.0),
(28322, 5, 1.0),
(80175, 2, 1.0),
(80175, 9, 1.0),
(1022789, 18, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(1022789, 10, 1.0),
(1022789, 8, 1.0),
(1022789, 15, 1.0),
(1321179, 24, 1.0),
(1321179, 2, 1.0),
(1539104, 18, 1.0),
(1539104, 28, 1.0),
(950396, 9, 1.0),
(950396, 20, 1.0),
(950396, 21, 1.0),
(1499885, 22, 1.0),
(361743, 28, 1.0),
(361743, 2, 1.0),
(680493, 21, 1.0),
(680493, 2, 1.0),
(680493, 22, 1.0),
(253376, 22, 1.0),
(253376, 10, 1.0),
(1120368, 2, 1.0),
(1306368, 28, 1.0),
(1306368, 21, 1.0),
(1306368, 5, 1.0),
(932086, 2, 1.0),
(1002398, 2, 1.0),
(1002398, 9, 1.0),
(120, 10, 1.0),
(120, 18, 1.0),
(120, 28, 1.0),
(13, 8, 1.0),
(13, 2, 1.0),
(13, 9, 1.0),
(1336770, 8, 1.0),
(1336770, 2, 1.0),
(214756, 8, 1.0),
(214756, 18, 1.0),
(1658216, 2, 1.0),
(567609, 22, 1.0),
(567609, 8, 1.0),
(597, 2, 1.0),
(597, 9, 1.0),
(129, 18, 1.0),
(129, 15, 1.0),
(1011985, 28, 1.0),
(1011985, 10, 1.0),
(1011985, 18, 1.0),
(1011985, 8, 1.0),
(1011985, 15, 1.0),
(550, 2, 1.0),
(550, 21, 1.0),
(769, 2, 1.0),
(769, 5, 1.0),
(1430077, 22, 1.0),
(1236153, 20, 1.0),
(1236153, 28, 1.0),
(1236153, 21, 1.0),
(933720, 10, 1.0),
(933720, 18, 1.0),
(1246049, 22, 1.0),
(1246049, 18, 1.0),
(1246049, 9, 1.0),
(1218925, 18, 1.0),
(1218925, 28, 1.0),
(1218925, 9, 1.0),
(1193501, 22, 1.0),
(1193501, 21, 1.0),
(1088434, 28, 1.0),
(1088434, 21, 1.0),
(1233413, 22, 1.0),
(1233413, 28, 1.0),
(1233413, 21, 1.0),
(979, 2, 1.0),
(979, 21, 1.0),
(979, 5, 1.0),
(137051, 22, 1.0),
(137051, 21, 1.0),
(1061474, 20, 1.0),
(1061474, 10, 1.0),
(1061474, 28, 1.0),
(1228710, 10, 1.0),
(1228710, 20, 1.0),
(1228710, 28, 1.0),
(1472638, 8, 1.0),
(1472638, 15, 1.0),
(1472638, 10, 1.0),
(866398, 28, 1.0),
(866398, 5, 1.0),
(866398, 21, 1.0),
(1383519, 8, 1.0),
(1383519, 21, 1.0),
(872585, 2, 1.0),
(872585, 24, 1.0),
(1268127, 21, 1.0),
(1268127, 28, 1.0),
(1268127, 2, 1.0),
(1659087, 21, 1.0),
(1659087, 5, 1.0),
(1659087, 2, 1.0),
(278986, 2, 1.0),
(497, 18, 1.0),
(497, 2, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(497, 5, 1.0),
(11, 10, 1.0),
(11, 28, 1.0),
(11, 20, 1.0),
(808, 18, 1.0),
(808, 8, 1.0),
(808, 10, 1.0),
(808, 15, 1.0),
(240, 2, 1.0),
(240, 5, 1.0),
(181808, 10, 1.0),
(181808, 28, 1.0),
(181808, 20, 1.0),
(671, 10, 1.0),
(671, 18, 1.0),
(1671548, 2, 1.0),
(1671548, 15, 1.0),
(76600, 28, 1.0),
(76600, 10, 1.0),
(76600, 20, 1.0),
(575265, 28, 1.0),
(575265, 21, 1.0),
(575265, 10, 1.0),
(980477, 18, 1.0),
(980477, 28, 1.0),
(980477, 10, 1.0),
(807, 5, 1.0),
(807, 21, 1.0),
(858024, 2, 1.0),
(858024, 9, 1.0),
(858024, 24, 1.0),
(729791, 2, 1.0),
(729791, 24, 1.0),
(1173476, 5, 1.0),
(424, 2, 1.0),
(424, 24, 1.0),
(424, 13, 1.0),
(1167307, 18, 1.0),
(1167307, 2, 1.0),
(1167307, 15, 1.0),
(1167307, 24, 1.0),
(438631, 20, 1.0),
(438631, 10, 1.0),
(39254, 28, 1.0),
(39254, 20, 1.0),
(39254, 2, 1.0),
(1156594, 9, 1.0),
(1156594, 2, 1.0),
(875828, 5, 1.0),
(875828, 2, 1.0),
(519182, 28, 1.0),
(519182, 18, 1.0),
(519182, 8, 1.0),
(519182, 15, 1.0),
(519182, 20, 1.0),
(269955, 2, 1.0),
(258216, 2, 1.0),
(14836, 18, 1.0),
(14836, 15, 1.0),
(1239198, 2, 1.0),
(1239198, 9, 1.0),
(664767, 18, 1.0),
(664767, 28, 1.0),
(1215106, 8, 1.0),
(1215106, 22, 1.0),
(1408208, 22, 1.0),
(1408208, 21, 1.0),
(372058, 18, 1.0),
(372058, 9, 1.0),
(372058, 2, 1.0),
(10138, 10, 1.0),
(10138, 28, 1.0),
(10138, 20, 1.0),
(696393, 22, 1.0),
(696393, 20, 1.0),
(696393, 8, 1.0),
(106646, 5, 1.0),
(106646, 2, 1.0),
(106646, 8, 1.0),
(1228246, 22, 1.0),
(1228246, 21, 1.0),
(1049471, 8, 1.0),
(1049471, 2, 1.0),
(569094, 18, 1.0),
(569094, 28, 1.0),
(569094, 10, 1.0),
(569094, 20, 1.0),
(1317288, 2, 1.0),
(1317288, 21, 1.0),
(19995, 20, 1.0),
(19995, 28, 1.0),
(19995, 10, 1.0),
(1669057, 2, 1.0),
(1387382, 28, 1.0),
(1387382, 2, 1.0),
(1387382, 21, 1.0),
(1339713, 22, 1.0),
(969681, 20, 1.0),
(969681, 28, 1.0),
(969681, 10, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(1209511, 9, 1.0),
(1209511, 20, 1.0),
(1209511, 8, 1.0),
(269149, 18, 1.0),
(269149, 10, 1.0),
(269149, 15, 1.0),
(269149, 8, 1.0),
(1184918, 15, 1.0),
(1184918, 18, 1.0),
(1184918, 20, 1.0),
(1184918, 10, 1.0),
(1241982, 10, 1.0),
(1241982, 18, 1.0),
(1241982, 8, 1.0),
(1241982, 15, 1.0),
(121, 10, 1.0),
(121, 18, 1.0),
(121, 28, 1.0),
(991494, 10, 1.0),
(991494, 18, 1.0),
(991494, 8, 1.0),
(991494, 15, 1.0),
(1223601, 28, 1.0),
(1223601, 13, 1.0),
(1223601, 21, 1.0),
(950387, 15, 1.0),
(950387, 18, 1.0),
(950387, 8, 1.0),
(950387, 10, 1.0),
(50619, 10, 1.0),
(50619, 18, 1.0),
(50619, 9, 1.0),
(1054867, 21, 1.0),
(1054867, 5, 1.0),
(1054867, 8, 1.0),
(1358280, 9, 1.0),
(1358280, 2, 1.0),
(1358280, 21, 1.0),
(348, 22, 1.0),
(348, 20, 1.0),
(12153, 8, 1.0),
(12153, 5, 1.0),
(617126, 20, 1.0),
(617126, 10, 1.0),
(617126, 28, 1.0),
(939243, 28, 1.0),
(939243, 20, 1.0),
(939243, 8, 1.0),
(939243, 15, 1.0),
(150540, 18, 1.0),
(150540, 15, 1.0),
(150540, 10, 1.0),
(150540, 2, 1.0),
(150540, 8, 1.0),
(346698, 8, 1.0),
(346698, 10, 1.0),
(346698, 18, 1.0),
(315635, 28, 1.0),
(315635, 10, 1.0),
(315635, 20, 1.0),
(1726, 28, 1.0),
(1726, 20, 1.0),
(1726, 10, 1.0),
(338803, 2, 1.0),
(338803, 24, 1.0),
(338803, 5, 1.0),
(1424965, 2, 1.0),
(1424965, 21, 1.0),
(1087192, 18, 1.0),
(1087192, 15, 1.0),
(1087192, 28, 1.0),
(1087192, 10, 1.0),
(7131, 22, 1.0),
(7131, 10, 1.0),
(7131, 28, 1.0),
(272148, 28, 1.0),
(829487, 8, 1.0),
(829487, 2, 1.0),
(829487, 9, 1.0),
(693134, 20, 1.0),
(693134, 10, 1.0),
(1078605, 22, 1.0),
(1078605, 21, 1.0),
(389, 2, 1.0),
(1303055, 22, 1.0),
(1303055, 21, 1.0),
(1303055, 28, 1.0),
(1159831, 20, 1.0),
(1159831, 22, 1.0),
(1159831, 18, 1.0),
(1191876, 2, 1.0),
(1317920, 8, 1.0),
(1480387, 22, 1.0),
(1480387, 21, 1.0),
(1511417, 28, 1.0),
(1511417, 2, 1.0),
(62177, 18, 1.0),
(62177, 15, 1.0),
(62177, 10, 1.0),
(99861, 28, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(99861, 10, 1.0),
(99861, 20, 1.0),
(541671, 28, 1.0),
(541671, 21, 1.0),
(541671, 5, 1.0),
(101, 5, 1.0),
(101, 2, 1.0),
(101, 28, 1.0),
(22512, 8, 1.0),
(22512, 2, 1.0),
(22512, 9, 1.0),
(198663, 28, 1.0),
(198663, 21, 1.0),
(198663, 20, 1.0),
(1175942, 15, 1.0),
(1175942, 8, 1.0),
(1175942, 5, 1.0),
(1175942, 10, 1.0),
(1175942, 18, 1.0),
(585, 18, 1.0),
(585, 8, 1.0),
(585, 15, 1.0),
(1156593, 2, 1.0),
(1156593, 9, 1.0),
(8587, 18, 1.0),
(8587, 15, 1.0),
(8587, 2, 1.0),
(1062722, 2, 1.0),
(1062722, 18, 1.0),
(1062722, 22, 1.0),
(402431, 2, 1.0),
(402431, 9, 1.0),
(402431, 18, 1.0),
(1214931, 24, 1.0),
(1214931, 2, 1.0),
(687259, 22, 1.0),
(11324, 2, 1.0),
(11324, 21, 1.0),
(4935, 18, 1.0),
(4935, 10, 1.0),
(384527, 2, 1.0),
(744, 28, 1.0),
(744, 2, 1.0),
(744, 9, 1.0),
(414906, 5, 1.0),
(414906, 21, 1.0),
(111, 28, 1.0),
(111, 5, 1.0),
(111, 2, 1.0),
(10681, 18, 1.0),
(10681, 15, 1.0),
(10681, 20, 1.0),
(138843, 22, 1.0),
(138843, 21, 1.0),
(354912, 15, 1.0),
(354912, 18, 1.0),
(354912, 10, 1.0),
(244786, 2, 1.0),
(244786, 21, 1.0),
(9823, 28, 1.0),
(9823, 18, 1.0),
(9823, 20, 1.0),
(324857, 18, 1.0),
(324857, 28, 1.0),
(324857, 10, 1.0),
(324857, 20, 1.0),
(1119449, 20, 1.0),
(1119449, 28, 1.0),
(1119449, 8, 1.0),
(673, 10, 1.0),
(673, 18, 1.0),
(557, 28, 1.0),
(557, 20, 1.0),
(329505, 2, 1.0),
(329505, 8, 1.0),
(329505, 22, 1.0),
(652, 13, 1.0),
(652, 28, 1.0),
(652, 24, 1.0),
(385687, 28, 1.0),
(385687, 5, 1.0),
(385687, 21, 1.0),
(564, 10, 1.0),
(564, 28, 1.0),
(564, 18, 1.0),
(14160, 18, 1.0),
(14160, 8, 1.0),
(14160, 15, 1.0),
(14160, 10, 1.0),
(216015, 2, 1.0),
(216015, 9, 1.0),
(216015, 21, 1.0),
(335984, 20, 1.0),
(335984, 2, 1.0),
(862, 15, 1.0),
(862, 8, 1.0),
(862, 18, 1.0),
(862, 10, 1.0),
(603692, 28, 1.0),
(603692, 21, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(603692, 5, 1.0),
(18240, 8, 1.0),
(18240, 9, 1.0),
(18240, 2, 1.0),
(12444, 10, 1.0),
(12444, 18, 1.0),
(105, 10, 1.0),
(105, 8, 1.0),
(105, 20, 1.0),
(1643, 2, 1.0),
(1643, 9, 1.0),
(280, 28, 1.0),
(280, 21, 1.0),
(280, 20, 1.0),
(346364, 22, 1.0),
(346364, 21, 1.0),
(346364, 2, 1.0),
(64641, 9, 1.0),
(64641, 2, 1.0),
(9312, 28, 1.0),
(9312, 18, 1.0);

-- ============================================================
-- 10. Updated Steam game data
-- Source: 游戏.xlsx
-- Rows in workbook: 792; unique Steam AppID rows imported: 641
-- Game content_id rule: 2000000000 + Steam appid
-- ============================================================

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2000000010, 'Counter-Strike', 'Counter-Strike', 3, 2, '2000-11-01', 8.8, 0.0, 'Steam AppID: 10; Developer: Valve; Publisher: Valve; Price: ¥ 37.00; Original genres: Action; Free: False'),
(2000000020, 'Team Fortress Classic', 'Team Fortress Classic', 3, 2, '1999-04-01', 0.0, 0.0, 'Steam AppID: 20; Developer: Valve; Publisher: Valve; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000000030, 'Day of Defeat', 'Day of Defeat', 3, 2, '2003-05-01', 7.9, 0.0, 'Steam AppID: 30; Developer: Valve; Publisher: Valve; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000000040, 'Deathmatch Classic', 'Deathmatch Classic', 3, 2, '2001-06-01', 0.0, 0.0, 'Steam AppID: 40; Developer: Valve; Publisher: Valve; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000000050, 'Half-Life: Opposing Force', 'Half-Life: Opposing Force', 3, 2, '1999-11-01', 0.0, 0.0, 'Steam AppID: 50; Developer: Gearbox Software; Publisher: Valve; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000000060, 'Ricochet', 'Ricochet', 3, 2, '2000-11-01', 0.0, 0.0, 'Steam AppID: 60; Developer: Valve; Publisher: Valve; Price: ¥ 580; Original genres: 动作; Free: False'),
(2000000070, 'Half-Life', 'Half-Life', 3, 2, '1998-11-19', 9.6, 0.0, 'Steam AppID: 70; Developer: Valve; Publisher: Valve; Price: ¥ 37.00; Original genres: Action; Free: False'),
(2000000080, 'Counter-Strike: Condition Zero', 'Counter-Strike: Condition Zero', 3, 2, '2004-03-01', 6.5, 0.0, 'Steam AppID: 80; Developer: Valve; Publisher: Valve; Price: ¥ 1,010; Original genres: 动作; Free: False'),
(2000000100, 'Counter-Strike: Condition Zero', 'Counter-Strike: Condition Zero', 3, 2, '2004-03-01', 6.5, 0.0, 'Steam AppID: 100; Developer: Valve; Publisher: Valve; Price: ¥ 37.00; Original genres: Action; Free: False'),
(2000000130, 'Half-Life: Blue Shift', 'Half-Life: Blue Shift', 3, 2, '2001-06-01', 7.1, 0.0, 'Steam AppID: 130; Developer: Gearbox Software; Publisher: Valve; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000000150, 'Counter-Strike Beta', 'Counter-Strike Beta', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 150; Developer: ; Publisher: ; Price: Free; Original genres: Action; Free: False'),
(2000000220, 'Half-Life 2', 'Half-Life 2', 3, 2, '2004-11-16', 9.6, 0.0, 'Steam AppID: 220; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000000240, 'Counter-Strike: Source', 'Counter-Strike: Source', 3, 2, '2004-11-01', 8.8, 0.0, 'Steam AppID: 240; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000000280, 'Half-Life: Source', 'Half-Life: Source', 3, 2, '2004-06-01', 0.0, 0.0, 'Steam AppID: 280; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000000300, 'Day of Defeat: Source', 'Day of Defeat: Source', 3, 2, '2010-07-12', 8.0, 0.0, 'Steam AppID: 300; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000000320, 'Half-Life 2: Deathmatch', 'Half-Life 2: Deathmatch', 3, 2, '2004-11-01', 0.0, 0.0, 'Steam AppID: 320; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action; Free: False'),
(2000000340, 'Half-Life 2: Lost Coast', 'Half-Life 2: Lost Coast', 3, 2, '2005-10-27', 0.0, 0.0, 'Steam AppID: 340; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action; Free: False'),
(2000000360, 'Half-Life Deathmatch: Source', 'Half-Life Deathmatch: Source', 3, 2, '2006-05-01', 0.0, 0.0, 'Steam AppID: 360; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000000380, 'Half-Life 2: Episode One', 'Half-Life 2: Episode One', 3, 2, '2006-06-01', 8.7, 0.0, 'Steam AppID: 380; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action; Free: False'),
(2000000400, 'Portal', 'Portal', 3, 2, '2007-10-10', 9.0, 0.0, 'Steam AppID: 400; Developer: Valve; Publisher: Valve; Price: 9,75€; Original genres: Action; Free: False'),
(2000000410, 'Portal: First Slice', 'Portal: First Slice', 3, 2, '2008-05-08', 9.0, 0.0, 'Steam AppID: 410; Developer: Valve; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000000420, 'Half-Life 2: Episode Two', 'Half-Life 2: Episode Two', 3, 2, '2007-10-10', 9.0, 0.0, 'Steam AppID: 420; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action; Free: False'),
(2000000440, 'Team Fortress 2', 'Team Fortress 2', 3, 2, '2007-10-10', 9.2, 0.0, 'Steam AppID: 440; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action, Free To Play; Free: True'),
(2000000500, 'Left 4 Dead', 'Left 4 Dead', 3, 2, '2008-11-17', 8.9, 0.0, 'Steam AppID: 500; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000000550, 'Left 4 Dead 2', 'Left 4 Dead 2', 3, 2, '2009-11-16', 8.9, 0.0, 'Steam AppID: 550; Developer: Valve; Publisher: Valve; Price: R$ 32,99; Original genres: Ação; Free: False'),
(2000000570, 'Dota 2', 'Dota 2', 3, 2, '2013-07-09', 9.0, 0.0, 'Steam AppID: 570; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action, Strategy, Free To Play; Free: True'),
(2000000620, 'Portal 2', 'Portal 2', 3, 2, '2011-04-18', 9.5, 0.0, 'Steam AppID: 620; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action, Adventure; Free: False'),
(2000000630, 'Alien Swarm', 'Alien Swarm', 3, 2, '2010-07-19', 7.7, 0.0, 'Steam AppID: 630; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action, Free To Play; Free: True'),
(2000000730, 'Counter-Strike 2', 'Counter-Strike 2', 3, 2, '2017-09-15', 0.0, 0.0, 'Steam AppID: 730; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Action, Free To Play; Free: True'),
(2000000870, 'Left 4 Dead 2', 'Left 4 Dead 2', 3, 2, '2009-11-16', 8.9, 0.0, 'Steam AppID: 870; Developer: Valve; Publisher: Valve; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000001200, 'Red Orchestra: Ostfront 41-45', 'Red Orchestra: Ostfront 41-45', 3, 2, '2006-03-14', 8.1, 0.0, 'Steam AppID: 1200; Developer: Tripwire Interactive; Publisher: Tripwire Interactive; Price: ¥ 11.00; Original genres: Action; Free: False'),
(2000001230, 'Mare Nostrum', 'Mare Nostrum', 3, 2, '2008-10-17', 0.0, 0.0, 'Steam AppID: 1230; Developer: Sandstorm Productions; Publisher: Tripwire Interactive; Price: Free; Original genres: Action; Free: True'),
(2000001250, 'Killing Floor', 'Killing Floor', 3, 2, '2009-05-14', 7.2, 0.0, 'Steam AppID: 1250; Developer: Tripwire Interactive; Publisher: Tripwire Interactive; Price: ¥ 6.80; Original genres: Action; Free: False'),
(2000001280, 'Darkest Hour: Europe ''44-''45', 'Darkest Hour: Europe ''44-''45', 3, 2, '2009-06-09', 0.0, 0.0, 'Steam AppID: 1280; Developer: Darklight Games; Publisher: Darklight Games; Price: Free; Original genres: Action, Simulation; Free: True'),
(2000001300, 'SiN Episodes: Emergence', 'SiN Episodes: Emergence', 3, 2, '2006-05-10', 7.5, 0.0, 'Steam AppID: 1300; Developer: Ritual Entertainment; Publisher: Atari, Nightdive Studios; Price: ¥ 37.00; Original genres: Action; Free: False'),
(2000001500, 'Darwinia', 'Darwinia', 3, 2, '2005-12-01', 8.4, 0.0, 'Steam AppID: 1500; Developer: Introversion Software; Publisher: Introversion Software; Price: ¥ 48.00; Original genres: Indie, Strategy; Free: False'),
(2000001510, 'Uplink', 'Uplink', 3, 2, '2006-08-23', 7.5, 0.0, 'Steam AppID: 1510; Developer: Introversion Software; Publisher: Introversion Software; Price: ¥ 48.00; Original genres: Indie, Strategy; Free: False'),
(2000001520, 'DEFCON', 'DEFCON', 3, 2, '2006-09-29', 8.4, 0.0, 'Steam AppID: 1520; Developer: Introversion Software; Publisher: Introversion Software; Price: ¥ 48.00; Original genres: Indie, Strategy; Free: False'),
(2000001530, 'Multiwinia', 'Multiwinia', 3, 2, '2008-09-19', 7.6, 0.0, 'Steam AppID: 1530; Developer: Introversion Software; Publisher: Introversion Software; Price: ¥ 48.00; Original genres: Indie; Free: False'),
(2000001540, 'Multiwinia Demo', 'Multiwinia Demo', 3, 2, '2008-09-19', 7.6, 0.0, 'Steam AppID: 1540; Developer: Introversion Software; Publisher: ; Price: Free; Original genres: Indie; Free: True'),
(2000001600, 'Dangerous Waters', 'Dangerous Waters', 3, 2, '2006-02-07', 8.2, 0.0, 'Steam AppID: 1600; Developer: Sonalysts; Publisher: Strategy First; Price: ¥ 48.00; Original genres: Strategy; Free: False'),
(2000001610, 'Space Empires IV Deluxe', 'Space Empires IV Deluxe', 3, 2, '2006-02-07', 7.9, 0.0, 'Steam AppID: 1610; Developer: Malfador Machinations; Publisher: Strategy First; Price: ¥ 8.40; Original genres: Strategy; Free: False'),
(2000001620, 'Jagged Alliance 2 Gold', 'Jagged Alliance 2 Gold', 3, 2, '2006-07-06', 0.0, 0.0, 'Steam AppID: 1620; Developer: Sir-Tech; Publisher: Strategy First; Price: 3,99€; Original genres: Strategy; Free: False'),
(2000001630, 'Disciples II: Rise of the Elves', 'Disciples II: Rise of the Elves', 3, 2, '2006-07-06', 8.0, 0.0, 'Steam AppID: 1630; Developer: Strategy First; Publisher: Strategy First; Price: ¥ 26.00; Original genres: Strategy; Free: False'),
(2000001640, 'Disciples II: Gallean''s Return', 'Disciples II: Gallean''s Return', 3, 2, '2006-07-06', 8.4, 0.0, 'Steam AppID: 1640; Developer: Strategy First; Publisher: Strategy First; Price: ¥ 26.00; Original genres: Strategy; Free: False'),
(2000001670, 'Iron Warriors: T-72 Tank Command', 'Iron Warriors: T-72 Tank Command', 3, 2, '2006-07-26', 5.6, 0.0, 'Steam AppID: 1670; Developer: Crazy House; Publisher: Strategy First; Price: ¥ 26.00; Original genres: Action, Simulation, Strategy; Free: False'),
(2000001690, 'Space Empires V', 'Space Empires V', 3, 2, '2006-10-16', 6.8, 0.0, 'Steam AppID: 1690; Developer: Malfador Machinations; Publisher: Strategy First; Price: ¥ 11.60; Original genres: Strategy; Free: False'),
(2000001700, 'Arx Fatalis', 'Arx Fatalis', 3, 2, '2007-04-03', 7.7, 0.0, 'Steam AppID: 1700; Developer: Arkane Studios; Publisher: Arkane Studios; Price: ¥ 20.00; Original genres: RPG; Free: False'),
(2000001710, 'Arx Fatalis Demo', 'Arx Fatalis Demo', 3, 2, '2007-04-04', 7.7, 0.0, 'Steam AppID: 1710; Developer: Arkane Studios; Publisher: ; Price: Free; Original genres: RPG; Free: True'),
(2000001840, 'Source Filmmaker', 'Source Filmmaker', 3, 2, '2012-07-10', 0.0, 0.0, 'Steam AppID: 1840; Developer: Valve; Publisher: Valve; Price: Free; Original genres: Animation & Modeling, Video Production; Free: True'),
(2000001900, 'Earth 2160', 'Earth 2160', 3, 2, '2006-04-01', 7.3, 0.0, 'Steam AppID: 1900; Developer: Reality Pump Studios; Publisher: Topware Interactive, ACE; Price: ¥ 21.00; Original genres: Strategy; Free: False'),
(2000001920, 'Two Worlds', 'Two Worlds', 3, 2, '2007-11-06', 0.0, 0.0, 'Steam AppID: 1920; Developer: Reality Pump Studios; Publisher: ; Price: Free; Original genres: RPG; Free: False'),
(2000001930, 'Two Worlds Epic Edition', 'Two Worlds Epic Edition', 3, 2, '2009-04-30', 6.5, 0.0, 'Steam AppID: 1930; Developer: Reality Pump Studios; Publisher: Topware Interactive; Price: ¥ 17.40; Original genres: RPG; Free: False'),
(2000002280, 'DOOM + DOOM II', 'DOOM + DOOM II', 3, 2, '2007-08-03', 0.0, 0.0, 'Steam AppID: 2280; Developer: id Software, Nightdive Studios; Publisher: Bethesda; Price: CDN$ 5.19; Original genres: Action; Free: False'),
(2000003480, 'Peggle Deluxe', 'Peggle Deluxe', 3, 2, '2007-03-06', 0.0, 0.0, 'Steam AppID: 3480; Developer: PopCap Games, Inc.; Publisher: PopCap Games, Inc., Electronic Arts; Price: ¥ 28.00; Original genres: Casual; Free: False'),
(2000003490, 'Venice Deluxe', 'Venice Deluxe', 3, 2, '2007-06-25', 0.0, 0.0, 'Steam AppID: 3490; Developer: Retro64, Inc.; Publisher: PopCap Games, Inc.; Price: Free; Original genres: Casual; Free: False'),
(2000003500, 'Mystery P.I.™ - The Lottery Ticket', 'Mystery P.I.™ - The Lottery Ticket', 3, 2, '2007-10-16', 0.0, 0.0, 'Steam AppID: 3500; Developer: SpinTop Games; Publisher: Electronic Arts; Price: ¥ 21.00; Original genres: Casual; Free: False'),
(2000003510, 'Amazing Adventures The Lost Tomb™', 'Amazing Adventures The Lost Tomb™', 3, 2, '2007-12-13', 0.0, 0.0, 'Steam AppID: 3510; Developer: SpinTop Games; Publisher: PopCap Games, Inc.; Price: ¥ 21.00; Original genres: Casual; Free: False'),
(2000003520, 'Mystery P.I.™ - The Vegas Heist', 'Mystery P.I.™ - The Vegas Heist', 3, 2, '2008-06-05', 0.0, 0.0, 'Steam AppID: 3520; Developer: SpinTop Games; Publisher: Electronic Arts; Price: ¥ 21.00; Original genres: Casual; Free: False'),
(2000003530, 'Amazing Adventures Around the World', 'Amazing Adventures Around the World', 3, 2, '2009-04-15', 0.0, 0.0, 'Steam AppID: 3530; Developer: SpinTop Games; Publisher: Electronic Arts; Price: ¥ 21.00; Original genres: Casual; Free: False'),
(2000003540, 'Peggle™ Nights', 'Peggle™ Nights', 3, 2, '2008-10-15', 7.6, 0.0, 'Steam AppID: 3540; Developer: PopCap Games, Inc.; Publisher: PopCap Games, Inc., Electronic Arts; Price: ¥ 28.00; Original genres: Casual; Free: False'),
(2000003580, 'The Wizard''s Pen™', 'The Wizard''s Pen™', 3, 2, '2009-02-18', 0.0, 0.0, 'Steam AppID: 3580; Developer: PopCap Games, Inc.; Publisher: Electronic Arts; Price: ¥ 21.00; Original genres: Casual; Free: False'),
(2000003590, 'Plants vs. Zombies GOTY Edition', 'Plants vs. Zombies GOTY Edition', 3, 2, '2009-05-05', 8.7, 0.0, 'Steam AppID: 3590; Developer: PopCap Games, Inc.; Publisher: PopCap Games, Inc., Electronic Arts; Price: ¥ 21.00; Original genres: Strategy; Free: False'),
(2000003600, 'Escape Rosecliff Island', 'Escape Rosecliff Island', 3, 2, '2009-04-15', 0.0, 0.0, 'Steam AppID: 3600; Developer: SpinTop Games; Publisher: Electronic Arts; Price: ¥ 21.00; Original genres: Casual; Free: False'),
(2000003610, 'Mystery P.I. - Lost in Los Angeles', 'Mystery P.I. - Lost in Los Angeles', 3, 2, '2009-07-27', 0.0, 0.0, 'Steam AppID: 3610; Developer: SpinTop Games; Publisher: Electronic Arts; Price: ¥ 21.00; Original genres: Casual; Free: False'),
(2000003620, 'Zuma''s Revenge!', 'Zuma''s Revenge!', 3, 2, '2009-09-15', 7.8, 0.0, 'Steam AppID: 3620; Developer: PopCap Games, Inc.; Publisher: PopCap Games, Inc., Electronic Arts; Price: ¥ 21.00; Original genres: Action, Casual; Free: False'),
(2000003700, 'Sniper Elite', 'Sniper Elite', 3, 2, '2009-07-16', 7.6, 0.0, 'Steam AppID: 3700; Developer: Rebellion; Publisher: Rebellion; Price: ¥ 31.00; Original genres: Action; Free: False'),
(2000003710, 'Judge Dredd: Dredd vs. Death', 'Judge Dredd: Dredd vs. Death', 3, 2, '2009-03-26', 5.5, 0.0, 'Steam AppID: 3710; Developer: Rebellion; Publisher: Rebellion; Price: 7,99€; Original genres: Action; Free: False'),
(2000003720, 'Evil Genius', 'Evil Genius', 3, 2, '2009-06-22', 7.5, 0.0, 'Steam AppID: 3720; Developer: Elixir Studios; Publisher: Rebellion; Price: ¥ 36.00; Original genres: Strategy; Free: False'),
(2000003730, 'Aliens versus Predator Classic 2000', 'Aliens versus Predator Classic 2000', 3, 2, '2010-01-15', 0.0, 0.0, 'Steam AppID: 3730; Developer: Rebellion; Publisher: Rebellion; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000003800, 'Advent Rising', 'Advent Rising', 3, 2, '2006-09-14', 7.0, 0.0, 'Steam AppID: 3800; Developer: GlyphX Games, Cavetap; Publisher: Ziggurat; Price: ¥ 37.00; Original genres: Action; Free: False'),
(2000003810, 'BloodRayne (Legacy)', 'BloodRayne (Legacy)', 3, 2, '2006-09-14', 6.5, 0.0, 'Steam AppID: 3810; Developer: Terminal Reality; Publisher: Ziggurat; Price: Free; Original genres: Action; Free: False'),
(2000003820, 'BloodRayne 2 (Legacy)', 'BloodRayne 2 (Legacy)', 3, 2, '2006-09-14', 6.7, 0.0, 'Steam AppID: 3820; Developer: Terminal Reality; Publisher: Ziggurat; Price: Free; Original genres: Action; Free: False'),
(2000003830, 'Psychonauts', 'Psychonauts', 3, 2, '2006-10-11', 8.7, 0.0, 'Steam AppID: 3830; Developer: Double Fine Productions; Publisher: Double Fine Productions, Xbox Game Studios; Price: ¥ 36.00; Original genres: Action; Free: False'),
(2000003850, 'BloodRayne 2 Demo', 'BloodRayne 2 Demo', 3, 2, '2006-11-07', 6.7, 0.0, 'Steam AppID: 3850; Developer: Terminal Reality; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000003900, 'Sid Meier''s Civilization® IV', 'Sid Meier''s Civilization® IV', 3, 2, '2006-10-25', 9.4, 0.0, 'Steam AppID: 3900; Developer: Firaxis Games; Publisher: 2K; Price: ¥ 12.80; Original genres: Strategy; Free: False'),
(2000003910, 'Sid Meier''s Civilization® III Complete', 'Sid Meier''s Civilization® III Complete', 3, 2, '2006-10-25', 9.0, 0.0, 'Steam AppID: 3910; Developer: Firaxis Games; Publisher: 2K; Price: ¥ 4.40; Original genres: Strategy; Free: False'),
(2000003920, 'Sid Meier''s Pirates!', 'Sid Meier''s Pirates!', 3, 2, '2005-07-11', 8.8, 0.0, 'Steam AppID: 3920; Developer: Firaxis Games; Publisher: 2K; Price: ¥ 32.00; Original genres: RPG; Free: False'),
(2000003980, 'CivCity: Rome', 'CivCity: Rome', 3, 2, '2007-04-06', 6.7, 0.0, 'Steam AppID: 3980; Developer: FireFly Studios, Firaxis Games; Publisher: 2K; Price: ¥ 8.00; Original genres: Strategy; Free: False'),
(2000004000, 'Garry''s Mod', 'Garry''s Mod', 3, 2, '2006-11-29', 0.0, 0.0, 'Steam AppID: 4000; Developer: Facepunch Studios; Publisher: Valve; Price: CHF 10.--; Original genres: Casual, Indie, Simulation; Free: False');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2000004100, 'Poker Superstars II', 'Poker Superstars II', 3, 2, '2006-10-05', 0.0, 0.0, 'Steam AppID: 4100; Developer: Funkitron; Publisher: ; Price: Free; Original genres: Casual, Strategy, Indie; Free: False'),
(2000004230, 'RACE - The WTCC Game', 'RACE - The WTCC Game', 3, 2, '2006-11-24', 0.0, 0.0, 'Steam AppID: 4230; Developer: SimBin; Publisher: SimBin; Price: ¥ 116.00; Original genres: Racing; Free: False'),
(2000004240, 'RACE - The WTCC Game', 'RACE - The WTCC Game', 3, 2, '2006-11-24', 0.0, 0.0, 'Steam AppID: 4240; Developer: SimBin; Publisher: SimBin; Price: ¥ 116.00; Original genres: Racing; Free: False'),
(2000004260, 'RACE 07 Demo', 'RACE 07 Demo', 3, 2, '2007-09-07', 8.3, 0.0, 'Steam AppID: 4260; Developer: SimBin; Publisher: ; Price: Free; Original genres: Racing; Free: True'),
(2000004290, 'RACE: Caterham Expansion', 'RACE: Caterham Expansion', 3, 2, '2007-06-22', 0.0, 0.0, 'Steam AppID: 4290; Developer: SimBin; Publisher: SimBin; Price: ¥ 18.00; Original genres: Racing; Free: False'),
(2000004300, 'RoboBlitz', 'RoboBlitz', 3, 2, '2006-11-07', 8.0, 0.0, 'Steam AppID: 4300; Developer: Naked Sky Entertainment; Publisher: ; Price: Free; Original genres: Action, Indie; Free: False'),
(2000004310, 'RoboBlitz Demo', 'RoboBlitz Demo', 3, 2, '2006-11-07', 8.0, 0.0, 'Steam AppID: 4310; Developer: Naked Sky Entertainment; Publisher: ; Price: Free; Original genres: Action, Indie; Free: True'),
(2000004320, 'STAR TREK®: D-A-C', 'STAR TREK®: D-A-C', 3, 2, '2009-11-12', 5.0, 0.0, 'Steam AppID: 4320; Developer: Naked Sky Entertainment; Publisher: Paramount Digital Entertainment; Price: Free; Original genres: Action; Free: False'),
(2000004400, 'City Life', 'City Life', 3, 2, '2006-10-12', 0.0, 0.0, 'Steam AppID: 4400; Developer: Monte Cristo; Publisher: ; Price: Free; Original genres: Strategy, Simulation; Free: False'),
(2000004410, 'City Life Deluxe', 'City Life Deluxe', 3, 2, '2007-03-02', 0.0, 0.0, 'Steam AppID: 4410; Developer: Monte Cristo; Publisher: ; Price: Free; Original genres: Strategy, Simulation; Free: False'),
(2000004420, 'Silverfall', 'Silverfall', 3, 2, '2007-03-20', 6.2, 0.0, 'Steam AppID: 4420; Developer: Monte Cristo; Publisher: Focus Entertainment; Price: ¥ 20.00; Original genres: RPG; Free: False'),
(2000004440, 'Silverfall Demo', 'Silverfall Demo', 3, 2, '2007-03-09', 6.2, 0.0, 'Steam AppID: 4440; Developer: Monte Cristo; Publisher: ; Price: Free; Original genres: RPG; Free: True'),
(2000004460, 'City Life 2008', 'City Life 2008', 3, 2, '2008-09-29', 0.0, 0.0, 'Steam AppID: 4460; Developer: Monte Cristo; Publisher: Focus Entertainment; Price: ¥ 39.00; Original genres: Simulation, Strategy; Free: False'),
(2000004470, 'Silverfall: Earth Awakening', 'Silverfall: Earth Awakening', 3, 2, '2008-07-18', 0.0, 0.0, 'Steam AppID: 4470; Developer: Monte Cristo; Publisher: Focus Entertainment; Price: ¥ 20.00; Original genres: RPG; Free: False'),
(2000004500, 'S.T.A.L.K.E.R.: Shadow of Chernobyl', 'S.T.A.L.K.E.R.: Shadow of Chernobyl', 3, 2, '2007-03-20', 8.2, 0.0, 'Steam AppID: 4500; Developer: GSC Game World; Publisher: GSC Game World; Price: ¥ 88.00; Original genres: Action, RPG; Free: False'),
(2000004520, 'Full Spectrum Warrior', 'Full Spectrum Warrior', 3, 2, '2007-07-17', 8.0, 0.0, 'Steam AppID: 4520; Developer: Pandemic Studios; Publisher: THQ Nordic; Price: ¥ 36.00; Original genres: Action, Strategy; Free: False'),
(2000004530, 'Full Spectrum Warrior: Ten Hammers', 'Full Spectrum Warrior: Ten Hammers', 3, 2, '2007-07-17', 7.0, 0.0, 'Steam AppID: 4530; Developer: Pandemic Studios; Publisher: THQ Nordic; Price: ¥ 36.00; Original genres: Action, Strategy; Free: False'),
(2000004560, 'Company of Heroes - Legacy Edition', 'Company of Heroes - Legacy Edition', 3, 2, '2007-07-17', 9.3, 0.0, 'Steam AppID: 4560; Developer: Relic Entertainment; Publisher: SEGA; Price: ¥ 118.00; Original genres: Action, Strategy; Free: False'),
(2000004570, 'Warhammer 40,000: Dawn of War - Anniversary Edition (Classic)', 'Warhammer 40,000: Dawn of War - Anniversary Edition (Classic)', 3, 2, '2007-08-07', 8.6, 0.0, 'Steam AppID: 4570; Developer: Relic Entertainment; Publisher: Relic Entertainment; Price: ¥ 53.00; Original genres: Strategy; Free: False'),
(2000004580, 'Warhammer® 40,000: Dawn of War® - Dark Crusade', 'Warhammer® 40,000: Dawn of War® - Dark Crusade', 3, 2, '2007-08-07', 8.7, 0.0, 'Steam AppID: 4580; Developer: Relic Entertainment; Publisher: SEGA; Price: Free; Original genres: Strategy; Free: False'),
(2000004600, 'Full Pipe', 'Full Pipe', 3, 2, '2006-12-18', 0.0, 0.0, 'Steam AppID: 4600; Developer: PipeStudio; Publisher: ; Price: Free; Original genres: Indie, Adventure; Free: False'),
(2000004700, 'Total War: MEDIEVAL II – Definitive Edition', 'Total War: MEDIEVAL II – Definitive Edition', 3, 2, '2006-11-15', 0.0, 0.0, 'Steam AppID: 4700; Developer: CREATIVE ASSEMBLY, Feral Interactive (Mac), Feral Interactive (Linux); Publisher: SEGA, Feral Interactive (Mac), Feral Interactive (Linux); Price: ¥ 112.00; Original genres: Strategy; Free: False'),
(2000004720, 'Condemned: Criminal Origins', 'Condemned: Criminal Origins', 3, 2, '2006-04-11', 7.8, 0.0, 'Steam AppID: 4720; Developer: Monolith; Publisher: SEGA; Price: Free; Original genres: Action; Free: False'),
(2000004760, 'Rome: Total War™ - Collection', 'Rome: Total War™ - Collection', 3, 2, '2007-08-28', 9.2, 0.0, 'Steam AppID: 4760; Developer: CREATIVE ASSEMBLY; Publisher: SEGA; Price: Free; Original genres: Strategy; Free: False'),
(2000004770, 'Rome: Total War™ - Alexander', 'Rome: Total War™ - Alexander', 3, 2, '2007-08-28', 7.9, 0.0, 'Steam AppID: 4770; Developer: The Creative Assembly; Publisher: SEGA; Price: Free; Original genres: Strategy; Free: False'),
(2000004780, 'Medieval II: Total War™ Kingdoms', 'Medieval II: Total War™ Kingdoms', 3, 2, '2007-08-28', 8.5, 0.0, 'Steam AppID: 4780; Developer: The Creative Assembly, Feral Interactive (Mac), Feral Interactive (Linux); Publisher: SEGA, Feral Interactive (Mac), Feral Interactive (Linux); Price: ¥ 112.00; Original genres: Strategy; Free: False'),
(2000004800, 'Heroes of Annihilated Empires', 'Heroes of Annihilated Empires', 3, 2, '2006-11-22', 6.5, 0.0, 'Steam AppID: 4800; Developer: GSC Game World; Publisher: GSC Game World; Price: ¥ 50.00; Original genres: Strategy; Free: False'),
(2000004810, 'Heroes of Annihilated Empires Demo', 'Heroes of Annihilated Empires Demo', 3, 2, '2006-11-16', 6.5, 0.0, 'Steam AppID: 4810; Developer: GSC Game World; Publisher: ; Price: Free; Original genres: Strategy; Free: True'),
(2000004820, 'Heroes... Multiplayer Demo', 'Heroes... Multiplayer Demo', 3, 2, '2007-03-06', 6.5, 0.0, 'Steam AppID: 4820; Developer: GSC Game World; Publisher: ; Price: Free; Original genres: Strategy; Free: True'),
(2000004850, 'Cossacks: Back to War', 'Cossacks: Back to War', 3, 2, '2010-09-02', 6.0, 0.0, 'Steam AppID: 4850; Developer: GSC Game World; Publisher: GSC World Publishing; Price: ¥ 22.00; Original genres: Strategy; Free: False'),
(2000004870, 'Cossacks: Art of War', 'Cossacks: Art of War', 3, 2, '2011-08-26', 0.0, 0.0, 'Steam AppID: 4870; Developer: GSC Game World; Publisher: GSC World Publishing; Price: ¥ 22.00; Original genres: Strategy; Free: False'),
(2000004880, 'Cossacks: European Wars', 'Cossacks: European Wars', 3, 2, '2011-08-26', 7.4, 0.0, 'Steam AppID: 4880; Developer: GSC Game World; Publisher: GSC World Publishing; Price: ¥ 22.00; Original genres: Strategy; Free: False'),
(2000004890, 'Cossacks II: Battle for Europe', 'Cossacks II: Battle for Europe', 3, 2, '2011-08-26', 6.9, 0.0, 'Steam AppID: 4890; Developer: GSC Game World; Publisher: GSC World Publishing; Price: ¥ 22.00; Original genres: Strategy; Free: False'),
(2000004900, 'Zen of Sudoku', 'Zen of Sudoku', 3, 2, '2006-12-14', 0.0, 0.0, 'Steam AppID: 4900; Developer: Unknown Worlds Entertainment; Publisher: Unknown Worlds Entertainment; Price: Free; Original genres: Casual, Indie; Free: True'),
(2000004920, 'Natural Selection 2', 'Natural Selection 2', 3, 2, '2012-10-30', 8.0, 0.0, 'Steam AppID: 4920; Developer: Unknown Worlds Entertainment; Publisher: Unknown Worlds Entertainment, KRAFTON, Inc.; Price: ¥ 22.00; Original genres: Action, Indie, Strategy; Free: False'),
(2000006010, 'Indiana Jones® and the Fate of Atlantis™', 'Indiana Jones® and the Fate of Atlantis™', 3, 2, '2009-07-08', 0.0, 0.0, 'Steam AppID: 6010; Developer: LucasArts; Publisher: LucasArts, Lucasfilm, Disney; Price: 5,89€; Original genres: Adventure; Free: False'),
(2000006270, 'Ducati World Championship', 'Ducati World Championship', 3, 2, '2007-09-21', 3.5, 0.0, 'Steam AppID: 6270; Developer: Artematica Entertainment; Publisher: Strategy First; Price: ¥ 18.00; Original genres: Racing; Free: False'),
(2000006290, 'Alien Shooter - Vengeance', 'Alien Shooter - Vengeance', 3, 2, '2007-12-21', 0.0, 0.0, 'Steam AppID: 6290; Developer: Sigma Team Inc.; Publisher: ; Price: Free; Original genres: Action; Free: False'),
(2000006300, 'Dreamfall: The Longest Journey', 'Dreamfall: The Longest Journey', 3, 2, '2007-01-12', 7.5, 0.0, 'Steam AppID: 6300; Developer: Funcom; Publisher: Funcom; Price: ¥ 30.67; Original genres: Adventure, RPG; Free: False'),
(2000006310, 'The Longest Journey', 'The Longest Journey', 3, 2, '2007-05-01', 9.1, 0.0, 'Steam AppID: 6310; Developer: Funcom; Publisher: Funcom; Price: ¥ 16.79; Original genres: Action, Adventure, RPG; Free: False'),
(2000006320, 'The Longest Journey Demo', 'The Longest Journey Demo', 3, 2, '2007-05-01', 9.1, 0.0, 'Steam AppID: 6320; Developer: Funcom; Publisher: ; Price: Free; Original genres: RPG, Adventure, Action; Free: True'),
(2000006340, 'Age of Conan: Hyborian Adventures', 'Age of Conan: Hyborian Adventures', 3, 2, '2008-09-04', 8.0, 0.0, 'Steam AppID: 6340; Developer: Funcom; Publisher: ; Price: Free; Original genres: Massively Multiplayer, RPG; Free: False'),
(2000006370, 'Bloodline Champions', 'Bloodline Champions', 3, 2, '2011-10-28', 7.9, 0.0, 'Steam AppID: 6370; Developer: Stunlock Studios; Publisher: Stunlock Studios; Price: Free; Original genres: Action, Free To Play, Massively Multiplayer; Free: True'),
(2000006400, 'Joint Task Force', 'Joint Task Force', 3, 2, '2007-03-27', 6.8, 0.0, 'Steam AppID: 6400; Developer: Most Wanted Entertainment; Publisher: HD Publishing; Price: ¥ 32.00; Original genres: Action, Strategy; Free: False'),
(2000006410, 'Joint Task Force Demo', 'Joint Task Force Demo', 3, 2, '2007-03-27', 6.8, 0.0, 'Steam AppID: 6410; Developer: Most Wanted Entertainment; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000006420, 'Nexus - The Jupiter Incident', 'Nexus - The Jupiter Incident', 3, 2, '2007-07-03', 7.7, 0.0, 'Steam AppID: 6420; Developer: Mithis Games; Publisher: HandyGames; Price: ¥ 45.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2000006510, 'Lost Planet™: Extreme Condition', 'Lost Planet™: Extreme Condition', 3, 2, '2007-06-26', 6.6, 0.0, 'Steam AppID: 6510; Developer: CAPCOM Co., Ltd.; Publisher: Capcom; Price: ¥ 78.00; Original genres: Action, Adventure; Free: False'),
(2000006550, 'Devil May Cry® 3 Special Edition', 'Devil May Cry® 3 Special Edition', 3, 2, '2007-06-12', 6.6, 0.0, 'Steam AppID: 6550; Developer: CAPCOM Co., Ltd.; Publisher: Capcom; Price: Free; Original genres: Action; Free: False'),
(2000006580, 'Lost Planet Demo', 'Lost Planet Demo', 3, 2, '2007-05-15', 6.6, 0.0, 'Steam AppID: 6580; Developer: CAPCOM Co., Ltd.; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000006600, 'Bullet Candy', 'Bullet Candy', 3, 2, '2007-02-14', 0.0, 0.0, 'Steam AppID: 6600; Developer: R C Knight; Publisher: ; Price: ¥ 18.00; Original genres: Casual, Indie; Free: False'),
(2000006800, 'Commandos: Behind Enemy Lines', 'Commandos: Behind Enemy Lines', 3, 2, '2007-03-15', 0.0, 0.0, 'Steam AppID: 6800; Developer: Pyro Studios; Publisher: Kalypso Media Digital; Price: ¥ 14.00; Original genres: Action; Free: False'),
(2000006810, 'Commandos: Beyond the Call of Duty', 'Commandos: Beyond the Call of Duty', 3, 2, '2007-03-15', 0.0, 0.0, 'Steam AppID: 6810; Developer: Pyro Studios; Publisher: Kalypso Media Digital; Price: ¥ 14.00; Original genres: Action; Free: False'),
(2000006830, 'Commandos 2: Men of Courage', 'Commandos 2: Men of Courage', 3, 2, '2007-03-15', 8.7, 0.0, 'Steam AppID: 6830; Developer: Pyro Studios; Publisher: Kalypso Media Digital; Price: ¥ 14.00; Original genres: Strategy; Free: False'),
(2000006840, 'Commandos 3: Destination Berlin', 'Commandos 3: Destination Berlin', 3, 2, '2007-03-15', 7.2, 0.0, 'Steam AppID: 6840; Developer: Pyro Studios; Publisher: Kalypso Media Digital; Price: ¥ 14.00; Original genres: Action; Free: False'),
(2000006850, 'Hitman 2: Silent Assassin', 'Hitman 2: Silent Assassin', 3, 2, '2007-03-15', 8.7, 0.0, 'Steam AppID: 6850; Developer: Io-Interactive A/S; Publisher: Io-Interactive A/S; Price: ¥ 39.00; Original genres: Action; Free: False'),
(2000006860, 'Hitman: Blood Money', 'Hitman: Blood Money', 3, 2, '2007-03-15', 8.2, 0.0, 'Steam AppID: 6860; Developer: Io-Interactive A/S; Publisher: Io-Interactive A/S; Price: $9.99; Original genres: Action; Free: False'),
(2000006870, 'Battlestations: Midway', 'Battlestations: Midway', 3, 2, '2007-03-15', 7.6, 0.0, 'Steam AppID: 6870; Developer: Eidos Interactive; Publisher: Square Enix; Price: ¥ 3.92; Original genres: Action; Free: False'),
(2000006880, 'Just Cause', 'Just Cause', 3, 2, '2007-03-15', 7.5, 0.0, 'Steam AppID: 6880; Developer: Avalanche Studios; Publisher: Square Enix; Price: ¥ 28.00; Original genres: Action; Free: False'),
(2000006900, 'Hitman: Codename 47', 'Hitman: Codename 47', 3, 2, '2007-03-15', 7.3, 0.0, 'Steam AppID: 6900; Developer: IO Interactive A/S; Publisher: IO Interactive A/S; Price: ¥ 37.00; Original genres: Action; Free: False'),
(2000006910, 'Deus Ex: Game of the Year Edition', 'Deus Ex: Game of the Year Edition', 3, 2, '2007-03-29', 9.0, 0.0, 'Steam AppID: 6910; Developer: Ion Storm; Publisher: Eidos Interactive Corp.; Price: ¥ 34.00; Original genres: Action; Free: False'),
(2000006920, 'Deus Ex: Invisible War', 'Deus Ex: Invisible War', 3, 2, '2007-03-29', 8.0, 0.0, 'Steam AppID: 6920; Developer: Ion Storm; Publisher: Eidos Interactive Corp.; Price: ¥ 34.00; Original genres: Action; Free: False'),
(2000006930, 'Just Cause Demo', 'Just Cause Demo', 3, 2, '2007-03-15', 7.5, 0.0, 'Steam AppID: 6930; Developer: Avalanche; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000006940, 'Battlestations: Midway Demo', 'Battlestations: Midway Demo', 3, 2, '2007-03-15', 7.6, 0.0, 'Steam AppID: 6940; Developer: Eidos Interactive; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000006950, 'Hitman Blood Money Demo', 'Hitman Blood Money Demo', 3, 2, '2007-03-15', 8.2, 0.0, 'Steam AppID: 6950; Developer: Io Interactive; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000006980, 'Thief: Deadly Shadows', 'Thief: Deadly Shadows', 3, 2, '2007-03-29', 8.5, 0.0, 'Steam AppID: 6980; Developer: Ion Storm; Publisher: Eidos Interactive Corp.; Price: ¥ 44.00; Original genres: Action; Free: False'),
(2000007000, 'Tomb Raider: Legend', 'Tomb Raider: Legend', 3, 2, '2007-03-29', 8.2, 0.0, 'Steam AppID: 7000; Developer: Crystal Dynamics; Publisher: Crystal Dynamics; Price: ¥ 34.00; Original genres: Action, Adventure; Free: False'),
(2000007010, 'Project: Snowblind', 'Project: Snowblind', 3, 2, '2007-03-29', 7.6, 0.0, 'Steam AppID: 7010; Developer: Crystal Dynamics; Publisher: Square Enix; Price: ¥ 3.75; Original genres: Action; Free: False'),
(2000007020, 'Rogue Trooper', 'Rogue Trooper', 3, 2, '2007-03-29', 6.9, 0.0, 'Steam AppID: 7020; Developer: Rebellion; Publisher: Rebellion; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000007030, 'Tomb Raider: Legend Demo', 'Tomb Raider: Legend Demo', 3, 2, '2007-03-29', 8.2, 0.0, 'Steam AppID: 7030; Developer: Crystal Dynamics; Publisher: ; Price: Free; Original genres: Action, Adventure; Free: True'),
(2000007050, 'Project: Snowblind Demo', 'Project: Snowblind Demo', 3, 2, '2007-03-29', 7.6, 0.0, 'Steam AppID: 7050; Developer: Crystal Dynamics; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000007110, 'Jade Empire™: Special Edition', 'Jade Empire™: Special Edition', 3, 2, '2007-02-27', 8.1, 0.0, 'Steam AppID: 7110; Developer: BioWare; Publisher: BioWare, Electronic Arts; Price: ¥ 68.00; Original genres: RPG; Free: False'),
(2000007200, 'Trackmania United Forever', 'Trackmania United Forever', 3, 2, '2008-04-16', 8.0, 0.0, 'Steam AppID: 7200; Developer: Nadeo; Publisher: Ubisoft; Price: ¥ 148.00; Original genres: Racing; Free: False'),
(2000007210, 'Runaway, A Road Adventure', 'Runaway, A Road Adventure', 3, 2, '2007-03-14', 7.4, 0.0, 'Steam AppID: 7210; Developer: Pendulo Studios; Publisher: Focus Entertainment; Price: ¥ 20.00; Original genres: Adventure; Free: False'),
(2000007220, 'Runaway, The Dream of The Turtle', 'Runaway, The Dream of The Turtle', 3, 2, '2007-03-14', 0.0, 0.0, 'Steam AppID: 7220; Developer: Pendulo Studios; Publisher: Focus Entertainment; Price: ¥ 20.00; Original genres: Adventure; Free: False'),
(2000007230, 'Runaway, The Dream of The Turtle Demo', 'Runaway, The Dream of The Turtle Demo', 3, 2, '2007-03-14', 0.0, 0.0, 'Steam AppID: 7230; Developer: Pendulo Studios; Publisher: ; Price: Free; Original genres: Adventure; Free: True'),
(2000007260, 'Loki', 'Loki', 3, 2, '2007-11-05', 6.1, 0.0, 'Steam AppID: 7260; Developer: Cyanide Studios; Publisher: ; Price: ¥ 36.00; Original genres: RPG; Free: False'),
(2000007280, 'Loki Demo - Egyptian Sorcerer', 'Loki Demo - Egyptian Sorcerer', 3, 2, '2007-10-05', 6.1, 0.0, 'Steam AppID: 7280; Developer: Cyanide Studios; Publisher: ; Price: Free; Original genres: RPG; Free: True'),
(2000007340, 'Azada', 'Azada', 3, 2, '2010-04-21', 0.0, 0.0, 'Steam AppID: 7340; Developer: Big Fish Games; Publisher: BFG Entertainment; Price: ¥ 36.00; Original genres: Casual, Indie; Free: False'),
(2000007400, 'Ricochet: Lost Worlds', 'Ricochet: Lost Worlds', 3, 2, '2007-04-20', 0.0, 0.0, 'Steam AppID: 7400; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Casual; Free: False'),
(2000007410, 'Ricochet: Lost Worlds', 'Ricochet: Lost Worlds', 3, 2, '2007-04-20', 0.0, 0.0, 'Steam AppID: 7410; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Casual; Free: False');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2000007420, 'Wik™ & The Fable of Souls', 'Wik™ & The Fable of Souls', 3, 2, '2007-05-10', 0.0, 0.0, 'Steam AppID: 7420; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Indie; Free: False'),
(2000007430, 'Wik™ & The Fable of Souls', 'Wik™ & The Fable of Souls', 3, 2, '2007-05-10', 0.0, 0.0, 'Steam AppID: 7430; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Indie; Free: False'),
(2000007440, 'Big Kahuna Reef', 'Big Kahuna Reef', 3, 2, '2008-10-14', 0.0, 0.0, 'Steam AppID: 7440; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Casual; Free: False'),
(2000007450, 'Ricochet Infinity', 'Ricochet Infinity', 3, 2, '2008-10-14', 0.0, 0.0, 'Steam AppID: 7450; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Casual; Free: False'),
(2000007470, 'Simplz Zoo', 'Simplz Zoo', 3, 2, '2010-01-27', 0.0, 0.0, 'Steam AppID: 7470; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Casual, Simulation; Free: False'),
(2000007490, 'Simplz Zoo', 'Simplz Zoo', 3, 2, '2010-01-27', 0.0, 0.0, 'Steam AppID: 7490; Developer: Reflexive Entertainment; Publisher: ; Price: Free; Original genres: Casual, Simulation; Free: False'),
(2000007510, 'X-Blades', 'X-Blades', 3, 2, '2009-04-30', 5.4, 0.0, 'Steam AppID: 7510; Developer: Gaijin Entertainment; Publisher: Topware Interactive; Price: ¥ 26.00; Original genres: Nudity, Violent, Action, Adventure, RPG; Free: False'),
(2000007520, 'Two Worlds II HD', 'Two Worlds II HD', 3, 2, '2011-02-03', 7.5, 0.0, 'Steam AppID: 7520; Developer: Reality Pump Studios; Publisher: Topware Interactive, ACE; Price: ¥ 27.60; Original genres: RPG; Free: False'),
(2000007530, 'Two Worlds II Castle Defense', 'Two Worlds II Castle Defense', 3, 2, '2011-06-14', 0.0, 0.0, 'Steam AppID: 7530; Developer: Reality Pump Studios; Publisher: Topware Interactive; Price: ¥ 10.50; Original genres: Strategy; Free: False'),
(2000007600, 'Sid Meier''s Railroads!', 'Sid Meier''s Railroads!', 3, 2, '2007-05-04', 7.7, 0.0, 'Steam AppID: 7600; Developer: Firaxis Games, Feral Interactive (Mac); Publisher: 2K, Feral Interactive (Mac); Price: ¥ 8.00; Original genres: Strategy; Free: False'),
(2000007670, 'BioShock™', 'BioShock™', 3, 2, '2007-08-21', 9.6, 0.0, 'Steam AppID: 7670; Developer: 2K Boston, 2K Australia; Publisher: 2K; Price: ¥ 64.00; Original genres: Action, RPG; Free: False'),
(2000007740, 'NBA 2K9', 'NBA 2K9', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 7740; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2000007780, 'MLB® Front Office Manager', 'MLB® Front Office Manager', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 7780; Developer: Sunflowers; Publisher: ; Price: Free; Original genres: Strategy, Simulation; Free: False'),
(2000007800, 'Stubbs the Zombie in Rebel Without a Pulse', 'Stubbs the Zombie in Rebel Without a Pulse', 3, 2, '2021-03-16', 7.2, 0.0, 'Steam AppID: 7800; Developer: Aspyr; Publisher: Aspyr; Price: ¥ 76.00; Original genres: Action; Free: False'),
(2000007810, 'Top Spin 2', 'Top Spin 2', 3, 2, '2007-05-18', 0.0, 0.0, 'Steam AppID: 7810; Developer: Aspyr Studios; Publisher: ; Price: Free; Original genres: Sports; Free: False'),
(2000007830, 'Men of War™', 'Men of War™', 3, 2, '2009-05-06', 8.0, 0.0, 'Steam AppID: 7830; Developer: Best Way, Digitalmindsoft; Publisher: Fulqrum Publishing; Price: ¥ 3.30; Original genres: Strategy; Free: False'),
(2000007840, 'Death Track®: Resurrection', 'Death Track®: Resurrection', 3, 2, '2009-05-06', 5.3, 0.0, 'Steam AppID: 7840; Developer: Sky Fallen; Publisher: Fulqrum Publishing; Price: ¥ 15.00; Original genres: Racing; Free: False'),
(2000007860, 'NecroVision', 'NecroVision', 3, 2, '2009-05-20', 6.3, 0.0, 'Steam AppID: 7860; Developer: The Farm 51; Publisher: Fulqrum Publishing; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000007880, '1701 A.D.: Sunken Dragon', '1701 A.D.: Sunken Dragon', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 7880; Developer: Sunflowers; Publisher: ; Price: Free; Original genres: Strategy, Simulation; Free: False'),
(2000007890, 'Men of War™ Demo', 'Men of War™ Demo', 3, 2, '2009-05-08', 8.0, 0.0, 'Steam AppID: 7890; Developer: Best Way; Publisher: Fulqrum Publishing; Price: Free; Original genres: Strategy; Free: True'),
(2000007900, 'The Movies', 'The Movies', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 7900; Developer: Lionhead Studios; Publisher: ; Price: Free; Original genres: Simulation; Free: False'),
(2000007910, 'The Movies: Stunts and Effects', 'The Movies: Stunts and Effects', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 7910; Developer: Lionhead Studios; Publisher: ; Price: Free; Original genres: Simulation; Free: False'),
(2000007940, 'Call of Duty® 4: Modern Warfare® (2007)', 'Call of Duty® 4: Modern Warfare® (2007)', 3, 2, '2007-11-12', 9.2, 0.0, 'Steam AppID: 7940; Developer: Infinity Ward; Publisher: Activision; Price: ¥ 59.00; Original genres: Action; Free: False'),
(2000007980, 'Soldier of Fortune®: Payback', 'Soldier of Fortune®: Payback', 3, 2, '2008-05-16', 4.5, 0.0, 'Steam AppID: 7980; Developer: Cauldron; Publisher: Activision; Price: Free; Original genres: Action; Free: False'),
(2000007990, 'Monster Jam®', 'Monster Jam®', 3, 2, '2008-05-16', 0.0, 0.0, 'Steam AppID: 7990; Developer: Torus Games; Publisher: Activision; Price: Free; Original genres: Racing, Sports; Free: False'),
(2000008000, 'Tomb Raider: Anniversary', 'Tomb Raider: Anniversary', 3, 2, '2007-06-05', 8.3, 0.0, 'Steam AppID: 8000; Developer: Crystal Dynamics; Publisher: Crystal Dynamics; Price: ¥ 44.00; Original genres: Action, Adventure; Free: False'),
(2000008010, 'Ancient Wars: Sparta', 'Ancient Wars: Sparta', 3, 2, '2007-05-25', 0.0, 0.0, 'Steam AppID: 8010; Developer: World Forge; Publisher: ; Price: Free; Original genres: Strategy; Free: False'),
(2000008030, 'Tomb Raider: Anniversary Demo', 'Tomb Raider: Anniversary Demo', 3, 2, '2007-05-29', 8.3, 0.0, 'Steam AppID: 8030; Developer: Crystal Dynamics; Publisher: ; Price: Free; Original genres: Action, Adventure; Free: True'),
(2000008080, 'Kane and Lynch: Dead Men™', 'Kane and Lynch: Dead Men™', 3, 2, '2007-12-13', 6.7, 0.0, 'Steam AppID: 8080; Developer: IO Interactive; Publisher: Square Enix; Price: Free; Original genres: Action; Free: False'),
(2000008090, 'Conflict: Denied Ops Demo', 'Conflict: Denied Ops Demo', 3, 2, '2008-01-25', 5.8, 0.0, 'Steam AppID: 8090; Developer: Pivotal Games; Publisher: ; Price: Free; Original genres: Action; Free: True'),
(2000008100, 'Conflict: Denied Ops', 'Conflict: Denied Ops', 3, 2, '2008-02-08', 5.8, 0.0, 'Steam AppID: 8100; Developer: Pivotal Games; Publisher: Square Enix; Price: ¥ 3.75; Original genres: Action; Free: False'),
(2000008140, 'Tomb Raider: Underworld', 'Tomb Raider: Underworld', 3, 2, '2008-11-21', 8.0, 0.0, 'Steam AppID: 8140; Developer: Crystal Dynamics; Publisher: Crystal Dynamics; Price: ¥ 44.00; Original genres: Action, Adventure; Free: False'),
(2000008150, 'Tomb Raider: Underworld Demo', 'Tomb Raider: Underworld Demo', 3, 2, '2008-10-31', 8.0, 0.0, 'Steam AppID: 8150; Developer: Crystal Dynamics; Publisher: Square Enix; Price: Free; Original genres: Action; Free: True'),
(2000008170, 'Battlestations Pacific', 'Battlestations Pacific', 3, 2, '2009-05-12', 7.4, 0.0, 'Steam AppID: 8170; Developer: Eidos Studio Hungary; Publisher: Square Enix; Price: Free; Original genres: Action, Strategy; Free: False'),
(2000008180, 'Battlestations Pacific Demo', 'Battlestations Pacific Demo', 3, 2, '2009-05-01', 7.4, 0.0, 'Steam AppID: 8180; Developer: Eidos Studio Hungary; Publisher: Square Enix; Price: Free; Original genres: Action; Free: True'),
(2000008190, 'Just Cause 2', 'Just Cause 2', 3, 2, '2010-03-23', 8.4, 0.0, 'Steam AppID: 8190; Developer: Avalanche Studios; Publisher: Square Enix; Price: ¥ 48.00; Original genres: Action, Adventure; Free: False'),
(2000008200, 'Sam & Max 101: Culture Shock', 'Sam & Max 101: Culture Shock', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 8200; Developer: Telltale Games; Publisher: Skunkape Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2000008210, 'Sam & Max 102: Situation: Comedy', 'Sam & Max 102: Situation: Comedy', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 8210; Developer: Telltale Games; Publisher: Skunkape Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2000008220, 'Sam & Max 103: The Mole, the Mob and the Meatball', 'Sam & Max 103: The Mole, the Mob and the Meatball', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 8220; Developer: Telltale Games; Publisher: Skunkape Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2000008230, 'Sam & Max 104: Abe Lincoln Must Die!', 'Sam & Max 104: Abe Lincoln Must Die!', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 8230; Developer: Telltale Games; Publisher: Telltale Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2000008240, 'Sam & Max 105: Reality 2.0', 'Sam & Max 105: Reality 2.0', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 8240; Developer: Telltale Games; Publisher: Skunkape Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2000008250, 'Sam & Max 106: Bright Side of the Moon', 'Sam & Max 106: Bright Side of the Moon', 3, 2, '2007-06-15', 0.0, 0.0, 'Steam AppID: 8250; Developer: Telltale Games; Publisher: Skunkape Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2000008260, 'Sam & Max 201: Ice Station Santa', 'Sam & Max 201: Ice Station Santa', 3, 2, '2008-05-16', 8.2, 0.0, 'Steam AppID: 8260; Developer: Telltale Games; Publisher: Skunkape Games; Price: Free; Original genres: Adventure; Free: False'),
(2000008270, 'Sam & Max 202: Moai Better Blues', 'Sam & Max 202: Moai Better Blues', 3, 2, '2008-05-16', 8.0, 0.0, 'Steam AppID: 8270; Developer: Telltale Games; Publisher: Skunkape Games; Price: Free; Original genres: Adventure; Free: False'),
(2000009900, 'Star Trek Online', 'Star Trek Online', 3, 2, '2012-01-31', 6.6, 0.0, 'Steam AppID: 9900; Developer: Cryptic Studios; Publisher: Arc Games; Price: Free; Original genres: Massively Multiplayer, RPG, Free To Play; Free: True'),
(2000009940, 'Blade Kitten', 'Blade Kitten', 3, 2, '2014-05-22', 5.2, 0.0, 'Steam AppID: 9940; Developer: Krome Studios; Publisher: Krome Studios; Price: ¥ 22.00; Original genres: Action, Adventure; Free: False'),
(2000009950, 'Blade Kitten Demo', 'Blade Kitten Demo', 3, 2, '2010-09-22', 5.2, 0.0, 'Steam AppID: 9950; Developer: Krome Studios; Publisher: ; Price: Free; Original genres: Action, Adventure; Free: True'),
(2000009960, 'Haunted House™ (2010)', 'Haunted House™ (2010)', 3, 2, '2010-09-28', 0.0, 0.0, 'Steam AppID: 9960; Developer: ImagineEngline; Publisher: Atari; Price: ¥ 25.00; Original genres: Adventure; Free: False'),
(2000009970, 'Star Raiders', 'Star Raiders', 3, 2, '2011-05-11', 0.0, 0.0, 'Steam AppID: 9970; Developer: Incinerator Studios; Publisher: Atari; Price: ¥ 7.20; Original genres: Action; Free: False'),
(2000009980, 'The UnderGarden', 'The UnderGarden', 3, 2, '2010-11-10', 6.7, 0.0, 'Steam AppID: 9980; Developer: Artech Studios; Publisher: Atari; Price: ¥ 5.60; Original genres: Casual; Free: False'),
(2000578080, 'PUBG: BATTLEGROUNDS', 'PUBG: BATTLEGROUNDS', 3, 2, '2017-12-21', 0.0, 0.0, 'Steam AppID: 578080; Developer: PUBG Corporation; Publisher: KRAFTON, Inc.; Price: Free; Original genres: Action, Adventure, Massively Multiplayer, Free To Play; Free: True'),
(2000271590, 'Grand Theft Auto V Legacy', 'Grand Theft Auto V Legacy', 3, 2, '2015-04-13', 9.6, 0.0, 'Steam AppID: 271590; Developer: Rockstar North; Publisher: Rockstar Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2000252490, 'Rust', 'Rust', 3, 2, '2018-02-08', 6.9, 0.0, 'Steam AppID: 252490; Developer: Facepunch Studios; Publisher: Facepunch Studios; Price: $39.99; Original genres: Action, Adventure, Indie, Massively Multiplayer, RPG; Free: False'),
(2000105600, 'Terraria', 'Terraria', 3, 2, '2011-05-16', 8.3, 0.0, 'Steam AppID: 105600; Developer: Re-Logic; Publisher: Re-Logic; Price: ₹ 480; Original genres: Action, Adventure, Indie, RPG; Free: False'),
(2000381210, 'Dead by Daylight', 'Dead by Daylight', 3, 2, '2016-06-14', 0.0, 0.0, 'Steam AppID: 381210; Developer: Behaviour Interactive Inc.; Publisher: Behaviour Interactive Inc.; Price: ¥ 93.75; Original genres: Action; Free: False'),
(2000322330, 'Don''t Starve Together', 'Don''t Starve Together', 3, 2, '2016-04-21', 8.3, 0.0, 'Steam AppID: 322330; Developer: Klei Entertainment; Publisher: Klei Entertainment; Price: S$14.50; Original genres: Action, Adventure, Indie, RPG, Simulation, Strategy; Free: False'),
(2000292030, 'The Witcher 3: Wild Hunt', 'The Witcher 3: Wild Hunt', 3, 2, '2015-05-18', 9.3, 0.0, 'Steam AppID: 292030; Developer: CD PROJEKT RED; Publisher: CD PROJEKT RED; Price: CHF 27.99; Original genres: RPG; Free: False'),
(2000413150, 'Stardew Valley', 'Stardew Valley', 3, 2, '2016-02-26', 8.9, 0.0, 'Steam AppID: 413150; Developer: ConcernedApe; Publisher: ConcernedApe; Price: CDN$ 16.99; Original genres: Indie, RPG, Simulation; Free: False'),
(2000359550, 'Tom Clancy''s Rainbow Six Siege', 'Tom Clancy''s Rainbow Six Siege', 3, 2, '2015-12-01', 0.0, 0.0, 'Steam AppID: 359550; Developer: Ubisoft Montreal; Publisher: Ubisoft; Price: Free; Original genres: Action, Free To Play; Free: True'),
(2000739630, 'Phasmophobia', 'Phasmophobia', 3, 2, '2020-09-18', 0.0, 0.0, 'Steam AppID: 739630; Developer: Kinetic Games; Publisher: Kinetic Games; Price: S$12.95; Original genres: Action, Indie, Early Access; Free: False'),
(2001085660, 'Destiny 2', 'Destiny 2', 3, 2, '2019-10-01', 8.3, 0.0, 'Steam AppID: 1085660; Developer: Bungie; Publisher: Bungie; Price: Free; Original genres: Action, Adventure, Free To Play; Free: True'),
(2001091500, 'Cyberpunk 2077', 'Cyberpunk 2077', 3, 2, '2020-12-09', 8.6, 0.0, 'Steam AppID: 1091500; Developer: CD PROJEKT RED; Publisher: CD PROJEKT RED; Price: ¥ 298.00; Original genres: RPG; Free: False'),
(2001229490, 'ULTRAKILL', 'ULTRAKILL', 3, 2, '2020-09-03', 0.0, 0.0, 'Steam AppID: 1229490; Developer: Arsi "Hakita" Patala; Publisher: New Blood Interactive; Price: ¥ 92.00; Original genres: Action, Indie, Early Access; Free: False'),
(2001174180, 'Red Dead Redemption 2', 'Red Dead Redemption 2', 3, 2, '2019-12-05', 9.3, 0.0, 'Steam AppID: 1174180; Developer: Rockstar Games; Publisher: Rockstar Games; Price: 14,99€; Original genres: Action, Adventure; Free: False'),
(2001326470, 'Sons Of The Forest', 'Sons Of The Forest', 3, 2, '2024-02-22', 0.0, 0.0, 'Steam AppID: 1326470; Developer: Endnight Games Ltd; Publisher: Newnight; Price: ¥ 108.00; Original genres: Action, Adventure, Indie, Simulation; Free: False'),
(2001284210, 'Guild Wars 2®', 'Guild Wars 2®', 3, 2, '2022-08-23', 9.0, 0.0, 'Steam AppID: 1284210; Developer: ArenaNet®; Publisher: ArenaNet®, NCSOFT; Price: Free; Original genres: Adventure, Massively Multiplayer, RPG, Free To Play; Free: True'),
(2001172470, 'Apex Legends™', 'Apex Legends™', 3, 2, '2020-11-04', 8.8, 0.0, 'Steam AppID: 1172470; Developer: Respawn; Publisher: Electronic Arts; Price: Free; Original genres: Action, Adventure, Free To Play; Free: True'),
(2001293830, 'Forza Horizon 4', 'Forza Horizon 4', 3, 2, '2021-03-09', 0.0, 0.0, 'Steam AppID: 1293830; Developer: Playground Games; Publisher: Xbox Game Studios; Price: Free; Original genres: Racing; Free: False'),
(2001113000, 'Persona 4 Golden', 'Persona 4 Golden', 3, 2, '2020-06-13', 8.7, 0.0, 'Steam AppID: 1113000; Developer: ATLUS; Publisher: SEGA; Price: $19.99; Original genres: RPG; Free: False'),
(2001332010, 'Stray', 'Stray', 3, 2, '2022-07-19', 8.2, 0.0, 'Steam AppID: 1332010; Developer: BlueTwelve Studio; Publisher: Annapurna Interactive; Price: CHF 26.99; Original genres: Adventure, Indie; Free: False'),
(2001222670, 'The Sims™ 4', 'The Sims™ 4', 3, 2, '2020-06-18', 0.0, 0.0, 'Steam AppID: 1222670; Developer: Maxis; Publisher: Electronic Arts; Price: Free; Original genres: Adventure, Casual, Simulation, Free To Play; Free: True'),
(2001328670, 'Mass Effect™ Legendary Edition', 'Mass Effect™ Legendary Edition', 3, 2, '2021-05-14', 8.6, 0.0, 'Steam AppID: 1328670; Developer: BioWare; Publisher: Electronic Arts; Price: CHF 69.90; Original genres: Action, RPG; Free: False'),
(2001233570, 'Mirror''s Edge™ Catalyst', 'Mirror''s Edge™ Catalyst', 3, 2, '2020-06-04', 7.4, 0.0, 'Steam AppID: 1233570; Developer: DICE; Publisher: Electronic Arts; Price: CHF 19.90; Original genres: Action, Adventure; Free: False'),
(2001250410, 'Microsoft Flight Simulator (2020) 40th Anniversary Edition', 'Microsoft Flight Simulator (2020) 40th Anniversary Edition', 3, 2, '2020-08-17', 9.1, 0.0, 'Steam AppID: 1250410; Developer: Asobo Studio; Publisher: Xbox Game Studios; Price: ¥ 298.00; Original genres: Simulation; Free: False'),
(2001117090, 'Purple Place - Classic Games', 'Purple Place - Classic Games', 3, 2, '2023-10-20', 0.0, 0.0, 'Steam AppID: 1117090; Developer: Sam Cohle; Publisher: Sam Cohle; Price: ¥ 7.15; Original genres: Casual, Indie, Simulation; Free: False'),
(2001167630, 'Teardown', 'Teardown', 3, 2, '2022-04-21', 8.0, 0.0, 'Steam AppID: 1167630; Developer: Tuxedo Labs; Publisher: Tuxedo Labs; Price: ¥ 119.00; Original genres: Action, Indie, Simulation, Strategy; Free: False'),
(2001145360, 'Hades', 'Hades', 3, 2, '2020-09-17', 9.3, 0.0, 'Steam AppID: 1145360; Developer: Supergiant Games; Publisher: Supergiant Games; Price: ¥ 92.00; Original genres: Action, Indie, RPG; Free: False'),
(2001245620, 'ELDEN RING', 'ELDEN RING', 3, 2, '2022-02-24', 9.4, 0.0, 'Steam AppID: 1245620; Developer: FromSoftware, Inc.; Publisher: FromSoftware, Inc., Bandai Namco Entertainment; Price: $59.99; Original genres: Action, RPG; Free: False'),
(2001447430, '小黑盒加速器', '小黑盒加速器', 3, 2, '2021-05-24', 0.0, 0.0, 'Steam AppID: 1447430; Developer: Qing Feng Beijing Technology; Publisher: Qing Feng Beijing Technology; Price: Free; Original genres: Software Training, Web Publishing, Game Development; Free: True'),
(2001426210, 'It Takes Two', 'It Takes Two', 3, 2, '2021-03-25', 8.9, 0.0, 'Steam AppID: 1426210; Developer: Hazelight Studios; Publisher: Electronic Arts; Price: 39,99€; Original genres: Action, Adventure; Free: False');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2001404850, 'Luck be a Landlord', 'Luck be a Landlord', 3, 2, '2023-01-06', 0.0, 0.0, 'Steam AppID: 1404850; Developer: TrampolineTales; Publisher: TrampolineTales; Price: ¥ 42.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2001252330, 'DEATHLOOP', 'DEATHLOOP', 3, 2, '2021-09-13', 8.7, 0.0, 'Steam AppID: 1252330; Developer: Arkane Studios; Publisher: Bethesda Softworks; Price: 59,99€; Original genres: Action; Free: False'),
(2001268000, 'Ragdoll Laser Battle', 'Ragdoll Laser Battle', 3, 2, '2020-08-27', 0.0, 0.0, 'Steam AppID: 1268000; Developer: KodiiGames; Publisher: KodiiGames; Price: ¥ 15.00; Original genres: Casual; Free: False'),
(2001384160, 'GUILTY GEAR -STRIVE-', 'GUILTY GEAR -STRIVE-', 3, 2, '2021-06-11', 8.5, 0.0, 'Steam AppID: 1384160; Developer: Arc System Works; Publisher: Arc System Works; Price: ¥ 218.00; Original genres: Action; Free: False'),
(2001602440, 'Pasta Master', 'Pasta Master', 3, 2, '2021-07-15', 0.0, 0.0, 'Steam AppID: 1602440; Developer: Ethan Goodchild; Publisher: Ethan Goodchild; Price: ¥ 15.00; Original genres: Indie; Free: False'),
(2001462040, 'FINAL FANTASY VII REMAKE INTERGRADE', 'FINAL FANTASY VII REMAKE INTERGRADE', 3, 2, '2022-06-17', 0.0, 0.0, 'Steam AppID: 1462040; Developer: Square Enix; Publisher: Square Enix; Price: CDN$ 53.49; Original genres: Action, Adventure, RPG; Free: False'),
(2001346480, 'Floor Chess', 'Floor Chess', 3, 2, '2023-04-18', 0.0, 0.0, 'Steam AppID: 1346480; Developer: Random Theory Games; Publisher: Random Theory Games; Price: ¥ 36.00; Original genres: Sports, Strategy; Free: False'),
(2001291340, 'Townscaper', 'Townscaper', 3, 2, '2021-08-26', 0.0, 0.0, 'Steam AppID: 1291340; Developer: Oskar Stålberg; Publisher: Raw Fury; Price: ¥ 26.00; Original genres: Casual, Indie, Simulation; Free: False'),
(2001261310, 'Super Jigsaw Puzzle: Generations - First Anniversary', 'Super Jigsaw Puzzle: Generations - First Anniversary', 3, 2, '2020-04-03', 0.0, 0.0, 'Steam AppID: 1261310; Developer: Flat Cat Games; Publisher: Flat Cat Games; Price: ¥ 11.00; Original genres: Casual, Free To Play, Indie, Strategy; Free: False'),
(2001217060, 'Gunfire Reborn', 'Gunfire Reborn', 3, 2, '2021-11-17', 0.0, 0.0, 'Steam AppID: 1217060; Developer: Gunfire Reborn Studio; Publisher: Duoyi Games; Price: ¥ 68.00; Original genres: Action, Adventure, Indie, RPG; Free: False'),
(2001687950, 'Persona 5 Royal', 'Persona 5 Royal', 3, 2, '2022-10-20', 9.5, 0.0, 'Steam AppID: 1687950; Developer: ATLUS; Publisher: SEGA; Price: $59.99; Original genres: RPG; Free: False'),
(2001659040, 'HITMAN World of Assassination', 'HITMAN World of Assassination', 3, 2, '2022-01-20', 8.7, 0.0, 'Steam AppID: 1659040; Developer: IO Interactive A/S; Publisher: IO Interactive A/S; Price: ¥ 21.60; Original genres: Action, Adventure; Free: False'),
(2001599660, 'Sackboy™: A Big Adventure', 'Sackboy™: A Big Adventure', 3, 2, '2022-10-27', 0.0, 0.0, 'Steam AppID: 1599660; Developer: Sumo Digital; Publisher: PlayStation Publishing LLC; Price: 59,99€; Original genres: Adventure; Free: False'),
(2001505500, 'Fluffy Gore', 'Fluffy Gore', 3, 2, '2021-05-28', 0.0, 0.0, 'Steam AppID: 1505500; Developer: Darkenauts Studio; Publisher: Darkenauts Studio; Price: ¥ 11.00; Original genres: Action, Indie, RPG; Free: False'),
(2001483190, 'Memory Lost', 'Memory Lost', 3, 2, '2025-03-06', 0.0, 0.0, 'Steam AppID: 1483190; Developer: Magic Hazard; Publisher: ESDigital Games; Price: ¥ 76.00; Original genres: Action, Adventure, Indie; Free: False'),
(2001386870, 'Wraith: The Oblivion - Afterlife', 'Wraith: The Oblivion - Afterlife', 3, 2, '2021-05-25', 7.6, 0.0, 'Steam AppID: 1386870; Developer: Fast Travel Games; Publisher: Fast Travel Games; Price: ¥ 42.00; Original genres: Adventure; Free: False'),
(2001324410, 'Car Parking Simulator VR', 'Car Parking Simulator VR', 3, 2, '2022-01-07', 0.0, 0.0, 'Steam AppID: 1324410; Developer: Sloppy Studios; Publisher: Sloppy Studios; Price: ¥ 50.00; Original genres: Indie, Racing, Simulation; Free: False'),
(2001291610, 'Space Trains', 'Space Trains', 3, 2, '2020-05-23', 0.0, 0.0, 'Steam AppID: 1291610; Developer: Noisy Owl; Publisher: Noisy Owl; Price: ¥ 50.00; Original genres: Indie, Strategy; Free: False'),
(2001719660, 'My Cute Succubus', 'My Cute Succubus', 3, 2, '2021-10-22', 0.0, 0.0, 'Steam AppID: 1719660; Developer: CUTE ANIME GIRLS; Publisher: Tranquility games; Price: ¥ 5.25; Original genres: Adventure, Casual, Indie; Free: False'),
(2001665460, 'eFootball™', 'eFootball™', 3, 2, '2021-09-29', 0.0, 0.0, 'Steam AppID: 1665460; Developer: KONAMI; Publisher: KONAMI; Price: Free; Original genres: Simulation, Sports, Free To Play; Free: True'),
(2001517290, 'Battlefield™ 2042', 'Battlefield™ 2042', 3, 2, '2021-11-19', 0.0, 0.0, 'Steam AppID: 1517290; Developer: DICE; Publisher: Electronic Arts; Price: 59,99€; Original genres: Action, Adventure, Casual; Free: False'),
(2001469750, '3x3 the immersive fiction chapter one : Math awakening', '3x3 the immersive fiction chapter one : Math awakening', 3, 2, '2020-12-15', 0.0, 0.0, 'Steam AppID: 1469750; Developer: 3x3.zero; Publisher: 3x3.zero, Treecircle Media; Price: ¥ 22.00; Original genres: Adventure, Casual, Indie, Early Access; Free: False'),
(2001424210, 'Guardians of Greyrock - Free Wallpaper Pack', 'Guardians of Greyrock - Free Wallpaper Pack', 3, 2, '2021-04-02', 0.0, 0.0, 'Steam AppID: 1424210; Developer: MythicWare; Publisher: Dark Illusions Entertainment LLC; Price: Free; Original genres: Adventure, Casual, Indie, Strategy; Free: True'),
(2001384520, 'WOODS Part I', 'WOODS Part I', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1384520; Developer: BadJulie; Publisher: BadJulie; Price: Free; Original genres: Adventure, Casual, Indie; Free: False'),
(2001307550, 'Craftopia', 'Craftopia', 3, 2, '2020-09-04', 0.0, 0.0, 'Steam AppID: 1307550; Developer: Pocketpair; Publisher: Pocketpair; Price: ¥ 92.00; Original genres: Action, Adventure, Indie, RPG, Early Access; Free: False'),
(2001761390, 'Hatsune Miku: Project DIVA Mega Mix+', 'Hatsune Miku: Project DIVA Mega Mix+', 3, 2, '2022-05-26', 0.0, 0.0, 'Steam AppID: 1761390; Developer: SEGA; Publisher: SEGA; Price: ¥ 198.00; Original genres: Action; Free: False'),
(2001708110, 'Misericorde: Volume One', 'Misericorde: Volume One', 3, 2, '2023-03-23', 0.0, 0.0, 'Steam AppID: 1708110; Developer: XEECEE; Publisher: XEECEE; Price: ¥ 35.00; Original genres: Adventure, Casual, Indie; Free: False'),
(2001680140, 'Tiger Tank 59 Ⅰ Battleship MP051', 'Tiger Tank 59 Ⅰ Battleship MP051', 3, 2, '2021-07-01', 0.0, 0.0, 'Steam AppID: 1680140; Developer: TigerQiuQiu; Publisher: TigerQiuQiu; Price: ¥ 15.00; Original genres: Action, Casual, Indie; Free: False'),
(2001527590, 'Fantasy Grounds - Deadlands: the Weird West Companion', 'Fantasy Grounds - Deadlands: the Weird West Companion', 3, 2, '2021-01-27', 0.0, 0.0, 'Steam AppID: 1527590; Developer: SmiteWorks USA, LLC; Publisher: ; Price: ¥ 70.00; Original genres: Indie, RPG, Strategy; Free: False'),
(2001477590, 'EZ2ON REBOOT : R', 'EZ2ON REBOOT : R', 3, 2, '2022-04-14', 0.0, 0.0, 'Steam AppID: 1477590; Developer: Neonovice Co., Ltd., SQUARE PIXELS; Publisher: Neonovice Co., Ltd.; Price: ¥ 138.00; Original genres: Action, Casual, Sports; Free: False'),
(2001385470, 'The Outcast Lovers Soundtrack', 'The Outcast Lovers Soundtrack', 3, 2, '2020-08-04', 0.0, 0.0, 'Steam AppID: 1385470; Developer: Richard Campbell; Publisher: Far Few Giants; Price: Free; Original genres: ; Free: False'),
(2001344620, 'PROP AND SEEK® - 2ND SLOT KEY', 'PROP AND SEEK® - 2ND SLOT KEY', 3, 2, '2020-06-10', 0.0, 0.0, 'Steam AppID: 1344620; Developer: Vidibidi Games®; Publisher: ; Price: Free; Original genres: Action, Casual, Massively Multiplayer, Strategy; Free: False'),
(2001817070, 'Marvel’s Spider-Man Remastered', 'Marvel’s Spider-Man Remastered', 3, 2, '2022-08-12', 0.0, 0.0, 'Steam AppID: 1817070; Developer: Insomniac Games, Nixxes Software; Publisher: PlayStation Publishing LLC; Price: 59,99€; Original genres: Action, Adventure, Casual; Free: False'),
(2001750000, 'Sweet Match 3', 'Sweet Match 3', 3, 2, '2021-09-23', 0.0, 0.0, 'Steam AppID: 1750000; Developer: hellydev; Publisher: hellydev; Price: ¥ 32.00; Original genres: Casual, Indie; Free: False'),
(2001693980, 'Dead Space', 'Dead Space', 3, 2, '2023-01-27', 8.7, 0.0, 'Steam AppID: 1693980; Developer: Motive; Publisher: Electronic Arts; Price: ¥ 248.00; Original genres: Action, Adventure; Free: False'),
(2001625720, 'The Dream Libra had', 'The Dream Libra had', 3, 2, '2021-05-26', 0.0, 0.0, 'Steam AppID: 1625720; Developer: Laineus; Publisher: Laineus; Price: Free; Original genres: Adventure, Free To Play, Indie, RPG; Free: True'),
(2001432880, '4Line', '4Line', 3, 2, '2020-12-30', 0.0, 0.0, 'Steam AppID: 1432880; Developer: y₀ studios; Publisher: y₀ studios; Price: ¥ 15.00; Original genres: Action, Strategy; Free: False'),
(2001346040, 'Die for Valhalla! Soundtrack', 'Die for Valhalla! Soundtrack', 3, 2, '2020-06-25', 0.0, 0.0, 'Steam AppID: 1346040; Developer: Monster Couch; Publisher: Monster Couch; Price: ¥ 33.00; Original genres: Action, Indie, RPG; Free: False'),
(2001850570, 'DEATH STRANDING DIRECTOR''S CUT', 'DEATH STRANDING DIRECTOR''S CUT', 3, 2, '2022-03-30', 8.5, 0.0, 'Steam AppID: 1850570; Developer: KOJIMA PRODUCTIONS; Publisher: 505 Games; Price: ¥ 198.00; Original genres: Action, Adventure; Free: False'),
(2001784570, 'Trainz Railroad Simulator 2022', 'Trainz Railroad Simulator 2022', 3, 2, '2022-05-30', 0.0, 0.0, 'Steam AppID: 1784570; Developer: N3V Games; Publisher: N3V Games; Price: ¥ 136.00; Original genres: Simulation; Free: False'),
(2001722820, 'I''m Not Jelly', 'I''m Not Jelly', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1722820; Developer: 1 Simple Game; Publisher: 1 Simple Game; Price: Free; Original genres: Action, Indie; Free: False'),
(2001638380, 'FINAL FANTASY IV: OST & Wallpaper', 'FINAL FANTASY IV: OST & Wallpaper', 3, 2, '2021-09-08', 0.0, 0.0, 'Steam AppID: 1638380; Developer: Square Enix; Publisher: Square Enix; Price: Free; Original genres: RPG; Free: False'),
(2001566460, 'Freyr''s Love', 'Freyr''s Love', 3, 2, '2021-04-09', 0.0, 0.0, 'Steam AppID: 1566460; Developer: Quince Games; Publisher: Quince Studios; Price: ¥ 6.00; Original genres: Action, Adventure, Indie, Early Access; Free: False'),
(2001442840, 'DIG - Deep In Galaxies', 'DIG - Deep In Galaxies', 3, 2, '2023-03-08', 0.0, 0.0, 'Steam AppID: 1442840; Developer: Molton Studio; Publisher: Molton Studio; Price: ¥ 42.00; Original genres: Action, Adventure, Indie; Free: False'),
(2001400280, 'Trainz 2019 DLC - New York Central 10a 2-8-2', 'Trainz 2019 DLC - New York Central 10a 2-8-2', 3, 2, '2020-09-02', 0.0, 0.0, 'Steam AppID: 1400280; Developer: N3V Games; Publisher: N3V Games; Price: ¥ 58.00; Original genres: Simulation; Free: False'),
(2001341270, 'Die drei Freunde von der Reitschule', 'Die drei Freunde von der Reitschule', 3, 2, '2020-07-31', 0.0, 0.0, 'Steam AppID: 1341270; Developer: Caipirinha Games GmbH; Publisher: ; Price: ¥ 15.00; Original genres: Adventure, Casual, Racing, Simulation, Sports; Free: False'),
(2001835240, 'Spiritfall', 'Spiritfall', 3, 2, '2024-02-28', 0.0, 0.0, 'Steam AppID: 1835240; Developer: Gentle Giant; Publisher: Gentle Giant; Price: ¥ 72.00; Original genres: Action, Indie; Free: False'),
(2001764590, 'Inno World Demo', 'Inno World Demo', 3, 2, '2021-09-20', 0.0, 0.0, 'Steam AppID: 1764590; Developer: Technologies&Simulators; Publisher: Technologies&Simulators; Price: Free; Original genres: ; Free: True'),
(2001677360, 'satryn deluxe', 'satryn deluxe', 3, 2, '2021-10-14', 0.0, 0.0, 'Steam AppID: 1677360; Developer: maybell🌻; Publisher: maybell🌻; Price: ¥ 28.00; Original genres: Action, Indie; Free: False'),
(2001594560, 'Chrome Switcher', 'Chrome Switcher', 3, 2, '2021-06-11', 0.0, 0.0, 'Steam AppID: 1594560; Developer: PixelSteel Studios; Publisher: PixelSteel Studios; Price: ¥ 22.00; Original genres: Indie; Free: False'),
(2001508700, 'Yeminj Soundtrack', 'Yeminj Soundtrack', 3, 2, '2021-01-06', 0.0, 0.0, 'Steam AppID: 1508700; Developer: T_T Games; Publisher: T_T Games; Price: ¥ 18.00; Original genres: ; Free: False'),
(2001451940, 'NEEDY STREAMER OVERLOAD', 'NEEDY STREAMER OVERLOAD', 3, 2, '2022-01-21', 0.0, 0.0, 'Steam AppID: 1451940; Developer: WSS playground, xemono; Publisher: WSS playground, Alliance Arts; Price: ¥ 1,680; Original genres: Adventure, Indie; Free: False'),
(2001406070, 'Gripper Demo', 'Gripper Demo', 3, 2, '2020-10-07', 0.0, 0.0, 'Steam AppID: 1406070; Developer: Heart Core; Publisher: Heart Core; Price: Free; Original genres: ; Free: True'),
(2001353840, 'TIGER GAME ASSETS ROGUELIKE INDOOR PACK VOL.04', 'TIGER GAME ASSETS ROGUELIKE INDOOR PACK VOL.04', 3, 2, '2020-06-18', 0.0, 0.0, 'Steam AppID: 1353840; Developer: TigerQiuQiu; Publisher: TigerQiuQiu; Price: ¥ 15.00; Original genres: Animation & Modeling, Design & Illustration, Education, Photo Editing, Software Training, Video Production, Web Publishing, Game Development; Free: False'),
(2001324710, 'Twin Stick Heroes', 'Twin Stick Heroes', 3, 2, '2021-02-25', 0.0, 0.0, 'Steam AppID: 1324710; Developer: Franklin Burnett, Ronald Burnett; Publisher: Franklin Burnett; Price: ¥ 50.00; Original genres: Action, Casual, Indie; Free: False'),
(2001932050, 'Very Important Potato', 'Very Important Potato', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1932050; Developer: Anommymousse; Publisher: Anommymousse Games Limited; Price: Free; Original genres: Strategy; Free: False'),
(2001799260, 'There is No Stairs', 'There is No Stairs', 3, 2, '2021-12-05', 0.0, 0.0, 'Steam AppID: 1799260; Developer: HYPER GATE; Publisher: HYPER GATE; Price: ¥ 11.00; Original genres: Casual; Free: False'),
(2001702250, 'Dragon Saddle Melee Playtest', 'Dragon Saddle Melee Playtest', 3, 2, '2021-11-04', 0.0, 0.0, 'Steam AppID: 1702250; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2001621320, 'Eggcelerate! to the Tropics', 'Eggcelerate! to the Tropics', 3, 2, '2023-03-30', 0.0, 0.0, 'Steam AppID: 1621320; Developer: Tim Beaudet, Tyre Bytes LLC; Publisher: Tyre Bytes LLC; Price: ¥ 31.20; Original genres: Racing, Simulation, Sports; Free: False'),
(2001465740, 'Wicked Rails VR', 'Wicked Rails VR', 3, 2, '2020-12-10', 0.0, 0.0, 'Steam AppID: 1465740; Developer: Went2Play LLC; Publisher: Went2Play LLC; Price: ¥ 22.00; Original genres: Action, Adventure, Indie; Free: False'),
(2001417170, 'Don''t Miss The King', 'Don''t Miss The King', 3, 2, '2020-10-09', 0.0, 0.0, 'Steam AppID: 1417170; Developer: Casus Belli Game and Animation Studios; Publisher: Casus Belli Game and Animation Studios; Price: ¥ 11.00; Original genres: Strategy; Free: False'),
(2001334030, 'SHOOTING CHICKEN BRUTAL SUCKERS Soundtrack', 'SHOOTING CHICKEN BRUTAL SUCKERS Soundtrack', 3, 2, '2020-07-11', 0.0, 0.0, 'Steam AppID: 1334030; Developer: KoheiGallery; Publisher: KoheiGallery; Price: ¥ 160.00; Original genres: Action, Casual, Indie; Free: False'),
(2001966720, 'Lethal Company', 'Lethal Company', 3, 2, '2023-10-23', 0.0, 0.0, 'Steam AppID: 1966720; Developer: Zeekerss; Publisher: Zeekerss; Price: ¥ 42.00; Original genres: Action, Adventure, Indie, Early Access; Free: False'),
(2001893370, 'GHOSTWARE: Arena of the Dead', 'GHOSTWARE: Arena of the Dead', 3, 2, '2024-06-10', 0.0, 0.0, 'Steam AppID: 1893370; Developer: Daev Team; Publisher: Mothership Loudspeakerz; Price: ¥ 72.00; Original genres: Action, Adventure, Indie; Free: False'),
(2001829500, 'QuizPoker: Mix of Quiz and Poker', 'QuizPoker: Mix of Quiz and Poker', 3, 2, '2021-12-08', 0.0, 0.0, 'Steam AppID: 1829500; Developer: Siwalu; Publisher: Siwalu; Price: ¥ 26.00; Original genres: Casual; Free: False'),
(2001737030, 'The Enchanted Cave 2', 'The Enchanted Cave 2', 3, 2, '2015-06-03', 0.0, 0.0, 'Steam AppID: 1737030; Developer: dustinaux; Publisher: dustinaux; Price: ¥ 36.00; Original genres: Indie, RPG; Free: False'),
(2001651790, 'Peripeteia Demo', 'Peripeteia Demo', 3, 2, '2021-06-16', 0.0, 0.0, 'Steam AppID: 1651790; Developer: Ninth Exodus; Publisher: ; Price: Free; Original genres: ; Free: True'),
(2001477460, 'Angels Pact: Reversal World', 'Angels Pact: Reversal World', 3, 2, '2023-06-20', 0.0, 0.0, 'Steam AppID: 1477460; Developer: Game Hollywood Games; Publisher: Game Hollywood Games; Price: Free; Original genres: Action, Adventure, RPG, Free To Play; Free: True'),
(2001428290, 'Anime - Match The Memory', 'Anime - Match The Memory', 3, 2, '2020-10-06', 0.0, 0.0, 'Steam AppID: 1428290; Developer: Boogygames Studios; Publisher: Boogygames Studios; Price: ¥ 11.00; Original genres: Adventure, Casual, Indie, Simulation, Strategy; Free: False'),
(2001376970, 'Firestone Idle RPG - Golem, The Elemental of the Deep', 'Firestone Idle RPG - Golem, The Elemental of the Deep', 3, 2, '2020-07-31', 0.0, 0.0, 'Steam AppID: 1376970; Developer: Holyday Studios; Publisher: ; Price: Free; Original genres: Adventure, Free To Play, Indie, RPG; Free: False'),
(2001342060, 'The Dead End', 'The Dead End', 3, 2, '2022-05-13', 0.0, 0.0, 'Steam AppID: 1342060; Developer: P.+; Publisher: Kagura Games; Price: ¥ 49.00; Original genres: Action, Adventure, RPG; Free: False'),
(2001853410, 'The Shape of Things', 'The Shape of Things', 3, 2, '2023-05-26', 0.0, 0.0, 'Steam AppID: 1853410; Developer: Hyper Three Studio; Publisher: Maple Whispering Limited; Price: ¥ 28.00; Original genres: Casual, Indie; Free: False'),
(2001679060, 'Paper Nomad', 'Paper Nomad', 3, 2, '2022-06-04', 0.0, 0.0, 'Steam AppID: 1679060; Developer: Paper Crown Studio; Publisher: Paper Crown Studio; Price: Free; Original genres: Adventure, Indie, RPG, Simulation, Strategy, Free To Play, Early Access; Free: True'),
(2001493750, 'Evil Dead: The Game', 'Evil Dead: The Game', 3, 2, '2023-04-26', 0.0, 0.0, 'Steam AppID: 1493750; Developer: Saber Interactive; Publisher: Saber Interactive, Boss Team Games, LLC; Price: Free; Original genres: Action; Free: False'),
(2001439570, 'Fantasy Grounds - Pathfinder RPG - Chronicles: Classic Treasures Revisited', 'Fantasy Grounds - Pathfinder RPG - Chronicles: Classic Treasures Revisited', 3, 2, '2021-07-20', 0.0, 0.0, 'Steam AppID: 1439570; Developer: SmiteWorks USA, LLC; Publisher: ; Price: ¥ 70.00; Original genres: Indie, RPG, Strategy; Free: False'),
(2001389150, 'Hyper Treasure - The Legend of Macaron Demo', 'Hyper Treasure - The Legend of Macaron Demo', 3, 2, '2020-08-10', 0.0, 0.0, 'Steam AppID: 1389150; Developer: Rusimitu; Publisher: Rusimitu; Price: Free; Original genres: ; Free: True'),
(2001354080, 'The Horrors at Castle Wülhein', 'The Horrors at Castle Wülhein', 3, 2, '2020-07-13', 0.0, 0.0, 'Steam AppID: 1354080; Developer: Alex Ryan; Publisher: Alex Ryan; Price: Free; Original genres: Adventure, Casual, Indie; Free: False'),
(2001707990, 'Skydance''s BEHEMOTH', 'Skydance''s BEHEMOTH', 3, 2, '2024-12-05', 0.0, 0.0, 'Steam AppID: 1707990; Developer: Skydance Interactive; Publisher: Skydance Games; Price: ¥ 136.00; Original genres: Action, Adventure; Free: False'),
(2001621140, 'Clawfish', 'Clawfish', 3, 2, '2021-06-11', 0.0, 0.0, 'Steam AppID: 1621140; Developer: David Czarnowski; Publisher: davidczar; Price: ¥ 15.00; Original genres: Adventure, Casual, Indie; Free: False'),
(2001452110, 'Dominium Mundi', 'Dominium Mundi', 3, 2, '2020-11-10', 0.0, 0.0, 'Steam AppID: 1452110; Developer: Dusan Petrovic; Publisher: Dusan Petrovic; Price: ¥ 39.00; Original genres: Strategy; Free: False');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2001402620, 'Röki - Deluxe Edition Upgrade', 'Röki - Deluxe Edition Upgrade', 3, 2, '2020-10-08', 0.0, 0.0, 'Steam AppID: 1402620; Developer: Polygon Treehouse; Publisher: United Label; Price: ¥ 20.00; Original genres: Adventure, Indie; Free: False'),
(2001368160, 'Heart Of Muriet', 'Heart Of Muriet', 3, 2, '2026-01-01', 0.0, 0.0, 'Steam AppID: 1368160; Developer: Matthias Schindler; Publisher: Matthias Schindler; Price: Free; Original genres: Action, Indie, RPG, Simulation, Strategy; Free: False'),
(2002072850, 'YTGV Demo (progress transfers to full game)', 'YTGV Demo (progress transfers to full game)', 3, 2, '2023-01-31', 7.8, 0.0, 'Steam AppID: 2072850; Developer: Panik Arcade; Publisher: Those Awesome Guys; Price: Free; Original genres: ; Free: True'),
(2001985660, 'Spectral Showdown', 'Spectral Showdown', 3, 2, '2022-08-15', 0.0, 0.0, 'Steam AppID: 1985660; Developer: Tinkering Studios, Matthew Bullock; Publisher: Tinkering Studios; Price: Free; Original genres: Action, Free To Play, Indie; Free: True'),
(2001900730, '失落的王座TCG Playtest', '失落的王座TCG Playtest', 3, 2, '2022-02-14', 0.0, 0.0, 'Steam AppID: 1900730; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2001821250, 'DIM-EGION Demo', 'DIM-EGION Demo', 3, 2, '2021-11-17', 0.0, 0.0, 'Steam AppID: 1821250; Developer: aa9bb; Publisher: Akasha Apostles; Price: Free; Original genres: ; Free: True'),
(2001641120, 'Critter Crops', 'Critter Crops', 3, 2, '2024-07-22', 0.0, 0.0, 'Steam AppID: 1641120; Developer: Skyreach Studio; Publisher: Skyreach Studio; Price: ¥ 70.00; Original genres: Adventure, Casual, Indie, RPG, Simulation; Free: False'),
(2001418010, 'Black Chapter', 'Black Chapter', 3, 2, '2020-10-24', 0.0, 0.0, 'Steam AppID: 1418010; Developer: Spire Studio; Publisher: Spire Studio; Price: ¥ 37.00; Original genres: Adventure, Indie, RPG; Free: False'),
(2001379900, 'Shikokushi ~food and sightseeing and beauties~', 'Shikokushi ~food and sightseeing and beauties~', 3, 2, '2020-08-21', 0.0, 0.0, 'Steam AppID: 1379900; Developer: Flying Panjandrum / ふらいんぐパンジャンドラム; Publisher: OTAKU Plan; Price: ¥ 27.00; Original genres: RPG, Strategy; Free: False'),
(2001929740, 'Pixel Petkeeper Playtest', 'Pixel Petkeeper Playtest', 3, 2, '2022-08-19', 0.0, 0.0, 'Steam AppID: 1929740; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2001847160, 'Johnny Boy: Red Moon''s Kiss', 'Johnny Boy: Red Moon''s Kiss', 3, 2, '2022-01-31', 0.0, 0.0, 'Steam AppID: 1847160; Developer: Solocub Entertainment; Publisher: Solocub Entertainment; Price: ¥ 57.00; Original genres: Adventure; Free: False'),
(2001756810, 'Ninja Express', 'Ninja Express', 3, 2, '2021-09-30', 0.0, 0.0, 'Steam AppID: 1756810; Developer: Beast Of World; Publisher: Beast Of World; Price: ¥ 11.00; Original genres: Action, Casual, Indie; Free: False'),
(2001671820, 'HOT WHEELS™ - AcceleRacers Power Rage™', 'HOT WHEELS™ - AcceleRacers Power Rage™', 3, 2, '2022-02-17', 0.0, 0.0, 'Steam AppID: 1671820; Developer: Milestone S.r.l.; Publisher: Milestone S.r.l.; Price: ¥ 3.00; Original genres: Racing; Free: False'),
(2001581480, 'HUMANITY', 'HUMANITY', 3, 2, '2023-05-15', 8.4, 0.0, 'Steam AppID: 1581480; Developer: tha ltd., Enhance; Publisher: Enhance; Price: ¥ 108.00; Original genres: Action, Casual, Indie; Free: False'),
(2001497750, 'The Tower Of TigerQiuQiu The Wind', 'The Tower Of TigerQiuQiu The Wind', 3, 2, '2020-12-10', 0.0, 0.0, 'Steam AppID: 1497750; Developer: TigerQiuQiu; Publisher: TigerQiuQiu; Price: ¥ 15.00; Original genres: Action, Casual, Indie; Free: False'),
(2002052990, 'My Lovely Empress', 'My Lovely Empress', 3, 2, '2024-08-20', 0.0, 0.0, 'Steam AppID: 2052990; Developer: GameChanger Studio, Neon Doctrine; Publisher: Neon Doctrine; Price: ¥ 68.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2001964830, 'Backrooms: Perpetual', 'Backrooms: Perpetual', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1964830; Developer: Sapient; Publisher: Sapient; Price: Free; Original genres: Action, Adventure, Casual, Indie; Free: False'),
(2001879030, 'Return the Backrooms', 'Return the Backrooms', 3, 2, '2022-11-10', 0.0, 0.0, 'Steam AppID: 1879030; Developer: Skmaestro; Publisher: Skmaestro; Price: ¥ 18.00; Original genres: Adventure, Indie, Early Access; Free: False'),
(2001693640, 'Spice Sacrifice', 'Spice Sacrifice', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1693640; Developer: resnijars; Publisher: resnijars; Price: Free; Original genres: Adventure, Indie, RPG; Free: False'),
(2001602050, 'Wild Jigsaw VR', 'Wild Jigsaw VR', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1602050; Developer: Pixel Trapps; Publisher: Pixel Trapps; Price: Free; Original genres: Casual, Indie; Free: False'),
(2001403040, 'Physics Sandbox VR', 'Physics Sandbox VR', 3, 2, '2020-12-09', 0.0, 0.0, 'Steam AppID: 1403040; Developer: Kodii Games; Publisher: Kodii Games; Price: ¥ 18.00; Original genres: Casual; Free: False'),
(2002214620, 'WiZmans World Re;Try', 'WiZmans World Re;Try', 3, 2, '2026-02-18', 0.0, 0.0, 'Steam AppID: 2214620; Developer: CITY CONNECTION; Publisher: CITY CONNECTION, GRAVITY; Price: ¥ 92.00; Original genres: RPG; Free: False'),
(2002002010, 'My Academy''s Special Place', 'My Academy''s Special Place', 3, 2, '2023-12-15', 0.0, 0.0, 'Steam AppID: 2002010; Developer: feng, Sekai Project; Publisher: Sekai Project; Price: ¥ 58.00; Original genres: Casual; Free: False'),
(2001916690, 'Mindfulness Simulator - ASMR Meditation Game', 'Mindfulness Simulator - ASMR Meditation Game', 3, 2, '2022-06-21', 0.0, 0.0, 'Steam AppID: 1916690; Developer: ASMR Game Labs; Publisher: Enlightment Institute; Price: ¥ 28.00; Original genres: Adventure, Casual, Simulation; Free: False'),
(2001722250, 'CHAOS AQUAD Demo', 'CHAOS AQUAD Demo', 3, 2, '2022-02-20', 0.0, 0.0, 'Steam AppID: 1722250; Developer: 螺母游戏; Publisher: 螺母游戏; Price: Free; Original genres: ; Free: True'),
(2001631170, 'Objective H.A.S.T.E. - Survival Horror Escape', 'Objective H.A.S.T.E. - Survival Horror Escape', 3, 2, '2022-03-03', 0.0, 0.0, 'Steam AppID: 1631170; Developer: Sparking Games, Fkjaha; Publisher: Sparking Games; Price: ¥ 4.94; Original genres: Indie; Free: False'),
(2001467580, 'GENIUS AT WORK!', 'GENIUS AT WORK!', 3, 2, '2020-12-01', 0.0, 0.0, 'Steam AppID: 1467580; Developer: Lucas Fernandez; Publisher: Lucas Fernandez; Price: ¥ 15.00; Original genres: Indie, Simulation; Free: False'),
(2001418090, 'Cafe Deux Femmes', 'Cafe Deux Femmes', 3, 2, '2020-09-24', 0.0, 0.0, 'Steam AppID: 1418090; Developer: Double Peach Productions; Publisher: Little Black Book Entertainment; Price: ¥ 22.00; Original genres: Casual, Indie, Simulation; Free: False'),
(2002263320, 'Emblem of Valor - Demo', 'Emblem of Valor - Demo', 3, 2, '2023-03-06', 0.0, 0.0, 'Steam AppID: 2263320; Developer: Far Star Studio; Publisher: Far Star Studio; Price: Free; Original genres: ; Free: True'),
(2002143960, 'Fantasy Grounds - Pathfinder RPG - GameMastery Flip-Mat - Classic Keep', 'Fantasy Grounds - Pathfinder RPG - GameMastery Flip-Mat - Classic Keep', 3, 2, '2022-09-20', 0.0, 0.0, 'Steam AppID: 2143960; Developer: SmiteWorks USA, LLC; Publisher: ; Price: ¥ 50.00; Original genres: Indie, RPG, Strategy; Free: False'),
(2001951870, 'Fantasy Grounds - Pathfinder RPG - Map Pack - Marsh Trails', 'Fantasy Grounds - Pathfinder RPG - Map Pack - Marsh Trails', 3, 2, '2022-04-05', 0.0, 0.0, 'Steam AppID: 1951870; Developer: SmiteWorks USA, LLC; Publisher: ; Price: ¥ 50.00; Original genres: Indie, RPG, Strategy; Free: False'),
(2001848870, 'Hologram', 'Hologram', 3, 2, '2022-11-28', 0.0, 0.0, 'Steam AppID: 1848870; Developer: Enlighteneer; Publisher: Enlighteneer; Price: ¥ 76.00; Original genres: Action, Adventure; Free: False'),
(2001757350, 'ILL', 'ILL', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1757350; Developer: Team Clout inc.; Publisher: Team Clout inc.; Price: Free; Original genres: Action, Adventure; Free: False'),
(2001666310, 'Parasomnia Verum', 'Parasomnia Verum', 3, 2, '2021-06-29', 0.0, 0.0, 'Steam AppID: 1666310; Developer: Vidas Salavejus; Publisher: Vidas Salavejus; Price: ¥ 20.65; Original genres: Indie; Free: False'),
(2002183440, 'OceanCraft Demo', 'OceanCraft Demo', 3, 2, '2022-10-17', 0.0, 0.0, 'Steam AppID: 2183440; Developer: FlodLab UG (haftungsbeschränkt); Publisher: FlodLab UG (haftungsbeschränkt); Price: Free; Original genres: ; Free: True'),
(2002079430, 'Garden of Seif: Curse of Gravehollow Peaks', 'Garden of Seif: Curse of Gravehollow Peaks', 3, 2, '2023-12-13', 0.0, 0.0, 'Steam AppID: 2079430; Developer: Foxdrift Studios; Publisher: Foxdrift Studios; Price: ¥ 15.00; Original genres: Casual, Indie; Free: False'),
(2001869460, 'The BuildSphere ~ Rise of the Anomalbots', 'The BuildSphere ~ Rise of the Anomalbots', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1869460; Developer: Incurable Games; Publisher: Incurable Games; Price: Free; Original genres: Adventure, Indie; Free: False'),
(2001771380, 'The Hidden Room', 'The Hidden Room', 3, 2, '2021-10-14', 0.0, 0.0, 'Steam AppID: 1771380; Developer: Mario Amato, Emanuele Avallone; Publisher: Emanuele Avallone; Price: Free; Original genres: Adventure, Indie, Free To Play; Free: True'),
(2001678810, 'Glorious', 'Glorious', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 1678810; Developer: Rainfall Games, Bluemane; Publisher: Rainfall Games, Bluemane; Price: Free; Original genres: Action, Indie, Strategy; Free: False'),
(2001584260, 'Dark Sheep Soundtrack', 'Dark Sheep Soundtrack', 3, 2, '2021-04-23', 0.0, 0.0, 'Steam AppID: 1584260; Developer: Daisy Games; Publisher: Martin Games; Price: ¥ 6.00; Original genres: ; Free: False'),
(2001447460, 'Dungeon Of Dragon Knight - Ambient Music', 'Dungeon Of Dragon Knight - Ambient Music', 3, 2, '2020-10-25', 0.0, 0.0, 'Steam AppID: 1447460; Developer: HexGameStudio; Publisher: HexGameStudio; Price: ¥ 6.00; Original genres: Adventure, Indie, RPG, Strategy; Free: False'),
(2002352740, 'The Mountaineers', 'The Mountaineers', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2352740; Developer: Imaginative Ones AB; Publisher: Imaginative Ones AB; Price: Free; Original genres: Sports; Free: False'),
(2002227130, 'Caves of Lore', 'Caves of Lore', 3, 2, '2023-01-21', 0.0, 0.0, 'Steam AppID: 2227130; Developer: by Mike Robins; Publisher: by Mike Robins; Price: ¥ 42.00; Original genres: Indie, RPG, Strategy; Free: False'),
(2001642620, 'COLLECTION of SaGa FINAL FANTASY LEGEND', 'COLLECTION of SaGa FINAL FANTASY LEGEND', 3, 2, '2021-10-21', 0.0, 0.0, 'Steam AppID: 1642620; Developer: Square Enix, Racjin; Publisher: Square Enix; Price: CDN$ 26.99; Original genres: RPG; Free: False'),
(2002199000, 'IMPOSSIBALL', 'IMPOSSIBALL', 3, 2, '2022-11-11', 0.0, 0.0, 'Steam AppID: 2199000; Developer: Artic Wolf Games; Publisher: Artic Wolf Games; Price: ¥ 11.00; Original genres: Adventure, Indie; Free: False'),
(2002093000, 'Homeseek', 'Homeseek', 3, 2, '2023-07-20', 0.0, 0.0, 'Steam AppID: 2093000; Developer: Traptics; Publisher: iterco; Price: ¥ 88.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2000212680, 'FTL: Faster Than Light', 'FTL: Faster Than Light', 3, 2, '2012-09-14', 8.4, 0.0, 'Steam AppID: 212680; Developer: Subset Games; Publisher: Subset Games; Price: 9,99€; Original genres: Indie, Simulation, Strategy; Free: False'),
(2000218620, 'PAYDAY 2', 'PAYDAY 2', 3, 2, '2013-08-13', 7.9, 0.0, 'Steam AppID: 218620; Developer: OVERKILL - a Starbreeze Studio.; Publisher: Starbreeze Entertainment; Price: A$ 7.25; Original genres: Action, RPG; Free: False'),
(2000219740, 'Don''t Starve', 'Don''t Starve', 3, 2, '2013-04-23', 7.9, 0.0, 'Steam AppID: 219740; Developer: Klei Entertainment; Publisher: Klei Entertainment; Price: 8,19€; Original genres: Adventure, Indie, Simulation; Free: False'),
(2000220160, 'Trials Evolution: Gold Edition', 'Trials Evolution: Gold Edition', 3, 2, '2013-03-21', 8.5, 0.0, 'Steam AppID: 220160; Developer: Redlynx Ltd, Ubisoft  Shanghaï; Publisher: Ubisoft; Price: ¥ 98.00; Original genres: Action, Racing; Free: False'),
(2000221380, 'Age of Empires II (Retired)', 'Age of Empires II (Retired)', 3, 2, '2013-04-09', 6.8, 0.0, 'Steam AppID: 221380; Developer: Skybox Labs, Hidden Path Entertainment, Ensemble Studios, Forgotten Empires; Publisher: Xbox Game Studios; Price: ¥ 68.00; Original genres: Strategy; Free: False'),
(2000222640, 'Aarklash: Legacy', 'Aarklash: Legacy', 3, 2, '2013-09-12', 7.2, 0.0, 'Steam AppID: 222640; Developer: Cyanide Studio; Publisher: Nacon; Price: ¥ 54.00; Original genres: Adventure, Strategy; Free: False'),
(2000223730, 'Fly''N', 'Fly''N', 3, 2, '2012-11-09', 8.0, 0.0, 'Steam AppID: 223730; Developer: Ankama Games; Publisher: Ankama Games; Price: ¥ 65.00; Original genres: Action, Adventure, Indie; Free: False'),
(2000225260, 'Brutal Legend', 'Brutal Legend', 3, 2, '2013-02-26', 8.0, 0.0, 'Steam AppID: 225260; Developer: Double Fine Productions; Publisher: Double Fine Productions, Xbox Game Studios; Price: 14,99€; Original genres: Action, Adventure, Strategy; Free: False'),
(2000226860, 'Galactic Civilizations III', 'Galactic Civilizations III', 3, 2, '2015-05-14', 8.1, 0.0, 'Steam AppID: 226860; Developer: Stardock Entertainment; Publisher: Stardock Entertainment; Price: ¥ 109.00; Original genres: Strategy; Free: False'),
(2000228280, 'Baldur''s Gate: Enhanced Edition', 'Baldur''s Gate: Enhanced Edition', 3, 2, '2013-01-16', 7.8, 0.0, 'Steam AppID: 228280; Developer: Beamdog; Publisher: Beamdog; Price: ¥ 76.00; Original genres: Adventure, RPG; Free: False'),
(2000229580, 'Dream', 'Dream', 3, 2, '2015-07-31', 5.9, 0.0, 'Steam AppID: 229580; Developer: HyperSloth; Publisher: HyperSloth; Price: ¥ 34.00; Original genres: Adventure, Indie; Free: False'),
(2000231430, 'Company of Heroes 2', 'Company of Heroes 2', 3, 2, '2013-06-25', 8.0, 0.0, 'Steam AppID: 231430; Developer: Relic Entertainment, Feral Interactive (Mac), Feral Interactive (Linux); Publisher: Relic Entertainment, Feral Interactive (Mac), Feral Interactive (Linux); Price: R$ 57,99; Original genres: Strategy; Free: False'),
(2000233270, 'Far Cry 3 - Blood Dragon', 'Far Cry 3 - Blood Dragon', 3, 2, '2013-05-01', 8.1, 0.0, 'Steam AppID: 233270; Developer: Ubisoft Montreal; Publisher: Ubisoft; Price: ¥ 75.00; Original genres: Action, Adventure; Free: False'),
(2000236870, 'HITMAN™', 'HITMAN™', 3, 2, '2016-03-11', 0.0, 0.0, 'Steam AppID: 236870; Developer: IO Interactive A/S, Feral Interactive (Linux), Feral Interactive (Mac); Publisher: IO Interactive A/S, Feral Interactive (Linux), Feral Interactive (Mac); Price: Free; Original genres: Action; Free: False'),
(2000242530, 'The Chaos Engine', 'The Chaos Engine', 3, 2, '2013-08-29', 4.0, 0.0, 'Steam AppID: 242530; Developer: Abstraction Games, The Bitmap Brothers; Publisher: Rebellion; Price: ¥ 42.00; Original genres: Action; Free: False'),
(2000244450, 'Men of War: Assault Squad 2', 'Men of War: Assault Squad 2', 3, 2, '2014-05-15', 6.8, 0.0, 'Steam AppID: 244450; Developer: Digitalmindsoft; Publisher: Fulqrum Publishing; Price: ¥ 21.60; Original genres: Action, Simulation, Strategy; Free: False'),
(2000246420, 'Kingdom Rush  - Tower Defense', 'Kingdom Rush  - Tower Defense', 3, 2, '2014-01-06', 0.0, 0.0, 'Steam AppID: 246420; Developer: Ironhide Game Studio; Publisher: Ironhide Game Studio; Price: ¥ 37.00; Original genres: Strategy; Free: False'),
(2000250420, '8BitMMO', '8BitMMO', 3, 2, '2015-01-26', 0.0, 0.0, 'Steam AppID: 250420; Developer: Archive Entertainment; Publisher: Archive Entertainment; Price: Free; Original genres: Action, Adventure, Free To Play, Indie, Massively Multiplayer, RPG; Free: True'),
(2000252390, 'DwarfCorp', 'DwarfCorp', 3, 2, '2019-02-01', 0.0, 0.0, 'Steam AppID: 252390; Developer: Completely Fair Games LLC; Publisher: Completely Fair Games LLC; Price: ¥ 15.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2000254200, 'FortressCraft Evolved!', 'FortressCraft Evolved!', 3, 2, '2015-11-09', 0.0, 0.0, 'Steam AppID: 254200; Developer: ProjectorGames; Publisher: Digital Tribe; Price: ¥ 42.00; Original genres: Adventure, Casual, Indie, RPG, Simulation, Strategy; Free: False'),
(2000258280, 'Steam Music Beta', 'Steam Music Beta', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 258280; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2000260330, 'Flockers™', 'Flockers™', 3, 2, '2014-09-19', 6.6, 0.0, 'Steam AppID: 260330; Developer: Team17 Digital Ltd; Publisher: Team17 Digital Ltd; Price: ¥ 46.00; Original genres: Action, Indie, Strategy; Free: False'),
(2000262410, 'World of Guns: Gun Disassembly', 'World of Guns: Gun Disassembly', 3, 2, '2014-05-21', 0.0, 0.0, 'Steam AppID: 262410; Developer: Noble Empire Corp.; Publisher: Noble Empire Corp.; Price: Free; Original genres: Action, Casual, Indie, Simulation, Strategy, Free To Play; Free: True'),
(2000264460, 'A-Men', 'A-Men', 3, 2, '2014-01-24', 0.0, 0.0, 'Steam AppID: 264460; Developer: Bloober Team SA; Publisher: Bloober Team SA; Price: ¥ 36.00; Original genres: Action, Adventure, Indie; Free: False'),
(2000268650, 'From the Depths', 'From the Depths', 3, 2, '2020-11-06', 0.0, 0.0, 'Steam AppID: 268650; Developer: Brilliant Skies Ltd.; Publisher: Brilliant Skies Ltd.; Price: ¥ 92.00; Original genres: Action, Adventure, Indie, Simulation, Strategy; Free: False'),
(2000270790, 'Etherlords II', 'Etherlords II', 3, 2, '2014-02-13', 7.8, 0.0, 'Steam AppID: 270790; Developer: Nival; Publisher: Nival; Price: ¥ 21.00; Original genres: Adventure, Indie, RPG, Strategy; Free: False'),
(2000272920, 'Rail Adventures', 'Rail Adventures', 3, 2, '2019-06-21', 0.0, 0.0, 'Steam AppID: 272920; Developer: exosyphen studios; Publisher: exosyphen studios; Price: ¥ 26.00; Original genres: Action, Indie, Racing, Early Access; Free: False'),
(2000275080, 'Post Master', 'Post Master', 3, 2, '2014-03-07', 0.0, 0.0, 'Steam AppID: 275080; Developer: Excalibur; Publisher: Excalibur Publishing; Price: ¥ 21.00; Original genres: Casual, Indie, Simulation; Free: False'),
(2000279460, 'IHF Handball Challenge 14', 'IHF Handball Challenge 14', 3, 2, '2014-03-28', 0.0, 0.0, 'Steam AppID: 279460; Developer: Neutron Games GmbH; Publisher: Nacon, Plug In Digital; Price: ¥ 50.00; Original genres: Sports; Free: False'),
(2000286140, 'Eidolon', 'Eidolon', 3, 2, '2014-08-01', 6.4, 0.0, 'Steam AppID: 286140; Developer: Kevin Maxon, Michael Bell, Zoe Vartanian, Adam Murgittroyd, Meagan Malone, Jeffrey Klinicke, Shadie Hijazi, Jacob Leach, Aron Miller, Isa Hutchinson; Publisher: Ice Water Games; Price: ¥ 48.00; Original genres: Adventure, Indie; Free: False'),
(2000297720, 'Corpse of Discovery', 'Corpse of Discovery', 3, 2, '2015-08-25', 4.9, 0.0, 'Steam AppID: 297720; Developer: Phosphor Games; Publisher: Phosphor Games; Price: ¥ 11.00; Original genres: Adventure, Indie; Free: False'),
(2000304950, 'Castaway Paradise - live among the animals', 'Castaway Paradise - live among the animals', 3, 2, '2015-05-19', 0.0, 0.0, 'Steam AppID: 304950; Developer: Stolen Couch Games; Publisher: Stolen Couch Games; Price: ¥ 48.00; Original genres: Adventure, Casual, Indie, RPG, Simulation; Free: False'),
(2000309870, 'Call of Duty®: Ghosts - Blunt Force Character Pack', 'Call of Duty®: Ghosts - Blunt Force Character Pack', 3, 2, '2014-07-31', 0.0, 0.0, 'Steam AppID: 309870; Developer: Infinity Ward; Publisher: Activision; Price: ¥ 15.00; Original genres: Action; Free: False'),
(2000312360, 'To End All Wars', 'To End All Wars', 3, 2, '2014-08-29', 7.1, 0.0, 'Steam AppID: 312360; Developer: Ageod; Publisher: Slitherine Ltd.; Price: ¥ 136.00; Original genres: Simulation, Strategy; Free: False');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2000319980, 'MAGIX Music Maker 2015', 'MAGIX Music Maker 2015', 3, 2, '2014-09-08', 0.0, 0.0, 'Steam AppID: 319980; Developer: MAGIX Software GmbH; Publisher: MAGIX Software GmbH; Price: Free; Original genres: ; Free: False'),
(2000325160, 'Bik - A Space Adventure', 'Bik - A Space Adventure', 3, 2, '2014-10-14', 0.0, 0.0, 'Steam AppID: 325160; Developer: Zotnip; Publisher: Zotnip; Price: $4.99; Original genres: Adventure, Indie; Free: False'),
(2000330420, 'The Interactive Adventures of Dog Mendonça & Pizzaboy®', 'The Interactive Adventures of Dog Mendonça & Pizzaboy®', 3, 2, '2016-03-03', 0.0, 0.0, 'Steam AppID: 330420; Developer: OKAM Studio; Publisher: Ravenscourt; Price: ¥ 5.54; Original genres: Adventure; Free: False'),
(2000349460, 'Lord of the Dark Castle', 'Lord of the Dark Castle', 3, 2, '2015-08-13', 0.0, 0.0, 'Steam AppID: 349460; Developer: Craze Creative Studios; Publisher: Conglomerate 5; Price: ¥ 22.00; Original genres: Action, Adventure, Casual, Indie, RPG, Strategy; Free: False'),
(2000355080, 'Crazy Steam Bros 2', 'Crazy Steam Bros 2', 3, 2, '2015-04-02', 0.0, 0.0, 'Steam AppID: 355080; Developer: Ars Creativa; Publisher: Ars Creativa; Price: Free; Original genres: Action, Casual, Indie; Free: True'),
(2000357920, 'Final Strike', 'Final Strike', 3, 2, '2016-06-23', 0.0, 0.0, 'Steam AppID: 357920; Developer: Ghost Machine; Publisher: Ghost Machine; Price: ¥ 36.00; Original genres: Action, Indie, Simulation, Early Access; Free: False'),
(2000363660, 'Island Flight Simulator', 'Island Flight Simulator', 3, 2, '2015-04-17', 0.0, 0.0, 'Steam AppID: 363660; Developer: Caipirinha Games; Publisher: Libredia; Price: 6,99€; Original genres: Simulation; Free: False'),
(2000378360, 'Ymir', 'Ymir', 3, 2, '2019-03-16', 0.0, 0.0, 'Steam AppID: 378360; Developer: Thibaud Michaud; Publisher: Thibaud Michaud; Price: ¥ 103.00; Original genres: Indie, Simulation, Strategy, Early Access; Free: False'),
(2000384380, 'Blues and Bullets - Episode 2', 'Blues and Bullets - Episode 2', 3, 2, '2016-05-11', 0.0, 0.0, 'Steam AppID: 384380; Developer: A Crowd of Monsters; Publisher: A Crowd of Monsters; Price: ¥ 21.00; Original genres: Adventure; Free: False'),
(2000390480, 'Starlight Drifter - Wallpapers & BG Selector', 'Starlight Drifter - Wallpapers & BG Selector', 3, 2, '2016-05-18', 0.0, 0.0, 'Steam AppID: 390480; Developer: Dharker Studios; Publisher: Dharker Studios; Price: ¥ 15.00; Original genres: Adventure, Casual, Indie; Free: False'),
(2000393560, 'Borderless Gaming - Donation #1', 'Borderless Gaming - Donation #1', 3, 2, '2015-08-07', 0.0, 0.0, 'Steam AppID: 393560; Developer: AndrewMD5, Codeusa; Publisher: ; Price: ¥ 42.00; Original genres: Utilities; Free: False'),
(2000396660, 'Tahira: Echoes of the Astral Empire', 'Tahira: Echoes of the Astral Empire', 3, 2, '2016-08-31', 6.6, 0.0, 'Steam AppID: 396660; Developer: Whale Hammer Games; Publisher: Whale Hammer Games; Price: ¥ 50.00; Original genres: Adventure, Indie, RPG, Strategy; Free: False'),
(2000399780, 'Expand', 'Expand', 3, 2, '2015-09-30', 0.0, 0.0, 'Steam AppID: 399780; Developer: Chris Johnson, Chris Larkin; Publisher: Chris Johnson, Chris Larkin; Price: ¥ 26.00; Original genres: Adventure, Indie; Free: False'),
(2000406080, 'Ant War: Domination', 'Ant War: Domination', 3, 2, '2015-10-02', 0.0, 0.0, 'Steam AppID: 406080; Developer: Anarchy Enterprises; Publisher: Anarchy Enterprises; Price: ¥ 22.00; Original genres: Casual, Indie, Simulation, Strategy; Free: False'),
(2000412460, 'Villagers', 'Villagers', 3, 2, '2016-03-25', 0.0, 0.0, 'Steam AppID: 412460; Developer: bumblebee.; Publisher: Avanquest Software Publishing Ltd; Price: ¥ 50.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2000415680, 'Europa Universalis IV: Sabaton Soundtrack', 'Europa Universalis IV: Sabaton Soundtrack', 3, 2, '2015-12-01', 0.0, 0.0, 'Steam AppID: 415680; Developer: Sabaton; Publisher: Paradox Interactive; Price: ¥ 16.00; Original genres: Simulation, Strategy; Free: False'),
(2000422180, 'DROD: King Dugan''s Dungeon', 'DROD: King Dugan''s Dungeon', 3, 2, '2016-10-25', 0.0, 0.0, 'Steam AppID: 422180; Developer: Caravel Games; Publisher: Caravel Games; Price: ¥ 26.00; Original genres: Adventure, Indie, Strategy; Free: False'),
(2000425460, 'Tokyo Twilight Ghost Hunters Daybreak: Special Gigs', 'Tokyo Twilight Ghost Hunters Daybreak: Special Gigs', 3, 2, '2017-03-17', 0.0, 0.0, 'Steam AppID: 425460; Developer: Arc System Works, TOYBOX Inc.; Publisher: PQube; Price: ¥ 10.50; Original genres: Adventure, RPG, Strategy; Free: False'),
(2000428760, 'Hatch and Slay', 'Hatch and Slay', 3, 2, '2015-12-22', 0.0, 0.0, 'Steam AppID: 428760; Developer: Myrolit Studios; Publisher: Myrolit Studios; Price: Free; Original genres: Action, Casual, Indie; Free: False'),
(2000435420, 'Operation: Matriarchy', 'Operation: Matriarchy', 3, 2, '2016-01-29', 0.0, 0.0, 'Steam AppID: 435420; Developer: Madia Entertainment; Publisher: ESDigital Games; Price: ¥ 26.00; Original genres: Action; Free: False'),
(2000438780, 'Terrarium Land', 'Terrarium Land', 3, 2, '2016-03-29', 0.0, 0.0, 'Steam AppID: 438780; Developer: Layer games; Publisher: Layer games; Price: ¥ 37.00; Original genres: Action, Adventure, Indie; Free: False'),
(2000448980, 'The Divergent Series: Allegiant VR', 'The Divergent Series: Allegiant VR', 3, 2, '2016-03-17', 0.0, 0.0, 'Steam AppID: 448980; Developer: Wevr Inc, Big Red Button Entertainment; Publisher: Summit Entertainment LLC; Price: Free; Original genres: Adventure, Casual, Free To Play; Free: True'),
(2000452420, 'Koihime Enbu', 'Koihime Enbu', 3, 2, '2016-05-19', 6.8, 0.0, 'Steam AppID: 452420; Developer: UNKNOWN GAMES, M2 Co.,LTD; Publisher: KOMODO; Price: ¥ 22.00; Original genres: Action; Free: False'),
(2000459360, 'WildStar: Adventure Pack', 'WildStar: Adventure Pack', 3, 2, '2016-06-09', 8.2, 0.0, 'Steam AppID: 459360; Developer: Carbine Studios; Publisher: NCSOFT; Price: Free; Original genres: Free To Play, Massively Multiplayer, RPG; Free: False'),
(2000462860, 'Crawlers and Brawlers', 'Crawlers and Brawlers', 3, 2, '2016-08-22', 0.0, 0.0, 'Steam AppID: 462860; Developer: Ugly Beard Games, LLC; Publisher: Ugly Beard Games, LLC; Price: ¥ 32.00; Original genres: Action, Indie, RPG; Free: False'),
(2000466380, 'FIVE: Guardians of David Comics', 'FIVE: Guardians of David Comics', 3, 2, '2016-05-12', 0.0, 0.0, 'Steam AppID: 466380; Developer: Kingdom Games; Publisher: Kingdom Games; Price: Free; Original genres: Action, Adventure, RPG; Free: True'),
(2000469920, 'hackmud', 'hackmud', 3, 2, '2016-09-22', 0.0, 0.0, 'Steam AppID: 469920; Developer: ComCODE; Publisher: ComCODE; Price: ¥ 72.00; Original genres: Indie, Massively Multiplayer, RPG, Simulation; Free: False'),
(2000473480, 'Miko Mole', 'Miko Mole', 3, 2, '2016-05-25', 0.0, 0.0, 'Steam AppID: 473480; Developer: EnsenaSoft; Publisher: EnsenaSoft; Price: ¥ 21.00; Original genres: Action, Adventure, Casual, Indie; Free: False'),
(2000491580, 'Mahjong Destiny', 'Mahjong Destiny', 3, 2, '2016-06-17', 0.0, 0.0, 'Steam AppID: 491580; Developer: EnsenaSoft; Publisher: EnsenaSoft; Price: ¥ 11.00; Original genres: Casual; Free: False'),
(2000498960, 'Red vs. Blue: Volume 9', 'Red vs. Blue: Volume 9', 3, 2, '2016-08-08', 0.0, 0.0, 'Steam AppID: 498960; Developer: Rooster Teeth Productions; Publisher: Cinedigm; Price: Free; Original genres: ; Free: False'),
(2000510180, 'NDE Rescue', 'NDE Rescue', 3, 2, '2016-09-01', 0.0, 0.0, 'Steam AppID: 510180; Developer: 6L6 Interactive; Publisher: KSCM Consulting; Price: ¥ 31.00; Original genres: Action, Strategy; Free: False'),
(2000513960, 'Galactic Fighters', 'Galactic Fighters', 3, 2, '2017-03-15', 0.0, 0.0, 'Steam AppID: 513960; Developer: StarworkGC; Publisher: StarworkGC, Fatum Games SL; Price: ¥ 15.00; Original genres: Action, Indie; Free: False'),
(2000517760, 'Fritz for Fun 13: Chessbase Power Play Tutorial v1 by Daniel King - Mating Patterns', 'Fritz for Fun 13: Chessbase Power Play Tutorial v1 by Daniel King - Mating Patterns', 3, 2, '2016-08-25', 0.0, 0.0, 'Steam AppID: 517760; Developer: Chessbase; Publisher: Viva Media; Price: ¥ 108.00; Original genres: Casual, Strategy; Free: False'),
(2000521580, 'Where are my Internets?', 'Where are my Internets?', 3, 2, '2016-12-16', 0.0, 0.0, 'Steam AppID: 521580; Developer: Lokator Studio; Publisher: DNVA; Price: ¥ 15.00; Original genres: Indie; Free: False'),
(2000525420, 'Samplitude Music Studio 2017 Steam Edition', 'Samplitude Music Studio 2017 Steam Edition', 3, 2, '2016-09-20', 0.0, 0.0, 'Steam AppID: 525420; Developer: MAGIX Software GmbH; Publisher: MAGIX Software GmbH; Price: Free; Original genres: Audio Production; Free: False'),
(2000529280, 'TEOT - The End OF Tomorrow', 'TEOT - The End OF Tomorrow', 3, 2, '2016-09-30', 0.0, 0.0, 'Steam AppID: 529280; Developer: Edsenses Creative Co., Ltd; Publisher: Edsenses Creative Co., Ltd; Price: ¥ 30.00; Original genres: Action, Adventure, Casual, RPG, Simulation, Strategy, Early Access; Free: False'),
(2000537060, 'MagixHome™ VR', 'MagixHome™ VR', 3, 2, '2016-11-03', 0.0, 0.0, 'Steam AppID: 537060; Developer: SKYOPT; Publisher: SKYOPT; Price: Free; Original genres: Free To Play, Simulation, Early Access; Free: True'),
(2000552860, 'Fantasy Grounds - Mini-Dungeon #012: Nekh-ta-Nebi''s Tomb (5E)', 'Fantasy Grounds - Mini-Dungeon #012: Nekh-ta-Nebi''s Tomb (5E)', 3, 2, '2016-11-15', 0.0, 0.0, 'Steam AppID: 552860; Developer: SmiteWorks USA, LLC; Publisher: ; Price: ¥ 15.00; Original genres: Indie, RPG, Strategy; Free: False'),
(2000556860, 'Gladiator School', 'Gladiator School', 3, 2, '2017-11-09', 0.0, 0.0, 'Steam AppID: 556860; Developer: Raptor Claw Games; Publisher: Raptor Claw Games, Millendream; Price: ¥ 22.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2000564920, 'Smoots Tennis Survival Zombie', 'Smoots Tennis Survival Zombie', 3, 2, '2016-12-20', 0.0, 0.0, 'Steam AppID: 564920; Developer: Kaneda Games; Publisher: Plug In Digital; Price: ¥ 28.00; Original genres: Casual, Indie, Sports; Free: False'),
(2000568980, 'Tom Clancy''s Rainbow Six® Siege - Pulse Bushido Set', 'Tom Clancy''s Rainbow Six® Siege - Pulse Bushido Set', 3, 2, '2017-01-31', 0.0, 0.0, 'Steam AppID: 568980; Developer: Ubisoft Montreal; Publisher: ; Price: Free; Original genres: Action; Free: False'),
(2000573060, 'LOGistICAL', 'LOGistICAL', 3, 2, '2017-02-15', 0.0, 0.0, 'Steam AppID: 573060; Developer: Sacada; Publisher: Sacada; Price: ¥ 36.00; Original genres: Casual, Indie, Strategy; Free: False'),
(2000577160, 'Skyling: Garden Defense', 'Skyling: Garden Defense', 3, 2, '2017-02-13', 0.0, 0.0, 'Steam AppID: 577160; Developer: Mighty Studios, LLC; Publisher: Mighty Studios, LLC; Price: ¥ 6.00; Original genres: Action, Casual, Indie; Free: False'),
(2000585420, 'Trailmakers', 'Trailmakers', 3, 2, '2019-09-18', 0.0, 0.0, 'Steam AppID: 585420; Developer: Flashbulb; Publisher: Flashbulb; Price: ¥ 80.00; Original genres: Action, Adventure, Indie, Racing, Simulation; Free: False'),
(2000602180, 'Free Towns', 'Free Towns', 3, 2, '2017-03-24', 0.0, 0.0, 'Steam AppID: 602180; Developer: Vlad Cristian; Publisher: Vlad Cristian; Price: ¥ 36.00; Original genres: Casual, Simulation, Strategy, Early Access; Free: False'),
(2000610680, 'Starway Fleet', 'Starway Fleet', 3, 2, '2017-08-29', 0.0, 0.0, 'Steam AppID: 610680; Developer: StormCube Games; Publisher: StormCube Games; Price: ¥ 37.00; Original genres: Action, Casual, Simulation; Free: False'),
(2000614960, 'NEONomicon', 'NEONomicon', 3, 2, '2017-06-01', 0.0, 0.0, 'Steam AppID: 614960; Developer: CWH Entertainment; Publisher: CWH Entertainment; Price: ¥ 5.50; Original genres: Action, Casual, Indie; Free: False'),
(2000623580, 'POBEDA', 'POBEDA', 3, 2, '2017-05-09', 0.0, 0.0, 'Steam AppID: 623580; Developer: RCG, MyST; Publisher: Conglomerate 5; Price: ¥ 22.00; Original genres: Action, Casual, Indie; Free: False'),
(2000649920, 'Neko Navy Soundtrack', 'Neko Navy Soundtrack', 3, 2, '2017-06-14', 0.0, 0.0, 'Steam AppID: 649920; Developer: DeathMofuMofu; Publisher: Fruitbat Factory; Price: Free; Original genres: Action, Indie; Free: True'),
(2000658860, 'BATTLECREW Space Pirates : All Pirates Skins', 'BATTLECREW Space Pirates : All Pirates Skins', 3, 2, '2017-07-10', 0.0, 0.0, 'Steam AppID: 658860; Developer: DONTNOD ELEVEN; Publisher: ; Price: ¥ 48.00; Original genres: Action, Indie; Free: False'),
(2000667880, 'Dog Theatre', 'Dog Theatre', 3, 2, '2018-01-29', 0.0, 0.0, 'Steam AppID: 667880; Developer: Kyon Games; Publisher: Kyon Games; Price: ¥ 15.00; Original genres: Casual, Indie; Free: False'),
(2000681560, 'No Time to Explain OST', 'No Time to Explain OST', 3, 2, '2017-07-21', 0.0, 0.0, 'Steam AppID: 681560; Developer: tinyBuild, MrFuby; Publisher: tinyBuild; Price: ¥ 22.00; Original genres: Action, Adventure, Casual, Indie; Free: False'),
(2000695420, 'Hex: Origins', 'Hex: Origins', 3, 2, '2017-09-23', 0.0, 0.0, 'Steam AppID: 695420; Developer: Pretty Bat Games; Publisher: Pretty Bat Games; Price: ¥ 11.00; Original genres: Casual, Indie; Free: False'),
(2002377980, 'Dye The Bunny', 'Dye The Bunny', 3, 2, '2023-04-13', 0.0, 0.0, 'Steam AppID: 2377980; Developer: Vidas Salavejus; Publisher: Vidas Salavejus; Price: ¥ 13.77; Original genres: Casual, Indie; Free: False'),
(2002406360, 'SpeedOverflow', 'SpeedOverflow', 3, 2, '2023-07-19', 0.0, 0.0, 'Steam AppID: 2406360; Developer: 狼烟; Publisher: 狼烟; Price: ¥ 15.40; Original genres: Action, Casual, Indie; Free: False'),
(2002425380, '我和妹子的爱恨情仇', '我和妹子的爱恨情仇', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2425380; Developer: Shinyegg; Publisher: Shinyegg; Price: Free; Original genres: Casual, RPG, Free To Play, Early Access; Free: False'),
(2002444480, 'Riddle for your Life', 'Riddle for your Life', 3, 2, '2024-04-13', 0.0, 0.0, 'Steam AppID: 2444480; Developer: Catpix Studios; Publisher: Catpix Studios; Price: ¥ 15.00; Original genres: Casual, Indie; Free: False'),
(2002454060, 'MAZEMAZE', 'MAZEMAZE', 3, 2, '2023-06-17', 0.0, 0.0, 'Steam AppID: 2454060; Developer: LuuuLuuuL; Publisher: LuuuLuuuL; Price: ¥ 6.16; Original genres: Adventure, Casual, Indie; Free: False'),
(2002463660, 'Sweet Girl Gurumelo', 'Sweet Girl Gurumelo', 3, 2, '2023-08-01', 0.0, 0.0, 'Steam AppID: 2463660; Developer: Hamokalt; Publisher: Hamokalt; Price: Free; Original genres: Indie; Free: True'),
(2002492580, 'Rally Rock ''N Racing', 'Rally Rock ''N Racing', 3, 2, '2023-10-06', 0.0, 0.0, 'Steam AppID: 2492580; Developer: Super PowerUp Games; Publisher: Super PowerUp Games; Price: ¥ 42.00; Original genres: Racing, Simulation, Sports; Free: False'),
(2002502260, 'Dead Cells: Return to Castlevania Soundtrack', 'Dead Cells: Return to Castlevania Soundtrack', 3, 2, '2023-07-21', 0.0, 0.0, 'Steam AppID: 2502260; Developer: Yoann Laulan; Publisher: Motion Twin; Price: 320 руб.; Original genres: ; Free: False'),
(2002511960, '我想要你的心', '我想要你的心', 3, 2, '2023-08-10', 0.0, 0.0, 'Steam AppID: 2511960; Developer: 猫猫虫; Publisher: 猫猫虫; Price: Free; Original genres: Casual, Indie, Free To Play; Free: True'),
(2002531420, 'Bird Watching Simulator', 'Bird Watching Simulator', 3, 2, '2026-03-13', 0.0, 0.0, 'Steam AppID: 2531420; Developer: JustJeff; Publisher: The Reef Production Co.; Price: Free; Original genres: Indie, Simulation, Free To Play; Free: True'),
(2002541180, 'G-MODEアーカイブス+ 魔神転生 blind thinker', 'G-MODEアーカイブス+ 魔神転生 blind thinker', 3, 2, '2023-11-15', 0.0, 0.0, 'Steam AppID: 2541180; Developer: G-MODE, ATLUS; Publisher: G-MODE; Price: ¥ 62.00; Original genres: RPG; Free: False'),
(2002560760, 'Classified Chaos', 'Classified Chaos', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2560760; Developer: Cap Studios, Alex Metzler; Publisher: Cap Studios; Price: Free; Original genres: Casual, Indie; Free: False'),
(2002570580, 'Ground Zero Hero', 'Ground Zero Hero', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2570580; Developer: Rowan Edmondson; Publisher: Acclaim, Inc.; Price: Free; Original genres: Action, Adventure, Free To Play; Free: False'),
(2002619980, 'RA RA BOOM Playtest', 'RA RA BOOM Playtest', 3, 2, '2023-09-28', 0.0, 0.0, 'Steam AppID: 2619980; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002639880, 'GX  Sudoku', 'GX  Sudoku', 3, 2, '2023-10-27', 0.0, 0.0, 'Steam AppID: 2639880; Developer: GXPlay; Publisher: GXPlay; Price: ¥ 6.00; Original genres: Casual, Strategy; Free: False'),
(2002649860, 'Gombo', 'Gombo', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2649860; Developer: Martin Cochet; Publisher: FDG Entertainment; Price: Free; Original genres: Action, Adventure, Early Access; Free: False'),
(2002700060, 'DarkAndLight', 'DarkAndLight', 3, 2, '2023-12-26', 0.0, 0.0, 'Steam AppID: 2700060; Developer: CJBNY; Publisher: CJBNY; Price: Free; Original genres: Action, Indie, Free To Play; Free: True'),
(2002710160, 'Alien Agent X DLC Dance Skirt', 'Alien Agent X DLC Dance Skirt', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2710160; Developer: SGALIEN.Software.US; Publisher: SUPERSG.Software.US; Price: Free; Original genres: Action, Adventure, Casual, Indie, Massively Multiplayer, Racing, RPG, Simulation, Sports, Strategy; Free: True'),
(2002720280, 'Follow the meaning', 'Follow the meaning', 3, 2, '2024-11-22', 0.0, 0.0, 'Steam AppID: 2720280; Developer: HiKing Mind Studio; Publisher: Second Maze; Price: ¥ 22.00; Original genres: Adventure, Indie; Free: False'),
(2002730420, 'Dismay', 'Dismay', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2730420; Developer: Gnaw Games; Publisher: Gnaw Games; Price: Free; Original genres: Action, Adventure, Indie, Simulation; Free: False'),
(2002740580, 'Ys X: Nordics - Nosfleet Ship Set', 'Ys X: Nordics - Nosfleet Ship Set', 3, 2, '2024-03-13', 0.0, 0.0, 'Steam AppID: 2740580; Developer: Nihon Falcom; Publisher: Clouded Leopard Entertainment; Price: ¥ 17.08; Original genres: Action, RPG; Free: False'),
(2002750760, 'Dumb Castle', 'Dumb Castle', 3, 2, '2025-01-10', 0.0, 0.0, 'Steam AppID: 2750760; Developer: Games Of Vaibhav; Publisher: Games Of Vaibhav; Price: Free; Original genres: Action, Adventure, Casual, Indie, Massively Multiplayer, Racing, Strategy, Free To Play; Free: True'),
(2002760960, 'Project Rivalsworn Playtest in March 2024', 'Project Rivalsworn Playtest in March 2024', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2760960; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002771180, 'Lucky Farm', 'Lucky Farm', 3, 2, '2024-11-15', 0.0, 0.0, 'Steam AppID: 2771180; Developer: 帝歌 DIGEGames; Publisher: 帝歌 DIGEGames; Price: ¥ 18.80; Original genres: Casual, Indie, Simulation, Strategy; Free: False'),
(2002781420, 'Surradia: An Art Retrospective', 'Surradia: An Art Retrospective', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2781420; Developer: Nightwell Games; Publisher: Nightwell Games; Price: Free; Original genres: Adventure, Indie; Free: False'),
(2002812260, 'NADYR Demo', 'NADYR Demo', 3, 2, '2024-02-04', 0.0, 0.0, 'Steam AppID: 2812260; Developer: Logan Makes Games; Publisher: Logan Makes Games; Price: Free; Original genres: ; Free: True'),
(2002832920, 'Stray Shot Demo', 'Stray Shot Demo', 3, 2, '2024-03-15', 0.0, 0.0, 'Steam AppID: 2832920; Developer: PUNKCAKE Délicieux; Publisher: PUNKCAKE Délicieux; Price: Free; Original genres: ; Free: True');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2002843280, 'Beyond Galaxyland - Demo', 'Beyond Galaxyland - Demo', 3, 2, '2024-06-10', 0.0, 0.0, 'Steam AppID: 2843280; Developer: Sam Enright; Publisher: United Label; Price: Free; Original genres: ; Free: True'),
(2002884920, 'Bossfight Tactics Playtest', 'Bossfight Tactics Playtest', 3, 2, '2024-03-15', 0.0, 0.0, 'Steam AppID: 2884920; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002905860, 'CHAT WARS! Demo', 'CHAT WARS! Demo', 3, 2, '2024-04-01', 0.0, 0.0, 'Steam AppID: 2905860; Developer: AvoCavo; Publisher: AvoCavo; Price: Free; Original genres: ; Free: True'),
(2002916360, 'Plastic Trick', 'Plastic Trick', 3, 2, '2024-10-30', 0.0, 0.0, 'Steam AppID: 2916360; Developer: Nochi Studios; Publisher: Nochi Studios; Price: ¥ 36.40; Original genres: Casual, Indie, RPG, Simulation; Free: False'),
(2002926880, 'Pyromania', 'Pyromania', 3, 2, '2024-12-13', 0.0, 0.0, 'Steam AppID: 2926880; Developer: SebiMed Games; Publisher: SebiMed Games; Price: ¥ 18.00; Original genres: Action, Casual, Indie; Free: False'),
(2002947980, 'The Restless Sheep & The Lone Wolf -Woolly Eyes GAIDEN-', 'The Restless Sheep & The Lone Wolf -Woolly Eyes GAIDEN-', 3, 2, '2024-12-09', 0.0, 0.0, 'Steam AppID: 2947980; Developer: CLOCKUP; Publisher: Shiravune; Price: ¥ 58.00; Original genres: Adventure, Casual; Free: False'),
(2002969160, '除邪(CHUXIE)', '除邪(CHUXIE)', 3, 2, '2024-07-28', 0.0, 0.0, 'Steam AppID: 2969160; Developer: LCGaming; Publisher: LCGaming; Price: ¥ 29.00; Original genres: Action, Adventure; Free: False'),
(2002979780, 'Sayo', 'Sayo', 3, 2, '2024-05-31', 0.0, 0.0, 'Steam AppID: 2979780; Developer: ⠀,; Publisher: ⠀; Price: ¥ 22.00; Original genres: Adventure, Indie, Simulation; Free: False'),
(2002990420, 'The Void Project: Demo', 'The Void Project: Demo', 3, 2, '2024-06-10', 0.0, 0.0, 'Steam AppID: 2990420; Developer: Silver Demon Studios; Publisher: Silver Demon Studios; Price: Free; Original genres: Action, Indie; Free: True'),
(2003011760, 'RPG Maker MZ - KR Country Cottage Tileset', 'RPG Maker MZ - KR Country Cottage Tileset', 3, 2, '2024-07-25', 0.0, 0.0, 'Steam AppID: 3011760; Developer: Kokoro Reflections; Publisher: KOMODO; Price: ¥ 62.00; Original genres: RPG, Design & Illustration, Education, Web Publishing, Game Development; Free: False'),
(2003033180, 'Ancient Demon Shadow', 'Ancient Demon Shadow', 3, 2, '2024-08-02', 0.0, 0.0, 'Steam AppID: 3033180; Developer: WJLE; Publisher: WJLE; Price: ¥ 28.00; Original genres: Action, Adventure, Indie, Racing, RPG, Strategy; Free: False'),
(2003043920, 'SpaceFire Fury', 'SpaceFire Fury', 3, 2, '2024-07-10', 0.0, 0.0, 'Steam AppID: 3043920; Developer: Ballantine Elizondo Soto; Publisher: Ballantine Elizondo Soto; Price: ¥ 26.00; Original genres: Action; Free: False'),
(2003054680, 'Multiplayer RPG', 'Multiplayer RPG', 3, 2, '2024-07-02', 0.0, 0.0, 'Steam AppID: 3054680; Developer: Archor Wright; Publisher: Archor Games; Price: ¥ 4.20; Original genres: RPG; Free: False'),
(2003065460, 'Innerchild VR', 'Innerchild VR', 3, 2, '2024-07-09', 0.0, 0.0, 'Steam AppID: 3065460; Developer: Lee SeungJe, Lee SeungHeon; Publisher: VeRapy; Price: Free; Original genres: Casual, Indie, Free To Play; Free: True'),
(2003076260, 'Candy Factory TD Demo', 'Candy Factory TD Demo', 3, 2, '2024-07-05', 0.0, 0.0, 'Steam AppID: 3076260; Developer: Tbjbu2 Originals; Publisher: Tbjbu2 Originals; Price: Free; Original genres: ; Free: True'),
(2003108780, 'Warrior Architects', 'Warrior Architects', 3, 2, '2024-10-25', 0.0, 0.0, 'Steam AppID: 3108780; Developer: jamespitfire77; Publisher: jamespitfire77; Price: ¥ 42.00; Original genres: Adventure, Indie, RPG, Strategy; Free: False'),
(2003119660, 'Educational Virtual Reality Campus', 'Educational Virtual Reality Campus', 3, 2, '2024-08-30', 0.0, 0.0, 'Steam AppID: 3119660; Developer: Ali Geris, Furkan Özkaya; Publisher: XRLab; Price: Free; Original genres: Casual, Indie, Simulation, Free To Play; Free: True'),
(2003130560, '-', '-', 3, 2, '2024-07-29', 0.0, 0.0, 'Steam AppID: 3130560; Developer: Tophats N Tales; Publisher: ; Price: Free; Original genres: Indie, RPG; Free: False'),
(2003141480, 'Immortals Revenge', 'Immortals Revenge', 3, 2, '2024-09-08', 0.0, 0.0, 'Steam AppID: 3141480; Developer: Game Hollywood Games; Publisher: Game Hollywood Games; Price: Free; Original genres: Massively Multiplayer, RPG, Free To Play; Free: True'),
(2003163380, 'Fireside Feelings Demo', 'Fireside Feelings Demo', 3, 2, '2024-08-15', 0.0, 0.0, 'Steam AppID: 3163380; Developer: Team Empreintes; Publisher: Team Empreintes; Price: Free; Original genres: Indie; Free: True'),
(2003174360, 'Victoria 3: Pivot of Empire - Immersion Pack', 'Victoria 3: Pivot of Empire - Immersion Pack', 3, 2, '2024-11-21', 0.0, 0.0, 'Steam AppID: 3174360; Developer: Paradox Development Studio; Publisher: Paradox Interactive; Price: ¥ 48.00; Original genres: 模拟, 策略; Free: False'),
(2003196380, 'Defense Golem', 'Defense Golem', 3, 2, '2024-11-09', 0.0, 0.0, 'Steam AppID: 3196380; Developer: LodisGame; Publisher: LodisGame; Price: ¥ 6.00; Original genres: Casual; Free: False'),
(2003218480, 'Sammy Jukes: Twin Lakes Demo', 'Sammy Jukes: Twin Lakes Demo', 3, 2, '2024-09-18', 0.0, 0.0, 'Steam AppID: 3218480; Developer: Wamill; Publisher: Wamill; Price: Free; Original genres: ; Free: True'),
(2003251780, 'Toushin Gent Demo', 'Toushin Gent Demo', 3, 2, '2024-10-09', 0.0, 0.0, 'Steam AppID: 3251780; Developer: PhijkchuGames; Publisher: Team Phijkchu; Price: Free; Original genres: ; Free: True'),
(2003285260, 'Cosy Company Puzzle', 'Cosy Company Puzzle', 3, 2, '2025-07-24', 0.0, 0.0, 'Steam AppID: 3285260; Developer: DouckDouck Studio; Publisher: DouckDouck Studio; Price: ¥ 22.00; Original genres: Casual, Indie; Free: False'),
(2003296460, 'GESTALT: The Fifth Day - Another Day DLC', 'GESTALT: The Fifth Day - Another Day DLC', 3, 2, '2024-10-28', 0.0, 0.0, 'Steam AppID: 3296460; Developer: KINJAKO; Publisher: 072 Project; Price: ¥ 15.00; Original genres: Casual, Indie; Free: False'),
(2003307680, 'Rooked', 'Rooked', 3, 2, '2026-01-01', 0.0, 0.0, 'Steam AppID: 3307680; Developer: Hack The Publisher; Publisher: TBA; Price: Free; Original genres: Indie, Strategy; Free: False'),
(2003318920, 'Quickball', 'Quickball', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3318920; Developer: LeapStone Studios; Publisher: LeapStone Studios; Price: Free; Original genres: Action, Indie, Racing, Sports, Strategy; Free: False'),
(2003330180, 'RANDOBOUNCE', 'RANDOBOUNCE', 3, 2, '2025-06-19', 0.0, 0.0, 'Steam AppID: 3330180; Developer: Eagle Studio; Publisher: Eagle Studio; Price: ¥ 15.00; Original genres: Action, Casual, Indie; Free: False'),
(2003341460, 'Metathrone', 'Metathrone', 3, 2, '2024-12-05', 0.0, 0.0, 'Steam AppID: 3341460; Developer: Orion Games; Publisher: Strategy First; Price: ¥ 6.60; Original genres: Action, Adventure; Free: False'),
(2003364080, 'Blessing In The Darkness', 'Blessing In The Darkness', 3, 2, '2026-01-01', 0.0, 0.0, 'Steam AppID: 3364080; Developer: Oldbookstudio; Publisher: Oldbookstudio; Price: Free; Original genres: Action, Casual, Indie, RPG, Strategy; Free: False'),
(2003375420, 'Epic Roller Coasters - Fantasy Thrills Bundle', 'Epic Roller Coasters - Fantasy Thrills Bundle', 3, 2, '2024-12-06', 0.0, 0.0, 'Steam AppID: 3375420; Developer: B4T Games; Publisher: ; Price: ¥ 42.00; Original genres: Casual, Indie, Racing, Simulation, Free To Play; Free: False'),
(2003398160, 'SUPER DEBT', 'SUPER DEBT', 3, 2, '2027-01-01', 0.0, 0.0, 'Steam AppID: 3398160; Developer: zagawee; Publisher: zagawee; Price: Free; Original genres: Action, Indie; Free: False'),
(2003409560, 'PATH  BALL', 'PATH  BALL', 3, 2, '2025-02-03', 0.0, 0.0, 'Steam AppID: 3409560; Developer: SEKTOR GAMES; Publisher: neostasunny; Price: ¥ 15.00; Original genres: Casual, Indie; Free: False'),
(2003420980, 'You Have A Delivery', 'You Have A Delivery', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3420980; Developer: CO''s Entertainment; Publisher: CO''s Entertainment; Price: Free; Original genres: Action, Indie; Free: False'),
(2003432420, 'Silent Woods', 'Silent Woods', 3, 2, '2025-05-06', 0.0, 0.0, 'Steam AppID: 3432420; Developer: SQUAD24, Elermond Studio; Publisher: Elermond Studio; Price: ¥ 29.00; Original genres: Action, Adventure, Indie, Early Access; Free: False'),
(2003443880, 'Soggy Beans Playtest', 'Soggy Beans Playtest', 3, 2, '2025-01-14', 0.0, 0.0, 'Steam AppID: 3443880; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2003478380, 'Lost in Random: The Eternal Die - Artbook', 'Lost in Random: The Eternal Die - Artbook', 3, 2, '2025-06-17', 0.0, 0.0, 'Steam AppID: 3478380; Developer: Stormteller Games; Publisher: Thunderful Publishing; Price: ¥ 32.00; Original genres: Action, Adventure, Indie; Free: False'),
(2003536280, 'SherloCAT Nonogram Rio Demo', 'SherloCAT Nonogram Rio Demo', 3, 2, '2025-02-24', 0.0, 0.0, 'Steam AppID: 3536280; Developer: LUDO Thinking; Publisher: LUDO Thinking; Price: Free; Original genres: ; Free: True'),
(2003547920, 'The Dark Delivers', 'The Dark Delivers', 3, 2, '2025-12-10', 0.0, 0.0, 'Steam AppID: 3547920; Developer: JaB Arcade; Publisher: Indie Game Publishing; Price: ¥ 36.00; Original genres: Action, Indie, Simulation, Strategy; Free: False'),
(2003571260, 'Cipheur -  Famous Ads 2', 'Cipheur -  Famous Ads 2', 3, 2, '2025-03-12', 0.0, 0.0, 'Steam AppID: 3571260; Developer: Error 300; Publisher: ; Price: HK$ 7.00; Original genres: Casual, Free To Play; Free: False'),
(2001506830, 'FIFA 22', 'FIFA 22', 3, 2, '2021-10-01', 0.0, 0.0, 'Steam AppID: 1506830; Developer: EA Canada & EA Romania; Publisher: Electronic Arts; Price: Free; Original genres: Simulation, Sports; Free: False'),
(2001793500, 'Christmas Live Wallpaper', 'Christmas Live Wallpaper', 3, 2, '2021-11-10', 0.0, 0.0, 'Steam AppID: 1793500; Developer: Jetblack Software; Publisher: Jetblack Software; Price: Free; Original genres: Casual, Indie, Simulation, Animation & Modeling, Design & Illustration, Utilities; Free: False'),
(2001604210, 'Grid Slayer', 'Grid Slayer', 3, 2, '2022-02-02', 0.0, 0.0, 'Steam AppID: 1604210; Developer: Otis Miller; Publisher: Fire Cycle Games; Price: ¥ 41.00; Original genres: RPG, Strategy; Free: False'),
(2001460060, 'Traveler of Artcaster Soundtrack', 'Traveler of Artcaster Soundtrack', 3, 2, '2020-11-23', 0.0, 0.0, 'Steam AppID: 1460060; Developer: A & D Cooperation; Publisher: A & D Cooperation; Price: Free; Original genres: ; Free: True'),
(2002013540, 'Belly Bumpers', 'Belly Bumpers', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2013540; Developer: enum Games; Publisher: enum Games; Price: Free; Original genres: Action, Adventure, Indie; Free: False'),
(2002901570, 'Footage', 'Footage', 3, 2, '2024-11-28', 0.0, 0.0, 'Steam AppID: 2901570; Developer: VHS; Publisher: VHS; Price: ¥ 22.00; Original genres: Action, Indie, Early Access; Free: False'),
(2002631240, 'Grog', 'Grog', 3, 2, '2023-11-15', 0.0, 0.0, 'Steam AppID: 2631240; Developer: Benjaydev; Publisher: Benjaydev; Price: Free; Original genres: Casual, Indie; Free: True'),
(2002504330, 'Farming Fever - Master Pack', 'Farming Fever - Master Pack', 3, 2, '2023-07-20', 0.0, 0.0, 'Steam AppID: 2504330; Developer: Matryoshka; Publisher: Matryoshka; Price: ¥ 198.00; Original genres: Adventure, Casual, Simulation; Free: False'),
(2002383070, '3D Lover- Beach Party Costumes', '3D Lover- Beach Party Costumes', 3, 2, '2023-04-16', 0.0, 0.0, 'Steam AppID: 2383070; Developer: William at Oxford; Publisher: William at Oxford; Price: ¥ 4.80; Original genres: Casual; Free: False'),
(2002269460, '創業王 CEO', '創業王 CEO', 3, 2, '2023-01-20', 0.0, 0.0, 'Steam AppID: 2269460; Developer: T-Time Technology CO., LTD.; Publisher: T-Time Technology CO., LTD.; Price: ¥ 59.00; Original genres: Simulation, Strategy; Free: False'),
(2001959390, 'Fear the Spotlight', 'Fear the Spotlight', 3, 2, '2024-10-22', 0.0, 0.0, 'Steam AppID: 1959390; Developer: Cozy Game Pals; Publisher: Blumhouse Games; Price: ¥ 76.00; Original genres: Action, Adventure, Indie; Free: False'),
(2002811790, 'QI', 'QI', 3, 2, '2024-02-01', 0.0, 0.0, 'Steam AppID: 2811790; Developer: STEVE SEVERDIJA; Publisher: STEVE SEVERDIJA; Price: Free; Original genres: RPG, Free To Play; Free: True'),
(2002680270, 'Hero''s Adventure:Road to Passion Soundtrack', 'Hero''s Adventure:Road to Passion Soundtrack', 3, 2, '2023-11-15', 0.0, 0.0, 'Steam AppID: 2680270; Developer: 半瓶醋工作室（Half Amateur Studio）; Publisher: Paleo; Price: Free; Original genres: ; Free: True'),
(2002428020, 'The Abyss Within', 'The Abyss Within', 3, 2, '2024-03-25', 0.0, 0.0, 'Steam AppID: 2428020; Developer: LOM Games; Publisher: LOM Games; Price: ¥ 22.00; Original genres: Indie, RPG, Strategy; Free: False'),
(2002314100, 'Hyper HitBoxing', 'Hyper HitBoxing', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2314100; Developer: Gx Development; Publisher: Gx Development; Price: Free; Original genres: Action; Free: True'),
(2002103580, 'Rogue Blight Playtest', 'Rogue Blight Playtest', 3, 2, '2022-08-03', 0.0, 0.0, 'Steam AppID: 2103580; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2001910180, 'Ghosts of Hollow Creek', 'Ghosts of Hollow Creek', 3, 2, '2022-06-21', 0.0, 0.0, 'Steam AppID: 1910180; Developer: Richard Holleman; Publisher: Aquatik Studios; Price: Free; Original genres: Indie, RPG; Free: True'),
(2003004920, 'Super Trailblazers', 'Super Trailblazers', 3, 2, '2024-09-13', 0.0, 0.0, 'Steam AppID: 3004920; Developer: odd sock; Publisher: odd sock; Price: Free; Original genres: Casual, Indie, Racing, Free To Play; Free: True'),
(2002861030, 'FourPoint:prologue', 'FourPoint:prologue', 3, 2, '2024-03-19', 0.0, 0.0, 'Steam AppID: 2861030; Developer: SeoJoonHyeok; Publisher: LeeKyungSook; Price: ¥ 18.00; Original genres: Action, Adventure, Indie; Free: False'),
(2002729280, 'SFXEngine Bolt-on: Filter Engines', 'SFXEngine Bolt-on: Filter Engines', 3, 2, '2023-12-30', 0.0, 0.0, 'Steam AppID: 2729280; Developer: Cornutopia Software; Publisher: Cornutopia Software; Price: ¥ 42.00; Original genres: Audio Production, Utilities, Game Development; Free: False'),
(2002598800, 'Psionic Sentry : Infinite', 'Psionic Sentry : Infinite', 3, 2, '2025-02-02', 0.0, 0.0, 'Steam AppID: 2598800; Developer: Roy, 響雨互動娛樂, HowlingRain; Publisher: 響雨互動娛樂, HowlingRain; Price: ¥ 19.99; Original genres: Action, Adventure, Indie, RPG, Early Access; Free: False'),
(2002472970, 'Hoverkitty In The Hoververse Chapter Two', 'Hoverkitty In The Hoververse Chapter Two', 3, 2, '2023-06-30', 0.0, 0.0, 'Steam AppID: 2472970; Developer: Hoverkitty Games; Publisher: Hoverkitty Games; Price: ¥ 22.00; Original genres: Action, Adventure; Free: False'),
(2002358760, 'Frozen Flame - Beholder''s Mask', 'Frozen Flame - Beholder''s Mask', 3, 2, '2023-04-10', 0.0, 0.0, 'Steam AppID: 2358760; Developer: Dreamside Interactive; Publisher: Ravenage Games, 2P Games; Price: Free; Original genres: Action, Adventure, RPG; Free: False'),
(2002248420, 'Infinity Trials', 'Infinity Trials', 3, 2, '2023-10-13', 0.0, 0.0, 'Steam AppID: 2248420; Developer: Olle Wahlström; Publisher: Olle Wahlström; Price: ¥ 15.00; Original genres: Action, Indie; Free: False'),
(2002148560, '传说世界', '传说世界', 3, 2, '2025-03-27', 0.0, 0.0, 'Steam AppID: 2148560; Developer: 佳哥RPG工作室; Publisher: 佳哥RPG工作室; Price: ¥ 33.00; Original genres: Action, Adventure, Casual, Indie, RPG; Free: False'),
(2001955380, 'Sarissa and the Legendary Sword', 'Sarissa and the Legendary Sword', 3, 2, '2022-07-19', 0.0, 0.0, 'Steam AppID: 1955380; Developer: Sdus Games; Publisher: Sdus Games; Price: ¥ 15.00; Original genres: RPG; Free: False'),
(2003056780, 'Gun Poker', 'Gun Poker', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3056780; Developer: Squires Systems; Publisher: Squires Systems; Price: Free; Original genres: Action, Casual; Free: False'),
(2002646070, 'HeadLight', 'HeadLight', 3, 2, '2023-11-09', 0.0, 0.0, 'Steam AppID: 2646070; Developer: Hooded Owl; Publisher: Hooded Owl; Price: Free; Original genres: Action, Indie, Strategy; Free: True'),
(2002517940, 'Century of Steam', 'Century of Steam', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2517940; Developer: Studio 346, Inc.; Publisher: Studio 346, Inc.; Price: Free; Original genres: Simulation; Free: False'),
(2002291510, 'GEN 2.1. No Escape', 'GEN 2.1. No Escape', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2291510; Developer: Corner.G; Publisher: no; Price: Free; Original genres: Action, Indie, Simulation; Free: False'),
(2002183870, 'DIMENSIONLESS', 'DIMENSIONLESS', 3, 2, '2023-03-15', 0.0, 0.0, 'Steam AppID: 2183870; Developer: SOLIDS Studio; Publisher: SOLIDS Studio; Price: ¥ 18.00; Original genres: Indie; Free: False'),
(2002079420, 'icosi-do Demo', 'icosi-do Demo', 3, 2, '2022-07-14', 0.0, 0.0, 'Steam AppID: 2079420; Developer: Martin Kraus; Publisher: Martin Kraus; Price: Free; Original genres: ; Free: True'),
(2001976590, 'Eternal Space', 'Eternal Space', 3, 2, '2023-03-16', 0.0, 0.0, 'Steam AppID: 1976590; Developer: Freeworld Developments, Burning Scale Studios; Publisher: Studio Grandis; Price: Free; Original genres: Action, Adventure, Strategy; Free: True'),
(2002959570, 'The Spell Brigade Playtest', 'The Spell Brigade Playtest', 3, 2, '2024-07-25', 0.0, 0.0, 'Steam AppID: 2959570; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002693340, 'DARK FOREST', 'DARK FOREST', 3, 2, '2023-12-20', 0.0, 0.0, 'Steam AppID: 2693340; Developer: LithiumStudios; Publisher: LithiumStudios; Price: ¥ 6.00; Original genres: Action, Adventure; Free: False'),
(2002562910, 'Creatures of the Night', 'Creatures of the Night', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2562910; Developer: Torchlight Studio; Publisher: Torchlight Studio; Price: Free; Original genres: Adventure, Casual, Indie; Free: False'),
(2002447620, 'Creature Lab - Succubus Monster Pack', 'Creature Lab - Succubus Monster Pack', 3, 2, '2023-10-02', 0.0, 0.0, 'Steam AppID: 2447620; Developer: Image Power S.A.; Publisher: Image Power S.A.; Price: Free; Original genres: Indie, Simulation, Strategy; Free: True'),
(2002334600, 'Family Land - Farmer Simulator', 'Family Land - Farmer Simulator', 3, 2, '2026-01-01', 0.0, 0.0, 'Steam AppID: 2334600; Developer: Codebusters Studio, Duality Games; Publisher: DRAGO entertainment; Price: Free; Original genres: Simulation; Free: False'),
(2002223480, 'Infinicity', 'Infinicity', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2223480; Developer: Ben Morris; Publisher: Ben Morris; Price: Free; Original genres: Action, Adventure, Indie, RPG, Simulation; Free: False');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2002116560, 'Cepheus Protocol Playtest', 'Cepheus Protocol Playtest', 3, 2, '2022-08-11', 0.0, 0.0, 'Steam AppID: 2116560; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2003160500, 'Kingdom of Cards', 'Kingdom of Cards', 3, 2, '2025-09-22', 0.0, 0.0, 'Steam AppID: 3160500; Developer: Rubber Duck Games; Publisher: Gamirror Games; Price: ¥ 42.00; Original genres: Casual, Indie, RPG, Strategy; Free: False'),
(2002876370, 'Portal Brawlers', 'Portal Brawlers', 3, 2, '2026-04-27', 0.0, 0.0, 'Steam AppID: 2876370; Developer: Crystal Spider Games; Publisher: Crystal Spider Games; Price: ¥ 77.00; Original genres: Action, Early Access; Free: False'),
(2002740610, 'Ys X: Nordics - Sail & Hull Color Set', 'Ys X: Nordics - Sail & Hull Color Set', 3, 2, '2024-03-13', 0.0, 0.0, 'Steam AppID: 2740610; Developer: Nihon Falcom; Publisher: Clouded Leopard Entertainment; Price: ¥ 8.47; Original genres: Action, RPG; Free: False'),
(2002607880, 'FADING HAVEN', 'FADING HAVEN', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2607880; Developer: GRIM RONIN; Publisher: GRIM RONIN; Price: Free; Original genres: Action, Adventure, Indie; Free: False'),
(2002372710, 'Cities of the World Jigsaw Puzzles - Rio de Janeiro', 'Cities of the World Jigsaw Puzzles - Rio de Janeiro', 3, 2, '2023-05-12', 0.0, 0.0, 'Steam AppID: 2372710; Developer: Boogygames Studios; Publisher: Boogygames Studios; Price: ¥ 6.00; Original genres: Adventure, Casual, Indie, Strategy; Free: False'),
(2003212000, 'Shovel & Swindle Demo', 'Shovel & Swindle Demo', 3, 2, '2025-02-23', 0.0, 0.0, 'Steam AppID: 3212000; Developer: Afterfire Studios; Publisher: Afterfire Studios; Price: Free; Original genres: ; Free: True'),
(2003058000, 'The Adventures of Penny & Lou', 'The Adventures of Penny & Lou', 3, 2, '2024-07-17', 0.0, 0.0, 'Steam AppID: 3058000; Developer: Wanech; Publisher: Wanech; Price: ¥ 6.00; Original genres: Action, Adventure, Casual; Free: False'),
(2002925000, 'Cosmic Breakout Playtest', 'Cosmic Breakout Playtest', 3, 2, '2024-04-22', 0.0, 0.0, 'Steam AppID: 2925000; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002789000, '侠落：百花杀尽 Playtest', '侠落：百花杀尽 Playtest', 3, 2, '2024-02-01', 0.0, 0.0, 'Steam AppID: 2789000; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002537000, 'Infuse PRO', 'Infuse PRO', 3, 2, '2025-02-19', 0.0, 0.0, 'Steam AppID: 2537000; Developer: Daniel Zettisch, Zoltan Erdos, Zsolt Szigetlaki; Publisher: ; Price: ¥ 168.00; Original genres: Racing, Utilities; Free: False'),
(2002421000, 'BANDIT KNIGHT', 'BANDIT KNIGHT', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2421000; Developer: Game Float; Publisher: Spiral Up Games; Price: Free; Original genres: Action, Indie; Free: False'),
(2003263500, 'Your wife oh DEMO', 'Your wife oh DEMO', 3, 2, '2024-10-04', 0.0, 0.0, 'Steam AppID: 3263500; Developer: 2024-NGame; Publisher: 2024-NGame; Price: Free; Original genres: ; Free: True'),
(2003107000, 'Bladesong Demo', 'Bladesong Demo', 3, 2, '2025-09-24', 0.0, 0.0, 'Steam AppID: 3107000; Developer: SUN AND SERPENT creations; Publisher: Mythwright; Price: Free; Original genres: Indie, RPG, Simulation; Free: True'),
(2002973000, 'ZRAGG', 'ZRAGG', 3, 2, '9000-05-29', 0.0, 0.0, 'Steam AppID: 2973000; Developer: jan Lanijo; Publisher: jan Lanijo; Price: Free; Original genres: Action, Casual, Indie, Strategy, Free To Play; Free: True'),
(2002702000, 'Project Faceless', 'Project Faceless', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2702000; Developer: Khyee; Publisher: Khyee; Price: Free; Original genres: Indie; Free: False'),
(2002586000, 'Endless RPG - Untold Tales', 'Endless RPG - Untold Tales', 3, 2, '2025-08-01', 0.0, 0.0, 'Steam AppID: 2586000; Developer: Kezarus; Publisher: Kezarus; Price: ¥ 47.00; Original genres: Adventure, Indie, RPG, Strategy; Free: False'),
(2002470000, '3 Hit Blunders Bundle Demo', '3 Hit Blunders Bundle Demo', 3, 2, '2023-06-22', 0.0, 0.0, 'Steam AppID: 2470000; Developer: Late teur t'' gem; Publisher: Late teur t'' gem; Price: Free; Original genres: ; Free: True'),
(2002355000, 'Girl Survivors', 'Girl Survivors', 3, 2, '2023-04-12', 0.0, 0.0, 'Steam AppID: 2355000; Developer: That Girl; Publisher: That Girl; Price: ¥ 18.00; Original genres: Adventure, Casual, Indie, RPG, Simulation, Early Access; Free: False'),
(2002135000, 'Norigin', 'Norigin', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2135000; Developer: Jugraaj S.; Publisher: JSS Games; Price: Free; Original genres: Action, Adventure; Free: False'),
(2003156000, 'GHUNTER', 'GHUNTER', 3, 2, '2024-11-08', 0.0, 0.0, 'Steam AppID: 3156000; Developer: Tiny Tavern; Publisher: Tiny Tavern, U-tad; Price: Free; Original genres: Action, Adventure, Indie, Free To Play; Free: True'),
(2003021000, 'Spin to Survive', 'Spin to Survive', 3, 2, '2025-12-06', 0.0, 0.0, 'Steam AppID: 3021000; Developer: Seal; Publisher: Seal; Price: ¥ 4.00; Original genres: Indie; Free: False'),
(2002885000, 'Taiko no Tatsujin: Rhythm Festival - Anime Pack Vol. 1', 'Taiko no Tatsujin: Rhythm Festival - Anime Pack Vol. 1', 3, 2, '2024-11-06', 0.0, 0.0, 'Steam AppID: 2885000; Developer: Bandai Namco Amusement Lab Inc.; Publisher: Bandai Namco Entertainment Inc.; Price: ¥ 28.00; Original genres: Casual; Free: False'),
(2002750000, 'Microtopia', 'Microtopia', 3, 2, '2025-02-18', 0.0, 0.0, 'Steam AppID: 2750000; Developer: Cordyceps Collective; Publisher: Goblinz Publishing, Gamirror Games; Price: ¥ 76.00; Original genres: Simulation, Strategy; Free: False'),
(2002634000, 'Rock A Bye', 'Rock A Bye', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2634000; Developer: Digital Dreamlands; Publisher: Digital Dreamlands; Price: Free; Original genres: Action, Adventure; Free: False'),
(2002518000, 'Rage of Mechs', 'Rage of Mechs', 3, 2, '2024-01-09', 0.0, 0.0, 'Steam AppID: 2518000; Developer: Custom Software Development Limited; Publisher: Custom Software Development Limited; Price: ¥ 42.00; Original genres: RPG, Strategy, Early Access; Free: False'),
(2002288000, 'GemCrusty: Artbook+ExclusiveArt', 'GemCrusty: Artbook+ExclusiveArt', 3, 2, '2023-04-20', 0.0, 0.0, 'Steam AppID: 2288000; Developer: RedSensationGames; Publisher: RedSensationGames; Price: ¥ 37.00; Original genres: Casual; Free: False'),
(2002173000, 'The Happies - Amber Falcon', 'The Happies - Amber Falcon', 3, 2, '2024-04-09', 0.0, 0.0, 'Steam AppID: 2173000; Developer: Troglodyte Studio; Publisher: Troglodyte Studio; Price: ¥ 22.00; Original genres: Adventure, Casual, Indie; Free: False'),
(2003366500, 'Hack And Slash Fury - Dinosaur Armor', 'Hack And Slash Fury - Dinosaur Armor', 3, 2, '2025-03-05', 0.0, 0.0, 'Steam AppID: 3366500; Developer: ; Publisher: ; Price: ¥ 15.00; Original genres: Action, Adventure, Indie, Free To Play; Free: False'),
(2003205000, 'Anomaly Mahjong', 'Anomaly Mahjong', 3, 2, '2024-09-26', 0.0, 0.0, 'Steam AppID: 3205000; Developer: YUTAMARO WORLD; Publisher: YUTAMARO WORLD; Price: ¥ 22.00; Original genres: Casual, Indie, Simulation, Strategy; Free: False'),
(2002933000, 'Falling for Transforming Lovers', 'Falling for Transforming Lovers', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2933000; Developer: LUCKY MELON FILMS LTD; Publisher: LUCKY MELON FILMS LTD; Price: Free; Original genres: Casual, RPG, Simulation; Free: False'),
(2002798000, 'Master Key Playtest', 'Master Key Playtest', 3, 2, '2024-01-23', 0.0, 0.0, 'Steam AppID: 2798000; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002566000, 'RPG Maker 3D Character Converter - Gee-kun-soft character 03 military uniform', 'RPG Maker 3D Character Converter - Gee-kun-soft character 03 military uniform', 3, 2, '2023-09-20', 0.0, 0.0, 'Steam AppID: 2566000; Developer: Gee-kun-soft, Gotcha Gotcha Games; Publisher: Gotcha Gotcha Games; Price: ¥ 40.80; Original genres: RPG, Animation & Modeling, Utilities, Game Development; Free: False'),
(2002336000, 'Brave Dungeon -The Meaning of Justice- OST', 'Brave Dungeon -The Meaning of Justice- OST', 3, 2, '2023-03-08', 0.0, 0.0, 'Steam AppID: 2336000; Developer: INSIDE SYSTEM; Publisher: INSIDE SYSTEM; Price: ¥ 42.00; Original genres: ; Free: False'),
(2002221000, 'Life of Slime Demo', 'Life of Slime Demo', 3, 2, '2023-03-17', 0.0, 0.0, 'Steam AppID: 2221000; Developer: 0-Game Studios; Publisher: 0-Game Studios; Price: Free; Original genres: ; Free: True'),
(2003418000, 'King''s Orders - Chronicles of Battle', 'King''s Orders - Chronicles of Battle', 3, 2, '2025-04-04', 0.0, 0.0, 'Steam AppID: 3418000; Developer: AFTERLIFE👻; Publisher: Games Operators; Price: ¥ 22.00; Original genres: Indie, Simulation, Strategy; Free: False'),
(2003254000, 'Return 回歸 Demo', 'Return 回歸 Demo', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3254000; Developer: Eric1001 Studio; Publisher: Eric1001 Studio; Price: Free; Original genres: Adventure, Indie, RPG; Free: True'),
(2002846000, 'Terunyan to Amanoiwato', 'Terunyan to Amanoiwato', 3, 2, '2025-04-02', 0.0, 0.0, 'Steam AppID: 2846000; Developer: Terunyan; Publisher: Terunyan; Price: ¥ 43.09; Original genres: Action; Free: False'),
(2002614000, 'TRAMCITY HAKODATE', 'TRAMCITY HAKODATE', 3, 2, '2024-01-04', 0.0, 0.0, 'Steam AppID: 2614000; Developer: TRAMWORKS; Publisher: TRAMWORKS; Price: ¥ 98.00; Original genres: Simulation, Early Access; Free: False'),
(2002384000, 'Molten Horn', 'Molten Horn', 3, 2, '2023-11-09', 0.0, 0.0, 'Steam AppID: 2384000; Developer: ; Publisher: Meridian4; Price: ¥ 22.00; Original genres: Action, Adventure, Indie; Free: False'),
(2002269000, 'The Book: Gunsmith''s Battles Echoes', 'The Book: Gunsmith''s Battles Echoes', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2269000; Developer: Stephigames; Publisher: Stephigames; Price: Free; Original genres: Action, Adventure, Indie; Free: False'),
(2003469500, 'Golden Knight', 'Golden Knight', 3, 2, '2025-03-07', 0.0, 0.0, 'Steam AppID: 3469500; Developer: Guara Studios; Publisher: Guara Studios; Price: ¥ 42.00; Original genres: Action, Adventure, Indie; Free: False'),
(2003303000, 'Combat Unleashed', 'Combat Unleashed', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3303000; Developer: Trevor Topham, Phantom Thunder Games; Publisher: Phantom Thunder Games; Price: Free; Original genres: Action, Adventure, Indie; Free: False'),
(2003165000, 'Angel Legion-DLC Crimson Demon', 'Angel Legion-DLC Crimson Demon', 3, 2, '2024-08-16', 0.0, 0.0, 'Steam AppID: 3165000; Developer: Shanghai SilverMoon Network Technology Co.Ltd; Publisher: Shanghai SilverMoon Network Technology Co.Ltd; Price: Free; Original genres: Adventure, Casual, Massively Multiplayer, RPG, Simulation, Strategy, Free To Play; Free: True'),
(2003029000, 'CrumbleMiner Demo', 'CrumbleMiner Demo', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3029000; Developer: CubeDeveloper; Publisher: CubeDeveloper Games; Price: Free; Original genres: ; Free: True'),
(2002547000, 'Roxy Raccoon''s Pinball Panic - Winter Whimsy', 'Roxy Raccoon''s Pinball Panic - Winter Whimsy', 3, 2, '2023-12-01', 0.0, 0.0, 'Steam AppID: 2547000; Developer: Sinomod Studios; Publisher: Sinomod Studios; Price: ¥ 6.00; Original genres: Action, Adventure, Casual, Indie, Simulation, Sports; Free: False'),
(2002432000, 'Inside the Labs', 'Inside the Labs', 3, 2, '2024-04-05', 0.0, 0.0, 'Steam AppID: 2432000; Developer: Chreseeba Games; Publisher: Chreseeba Games; Price: ¥ 18.00; Original genres: Action, Adventure, Indie; Free: False'),
(2003352000, 'Fried Dungeons', 'Fried Dungeons', 3, 2, '2025-08-18', 0.0, 0.0, 'Steam AppID: 3352000; Developer: Vitrusoft; Publisher: Vitrusoft; Price: Free; Original genres: Free To Play, Utilities, Early Access; Free: True'),
(2003213000, 'Starship Fighters: Space Combat Simulator', 'Starship Fighters: Space Combat Simulator', 3, 2, '2025-03-03', 0.0, 0.0, 'Steam AppID: 3213000; Developer: Hard Shark Games; Publisher: Hard Shark Games; Price: ¥ 44.99; Original genres: Action, Adventure, Indie, Simulation, Early Access; Free: False'),
(2002942000, 'Arcanatica', 'Arcanatica', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2942000; Developer: SUDT Games; Publisher: SUDT Games; Price: Free; Original genres: Action, Adventure, Casual, Indie, RPG, Simulation, Strategy, Early Access; Free: False'),
(2002826000, 'Expeditions: A MudRunner Game - Season 3: Icy Shores', 'Expeditions: A MudRunner Game - Season 3: Icy Shores', 3, 2, '2025-07-10', 0.0, 0.0, 'Steam AppID: 2826000; Developer: Saber Interactive; Publisher: Focus Entertainment; Price: ¥ 34.00; Original genres: Adventure, Racing, Simulation; Free: False'),
(2002595000, 'In Darkness We Hide', 'In Darkness We Hide', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2595000; Developer: MasterAirscrachDev; Publisher: ReplayStudios; Price: Free; Original genres: Adventure, Casual, Strategy; Free: False'),
(2002480000, 'Nightshift Survival', 'Nightshift Survival', 3, 2, '2023-08-01', 0.0, 0.0, 'Steam AppID: 2480000; Developer: Nebula Devs; Publisher: Bee Legacy Publishing; Price: ¥ 15.00; Original genres: Action, Casual, Indie; Free: False'),
(2003572500, 'How to Count to 100 - Thai Voice Pack', 'How to Count to 100 - Thai Voice Pack', 3, 2, '2025-03-07', 0.0, 0.0, 'Steam AppID: 3572500; Developer: Silver Scrolls; Publisher: Silver Scrolls; Price: ¥ 42.00; Original genres: Casual, Free To Play, Audio Production, Education, Utilities, Video Production, Web Publishing, Game Development; Free: False'),
(2003401000, 'Car Mechanic Shop Simulator', 'Car Mechanic Shop Simulator', 3, 2, '2025-03-05', 0.0, 0.0, 'Steam AppID: 3401000; Developer: Digital Melody; Publisher: Games Incubator, PlayWay S.A.; Price: ¥ 42.00; Original genres: Casual, Indie, Simulation; Free: False'),
(2003125000, 'HARGAI Advertising App', 'HARGAI Advertising App', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3125000; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2002758000, 'Vanity Fair: The Pursuit', 'Vanity Fair: The Pursuit', 3, 2, '2024-02-19', 0.0, 0.0, 'Steam AppID: 2758000; Developer: 木焱工作室; Publisher: Wave Games, 木焱工作室, CC_Games; Price: ¥ 22.50; Original genres: Casual, Indie, RPG, Simulation; Free: False'),
(2002643000, 'Mirrors of Epiphany', 'Mirrors of Epiphany', 3, 2, '2025-07-16', 0.0, 0.0, 'Steam AppID: 2643000; Developer: Sigmund Hoien; Publisher: Sigmund Hoien; Price: ¥ 7.45; Original genres: Casual, Indie; Free: False'),
(2002528000, 'Dead Underground', 'Dead Underground', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2528000; Developer: Sektan; Publisher: Sektan; Price: Free; Original genres: Action, Indie, RPG, Early Access; Free: False'),
(2002413000, 'Magic Cube 4D VR', 'Magic Cube 4D VR', 3, 2, '2023-06-08', 0.0, 0.0, 'Steam AppID: 2413000; Developer: Magic Cube 4D VR; Publisher: Magic Cube 4D VR; Price: ¥ 76.00; Original genres: Casual, Indie, Simulation; Free: False'),
(2003309000, 'MOMO Crash Playtest', 'MOMO Crash Playtest', 3, 2, '2025-06-13', 0.0, 0.0, 'Steam AppID: 3309000; Developer: ; Publisher: ; Price: Free; Original genres: ; Free: False'),
(2003173000, '2ME', '2ME', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3173000; Developer: N51 ATELIER; Publisher: N51 ATELIER; Price: Free; Original genres: Adventure, Casual, Indie; Free: False'),
(2002576000, 'おためし契約彼女 -Probationary Girlfriend-', 'おためし契約彼女 -Probationary Girlfriend-', 3, 2, '2023-09-20', 0.0, 0.0, 'Steam AppID: 2576000; Developer: CyberStep, Inc., Rideon Works Co. Ltd,; Publisher: CyberStep, Inc.; Price: ¥ 63.90; Original genres: Adventure, Simulation; Free: False'),
(2002461000, 'Let''s Learn Lingít', 'Let''s Learn Lingít', 3, 2, '2023-06-20', 0.0, 0.0, 'Steam AppID: 2461000; Developer: Da Ka Xeen; Publisher: Da Ka Xeen; Price: Free; Original genres: Free To Play; Free: True'),
(2003675500, 'Snake 贪吃蛇', 'Snake 贪吃蛇', 3, 2, '2025-05-05', 0.0, 0.0, 'Steam AppID: 3675500; Developer: Stars Sanctuary; Publisher: Stars Sanctuary; Price: Free; Original genres: Casual, Free To Play; Free: True'),
(2003499000, 'Partisan', 'Partisan', 3, 2, '2025-03-17', 0.0, 0.0, 'Steam AppID: 3499000; Developer: Paradigm; Publisher: Strategy First; Price: ¥ 6.60; Original genres: Action, RPG; Free: False'),
(2003357000, 'Dude, Where Is My Beer? A New Hop', 'Dude, Where Is My Beer? A New Hop', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3357000; Developer: Arik Games, Edo Brenes; Publisher: Arik Games; Price: Free; Original genres: Adventure, Indie; Free: False'),
(2003221000, 'Fengdu Chronicles of battle', 'Fengdu Chronicles of battle', 3, 2, '2024-11-01', 0.0, 0.0, 'Steam AppID: 3221000; Developer: Fun Workshop; Publisher: Fun Workshop; Price: ¥ 33.00; Original genres: Indie, RPG, Strategy, Early Access; Free: False'),
(2002970000, 'Train Sim World® 5: DB G6 Diesel Shunter Add-On', 'Train Sim World® 5: DB G6 Diesel Shunter Add-On', 3, 2, '2024-08-20', 0.0, 0.0, 'Steam AppID: 2970000; Developer: TSG; Publisher: Dovetail Games - TSW; Price: ¥ 38.00; Original genres: Simulation; Free: False'),
(2002854000, 'Granblue Fantasy: Relink - Weapon Uncap Items Pack 2', 'Granblue Fantasy: Relink - Weapon Uncap Items Pack 2', 3, 2, '2024-04-25', 0.0, 0.0, 'Steam AppID: 2854000; Developer: Cygames, Inc.; Publisher: Cygames, Inc.; Price: ¥ 12.00; Original genres: Action, Adventure, RPG; Free: False'),
(2002509000, 'Witch''s Rhythm Puzzle Original Soundtrack', 'Witch''s Rhythm Puzzle Original Soundtrack', 3, 2, '2023-07-27', 0.0, 0.0, 'Steam AppID: 2509000; Developer: Forgime; Publisher: Eroge Japan; Price: ¥ 22.00; Original genres: ; Free: False'),
(2003548000, 'Cosmobreeder Yiffai', 'Cosmobreeder Yiffai', 3, 2, '2025-04-24', 0.0, 0.0, 'Steam AppID: 3548000; Developer: KEMOSHOCO; Publisher: KEMOSHOCO; Price: ¥ 58.00; Original genres: Action, Adventure, Indie; Free: False'),
(2003134000, 'Mortal Kombat™ 1: Khaos Reigns Bundle', 'Mortal Kombat™ 1: Khaos Reigns Bundle', 3, 2, '2024-07-29', 0.0, 0.0, 'Steam AppID: 3134000; Developer: NetherRealm Studios, QLOC; Publisher: Warner Bros. Games; Price: ¥ 133.80; Original genres: Action; Free: False'),
(2002902000, 'Armored of Doom', 'Armored of Doom', 3, 2, '2024-09-20', 0.0, 0.0, 'Steam AppID: 2902000; Developer: Future Studio; Publisher: Future Studio; Price: Free; Original genres: Action, Massively Multiplayer, Strategy, Free To Play; Free: True'),
(2002787000, 'Dark Memories: Investigation', 'Dark Memories: Investigation', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2787000; Developer: visioxr_studio; Publisher: visioxr_studio; Price: Free; Original genres: Action, Adventure, Early Access; Free: False'),
(2002557000, 'Prominence Poker - Original Soundtrack', 'Prominence Poker - Original Soundtrack', 3, 2, '2023-08-29', 0.0, 0.0, 'Steam AppID: 2557000; Developer: Pipeworks Studios; Publisher: Pipeworks Studios; Price: ¥ 22.00; Original genres: ; Free: False'),
(2003453000, 'Spear', 'Spear', 3, 2, '2025-05-05', 0.0, 0.0, 'Steam AppID: 3453000; Developer: Andrea Cavuoto; Publisher: Polyhedric Studio; Price: ¥ 42.00; Original genres: Action, Adventure, Indie; Free: False'),
(2003317000, 'Blades of Crossed Hearts', 'Blades of Crossed Hearts', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 3317000; Developer: Owen CMYK; Publisher: Owen CMYK; Price: Free; Original genres: Action, Indie; Free: False'),
(2003066000, 'Golel Demo', 'Golel Demo', 3, 2, '2024-07-08', 0.0, 0.0, 'Steam AppID: 3066000; Developer: Ofer Rubinstein; Publisher: Ofer Rubinstein; Price: Free; Original genres: Indie, RPG; Free: True'),
(2002950000, 'Ninja Stealth 5', 'Ninja Stealth 5', 3, 2, '2024-04-30', 0.0, 0.0, 'Steam AppID: 2950000; Developer: SC Jogos; Publisher: SC Jogos; Price: ¥ 30.00; Original genres: Casual, Indie, Strategy; Free: False');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2002720000, 'Neon Goddess', 'Neon Goddess', 3, 2, NULL, 0.0, 0.0, 'Steam AppID: 2720000; Developer: Cotton Cat Studios; Publisher: Cotton Cat Studios; Price: Free; Original genres: Action, Adventure, Indie; Free: False');

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000000010, 6, 0.85),
(2000000010, 28, 1.00),
(2000000020, 6, 0.85),
(2000000020, 28, 1.00),
(2000000030, 6, 0.85),
(2000000030, 28, 1.00),
(2000000040, 6, 0.85),
(2000000040, 28, 1.00),
(2000000050, 6, 0.85),
(2000000050, 28, 1.00),
(2000000060, 6, 0.85),
(2000000060, 28, 1.00),
(2000000070, 6, 0.85),
(2000000070, 28, 1.00),
(2000000080, 6, 0.85),
(2000000080, 28, 1.00),
(2000000100, 6, 0.85),
(2000000100, 28, 1.00),
(2000000130, 6, 0.85),
(2000000130, 28, 1.00),
(2000000150, 6, 0.85),
(2000000150, 28, 1.00),
(2000000220, 6, 0.85),
(2000000220, 28, 1.00),
(2000000240, 6, 0.85),
(2000000240, 28, 1.00),
(2000000280, 6, 0.85),
(2000000280, 28, 1.00),
(2000000300, 6, 0.85),
(2000000300, 28, 1.00),
(2000000320, 6, 0.85),
(2000000320, 28, 1.00),
(2000000340, 6, 0.85),
(2000000340, 28, 1.00),
(2000000360, 6, 0.85),
(2000000360, 28, 1.00),
(2000000380, 6, 0.85),
(2000000380, 28, 1.00),
(2000000400, 6, 0.85),
(2000000400, 20, 0.70),
(2000000400, 28, 1.00),
(2000000400, 29, 0.90),
(2000000410, 6, 0.85),
(2000000410, 20, 0.70),
(2000000410, 28, 1.00),
(2000000410, 29, 0.90),
(2000000420, 6, 0.85),
(2000000420, 28, 1.00),
(2000000440, 6, 0.85),
(2000000440, 28, 1.00),
(2000000500, 6, 0.85),
(2000000500, 28, 1.00),
(2000000550, 6, 0.85),
(2000000550, 28, 1.00),
(2000000570, 6, 0.85),
(2000000570, 27, 1.00),
(2000000570, 28, 1.00),
(2000000620, 6, 0.85),
(2000000620, 10, 1.00),
(2000000620, 20, 0.70),
(2000000620, 26, 0.90),
(2000000620, 28, 1.00),
(2000000620, 29, 0.90),
(2000000630, 6, 0.85),
(2000000630, 13, 0.85),
(2000000630, 28, 1.00),
(2000000730, 6, 0.85),
(2000000730, 28, 1.00),
(2000000870, 6, 0.85),
(2000000870, 28, 1.00),
(2000001200, 6, 0.85),
(2000001200, 28, 1.00),
(2000001230, 6, 0.85),
(2000001230, 28, 1.00),
(2000001250, 6, 0.85),
(2000001250, 28, 1.00),
(2000001280, 6, 0.85),
(2000001280, 19, 0.70),
(2000001280, 28, 1.00),
(2000001280, 31, 0.80),
(2000001300, 6, 0.85),
(2000001300, 28, 1.00),
(2000001500, 17, 0.80),
(2000001500, 27, 1.00),
(2000001500, 32, 0.70),
(2000001510, 17, 0.80),
(2000001510, 27, 1.00),
(2000001510, 32, 0.70),
(2000001520, 17, 0.80),
(2000001520, 27, 1.00),
(2000001520, 32, 0.70),
(2000001530, 17, 0.80),
(2000001530, 32, 0.70),
(2000001540, 17, 0.80),
(2000001540, 32, 0.70),
(2000001600, 27, 1.00),
(2000001610, 20, 0.80),
(2000001610, 26, 0.65),
(2000001610, 27, 1.00),
(2000001620, 27, 1.00),
(2000001630, 27, 1.00),
(2000001640, 27, 1.00),
(2000001670, 6, 0.85),
(2000001670, 13, 0.85),
(2000001670, 19, 0.70),
(2000001670, 27, 1.00),
(2000001670, 28, 1.00),
(2000001670, 31, 0.80),
(2000001690, 20, 0.80),
(2000001690, 26, 0.65),
(2000001690, 27, 1.00),
(2000001700, 11, 0.75),
(2000001700, 18, 0.85),
(2000001700, 31, 0.80),
(2000001710, 11, 0.75),
(2000001710, 18, 0.85),
(2000001710, 31, 0.80),
(2000001840, 17, 0.60),
(2000001900, 27, 1.00),
(2000001920, 11, 0.75),
(2000001920, 18, 0.85),
(2000001920, 31, 0.80),
(2000001930, 11, 0.75),
(2000001930, 18, 0.85),
(2000001930, 31, 0.80),
(2000002280, 6, 0.85),
(2000002280, 28, 1.00),
(2000003480, 4, 0.85),
(2000003480, 8, 0.70),
(2000003490, 4, 0.85),
(2000003490, 8, 0.70),
(2000003500, 4, 0.85),
(2000003500, 8, 0.70),
(2000003500, 21, 0.85),
(2000003510, 4, 0.85),
(2000003510, 8, 0.70),
(2000003520, 4, 0.85),
(2000003520, 8, 0.70),
(2000003520, 21, 0.85),
(2000003530, 4, 0.85),
(2000003530, 8, 0.70),
(2000003540, 4, 0.85),
(2000003540, 8, 0.70),
(2000003580, 4, 0.85),
(2000003580, 8, 0.70),
(2000003590, 16, 0.70),
(2000003590, 22, 0.75),
(2000003590, 27, 1.00),
(2000003600, 4, 0.85),
(2000003600, 8, 0.70),
(2000003610, 4, 0.85),
(2000003610, 8, 0.70),
(2000003610, 21, 0.85),
(2000003620, 4, 0.85),
(2000003620, 6, 0.85),
(2000003620, 8, 0.70),
(2000003620, 28, 1.00),
(2000003700, 6, 0.85),
(2000003700, 28, 1.00),
(2000003710, 6, 0.85);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000003710, 28, 1.00),
(2000003720, 27, 1.00),
(2000003730, 6, 0.85),
(2000003730, 28, 1.00),
(2000003800, 6, 0.85),
(2000003800, 28, 1.00),
(2000003810, 6, 0.85),
(2000003810, 28, 1.00),
(2000003820, 6, 0.85),
(2000003820, 28, 1.00),
(2000003830, 6, 0.85),
(2000003830, 28, 1.00),
(2000003850, 6, 0.85),
(2000003850, 28, 1.00),
(2000003900, 27, 1.00),
(2000003910, 27, 1.00),
(2000003920, 11, 0.75),
(2000003920, 18, 0.85),
(2000003920, 31, 0.80),
(2000003980, 27, 1.00),
(2000004000, 4, 0.85),
(2000004000, 8, 0.70),
(2000004000, 17, 0.80),
(2000004000, 19, 0.70),
(2000004000, 31, 0.80),
(2000004000, 32, 0.70),
(2000004100, 4, 0.85),
(2000004100, 8, 0.70),
(2000004100, 17, 0.80),
(2000004100, 27, 1.00),
(2000004100, 32, 0.70),
(2000004230, 6, 0.75),
(2000004230, 30, 0.80),
(2000004240, 6, 0.75),
(2000004240, 30, 0.80),
(2000004260, 6, 0.75),
(2000004260, 30, 0.80),
(2000004290, 6, 0.75),
(2000004290, 30, 0.80),
(2000004300, 6, 0.85),
(2000004300, 17, 0.80),
(2000004300, 28, 1.00),
(2000004300, 32, 0.70),
(2000004310, 6, 0.85),
(2000004310, 17, 0.80),
(2000004310, 28, 1.00),
(2000004310, 32, 0.70),
(2000004320, 6, 0.85),
(2000004320, 28, 1.00),
(2000004400, 19, 0.70),
(2000004400, 27, 1.00),
(2000004400, 31, 0.80),
(2000004410, 19, 0.70),
(2000004410, 27, 1.00),
(2000004410, 31, 0.80),
(2000004420, 11, 0.75),
(2000004420, 18, 0.85),
(2000004420, 31, 0.80),
(2000004440, 11, 0.75),
(2000004440, 18, 0.85),
(2000004440, 31, 0.80),
(2000004460, 19, 0.70),
(2000004460, 27, 1.00),
(2000004460, 31, 0.80),
(2000004470, 11, 0.75),
(2000004470, 18, 0.85),
(2000004470, 31, 0.80),
(2000004500, 6, 0.85),
(2000004500, 11, 0.75),
(2000004500, 18, 0.85),
(2000004500, 28, 1.00),
(2000004500, 31, 0.80),
(2000004520, 6, 0.85),
(2000004520, 13, 0.85),
(2000004520, 27, 1.00),
(2000004520, 28, 1.00),
(2000004530, 6, 0.85),
(2000004530, 13, 0.85),
(2000004530, 27, 1.00),
(2000004530, 28, 1.00),
(2000004560, 6, 0.85),
(2000004560, 27, 1.00),
(2000004560, 28, 1.00),
(2000004570, 13, 0.85),
(2000004570, 27, 1.00),
(2000004580, 13, 0.85),
(2000004580, 27, 1.00),
(2000004600, 10, 1.00),
(2000004600, 17, 0.80),
(2000004600, 26, 0.90),
(2000004600, 32, 0.70),
(2000004700, 13, 0.85),
(2000004700, 27, 1.00),
(2000004720, 6, 0.85),
(2000004720, 28, 1.00),
(2000004760, 13, 0.85),
(2000004760, 27, 1.00),
(2000004770, 13, 0.85),
(2000004770, 27, 1.00),
(2000004780, 13, 0.85),
(2000004780, 27, 1.00),
(2000004800, 27, 1.00),
(2000004810, 27, 1.00),
(2000004820, 27, 1.00),
(2000004850, 13, 0.85),
(2000004850, 27, 1.00),
(2000004870, 13, 0.85),
(2000004870, 27, 1.00),
(2000004880, 13, 0.85),
(2000004880, 27, 1.00),
(2000004890, 27, 1.00),
(2000004890, 28, 0.80),
(2000004890, 30, 0.65),
(2000004900, 4, 0.85),
(2000004900, 8, 0.70),
(2000004900, 17, 0.80),
(2000004900, 32, 0.70),
(2000004920, 6, 0.85),
(2000004920, 17, 0.80),
(2000004920, 27, 1.00),
(2000004920, 28, 1.00),
(2000004920, 32, 0.70),
(2000006010, 10, 1.00),
(2000006010, 26, 0.90),
(2000006270, 6, 0.75),
(2000006270, 30, 0.80),
(2000006290, 6, 0.85),
(2000006290, 28, 1.00),
(2000006300, 10, 1.00),
(2000006300, 11, 0.75),
(2000006300, 18, 0.85),
(2000006300, 26, 0.90),
(2000006300, 31, 0.80),
(2000006310, 6, 0.85),
(2000006310, 10, 1.00),
(2000006310, 11, 0.75),
(2000006310, 18, 0.85),
(2000006310, 26, 0.90),
(2000006310, 28, 1.00),
(2000006310, 31, 0.80),
(2000006320, 6, 0.85),
(2000006320, 10, 1.00),
(2000006320, 11, 0.75),
(2000006320, 18, 0.85),
(2000006320, 26, 0.90),
(2000006320, 28, 1.00),
(2000006320, 31, 0.80),
(2000006340, 11, 0.75),
(2000006340, 18, 0.85),
(2000006340, 30, 0.90),
(2000006340, 31, 0.80),
(2000006370, 6, 0.85),
(2000006370, 28, 1.00),
(2000006370, 30, 0.90),
(2000006370, 31, 0.75),
(2000006400, 6, 0.85),
(2000006400, 27, 1.00),
(2000006400, 28, 1.00),
(2000006410, 6, 0.85),
(2000006410, 28, 1.00);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000006420, 17, 0.80),
(2000006420, 19, 0.70),
(2000006420, 27, 1.00),
(2000006420, 31, 0.80),
(2000006420, 32, 0.70),
(2000006510, 6, 0.85),
(2000006510, 10, 1.00),
(2000006510, 26, 0.90),
(2000006510, 28, 1.00),
(2000006550, 6, 0.85),
(2000006550, 28, 1.00),
(2000006580, 6, 0.85),
(2000006580, 28, 1.00),
(2000006600, 4, 0.85),
(2000006600, 8, 0.70),
(2000006600, 17, 0.80),
(2000006600, 32, 0.70),
(2000006800, 6, 0.85),
(2000006800, 28, 1.00),
(2000006810, 6, 0.85),
(2000006810, 28, 1.00),
(2000006830, 27, 1.00),
(2000006840, 6, 0.85),
(2000006840, 28, 1.00),
(2000006850, 6, 0.85),
(2000006850, 28, 1.00),
(2000006860, 6, 0.85),
(2000006860, 28, 1.00),
(2000006870, 6, 0.85),
(2000006870, 28, 1.00),
(2000006870, 30, 0.65),
(2000006880, 6, 0.85),
(2000006880, 28, 1.00),
(2000006900, 6, 0.85),
(2000006900, 28, 1.00),
(2000006910, 6, 0.85),
(2000006910, 28, 1.00),
(2000006920, 6, 0.85),
(2000006920, 13, 0.85),
(2000006920, 28, 1.00),
(2000006930, 6, 0.85),
(2000006930, 28, 1.00),
(2000006940, 6, 0.85),
(2000006940, 28, 1.00),
(2000006940, 30, 0.65),
(2000006950, 6, 0.85),
(2000006950, 28, 1.00),
(2000006980, 6, 0.85),
(2000006980, 28, 1.00),
(2000007000, 6, 0.85),
(2000007000, 10, 1.00),
(2000007000, 26, 0.90),
(2000007000, 28, 1.00),
(2000007010, 6, 0.85),
(2000007010, 28, 1.00),
(2000007020, 6, 0.85),
(2000007020, 28, 1.00),
(2000007030, 6, 0.85),
(2000007030, 10, 1.00),
(2000007030, 26, 0.90),
(2000007030, 28, 1.00),
(2000007050, 6, 0.85),
(2000007050, 28, 1.00),
(2000007110, 11, 0.75),
(2000007110, 18, 0.85),
(2000007110, 31, 0.80),
(2000007200, 6, 0.75),
(2000007200, 30, 0.80),
(2000007210, 10, 1.00),
(2000007210, 26, 0.90),
(2000007220, 10, 1.00),
(2000007220, 26, 0.90),
(2000007230, 10, 1.00),
(2000007230, 26, 0.90),
(2000007260, 11, 0.75),
(2000007260, 18, 0.85),
(2000007260, 31, 0.80),
(2000007280, 11, 0.75),
(2000007280, 18, 0.85),
(2000007280, 31, 0.80),
(2000007340, 4, 0.85),
(2000007340, 8, 0.70),
(2000007340, 17, 0.80),
(2000007340, 32, 0.70),
(2000007400, 4, 0.85),
(2000007400, 8, 0.70),
(2000007410, 4, 0.85),
(2000007410, 8, 0.70),
(2000007420, 17, 0.80),
(2000007420, 32, 0.70),
(2000007430, 17, 0.80),
(2000007430, 32, 0.70),
(2000007440, 4, 0.85),
(2000007440, 8, 0.70),
(2000007450, 4, 0.85),
(2000007450, 8, 0.70),
(2000007470, 4, 0.85),
(2000007470, 8, 0.70),
(2000007470, 19, 0.70),
(2000007470, 31, 0.80),
(2000007490, 4, 0.85),
(2000007490, 8, 0.70),
(2000007490, 19, 0.70),
(2000007490, 31, 0.80),
(2000007510, 5, 0.45),
(2000007510, 6, 0.85),
(2000007510, 9, 0.45),
(2000007510, 10, 1.00),
(2000007510, 11, 0.75),
(2000007510, 18, 0.85),
(2000007510, 26, 0.90),
(2000007510, 28, 1.00),
(2000007510, 31, 0.80),
(2000007520, 11, 0.75),
(2000007520, 18, 0.85),
(2000007520, 31, 0.80),
(2000007530, 27, 1.00),
(2000007600, 27, 1.00),
(2000007670, 6, 0.85),
(2000007670, 11, 0.75),
(2000007670, 18, 0.85),
(2000007670, 28, 1.00),
(2000007670, 31, 0.80),
(2000007780, 19, 0.70),
(2000007780, 27, 1.00),
(2000007780, 31, 0.80),
(2000007800, 6, 0.85),
(2000007800, 16, 0.70),
(2000007800, 22, 0.75),
(2000007800, 28, 1.00),
(2000007810, 30, 0.80),
(2000007830, 13, 0.85),
(2000007830, 27, 1.00),
(2000007840, 6, 0.75),
(2000007840, 30, 0.80),
(2000007860, 6, 0.85),
(2000007860, 28, 1.00),
(2000007880, 19, 0.70),
(2000007880, 27, 1.00),
(2000007880, 31, 0.80),
(2000007890, 13, 0.85),
(2000007890, 27, 1.00),
(2000007900, 19, 0.70),
(2000007900, 31, 0.80),
(2000007910, 19, 0.70),
(2000007910, 31, 0.80),
(2000007940, 6, 0.85),
(2000007940, 13, 0.85),
(2000007940, 28, 1.00),
(2000007980, 6, 0.85),
(2000007980, 28, 1.00),
(2000007990, 6, 0.75),
(2000007990, 30, 0.80),
(2000008000, 6, 0.85),
(2000008000, 10, 1.00),
(2000008000, 26, 0.90),
(2000008000, 28, 1.00),
(2000008010, 13, 0.85),
(2000008010, 27, 1.00),
(2000008030, 6, 0.85);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000008030, 10, 1.00),
(2000008030, 26, 0.90),
(2000008030, 28, 1.00),
(2000008080, 6, 0.85),
(2000008080, 28, 1.00),
(2000008090, 6, 0.85),
(2000008090, 28, 1.00),
(2000008100, 6, 0.85),
(2000008100, 28, 1.00),
(2000008140, 6, 0.85),
(2000008140, 10, 1.00),
(2000008140, 26, 0.90),
(2000008140, 28, 1.00),
(2000008150, 6, 0.85),
(2000008150, 28, 1.00),
(2000008170, 6, 0.85),
(2000008170, 27, 1.00),
(2000008170, 28, 1.00),
(2000008170, 30, 0.65),
(2000008180, 6, 0.85),
(2000008180, 28, 1.00),
(2000008180, 30, 0.65),
(2000008190, 6, 0.85),
(2000008190, 10, 1.00),
(2000008190, 26, 0.90),
(2000008190, 28, 1.00),
(2000008200, 6, 0.85),
(2000008200, 10, 1.00),
(2000008200, 26, 0.90),
(2000008200, 28, 1.00),
(2000008210, 6, 0.85),
(2000008210, 10, 1.00),
(2000008210, 26, 0.90),
(2000008210, 28, 1.00),
(2000008220, 6, 0.85),
(2000008220, 10, 1.00),
(2000008220, 26, 0.90),
(2000008220, 28, 1.00),
(2000008230, 6, 0.85),
(2000008230, 10, 1.00),
(2000008230, 26, 0.90),
(2000008230, 28, 1.00),
(2000008240, 6, 0.85),
(2000008240, 10, 1.00),
(2000008240, 26, 0.90),
(2000008240, 28, 1.00),
(2000008250, 6, 0.85),
(2000008250, 10, 1.00),
(2000008250, 26, 0.90),
(2000008250, 28, 1.00),
(2000008260, 10, 1.00),
(2000008260, 26, 0.90),
(2000008270, 10, 1.00),
(2000008270, 26, 0.90),
(2000009900, 11, 0.75),
(2000009900, 18, 0.85),
(2000009900, 30, 0.90),
(2000009900, 31, 0.80),
(2000009940, 6, 0.85),
(2000009940, 10, 1.00),
(2000009940, 26, 0.90),
(2000009940, 28, 1.00),
(2000009950, 6, 0.85),
(2000009950, 10, 1.00),
(2000009950, 26, 0.90),
(2000009950, 28, 1.00),
(2000009960, 10, 1.00),
(2000009960, 26, 0.90),
(2000009970, 6, 0.85),
(2000009970, 28, 1.00),
(2000009980, 4, 0.85),
(2000009980, 8, 0.70),
(2000578080, 6, 0.85),
(2000578080, 10, 1.00),
(2000578080, 26, 0.90),
(2000578080, 28, 1.00),
(2000578080, 30, 0.90),
(2000578080, 31, 0.75),
(2000271590, 6, 0.85),
(2000271590, 10, 1.00),
(2000271590, 26, 0.90),
(2000271590, 28, 1.00),
(2000252490, 6, 0.85),
(2000252490, 10, 1.00),
(2000252490, 11, 0.75),
(2000252490, 17, 0.80),
(2000252490, 18, 0.85),
(2000252490, 26, 0.90),
(2000252490, 28, 1.00),
(2000252490, 30, 0.90),
(2000252490, 31, 0.80),
(2000252490, 32, 0.70),
(2000105600, 6, 0.85),
(2000105600, 10, 1.00),
(2000105600, 11, 0.75),
(2000105600, 17, 0.80),
(2000105600, 18, 0.85),
(2000105600, 26, 0.90),
(2000105600, 28, 1.00),
(2000105600, 31, 0.80),
(2000105600, 32, 0.70),
(2000381210, 6, 0.85),
(2000381210, 28, 1.00),
(2000322330, 6, 0.85),
(2000322330, 10, 1.00),
(2000322330, 11, 0.75),
(2000322330, 17, 0.80),
(2000322330, 18, 0.85),
(2000322330, 19, 0.70),
(2000322330, 26, 0.90),
(2000322330, 27, 1.00),
(2000322330, 28, 1.00),
(2000322330, 31, 0.80),
(2000322330, 32, 0.70),
(2000292030, 11, 0.75),
(2000292030, 18, 0.85),
(2000292030, 31, 0.80),
(2000413150, 11, 0.75),
(2000413150, 17, 0.80),
(2000413150, 18, 0.85),
(2000413150, 19, 0.70),
(2000413150, 31, 0.80),
(2000413150, 32, 0.70),
(2000359550, 6, 0.85),
(2000359550, 28, 1.00),
(2000739630, 6, 0.85),
(2000739630, 17, 0.80),
(2000739630, 26, 0.55),
(2000739630, 28, 1.00),
(2000739630, 32, 0.70),
(2001085660, 6, 0.85),
(2001085660, 10, 1.00),
(2001085660, 26, 0.90),
(2001085660, 28, 1.00),
(2001091500, 11, 0.75),
(2001091500, 18, 0.85),
(2001091500, 20, 0.75),
(2001091500, 23, 1.00),
(2001091500, 31, 0.80),
(2001229490, 6, 0.85),
(2001229490, 17, 0.80),
(2001229490, 26, 0.55),
(2001229490, 28, 1.00),
(2001229490, 32, 0.70),
(2001174180, 6, 0.85),
(2001174180, 10, 1.00),
(2001174180, 26, 0.90),
(2001174180, 28, 1.00),
(2001326470, 6, 0.85),
(2001326470, 10, 1.00),
(2001326470, 17, 0.80),
(2001326470, 19, 0.70),
(2001326470, 26, 0.90),
(2001326470, 28, 1.00),
(2001326470, 31, 0.80),
(2001326470, 32, 0.70),
(2001284210, 10, 1.00),
(2001284210, 11, 0.75),
(2001284210, 13, 0.85),
(2001284210, 18, 0.85);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2001284210, 26, 0.90),
(2001284210, 30, 0.90),
(2001284210, 31, 0.80),
(2001172470, 6, 0.85),
(2001172470, 10, 1.00),
(2001172470, 26, 0.90),
(2001172470, 28, 1.00),
(2001293830, 6, 0.75),
(2001293830, 30, 0.80),
(2001113000, 11, 0.75),
(2001113000, 18, 0.85),
(2001113000, 31, 0.80),
(2001332010, 10, 1.00),
(2001332010, 17, 0.80),
(2001332010, 26, 0.90),
(2001332010, 32, 0.70),
(2001222670, 4, 0.85),
(2001222670, 8, 0.70),
(2001222670, 10, 1.00),
(2001222670, 19, 0.70),
(2001222670, 26, 0.90),
(2001222670, 31, 0.80),
(2001328670, 6, 0.85),
(2001328670, 11, 0.75),
(2001328670, 18, 0.85),
(2001328670, 28, 1.00),
(2001328670, 31, 0.80),
(2001233570, 6, 0.85),
(2001233570, 10, 1.00),
(2001233570, 26, 0.90),
(2001233570, 28, 1.00),
(2001250410, 19, 0.70),
(2001250410, 31, 0.80),
(2001117090, 4, 0.85),
(2001117090, 8, 0.70),
(2001117090, 17, 0.80),
(2001117090, 19, 0.70),
(2001117090, 31, 0.80),
(2001117090, 32, 0.70),
(2001167630, 6, 0.85),
(2001167630, 17, 0.80),
(2001167630, 19, 0.70),
(2001167630, 27, 1.00),
(2001167630, 28, 1.00),
(2001167630, 31, 0.80),
(2001167630, 32, 0.70),
(2001145360, 6, 0.85),
(2001145360, 11, 0.75),
(2001145360, 17, 0.80),
(2001145360, 18, 0.85),
(2001145360, 28, 1.00),
(2001145360, 31, 0.80),
(2001145360, 32, 0.70),
(2001245620, 6, 0.85),
(2001245620, 11, 0.75),
(2001245620, 18, 0.85),
(2001245620, 28, 1.00),
(2001245620, 31, 0.80),
(2001447430, 13, 0.85),
(2001447430, 27, 0.55),
(2001426210, 6, 0.85),
(2001426210, 10, 1.00),
(2001426210, 26, 0.90),
(2001426210, 28, 1.00),
(2001404850, 17, 0.80),
(2001404850, 19, 0.70),
(2001404850, 27, 1.00),
(2001404850, 31, 0.80),
(2001404850, 32, 0.70),
(2001252330, 6, 0.85),
(2001252330, 28, 1.00),
(2001268000, 4, 0.85),
(2001268000, 8, 0.70),
(2001268000, 28, 0.80),
(2001268000, 30, 0.65),
(2001384160, 6, 0.85),
(2001384160, 28, 1.00),
(2001602440, 17, 0.80),
(2001602440, 32, 0.70),
(2001462040, 6, 0.85),
(2001462040, 10, 1.00),
(2001462040, 11, 0.75),
(2001462040, 18, 0.85),
(2001462040, 26, 0.90),
(2001462040, 28, 1.00),
(2001462040, 31, 0.80),
(2001346480, 27, 1.00),
(2001346480, 30, 0.80),
(2001291340, 4, 0.85),
(2001291340, 8, 0.70),
(2001291340, 17, 0.80),
(2001291340, 19, 0.70),
(2001291340, 31, 0.80),
(2001291340, 32, 0.70),
(2001261310, 4, 0.85),
(2001261310, 8, 0.70),
(2001261310, 17, 0.80),
(2001261310, 27, 1.00),
(2001261310, 29, 0.90),
(2001261310, 32, 0.70),
(2001217060, 6, 0.85),
(2001217060, 10, 1.00),
(2001217060, 11, 0.75),
(2001217060, 17, 0.80),
(2001217060, 18, 0.85),
(2001217060, 26, 0.90),
(2001217060, 28, 1.00),
(2001217060, 31, 0.80),
(2001217060, 32, 0.70),
(2001687950, 11, 0.75),
(2001687950, 18, 0.85),
(2001687950, 31, 0.80),
(2001659040, 6, 0.85),
(2001659040, 10, 1.00),
(2001659040, 26, 0.90),
(2001659040, 28, 1.00),
(2001599660, 10, 1.00),
(2001599660, 26, 0.90),
(2001505500, 6, 0.85),
(2001505500, 11, 0.75),
(2001505500, 17, 0.80),
(2001505500, 18, 0.85),
(2001505500, 28, 1.00),
(2001505500, 31, 0.80),
(2001505500, 32, 0.70),
(2001483190, 6, 0.85),
(2001483190, 10, 1.00),
(2001483190, 17, 0.80),
(2001483190, 26, 0.90),
(2001483190, 28, 1.00),
(2001483190, 32, 0.70),
(2001386870, 10, 1.00),
(2001386870, 26, 0.90),
(2001324410, 6, 0.75),
(2001324410, 17, 0.80),
(2001324410, 19, 0.70),
(2001324410, 30, 0.80),
(2001324410, 31, 0.80),
(2001324410, 32, 0.70),
(2001291610, 17, 0.80),
(2001291610, 20, 0.80),
(2001291610, 26, 0.65),
(2001291610, 27, 1.00),
(2001291610, 32, 0.70),
(2001719660, 4, 0.85),
(2001719660, 8, 0.70),
(2001719660, 10, 1.00),
(2001719660, 17, 0.80),
(2001719660, 26, 0.90),
(2001719660, 32, 0.70),
(2001665460, 19, 0.70),
(2001665460, 30, 0.80),
(2001665460, 31, 0.80),
(2001517290, 4, 0.85),
(2001517290, 6, 0.85),
(2001517290, 8, 0.70),
(2001517290, 10, 1.00),
(2001517290, 26, 0.90),
(2001517290, 28, 1.00),
(2001517290, 30, 0.65);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2001469750, 4, 0.85),
(2001469750, 8, 0.70),
(2001469750, 10, 1.00),
(2001469750, 17, 0.80),
(2001469750, 26, 0.90),
(2001469750, 32, 0.70),
(2001424210, 4, 0.85),
(2001424210, 8, 0.70),
(2001424210, 10, 1.00),
(2001424210, 17, 0.80),
(2001424210, 26, 0.90),
(2001424210, 27, 1.00),
(2001424210, 32, 0.70),
(2001384520, 4, 0.85),
(2001384520, 8, 0.70),
(2001384520, 10, 1.00),
(2001384520, 17, 0.80),
(2001384520, 26, 0.90),
(2001384520, 32, 0.70),
(2001307550, 6, 0.85),
(2001307550, 10, 1.00),
(2001307550, 11, 0.75),
(2001307550, 17, 0.80),
(2001307550, 18, 0.85),
(2001307550, 26, 0.90),
(2001307550, 28, 1.00),
(2001307550, 31, 0.80),
(2001307550, 32, 0.70),
(2001761390, 6, 0.85),
(2001761390, 28, 1.00),
(2001708110, 4, 0.85),
(2001708110, 8, 0.70),
(2001708110, 10, 1.00),
(2001708110, 17, 0.80),
(2001708110, 26, 0.90),
(2001708110, 32, 0.70),
(2001680140, 4, 0.85),
(2001680140, 6, 0.85),
(2001680140, 8, 0.70),
(2001680140, 17, 0.80),
(2001680140, 28, 1.00),
(2001680140, 30, 0.65),
(2001680140, 32, 0.70),
(2001527590, 11, 0.75),
(2001527590, 17, 0.80),
(2001527590, 18, 0.85),
(2001527590, 27, 1.00),
(2001527590, 31, 0.80),
(2001527590, 32, 0.70),
(2001477590, 4, 0.85),
(2001477590, 6, 0.85),
(2001477590, 8, 0.70),
(2001477590, 28, 1.00),
(2001477590, 30, 0.80),
(2001344620, 4, 0.85),
(2001344620, 6, 0.85),
(2001344620, 8, 0.70),
(2001344620, 27, 1.00),
(2001344620, 28, 1.00),
(2001344620, 30, 0.90),
(2001344620, 31, 0.75),
(2001817070, 4, 0.85),
(2001817070, 6, 0.85),
(2001817070, 8, 0.70),
(2001817070, 10, 1.00),
(2001817070, 26, 0.90),
(2001817070, 28, 1.00),
(2001750000, 4, 0.85),
(2001750000, 8, 0.70),
(2001750000, 17, 0.80),
(2001750000, 32, 0.70),
(2001693980, 6, 0.85),
(2001693980, 10, 1.00),
(2001693980, 20, 0.80),
(2001693980, 26, 0.90),
(2001693980, 28, 1.00),
(2001625720, 10, 1.00),
(2001625720, 11, 0.75),
(2001625720, 17, 0.80),
(2001625720, 18, 0.85),
(2001625720, 26, 0.90),
(2001625720, 31, 0.80),
(2001625720, 32, 0.70),
(2001432880, 6, 0.85),
(2001432880, 27, 1.00),
(2001432880, 28, 1.00),
(2001346040, 6, 0.85),
(2001346040, 11, 0.75),
(2001346040, 17, 0.80),
(2001346040, 18, 0.85),
(2001346040, 28, 1.00),
(2001346040, 31, 0.80),
(2001346040, 32, 0.70),
(2001850570, 6, 0.85),
(2001850570, 10, 1.00),
(2001850570, 26, 0.90),
(2001850570, 28, 1.00),
(2001784570, 19, 0.70),
(2001784570, 31, 0.80),
(2001722820, 6, 0.85),
(2001722820, 17, 0.80),
(2001722820, 28, 1.00),
(2001722820, 32, 0.70),
(2001638380, 11, 0.75),
(2001638380, 18, 0.85),
(2001638380, 31, 0.80),
(2001566460, 6, 0.85),
(2001566460, 10, 1.00),
(2001566460, 17, 0.80),
(2001566460, 26, 0.90),
(2001566460, 28, 1.00),
(2001566460, 32, 0.70),
(2001442840, 6, 0.85),
(2001442840, 10, 1.00),
(2001442840, 17, 0.80),
(2001442840, 26, 0.90),
(2001442840, 28, 1.00),
(2001442840, 32, 0.70),
(2001400280, 19, 0.70),
(2001400280, 31, 0.80),
(2001341270, 4, 0.85),
(2001341270, 6, 0.75),
(2001341270, 8, 0.70),
(2001341270, 10, 1.00),
(2001341270, 19, 0.70),
(2001341270, 26, 0.90),
(2001341270, 30, 0.80),
(2001341270, 31, 0.80),
(2001835240, 6, 0.85),
(2001835240, 17, 0.80),
(2001835240, 28, 1.00),
(2001835240, 32, 0.70),
(2001677360, 6, 0.85),
(2001677360, 17, 0.80),
(2001677360, 28, 1.00),
(2001677360, 32, 0.70),
(2001594560, 17, 0.80),
(2001594560, 32, 0.70),
(2001451940, 10, 1.00),
(2001451940, 17, 0.80),
(2001451940, 26, 0.90),
(2001451940, 32, 0.70),
(2001353840, 13, 0.85),
(2001353840, 17, 0.60),
(2001353840, 27, 0.55),
(2001324710, 4, 0.85),
(2001324710, 6, 0.85),
(2001324710, 8, 0.70),
(2001324710, 17, 0.80),
(2001324710, 28, 1.00),
(2001324710, 32, 0.70),
(2001932050, 27, 1.00),
(2001799260, 4, 0.85),
(2001799260, 8, 0.70),
(2001621320, 6, 0.75),
(2001621320, 19, 0.70),
(2001621320, 30, 0.80),
(2001621320, 31, 0.80),
(2001465740, 6, 0.85),
(2001465740, 10, 1.00);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2001465740, 17, 0.80),
(2001465740, 26, 0.90),
(2001465740, 28, 1.00),
(2001465740, 31, 0.70),
(2001465740, 32, 0.70),
(2001417170, 27, 1.00),
(2001334030, 4, 0.85),
(2001334030, 6, 0.85),
(2001334030, 8, 0.70),
(2001334030, 17, 0.80),
(2001334030, 28, 1.00),
(2001334030, 32, 0.70),
(2001966720, 6, 0.85),
(2001966720, 10, 1.00),
(2001966720, 17, 0.80),
(2001966720, 26, 0.90),
(2001966720, 28, 1.00),
(2001966720, 32, 0.70),
(2001893370, 6, 0.85),
(2001893370, 10, 1.00),
(2001893370, 13, 0.85),
(2001893370, 17, 0.80),
(2001893370, 26, 0.90),
(2001893370, 28, 1.00),
(2001893370, 32, 0.70),
(2001829500, 4, 0.85),
(2001829500, 8, 0.70),
(2001737030, 11, 0.75),
(2001737030, 17, 0.80),
(2001737030, 18, 0.85),
(2001737030, 31, 0.80),
(2001737030, 32, 0.70),
(2001477460, 6, 0.85),
(2001477460, 10, 1.00),
(2001477460, 11, 0.75),
(2001477460, 18, 0.85),
(2001477460, 26, 0.90),
(2001477460, 28, 1.00),
(2001477460, 31, 0.80),
(2001428290, 4, 0.85),
(2001428290, 8, 0.70),
(2001428290, 10, 1.00),
(2001428290, 17, 0.80),
(2001428290, 19, 0.70),
(2001428290, 26, 0.90),
(2001428290, 27, 1.00),
(2001428290, 31, 0.80),
(2001428290, 32, 0.70),
(2001376970, 10, 1.00),
(2001376970, 11, 0.75),
(2001376970, 17, 0.80),
(2001376970, 18, 0.85),
(2001376970, 26, 0.90),
(2001376970, 31, 0.80),
(2001376970, 32, 0.70),
(2001342060, 6, 0.85),
(2001342060, 10, 1.00),
(2001342060, 11, 0.75),
(2001342060, 18, 0.85),
(2001342060, 26, 0.90),
(2001342060, 28, 1.00),
(2001342060, 31, 0.80),
(2001853410, 4, 0.85),
(2001853410, 8, 0.70),
(2001853410, 17, 0.80),
(2001853410, 32, 0.70),
(2001679060, 10, 1.00),
(2001679060, 11, 0.75),
(2001679060, 17, 0.80),
(2001679060, 18, 0.85),
(2001679060, 19, 0.70),
(2001679060, 26, 0.90),
(2001679060, 27, 1.00),
(2001679060, 31, 0.80),
(2001679060, 32, 0.70),
(2001493750, 6, 0.85),
(2001493750, 28, 1.00),
(2001439570, 11, 0.75),
(2001439570, 17, 0.80),
(2001439570, 18, 0.85),
(2001439570, 27, 1.00),
(2001439570, 31, 0.80),
(2001439570, 32, 0.70),
(2001354080, 4, 0.85),
(2001354080, 5, 0.70),
(2001354080, 8, 0.70),
(2001354080, 10, 1.00),
(2001354080, 17, 0.80),
(2001354080, 22, 0.85),
(2001354080, 26, 0.90),
(2001354080, 32, 0.70),
(2001707990, 6, 0.85),
(2001707990, 10, 1.00),
(2001707990, 26, 0.90),
(2001707990, 28, 1.00),
(2001621140, 4, 0.85),
(2001621140, 8, 0.70),
(2001621140, 10, 1.00),
(2001621140, 17, 0.80),
(2001621140, 26, 0.90),
(2001621140, 32, 0.70),
(2001452110, 27, 1.00),
(2001402620, 10, 1.00),
(2001402620, 17, 0.80),
(2001402620, 26, 0.90),
(2001402620, 32, 0.70),
(2001368160, 6, 0.85),
(2001368160, 11, 0.75),
(2001368160, 17, 0.80),
(2001368160, 18, 0.85),
(2001368160, 19, 0.70),
(2001368160, 27, 1.00),
(2001368160, 28, 1.00),
(2001368160, 31, 0.80),
(2001368160, 32, 0.70),
(2001985660, 6, 0.85),
(2001985660, 17, 0.80),
(2001985660, 28, 1.00),
(2001985660, 32, 0.70),
(2001641120, 4, 0.85),
(2001641120, 8, 0.70),
(2001641120, 10, 1.00),
(2001641120, 11, 0.75),
(2001641120, 17, 0.80),
(2001641120, 18, 0.85),
(2001641120, 19, 0.70),
(2001641120, 26, 0.90),
(2001641120, 31, 0.80),
(2001641120, 32, 0.70),
(2001418010, 10, 1.00),
(2001418010, 11, 0.75),
(2001418010, 17, 0.80),
(2001418010, 18, 0.85),
(2001418010, 26, 0.90),
(2001418010, 31, 0.80),
(2001418010, 32, 0.70),
(2001379900, 11, 0.75),
(2001379900, 18, 0.85),
(2001379900, 27, 1.00),
(2001379900, 31, 0.80),
(2001847160, 10, 1.00),
(2001847160, 26, 0.90),
(2001756810, 4, 0.85),
(2001756810, 6, 0.85),
(2001756810, 8, 0.70),
(2001756810, 17, 0.80),
(2001756810, 28, 1.00),
(2001756810, 32, 0.70),
(2001671820, 6, 0.75),
(2001671820, 30, 0.80),
(2001581480, 4, 0.85),
(2001581480, 6, 0.85),
(2001581480, 8, 0.70),
(2001581480, 17, 0.80),
(2001581480, 28, 1.00),
(2001581480, 32, 0.70),
(2001497750, 4, 0.85),
(2001497750, 6, 0.85),
(2001497750, 8, 0.70),
(2001497750, 17, 0.80);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2001497750, 28, 1.00),
(2001497750, 32, 0.70),
(2002052990, 17, 0.80),
(2002052990, 19, 0.70),
(2002052990, 27, 1.00),
(2002052990, 31, 0.80),
(2002052990, 32, 0.70),
(2001964830, 4, 0.85),
(2001964830, 6, 0.85),
(2001964830, 8, 0.70),
(2001964830, 10, 1.00),
(2001964830, 17, 0.80),
(2001964830, 26, 0.90),
(2001964830, 28, 1.00),
(2001964830, 32, 0.70),
(2001879030, 10, 1.00),
(2001879030, 17, 0.80),
(2001879030, 26, 0.90),
(2001879030, 32, 0.70),
(2001693640, 10, 1.00),
(2001693640, 11, 0.75),
(2001693640, 17, 0.80),
(2001693640, 18, 0.85),
(2001693640, 26, 0.90),
(2001693640, 31, 0.80),
(2001693640, 32, 0.70),
(2001602050, 4, 0.85),
(2001602050, 8, 0.70),
(2001602050, 17, 0.80),
(2001602050, 31, 0.70),
(2001602050, 32, 0.70),
(2001403040, 4, 0.85),
(2001403040, 8, 0.70),
(2001403040, 31, 0.70),
(2002214620, 11, 0.75),
(2002214620, 18, 0.85),
(2002214620, 31, 0.80),
(2002002010, 4, 0.85),
(2002002010, 8, 0.70),
(2001916690, 4, 0.85),
(2001916690, 8, 0.70),
(2001916690, 10, 1.00),
(2001916690, 19, 0.70),
(2001916690, 26, 0.90),
(2001916690, 31, 0.80),
(2001631170, 5, 0.70),
(2001631170, 16, 0.90),
(2001631170, 17, 0.80),
(2001631170, 22, 0.85),
(2001631170, 32, 0.70),
(2001467580, 17, 0.80),
(2001467580, 19, 0.70),
(2001467580, 31, 0.80),
(2001467580, 32, 0.70),
(2001418090, 4, 0.85),
(2001418090, 8, 0.70),
(2001418090, 17, 0.80),
(2001418090, 19, 0.70),
(2001418090, 31, 0.80),
(2001418090, 32, 0.70),
(2002143960, 11, 0.75),
(2002143960, 17, 0.80),
(2002143960, 18, 0.85),
(2002143960, 27, 1.00),
(2002143960, 31, 0.80),
(2002143960, 32, 0.70),
(2001951870, 11, 0.75),
(2001951870, 17, 0.80),
(2001951870, 18, 0.85),
(2001951870, 27, 1.00),
(2001951870, 31, 0.80),
(2001951870, 32, 0.70),
(2001848870, 6, 0.85),
(2001848870, 10, 1.00),
(2001848870, 26, 0.90),
(2001848870, 28, 1.00),
(2001757350, 6, 0.85),
(2001757350, 10, 1.00),
(2001757350, 26, 0.90),
(2001757350, 28, 1.00),
(2001666310, 17, 0.80),
(2001666310, 32, 0.70),
(2002079430, 4, 0.85),
(2002079430, 8, 0.70),
(2002079430, 17, 0.80),
(2002079430, 32, 0.70),
(2001869460, 10, 1.00),
(2001869460, 17, 0.80),
(2001869460, 26, 0.90),
(2001869460, 32, 0.70),
(2001771380, 10, 1.00),
(2001771380, 17, 0.80),
(2001771380, 26, 0.90),
(2001771380, 32, 0.70),
(2001678810, 6, 0.85),
(2001678810, 17, 0.80),
(2001678810, 27, 1.00),
(2001678810, 28, 1.00),
(2001678810, 32, 0.70),
(2001447460, 10, 1.00),
(2001447460, 11, 0.75),
(2001447460, 17, 0.80),
(2001447460, 18, 0.85),
(2001447460, 26, 0.90),
(2001447460, 27, 1.00),
(2001447460, 31, 0.80),
(2001447460, 32, 0.70),
(2002352740, 30, 0.80),
(2002227130, 11, 0.75),
(2002227130, 17, 0.80),
(2002227130, 18, 0.85),
(2002227130, 27, 1.00),
(2002227130, 31, 0.80),
(2002227130, 32, 0.70),
(2001642620, 11, 0.75),
(2001642620, 18, 0.85),
(2001642620, 31, 0.80),
(2002199000, 10, 1.00),
(2002199000, 17, 0.80),
(2002199000, 26, 0.90),
(2002199000, 32, 0.70),
(2002093000, 17, 0.80),
(2002093000, 19, 0.70),
(2002093000, 27, 1.00),
(2002093000, 31, 0.80),
(2002093000, 32, 0.70),
(2000212680, 17, 0.80),
(2000212680, 19, 0.70),
(2000212680, 27, 1.00),
(2000212680, 31, 0.80),
(2000212680, 32, 0.70),
(2000218620, 6, 0.85),
(2000218620, 11, 0.75),
(2000218620, 18, 0.85),
(2000218620, 28, 1.00),
(2000218620, 31, 0.80),
(2000219740, 10, 1.00),
(2000219740, 17, 0.80),
(2000219740, 19, 0.70),
(2000219740, 26, 0.90),
(2000219740, 31, 0.80),
(2000219740, 32, 0.70),
(2000220160, 6, 0.85),
(2000220160, 28, 1.00),
(2000220160, 30, 0.80),
(2000221380, 27, 1.00),
(2000222640, 10, 1.00),
(2000222640, 26, 0.90),
(2000222640, 27, 1.00),
(2000223730, 6, 0.85),
(2000223730, 10, 1.00),
(2000223730, 17, 0.80),
(2000223730, 26, 0.90),
(2000223730, 28, 1.00),
(2000223730, 32, 0.70),
(2000225260, 6, 0.85),
(2000225260, 10, 1.00),
(2000225260, 26, 0.90),
(2000225260, 27, 1.00),
(2000225260, 28, 1.00);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000226860, 27, 1.00),
(2000228280, 10, 1.00),
(2000228280, 11, 0.75),
(2000228280, 18, 0.85),
(2000228280, 26, 0.90),
(2000228280, 31, 0.80),
(2000229580, 10, 1.00),
(2000229580, 17, 0.80),
(2000229580, 26, 0.90),
(2000229580, 32, 0.70),
(2000231430, 27, 1.00),
(2000233270, 6, 0.85),
(2000233270, 10, 1.00),
(2000233270, 26, 0.90),
(2000233270, 28, 1.00),
(2000236870, 6, 0.85),
(2000236870, 28, 1.00),
(2000242530, 6, 0.85),
(2000242530, 28, 1.00),
(2000244450, 6, 0.85),
(2000244450, 13, 0.85),
(2000244450, 19, 0.70),
(2000244450, 27, 1.00),
(2000244450, 28, 1.00),
(2000244450, 31, 0.80),
(2000246420, 27, 1.00),
(2000250420, 6, 0.85),
(2000250420, 10, 1.00),
(2000250420, 11, 0.75),
(2000250420, 17, 0.80),
(2000250420, 18, 0.85),
(2000250420, 26, 0.90),
(2000250420, 28, 1.00),
(2000250420, 30, 0.90),
(2000250420, 31, 0.80),
(2000250420, 32, 0.70),
(2000252390, 13, 0.85),
(2000252390, 17, 0.80),
(2000252390, 19, 0.70),
(2000252390, 27, 1.00),
(2000252390, 31, 0.80),
(2000252390, 32, 0.70),
(2000254200, 4, 0.85),
(2000254200, 8, 0.70),
(2000254200, 10, 1.00),
(2000254200, 11, 0.75),
(2000254200, 17, 0.80),
(2000254200, 18, 0.85),
(2000254200, 19, 0.70),
(2000254200, 26, 0.90),
(2000254200, 27, 1.00),
(2000254200, 31, 0.80),
(2000254200, 32, 0.70),
(2000260330, 6, 0.85),
(2000260330, 17, 0.80),
(2000260330, 27, 1.00),
(2000260330, 28, 1.00),
(2000260330, 32, 0.70),
(2000262410, 4, 0.85),
(2000262410, 6, 0.85),
(2000262410, 8, 0.70),
(2000262410, 17, 0.80),
(2000262410, 19, 0.70),
(2000262410, 27, 1.00),
(2000262410, 28, 1.00),
(2000262410, 31, 0.80),
(2000262410, 32, 0.70),
(2000264460, 6, 0.85),
(2000264460, 10, 1.00),
(2000264460, 17, 0.80),
(2000264460, 26, 0.90),
(2000264460, 28, 1.00),
(2000264460, 32, 0.70),
(2000268650, 6, 0.85),
(2000268650, 10, 1.00),
(2000268650, 17, 0.80),
(2000268650, 19, 0.70),
(2000268650, 26, 0.90),
(2000268650, 27, 1.00),
(2000268650, 28, 1.00),
(2000268650, 31, 0.80),
(2000268650, 32, 0.70),
(2000270790, 10, 1.00),
(2000270790, 11, 0.75),
(2000270790, 17, 0.80),
(2000270790, 18, 0.85),
(2000270790, 26, 0.90),
(2000270790, 27, 1.00),
(2000270790, 31, 0.80),
(2000270790, 32, 0.70),
(2000272920, 6, 0.85),
(2000272920, 17, 0.80),
(2000272920, 26, 0.55),
(2000272920, 28, 1.00),
(2000272920, 30, 0.80),
(2000272920, 32, 0.70),
(2000275080, 4, 0.85),
(2000275080, 8, 0.70),
(2000275080, 17, 0.80),
(2000275080, 19, 0.70),
(2000275080, 31, 0.80),
(2000275080, 32, 0.70),
(2000279460, 30, 0.80),
(2000286140, 10, 1.00),
(2000286140, 17, 0.80),
(2000286140, 26, 0.90),
(2000286140, 32, 0.70),
(2000297720, 10, 1.00),
(2000297720, 17, 0.80),
(2000297720, 26, 0.90),
(2000297720, 32, 0.70),
(2000304950, 4, 0.85),
(2000304950, 8, 0.70),
(2000304950, 10, 1.00),
(2000304950, 11, 0.75),
(2000304950, 17, 0.80),
(2000304950, 18, 0.85),
(2000304950, 19, 0.70),
(2000304950, 26, 0.90),
(2000304950, 31, 0.80),
(2000304950, 32, 0.70),
(2000309870, 6, 0.85),
(2000309870, 28, 1.00),
(2000312360, 13, 0.85),
(2000312360, 19, 0.70),
(2000312360, 27, 1.00),
(2000312360, 31, 0.80),
(2000325160, 10, 1.00),
(2000325160, 17, 0.80),
(2000325160, 20, 0.80),
(2000325160, 26, 0.90),
(2000325160, 32, 0.70),
(2000330420, 10, 1.00),
(2000330420, 26, 0.90),
(2000349460, 4, 0.85),
(2000349460, 6, 0.85),
(2000349460, 8, 0.70),
(2000349460, 10, 1.00),
(2000349460, 11, 0.75),
(2000349460, 17, 0.80),
(2000349460, 18, 0.85),
(2000349460, 26, 0.90),
(2000349460, 27, 1.00),
(2000349460, 28, 1.00),
(2000349460, 31, 0.80),
(2000349460, 32, 0.70),
(2000355080, 4, 0.85),
(2000355080, 6, 0.85),
(2000355080, 8, 0.70),
(2000355080, 17, 0.80),
(2000355080, 28, 1.00),
(2000355080, 32, 0.70),
(2000357920, 6, 0.85),
(2000357920, 17, 0.80),
(2000357920, 19, 0.70),
(2000357920, 26, 0.55),
(2000357920, 28, 1.00),
(2000357920, 31, 0.80),
(2000357920, 32, 0.70),
(2000363660, 19, 0.70);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000363660, 31, 0.80),
(2000378360, 17, 0.80),
(2000378360, 19, 0.70),
(2000378360, 26, 0.55),
(2000378360, 27, 1.00),
(2000378360, 31, 0.80),
(2000378360, 32, 0.70),
(2000384380, 10, 1.00),
(2000384380, 26, 0.90),
(2000390480, 4, 0.85),
(2000390480, 8, 0.70),
(2000390480, 10, 1.00),
(2000390480, 17, 0.80),
(2000390480, 26, 0.90),
(2000390480, 32, 0.70),
(2000396660, 10, 1.00),
(2000396660, 11, 0.75),
(2000396660, 17, 0.80),
(2000396660, 18, 0.85),
(2000396660, 26, 0.90),
(2000396660, 27, 1.00),
(2000396660, 31, 0.80),
(2000396660, 32, 0.70),
(2000399780, 10, 1.00),
(2000399780, 17, 0.80),
(2000399780, 26, 0.90),
(2000399780, 32, 0.70),
(2000406080, 4, 0.85),
(2000406080, 8, 0.70),
(2000406080, 13, 0.85),
(2000406080, 17, 0.80),
(2000406080, 19, 0.70),
(2000406080, 27, 1.00),
(2000406080, 31, 0.80),
(2000406080, 32, 0.70),
(2000412460, 17, 0.80),
(2000412460, 19, 0.70),
(2000412460, 27, 1.00),
(2000412460, 31, 0.80),
(2000412460, 32, 0.70),
(2000415680, 19, 0.70),
(2000415680, 27, 1.00),
(2000415680, 31, 0.80),
(2000422180, 10, 1.00),
(2000422180, 17, 0.80),
(2000422180, 26, 0.90),
(2000422180, 27, 1.00),
(2000422180, 32, 0.70),
(2000425460, 10, 1.00),
(2000425460, 11, 0.75),
(2000425460, 18, 0.85),
(2000425460, 26, 0.90),
(2000425460, 27, 1.00),
(2000425460, 31, 0.80),
(2000428760, 4, 0.85),
(2000428760, 6, 0.85),
(2000428760, 8, 0.70),
(2000428760, 17, 0.80),
(2000428760, 28, 1.00),
(2000428760, 32, 0.70),
(2000435420, 6, 0.85),
(2000435420, 28, 1.00),
(2000438780, 6, 0.85),
(2000438780, 10, 1.00),
(2000438780, 17, 0.80),
(2000438780, 26, 0.90),
(2000438780, 28, 1.00),
(2000438780, 32, 0.70),
(2000448980, 4, 0.85),
(2000448980, 8, 0.70),
(2000448980, 10, 1.00),
(2000448980, 26, 0.90),
(2000448980, 31, 0.70),
(2000452420, 6, 0.85),
(2000452420, 28, 1.00),
(2000459360, 11, 0.75),
(2000459360, 18, 0.85),
(2000459360, 30, 0.90),
(2000459360, 31, 0.80),
(2000462860, 6, 0.85),
(2000462860, 11, 0.75),
(2000462860, 17, 0.80),
(2000462860, 18, 0.85),
(2000462860, 28, 1.00),
(2000462860, 31, 0.80),
(2000462860, 32, 0.70),
(2000466380, 6, 0.85),
(2000466380, 10, 1.00),
(2000466380, 11, 0.75),
(2000466380, 18, 0.85),
(2000466380, 26, 0.90),
(2000466380, 28, 1.00),
(2000466380, 31, 0.80),
(2000469920, 11, 0.75),
(2000469920, 17, 0.80),
(2000469920, 18, 0.85),
(2000469920, 19, 0.70),
(2000469920, 30, 0.90),
(2000469920, 31, 0.80),
(2000469920, 32, 0.70),
(2000473480, 4, 0.85),
(2000473480, 6, 0.85),
(2000473480, 8, 0.70),
(2000473480, 10, 1.00),
(2000473480, 17, 0.80),
(2000473480, 26, 0.90),
(2000473480, 28, 1.00),
(2000473480, 32, 0.70),
(2000491580, 4, 0.85),
(2000491580, 8, 0.70),
(2000510180, 6, 0.85),
(2000510180, 27, 1.00),
(2000510180, 28, 1.00),
(2000513960, 6, 0.85),
(2000513960, 17, 0.80),
(2000513960, 28, 1.00),
(2000513960, 32, 0.70),
(2000517760, 4, 0.85),
(2000517760, 8, 0.70),
(2000517760, 27, 1.00),
(2000521580, 17, 0.80),
(2000521580, 32, 0.70),
(2000525420, 17, 0.55),
(2000529280, 4, 0.85),
(2000529280, 6, 0.85),
(2000529280, 8, 0.70),
(2000529280, 10, 1.00),
(2000529280, 11, 0.75),
(2000529280, 18, 0.85),
(2000529280, 19, 0.70),
(2000529280, 26, 0.90),
(2000529280, 27, 1.00),
(2000529280, 28, 1.00),
(2000529280, 31, 0.80),
(2000537060, 19, 0.70),
(2000537060, 26, 0.55),
(2000537060, 31, 0.80),
(2000552860, 11, 0.75),
(2000552860, 17, 0.80),
(2000552860, 18, 0.85),
(2000552860, 27, 1.00),
(2000552860, 31, 0.80),
(2000552860, 32, 0.70),
(2000556860, 17, 0.80),
(2000556860, 19, 0.70),
(2000556860, 27, 1.00),
(2000556860, 31, 0.80),
(2000556860, 32, 0.70),
(2000564920, 4, 0.85),
(2000564920, 8, 0.70),
(2000564920, 16, 0.90),
(2000564920, 17, 0.80),
(2000564920, 22, 0.75),
(2000564920, 30, 0.80),
(2000564920, 32, 0.70),
(2000568980, 6, 0.85),
(2000568980, 28, 1.00),
(2000573060, 4, 0.85),
(2000573060, 8, 0.70),
(2000573060, 17, 0.80);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000573060, 27, 1.00),
(2000573060, 32, 0.70),
(2000577160, 4, 0.85),
(2000577160, 6, 0.85),
(2000577160, 8, 0.70),
(2000577160, 17, 0.80),
(2000577160, 28, 1.00),
(2000577160, 32, 0.70),
(2000585420, 6, 0.85),
(2000585420, 10, 1.00),
(2000585420, 17, 0.80),
(2000585420, 19, 0.70),
(2000585420, 26, 0.90),
(2000585420, 28, 1.00),
(2000585420, 30, 0.80),
(2000585420, 31, 0.80),
(2000585420, 32, 0.70),
(2000602180, 4, 0.85),
(2000602180, 8, 0.70),
(2000602180, 19, 0.70),
(2000602180, 26, 0.55),
(2000602180, 27, 1.00),
(2000602180, 31, 0.80),
(2000610680, 4, 0.85),
(2000610680, 6, 0.85),
(2000610680, 8, 0.70),
(2000610680, 19, 0.70),
(2000610680, 28, 1.00),
(2000610680, 31, 0.80),
(2000614960, 4, 0.85),
(2000614960, 6, 0.85),
(2000614960, 8, 0.70),
(2000614960, 17, 0.80),
(2000614960, 28, 1.00),
(2000614960, 32, 0.70),
(2000623580, 4, 0.85),
(2000623580, 6, 0.85),
(2000623580, 8, 0.70),
(2000623580, 17, 0.80),
(2000623580, 28, 1.00),
(2000623580, 32, 0.70),
(2000649920, 6, 0.85),
(2000649920, 17, 0.80),
(2000649920, 28, 1.00),
(2000649920, 32, 0.70),
(2000658860, 6, 0.85),
(2000658860, 17, 0.80),
(2000658860, 20, 0.80),
(2000658860, 26, 0.65),
(2000658860, 28, 1.00),
(2000658860, 30, 0.65),
(2000658860, 32, 0.70),
(2000667880, 4, 0.85),
(2000667880, 8, 0.70),
(2000667880, 17, 0.80),
(2000667880, 32, 0.70),
(2000681560, 4, 0.85),
(2000681560, 6, 0.85),
(2000681560, 8, 0.70),
(2000681560, 10, 1.00),
(2000681560, 17, 0.80),
(2000681560, 26, 0.90),
(2000681560, 28, 1.00),
(2000681560, 32, 0.70),
(2000695420, 4, 0.85),
(2000695420, 8, 0.70),
(2000695420, 17, 0.80),
(2000695420, 32, 0.70),
(2002377980, 4, 0.85),
(2002377980, 8, 0.70),
(2002377980, 17, 0.80),
(2002377980, 32, 0.70),
(2002406360, 4, 0.85),
(2002406360, 6, 0.85),
(2002406360, 8, 0.70),
(2002406360, 17, 0.80),
(2002406360, 28, 1.00),
(2002406360, 32, 0.70),
(2002425380, 4, 0.85),
(2002425380, 8, 0.70),
(2002425380, 11, 0.75),
(2002425380, 18, 0.85),
(2002425380, 26, 0.55),
(2002425380, 31, 0.80),
(2002444480, 4, 0.85),
(2002444480, 8, 0.70),
(2002444480, 17, 0.80),
(2002444480, 32, 0.70),
(2002454060, 4, 0.85),
(2002454060, 8, 0.70),
(2002454060, 10, 1.00),
(2002454060, 17, 0.80),
(2002454060, 26, 0.90),
(2002454060, 32, 0.70),
(2002463660, 17, 0.80),
(2002463660, 32, 0.70),
(2002492580, 6, 0.75),
(2002492580, 19, 0.70),
(2002492580, 30, 0.80),
(2002492580, 31, 0.80),
(2002511960, 4, 0.85),
(2002511960, 8, 0.70),
(2002511960, 17, 0.80),
(2002511960, 32, 0.70),
(2002531420, 17, 0.80),
(2002531420, 19, 0.70),
(2002531420, 31, 0.80),
(2002531420, 32, 0.70),
(2002541180, 11, 0.75),
(2002541180, 18, 0.85),
(2002541180, 31, 0.80),
(2002560760, 4, 0.85),
(2002560760, 8, 0.70),
(2002560760, 17, 0.80),
(2002560760, 32, 0.70),
(2002570580, 6, 0.85),
(2002570580, 10, 1.00),
(2002570580, 26, 0.90),
(2002570580, 28, 1.00),
(2002639880, 4, 0.85),
(2002639880, 8, 0.70),
(2002639880, 27, 1.00),
(2002649860, 6, 0.85),
(2002649860, 10, 1.00),
(2002649860, 26, 0.90),
(2002649860, 28, 1.00),
(2002700060, 6, 0.85),
(2002700060, 17, 0.80),
(2002700060, 28, 1.00),
(2002700060, 32, 0.70),
(2002710160, 4, 0.85),
(2002710160, 6, 0.85),
(2002710160, 8, 0.70),
(2002710160, 10, 1.00),
(2002710160, 11, 0.75),
(2002710160, 17, 0.80),
(2002710160, 18, 0.85),
(2002710160, 19, 0.70),
(2002710160, 26, 0.90),
(2002710160, 27, 1.00),
(2002710160, 28, 1.00),
(2002710160, 30, 0.90),
(2002710160, 31, 0.80),
(2002710160, 32, 0.70),
(2002720280, 10, 1.00),
(2002720280, 17, 0.80),
(2002720280, 26, 0.90),
(2002720280, 32, 0.70),
(2002730420, 6, 0.85),
(2002730420, 10, 1.00),
(2002730420, 17, 0.80),
(2002730420, 19, 0.70),
(2002730420, 26, 0.90),
(2002730420, 28, 1.00),
(2002730420, 31, 0.80),
(2002730420, 32, 0.70),
(2002740580, 6, 0.85),
(2002740580, 11, 0.75),
(2002740580, 18, 0.85),
(2002740580, 28, 1.00);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2002740580, 31, 0.80),
(2002750760, 4, 0.85),
(2002750760, 6, 0.85),
(2002750760, 8, 0.70),
(2002750760, 10, 1.00),
(2002750760, 17, 0.80),
(2002750760, 26, 0.90),
(2002750760, 27, 1.00),
(2002750760, 28, 1.00),
(2002750760, 30, 0.90),
(2002750760, 31, 0.75),
(2002750760, 32, 0.70),
(2002771180, 4, 0.85),
(2002771180, 8, 0.70),
(2002771180, 17, 0.80),
(2002771180, 19, 0.70),
(2002771180, 27, 1.00),
(2002771180, 31, 0.80),
(2002771180, 32, 0.70),
(2002781420, 10, 1.00),
(2002781420, 17, 0.80),
(2002781420, 26, 0.90),
(2002781420, 32, 0.70),
(2002905860, 13, 0.85),
(2002916360, 4, 0.85),
(2002916360, 8, 0.70),
(2002916360, 11, 0.75),
(2002916360, 17, 0.80),
(2002916360, 18, 0.85),
(2002916360, 19, 0.70),
(2002916360, 31, 0.80),
(2002916360, 32, 0.70),
(2002926880, 4, 0.85),
(2002926880, 6, 0.85),
(2002926880, 8, 0.70),
(2002926880, 17, 0.80),
(2002926880, 28, 1.00),
(2002926880, 32, 0.70),
(2002947980, 4, 0.85),
(2002947980, 8, 0.70),
(2002947980, 10, 1.00),
(2002947980, 26, 0.90),
(2002969160, 6, 0.85),
(2002969160, 10, 1.00),
(2002969160, 26, 0.90),
(2002969160, 28, 1.00),
(2002979780, 10, 1.00),
(2002979780, 17, 0.80),
(2002979780, 19, 0.70),
(2002979780, 26, 0.90),
(2002979780, 31, 0.80),
(2002979780, 32, 0.70),
(2002990420, 6, 0.85),
(2002990420, 17, 0.80),
(2002990420, 28, 1.00),
(2002990420, 32, 0.70),
(2003011760, 11, 0.75),
(2003011760, 17, 0.60),
(2003011760, 18, 0.85),
(2003011760, 27, 0.55),
(2003011760, 31, 0.80),
(2003033180, 6, 0.85),
(2003033180, 10, 1.00),
(2003033180, 11, 0.75),
(2003033180, 17, 0.80),
(2003033180, 18, 0.85),
(2003033180, 26, 0.90),
(2003033180, 27, 1.00),
(2003033180, 28, 1.00),
(2003033180, 30, 0.80),
(2003033180, 31, 0.80),
(2003033180, 32, 0.70),
(2003043920, 6, 0.85),
(2003043920, 20, 0.80),
(2003043920, 26, 0.65),
(2003043920, 28, 1.00),
(2003054680, 11, 0.75),
(2003054680, 18, 0.85),
(2003054680, 31, 0.80),
(2003065460, 4, 0.85),
(2003065460, 8, 0.70),
(2003065460, 17, 0.80),
(2003065460, 31, 0.70),
(2003065460, 32, 0.70),
(2003108780, 10, 1.00),
(2003108780, 11, 0.75),
(2003108780, 13, 0.85),
(2003108780, 17, 0.80),
(2003108780, 18, 0.85),
(2003108780, 26, 0.90),
(2003108780, 27, 1.00),
(2003108780, 31, 0.80),
(2003108780, 32, 0.70),
(2003119660, 4, 0.85),
(2003119660, 8, 0.70),
(2003119660, 17, 0.80),
(2003119660, 19, 0.70),
(2003119660, 31, 0.80),
(2003119660, 32, 0.70),
(2003130560, 11, 0.75),
(2003130560, 17, 0.80),
(2003130560, 18, 0.85),
(2003130560, 31, 0.80),
(2003130560, 32, 0.70),
(2003141480, 11, 0.75),
(2003141480, 18, 0.85),
(2003141480, 30, 0.90),
(2003141480, 31, 0.80),
(2003163380, 17, 0.80),
(2003163380, 32, 0.70),
(2003174360, 19, 0.70),
(2003174360, 27, 1.00),
(2003174360, 31, 0.80),
(2003196380, 4, 0.85),
(2003196380, 8, 0.70),
(2003285260, 4, 0.85),
(2003285260, 8, 0.70),
(2003285260, 17, 0.80),
(2003285260, 29, 0.90),
(2003285260, 32, 0.70),
(2003296460, 4, 0.85),
(2003296460, 8, 0.70),
(2003296460, 17, 0.80),
(2003296460, 32, 0.70),
(2003307680, 17, 0.80),
(2003307680, 27, 1.00),
(2003307680, 32, 0.70),
(2003318920, 6, 0.85),
(2003318920, 17, 0.80),
(2003318920, 27, 1.00),
(2003318920, 28, 1.00),
(2003318920, 30, 0.80),
(2003318920, 32, 0.70),
(2003330180, 4, 0.85),
(2003330180, 6, 0.85),
(2003330180, 8, 0.70),
(2003330180, 17, 0.80),
(2003330180, 28, 1.00),
(2003330180, 32, 0.70),
(2003341460, 6, 0.85),
(2003341460, 10, 1.00),
(2003341460, 26, 0.90),
(2003341460, 28, 1.00),
(2003364080, 4, 0.85),
(2003364080, 6, 0.85),
(2003364080, 8, 0.70),
(2003364080, 11, 0.75),
(2003364080, 17, 0.80),
(2003364080, 18, 0.85),
(2003364080, 27, 1.00),
(2003364080, 28, 1.00),
(2003364080, 31, 0.80),
(2003364080, 32, 0.70),
(2003375420, 4, 0.85),
(2003375420, 6, 0.75),
(2003375420, 8, 0.70),
(2003375420, 17, 0.80),
(2003375420, 18, 0.85),
(2003375420, 19, 0.70),
(2003375420, 30, 0.80);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2003375420, 31, 0.80),
(2003375420, 32, 0.70),
(2003398160, 6, 0.85),
(2003398160, 17, 0.80),
(2003398160, 28, 1.00),
(2003398160, 32, 0.70),
(2003409560, 4, 0.85),
(2003409560, 8, 0.70),
(2003409560, 17, 0.80),
(2003409560, 32, 0.70),
(2003420980, 6, 0.85),
(2003420980, 17, 0.80),
(2003420980, 28, 1.00),
(2003420980, 32, 0.70),
(2003432420, 6, 0.85),
(2003432420, 10, 1.00),
(2003432420, 17, 0.80),
(2003432420, 26, 0.90),
(2003432420, 28, 1.00),
(2003432420, 32, 0.70),
(2003478380, 6, 0.85),
(2003478380, 10, 1.00),
(2003478380, 17, 0.80),
(2003478380, 26, 0.90),
(2003478380, 28, 1.00),
(2003478380, 32, 0.70),
(2003547920, 6, 0.85),
(2003547920, 17, 0.80),
(2003547920, 19, 0.70),
(2003547920, 27, 1.00),
(2003547920, 28, 1.00),
(2003547920, 31, 0.80),
(2003547920, 32, 0.70),
(2003571260, 4, 0.85),
(2003571260, 8, 0.70),
(2001506830, 19, 0.70),
(2001506830, 30, 0.80),
(2001506830, 31, 0.80),
(2001793500, 4, 0.85),
(2001793500, 8, 0.70),
(2001793500, 17, 0.80),
(2001793500, 19, 0.70),
(2001793500, 31, 0.80),
(2001793500, 32, 0.70),
(2001604210, 11, 0.75),
(2001604210, 18, 0.85),
(2001604210, 27, 1.00),
(2001604210, 31, 0.80),
(2002013540, 6, 0.85),
(2002013540, 10, 1.00),
(2002013540, 17, 0.80),
(2002013540, 26, 0.90),
(2002013540, 28, 1.00),
(2002013540, 32, 0.70),
(2002901570, 6, 0.85),
(2002901570, 17, 0.80),
(2002901570, 26, 0.55),
(2002901570, 28, 1.00),
(2002901570, 32, 0.70),
(2002631240, 4, 0.85),
(2002631240, 8, 0.70),
(2002631240, 17, 0.80),
(2002631240, 32, 0.70),
(2002504330, 4, 0.85),
(2002504330, 8, 0.70),
(2002504330, 10, 1.00),
(2002504330, 19, 0.70),
(2002504330, 26, 0.90),
(2002504330, 31, 0.80),
(2002383070, 4, 0.85),
(2002383070, 8, 0.70),
(2002269460, 19, 0.70),
(2002269460, 27, 1.00),
(2002269460, 31, 0.80),
(2001959390, 6, 0.85),
(2001959390, 10, 1.00),
(2001959390, 17, 0.80),
(2001959390, 26, 0.90),
(2001959390, 28, 1.00),
(2001959390, 32, 0.70),
(2002811790, 11, 0.75),
(2002811790, 18, 0.85),
(2002811790, 31, 0.80),
(2002428020, 11, 0.75),
(2002428020, 17, 0.80),
(2002428020, 18, 0.85),
(2002428020, 27, 1.00),
(2002428020, 31, 0.80),
(2002428020, 32, 0.70),
(2002314100, 6, 0.85),
(2002314100, 28, 1.00),
(2001910180, 11, 0.75),
(2001910180, 17, 0.80),
(2001910180, 18, 0.85),
(2001910180, 31, 0.80),
(2001910180, 32, 0.70),
(2003004920, 4, 0.85),
(2003004920, 6, 0.75),
(2003004920, 8, 0.70),
(2003004920, 17, 0.80),
(2003004920, 30, 0.80),
(2003004920, 32, 0.70),
(2002861030, 6, 0.85),
(2002861030, 10, 1.00),
(2002861030, 17, 0.80),
(2002861030, 26, 0.90),
(2002861030, 28, 1.00),
(2002861030, 32, 0.70),
(2002729280, 17, 0.55),
(2002729280, 27, 0.55),
(2002598800, 6, 0.85),
(2002598800, 10, 1.00),
(2002598800, 11, 0.75),
(2002598800, 17, 0.80),
(2002598800, 18, 0.85),
(2002598800, 26, 0.90),
(2002598800, 28, 1.00),
(2002598800, 31, 0.80),
(2002598800, 32, 0.70),
(2002472970, 6, 0.85),
(2002472970, 10, 1.00),
(2002472970, 26, 0.90),
(2002472970, 28, 1.00),
(2002358760, 6, 0.85),
(2002358760, 10, 1.00),
(2002358760, 11, 0.75),
(2002358760, 18, 0.85),
(2002358760, 26, 0.90),
(2002358760, 28, 1.00),
(2002358760, 31, 0.80),
(2002248420, 6, 0.85),
(2002248420, 17, 0.80),
(2002248420, 28, 1.00),
(2002248420, 32, 0.70),
(2002148560, 4, 0.85),
(2002148560, 6, 0.85),
(2002148560, 8, 0.70),
(2002148560, 10, 1.00),
(2002148560, 11, 0.75),
(2002148560, 17, 0.80),
(2002148560, 18, 0.85),
(2002148560, 26, 0.90),
(2002148560, 28, 1.00),
(2002148560, 31, 0.80),
(2002148560, 32, 0.70),
(2001955380, 11, 0.75),
(2001955380, 18, 0.85),
(2001955380, 31, 0.80),
(2003056780, 4, 0.85),
(2003056780, 6, 0.85),
(2003056780, 8, 0.70),
(2003056780, 28, 1.00),
(2002646070, 6, 0.85),
(2002646070, 17, 0.80),
(2002646070, 27, 1.00),
(2002646070, 28, 1.00),
(2002646070, 32, 0.70),
(2002517940, 19, 0.70),
(2002517940, 31, 0.80),
(2002291510, 6, 0.85);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2002291510, 17, 0.80),
(2002291510, 19, 0.70),
(2002291510, 28, 1.00),
(2002291510, 31, 0.80),
(2002291510, 32, 0.70),
(2002183870, 17, 0.80),
(2002183870, 32, 0.70),
(2001976590, 6, 0.85),
(2001976590, 10, 1.00),
(2001976590, 20, 0.80),
(2001976590, 26, 0.90),
(2001976590, 27, 1.00),
(2001976590, 28, 1.00),
(2002693340, 6, 0.85),
(2002693340, 10, 1.00),
(2002693340, 26, 0.90),
(2002693340, 28, 1.00),
(2002562910, 4, 0.85),
(2002562910, 8, 0.70),
(2002562910, 10, 1.00),
(2002562910, 17, 0.80),
(2002562910, 26, 0.90),
(2002562910, 32, 0.70),
(2002447620, 17, 0.80),
(2002447620, 19, 0.70),
(2002447620, 27, 1.00),
(2002447620, 31, 0.80),
(2002447620, 32, 0.70),
(2002334600, 19, 0.70),
(2002334600, 31, 0.80),
(2002223480, 6, 0.85),
(2002223480, 10, 1.00),
(2002223480, 11, 0.75),
(2002223480, 17, 0.80),
(2002223480, 18, 0.85),
(2002223480, 19, 0.70),
(2002223480, 26, 0.90),
(2002223480, 28, 1.00),
(2002223480, 31, 0.80),
(2002223480, 32, 0.70),
(2003160500, 4, 0.85),
(2003160500, 8, 0.70),
(2003160500, 11, 0.75),
(2003160500, 17, 0.80),
(2003160500, 18, 0.85),
(2003160500, 27, 1.00),
(2003160500, 31, 0.80),
(2003160500, 32, 0.70),
(2002876370, 6, 0.85),
(2002876370, 20, 0.70),
(2002876370, 26, 0.55),
(2002876370, 28, 1.00),
(2002876370, 29, 0.90),
(2002740610, 6, 0.85),
(2002740610, 11, 0.75),
(2002740610, 18, 0.85),
(2002740610, 28, 1.00),
(2002740610, 31, 0.80),
(2002607880, 6, 0.85),
(2002607880, 10, 1.00),
(2002607880, 17, 0.80),
(2002607880, 26, 0.90),
(2002607880, 28, 1.00),
(2002607880, 32, 0.70),
(2002372710, 4, 0.85),
(2002372710, 8, 0.70),
(2002372710, 10, 1.00),
(2002372710, 17, 0.80),
(2002372710, 26, 0.90),
(2002372710, 27, 1.00),
(2002372710, 29, 0.90),
(2002372710, 32, 0.70),
(2003058000, 4, 0.85),
(2003058000, 6, 0.85),
(2003058000, 8, 0.70),
(2003058000, 10, 1.00),
(2003058000, 26, 0.90),
(2003058000, 28, 1.00),
(2002537000, 6, 0.75),
(2002537000, 30, 0.80),
(2002421000, 6, 0.85),
(2002421000, 17, 0.80),
(2002421000, 28, 1.00),
(2002421000, 32, 0.70),
(2003107000, 11, 0.75),
(2003107000, 17, 0.80),
(2003107000, 18, 0.85),
(2003107000, 19, 0.70),
(2003107000, 31, 0.80),
(2003107000, 32, 0.70),
(2002973000, 4, 0.85),
(2002973000, 6, 0.85),
(2002973000, 8, 0.70),
(2002973000, 17, 0.80),
(2002973000, 27, 1.00),
(2002973000, 28, 1.00),
(2002973000, 32, 0.70),
(2002702000, 17, 0.80),
(2002702000, 32, 0.70),
(2002586000, 10, 1.00),
(2002586000, 11, 0.75),
(2002586000, 17, 0.80),
(2002586000, 18, 0.85),
(2002586000, 26, 0.90),
(2002586000, 27, 1.00),
(2002586000, 31, 0.80),
(2002586000, 32, 0.70),
(2002355000, 4, 0.85),
(2002355000, 8, 0.70),
(2002355000, 10, 1.00),
(2002355000, 11, 0.75),
(2002355000, 17, 0.80),
(2002355000, 18, 0.85),
(2002355000, 19, 0.70),
(2002355000, 26, 0.90),
(2002355000, 31, 0.80),
(2002355000, 32, 0.70),
(2002135000, 6, 0.85),
(2002135000, 10, 1.00),
(2002135000, 26, 0.90),
(2002135000, 28, 1.00),
(2003156000, 6, 0.85),
(2003156000, 10, 1.00),
(2003156000, 17, 0.80),
(2003156000, 26, 0.90),
(2003156000, 28, 1.00),
(2003156000, 32, 0.70),
(2003021000, 17, 0.80),
(2003021000, 32, 0.70),
(2002885000, 4, 0.85),
(2002885000, 8, 0.70),
(2002750000, 19, 0.70),
(2002750000, 27, 1.00),
(2002750000, 31, 0.80),
(2002634000, 6, 0.85),
(2002634000, 10, 1.00),
(2002634000, 26, 0.90),
(2002634000, 28, 1.00),
(2002518000, 11, 0.75),
(2002518000, 18, 0.85),
(2002518000, 26, 0.55),
(2002518000, 27, 1.00),
(2002518000, 31, 0.80),
(2002288000, 4, 0.85),
(2002288000, 8, 0.70),
(2002173000, 4, 0.85),
(2002173000, 8, 0.70),
(2002173000, 10, 1.00),
(2002173000, 17, 0.80),
(2002173000, 26, 0.90),
(2002173000, 32, 0.70),
(2003366500, 6, 0.85),
(2003366500, 10, 1.00),
(2003366500, 17, 0.80),
(2003366500, 26, 0.90),
(2003366500, 28, 1.00),
(2003366500, 32, 0.70),
(2003205000, 4, 0.85),
(2003205000, 8, 0.70),
(2003205000, 17, 0.80);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2003205000, 19, 0.70),
(2003205000, 27, 1.00),
(2003205000, 31, 0.80),
(2003205000, 32, 0.70),
(2002933000, 4, 0.85),
(2002933000, 8, 0.70),
(2002933000, 11, 0.75),
(2002933000, 18, 0.85),
(2002933000, 19, 0.70),
(2002933000, 31, 0.80),
(2002566000, 11, 0.75),
(2002566000, 17, 0.60),
(2002566000, 18, 0.85),
(2002566000, 27, 0.55),
(2002566000, 31, 0.80),
(2003418000, 17, 0.80),
(2003418000, 19, 0.70),
(2003418000, 27, 1.00),
(2003418000, 28, 0.80),
(2003418000, 30, 0.65),
(2003418000, 31, 0.80),
(2003418000, 32, 0.70),
(2003254000, 10, 1.00),
(2003254000, 11, 0.75),
(2003254000, 17, 0.80),
(2003254000, 18, 0.85),
(2003254000, 26, 0.90),
(2003254000, 31, 0.80),
(2003254000, 32, 0.70),
(2002846000, 6, 0.85),
(2002846000, 28, 1.00),
(2002614000, 19, 0.70),
(2002614000, 26, 0.55),
(2002614000, 31, 0.80),
(2002384000, 6, 0.85),
(2002384000, 10, 1.00),
(2002384000, 17, 0.80),
(2002384000, 26, 0.90),
(2002384000, 28, 1.00),
(2002384000, 32, 0.70),
(2002269000, 6, 0.85),
(2002269000, 10, 1.00),
(2002269000, 17, 0.80),
(2002269000, 26, 0.90),
(2002269000, 28, 1.00),
(2002269000, 30, 0.65),
(2002269000, 32, 0.70),
(2003469500, 6, 0.85),
(2003469500, 10, 1.00),
(2003469500, 17, 0.80),
(2003469500, 26, 0.90),
(2003469500, 28, 1.00),
(2003469500, 32, 0.70),
(2003303000, 6, 0.85),
(2003303000, 10, 1.00),
(2003303000, 17, 0.80),
(2003303000, 26, 0.90),
(2003303000, 28, 1.00),
(2003303000, 32, 0.70),
(2003165000, 4, 0.85),
(2003165000, 8, 0.70),
(2003165000, 10, 1.00),
(2003165000, 11, 0.75),
(2003165000, 18, 0.85),
(2003165000, 19, 0.70),
(2003165000, 26, 0.90),
(2003165000, 27, 1.00),
(2003165000, 30, 0.90),
(2003165000, 31, 0.80),
(2002547000, 4, 0.85),
(2002547000, 6, 0.85),
(2002547000, 8, 0.70),
(2002547000, 10, 1.00),
(2002547000, 17, 0.80),
(2002547000, 19, 0.70),
(2002547000, 26, 0.90),
(2002547000, 28, 1.00),
(2002547000, 30, 0.80),
(2002547000, 31, 0.80),
(2002547000, 32, 0.70),
(2002432000, 6, 0.85),
(2002432000, 10, 1.00),
(2002432000, 17, 0.80),
(2002432000, 26, 0.90),
(2002432000, 28, 1.00),
(2002432000, 32, 0.70),
(2003352000, 26, 0.55),
(2003213000, 6, 0.85),
(2003213000, 10, 1.00),
(2003213000, 17, 0.80),
(2003213000, 19, 0.70),
(2003213000, 20, 0.80),
(2003213000, 26, 0.90),
(2003213000, 28, 1.00),
(2003213000, 31, 0.80),
(2003213000, 32, 0.70),
(2002942000, 4, 0.85),
(2002942000, 6, 0.85),
(2002942000, 8, 0.70),
(2002942000, 10, 1.00),
(2002942000, 11, 0.75),
(2002942000, 17, 0.80),
(2002942000, 18, 0.85),
(2002942000, 19, 0.70),
(2002942000, 26, 0.90),
(2002942000, 27, 1.00),
(2002942000, 28, 1.00),
(2002942000, 31, 0.80),
(2002942000, 32, 0.70),
(2002826000, 6, 0.75),
(2002826000, 10, 1.00),
(2002826000, 19, 0.70),
(2002826000, 26, 0.90),
(2002826000, 30, 0.80),
(2002826000, 31, 0.80),
(2002595000, 4, 0.85),
(2002595000, 8, 0.70),
(2002595000, 10, 1.00),
(2002595000, 26, 0.90),
(2002595000, 27, 1.00),
(2002480000, 4, 0.85),
(2002480000, 6, 0.85),
(2002480000, 8, 0.70),
(2002480000, 16, 0.90),
(2002480000, 17, 0.80),
(2002480000, 28, 1.00),
(2002480000, 32, 0.70),
(2003572500, 4, 0.85),
(2003572500, 8, 0.70),
(2003572500, 17, 0.55),
(2003572500, 27, 0.55),
(2003401000, 4, 0.85),
(2003401000, 8, 0.70),
(2003401000, 17, 0.80),
(2003401000, 19, 0.70),
(2003401000, 31, 0.80),
(2003401000, 32, 0.70),
(2002758000, 4, 0.85),
(2002758000, 8, 0.70),
(2002758000, 11, 0.75),
(2002758000, 17, 0.80),
(2002758000, 18, 0.85),
(2002758000, 19, 0.70),
(2002758000, 31, 0.80),
(2002758000, 32, 0.70),
(2002643000, 4, 0.85),
(2002643000, 8, 0.70),
(2002643000, 17, 0.80),
(2002643000, 32, 0.70),
(2002528000, 6, 0.85),
(2002528000, 11, 0.75),
(2002528000, 17, 0.80),
(2002528000, 18, 0.85),
(2002528000, 26, 0.55),
(2002528000, 28, 1.00),
(2002528000, 31, 0.80),
(2002528000, 32, 0.70),
(2002413000, 4, 0.85),
(2002413000, 8, 0.70),
(2002413000, 17, 0.80);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2002413000, 19, 0.70),
(2002413000, 31, 0.80),
(2002413000, 32, 0.70),
(2003173000, 4, 0.85),
(2003173000, 8, 0.70),
(2003173000, 10, 1.00),
(2003173000, 17, 0.80),
(2003173000, 26, 0.90),
(2003173000, 32, 0.70),
(2002576000, 10, 1.00),
(2002576000, 19, 0.70),
(2002576000, 26, 0.90),
(2002576000, 31, 0.80),
(2003675500, 4, 0.85),
(2003675500, 8, 0.70),
(2003499000, 6, 0.85),
(2003499000, 11, 0.75),
(2003499000, 18, 0.85),
(2003499000, 28, 1.00),
(2003499000, 31, 0.80),
(2003357000, 10, 1.00),
(2003357000, 17, 0.80),
(2003357000, 26, 0.90),
(2003357000, 32, 0.70),
(2003221000, 11, 0.75),
(2003221000, 17, 0.80),
(2003221000, 18, 0.85),
(2003221000, 26, 0.55),
(2003221000, 27, 1.00),
(2003221000, 28, 0.80),
(2003221000, 30, 0.65),
(2003221000, 31, 0.80),
(2003221000, 32, 0.70),
(2002970000, 19, 0.70),
(2002970000, 31, 0.80),
(2002854000, 6, 0.85),
(2002854000, 10, 1.00),
(2002854000, 11, 0.75),
(2002854000, 18, 0.85),
(2002854000, 26, 0.90),
(2002854000, 28, 1.00),
(2002854000, 31, 0.80),
(2002509000, 29, 0.90),
(2003548000, 6, 0.85),
(2003548000, 10, 1.00),
(2003548000, 17, 0.80),
(2003548000, 26, 0.90),
(2003548000, 28, 1.00),
(2003548000, 32, 0.70),
(2003134000, 6, 0.85),
(2003134000, 28, 1.00),
(2002902000, 6, 0.85),
(2002902000, 27, 1.00),
(2002902000, 28, 1.00),
(2002902000, 30, 0.90),
(2002902000, 31, 0.75),
(2002787000, 6, 0.85),
(2002787000, 10, 1.00),
(2002787000, 26, 0.90),
(2002787000, 28, 1.00),
(2003453000, 6, 0.85),
(2003453000, 10, 1.00),
(2003453000, 17, 0.80),
(2003453000, 26, 0.90),
(2003453000, 28, 1.00),
(2003453000, 32, 0.70),
(2003317000, 6, 0.85),
(2003317000, 17, 0.80),
(2003317000, 28, 1.00),
(2003317000, 32, 0.70),
(2003066000, 11, 0.75),
(2003066000, 17, 0.80),
(2003066000, 18, 0.85),
(2003066000, 31, 0.80),
(2003066000, 32, 0.70),
(2002950000, 4, 0.85),
(2002950000, 8, 0.70),
(2002950000, 17, 0.80),
(2002950000, 27, 1.00),
(2002950000, 32, 0.70),
(2002720000, 6, 0.85),
(2002720000, 10, 1.00),
(2002720000, 17, 0.80),
(2002720000, 26, 0.90),
(2002720000, 28, 1.00),
(2002720000, 32, 0.70);

-- Steam data load check
SELECT COUNT(*) AS updated_steam_game_count FROM content WHERE type_id = 3 AND source_id = 2;
SELECT COUNT(*) AS updated_steam_game_tag_count FROM content_tag ct JOIN content c ON ct.content_id = c.content_id WHERE c.type_id = 3 AND c.source_id = 2;
-- ============================================================
-- 11. Jikan / MyAnimeList anime data
-- ============================================================
-- Anime content_id uses 2000000 + MAL ID to avoid collision with movie/game IDs

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2016498, 'Shingeki no Kyojin', '進撃の巨人', 2, 3, '2013-04-07', 8.57, 1.0, 'Centuries ago, mankind was slaughtered to near extinction by monstrous humanoid creatures called Titans, forcing humans to hide in fear behind enormous concentric walls. What makes these giants truly terrifying is that their taste for human flesh is not born out of hunger but what appears to be out of pleasure. To ensure their survival, the remnants of humanity began living within defensive barriers, resulting in one hundred years without a single titan encounter. However, that fragile calm is soon shattered when a colossal Titan manages to breach the supposedly impregnable outer wall, reigniting the fight for survival against the man-eating abominations.

After witnessing a horrific personal loss at the hands of the invading creatures, Eren Yeager dedicates his life to their eradication by enlisting into the Survey Corps, an elite military unit that combats the merciless humanoids outside the protection of the walls. Eren, his adopted sister Mikasa Ackerman, and his childhood friend Armin Arlert join the brutal war against the Titans and race to discover a way of defeating them before the last walls are breached.

[Written by MAL Rewrite]'),
(2001535, 'Death Note', 'デスノート', 2, 3, '2006-10-04', 8.62, 2.0, 'Brutal murders, petty thefts, and senseless violence pollute the human world. In contrast, the realm of death gods is a humdrum, unchanging gambling den. The ingenious 17-year-old Japanese student Light Yagami and sadistic god of death Ryuk share one belief: their worlds are rotten.

For his own amusement, Ryuk drops his Death Note into the human world. Light stumbles upon it, deeming the first of its rules ridiculous: the human whose name is written in this note shall die. However, the temptation is too great, and Light experiments by writing a felon''s name, which disturbingly enacts his first murder.

Aware of the terrifying godlike power that has fallen into his hands, Light—under the alias Kira—follows his wicked sense of justice with the ultimate goal of cleansing the world of all evil-doers. The meticulous mastermind detective L is already on his trail, but as Light''s brilliance rivals L''s, the grand chase for Kira turns into an intense battle of wits that can only end when one of them is dead.

[Written by MAL Rewrite]'),
(2005114, 'Fullmetal Alchemist: Brotherhood', '鋼の錬金術師 FULLMETAL ALCHEMIST', 2, 3, '2009-04-05', 9.11, 3.0, 'After a horrific alchemy experiment goes wrong in the Elric household, brothers Edward and Alphonse are left in a catastrophic new reality. Ignoring the alchemical principle banning human transmutation, the boys attempted to bring their recently deceased mother back to life. Instead, they suffered brutal personal loss: Alphonse''s body disintegrated while Edward lost a leg and then sacrificed an arm to keep Alphonse''s soul in the physical realm by binding it to a hulking suit of armor.

The brothers are rescued by their neighbor Pinako Rockbell and her granddaughter Winry. Known as a bio-mechanical engineering prodigy, Winry creates prosthetic limbs for Edward by utilizing "automail," a tough, versatile metal used in robots and combat armor. After years of training, the Elric brothers set off on a quest to restore their bodies by locating the Philosopher''s Stone—a powerful gem that allows an alchemist to defy the traditional laws of Equivalent Exchange.

As Edward becomes an infamous alchemist and gains the nickname "Fullmetal," the boys'' journey embroils them in a growing conspiracy that threatens the fate of the world.

[Written by MAL Rewrite]'),
(2030276, 'One Punch Man', 'ワンパンマン', 2, 3, '2015-10-05', 8.47, 4.0, 'The seemingly unimpressive Saitama has a rather unique hobby: being a hero. In order to pursue his childhood dream, Saitama relentlessly trained for three years, losing all of his hair in the process. Now, Saitama is so powerful, he can defeat any enemy with just one punch. However, having no one capable of matching his strength has led Saitama to an unexpected problem—he is no longer able to enjoy the thrill of battling and has become quite bored.

One day, Saitama catches the attention of 19-year-old cyborg Genos, who witnesses his power and wishes to become Saitama''s disciple. Genos proposes that the two join the Hero Association in order to become certified heroes that will be recognized for their positive contributions to society. Saitama, who is shocked that no one knows who he is, quickly agrees. Meeting new allies and taking on new foes, Saitama embarks on a new journey as a member of the Hero Association to experience the excitement of battle he once felt.

[Written by MAL Rewrite]'),
(2038000, 'Kimetsu no Yaiba', '鬼滅の刃', 2, 3, '2019-04-06', 8.4, 5.0, 'Ever since the death of his father, the burden of supporting the family has fallen upon Tanjirou Kamado''s shoulders. Though living impoverished on a remote mountain, the Kamado family are able to enjoy a relatively peaceful and happy life. One day, Tanjirou decides to go down to the local village to make a little money selling charcoal. On his way back, night falls, forcing Tanjirou to take shelter in the house of a strange man, who warns him of the existence of flesh-eating demons that lurk in the woods at night.

When he finally arrives back home the next day, he is met with a horrifying sight—his whole family has been slaughtered. Worse still, the sole survivor is his sister Nezuko, who has been turned into a bloodthirsty demon. Consumed by rage and hatred, Tanjirou swears to avenge his family and stay by his only remaining sibling. Alongside the mysterious group calling themselves the Demon Slayer Corps, Tanjirou will do whatever it takes to slay the demons and protect the remnants of his beloved sister''s humanity.

[Written by MAL Rewrite]'),
(2031964, 'Boku no Hero Academia', '僕のヒーローアカデミア', 2, 3, '2016-04-03', 7.83, 6.0, 'The appearance of "quirks," newly discovered super powers, has been steadily increasing over the years, with 80 percent of humanity possessing various abilities from manipulation of elements to shapeshifting. This leaves the remainder of the world completely powerless, and Izuku Midoriya is one such individual.

Since he was a child, the ambitious middle schooler has wanted nothing more than to be a hero. Izuku''s unfair fate leaves him admiring heroes and taking notes on them whenever he can. But it seems that his persistence has borne some fruit: Izuku meets the number one hero and his personal idol, All Might. All Might''s quirk is a unique ability that can be inherited, and he has chosen Izuku to be his successor!

Enduring many months of grueling training, Izuku enrolls in UA High, a prestigious high school famous for its excellent hero training program, and this year''s freshmen look especially promising. With his bizarre but talented classmates and the looming threat of a villainous organization, Izuku will soon learn what it really means to be a hero.

[Written by MAL Rewrite]'),
(2011757, 'Sword Art Online', 'ソードアート・オンライン', 2, 3, '2012-07-08', 7.23, 7.0, 'Ever since the release of the innovative NerveGear, gamers from all around the globe have been given the opportunity to experience a completely immersive virtual reality. Sword Art Online (SAO), one of the most recent games on the console, offers a gateway into the wondrous world of Aincrad, a vivid, medieval landscape where users can do anything within the limits of imagination. With the release of this worldwide sensation, gaming has never felt more lifelike.

However, the idyllic fantasy rapidly becomes a brutal nightmare when SAO''s creator traps thousands of players inside the game. The "log-out" function has been removed, with the only method of escape involving beating all of Aincrad''s one hundred increasingly difficult levels. Adding to the struggle, any in-game death becomes permanent, ending the player''s life in the real world.

While Kazuto "Kirito" Kirigaya was fortunate enough to be a beta-tester for the game, he quickly finds that despite his advantages, he cannot overcome SAO''s challenges alone. Teaming up with Asuna Yuuki and other talented players, Kirito makes an effort to face the seemingly insurmountable trials head-on. But with difficult bosses and threatening dark cults impeding his progress, Kirito finds that such tasks are much easier said than done.

[Written by MAL Rewrite]'),
(2011061, 'Hunter x Hunter (2011)', 'HUNTER×HUNTER（ハンター×ハンター）', 2, 3, '2011-10-02', 9.03, 8.0, 'Hunters devote themselves to accomplishing hazardous tasks, all from traversing the world''s uncharted territories to locating rare items and monsters. Before becoming a Hunter, one must pass the Hunter Examination—a high-risk selection process in which most applicants end up handicapped or worse, deceased.

Ambitious participants who challenge the notorious exam carry their own reason. What drives 12-year-old Gon Freecss is finding Ging, his father and a Hunter himself. Believing that he will meet his father by becoming a Hunter, Gon takes the first step to walk the same path.

During the Hunter Examination, Gon befriends the medical student Leorio Paladiknight, the vindictive Kurapika, and ex-assassin Killua Zoldyck. While their motives vastly differ from each other, they band together for a common goal and begin to venture into a perilous world.

[Written by MAL Rewrite]'),
(2000020, 'Naruto', 'ナルト', 2, 3, '2002-10-03', 8.02, 9.0, 'Twelve years ago, a colossal demon fox terrorized the world. During the monster''s attack on the Hidden Leaf Village, the Hokage—the village''s leader and most powerful ninja—sacrifices himself to seal the beast inside a newborn, relieving civilization from destruction while dooming the baby to a lonely life.

Now, after years of being shunned and bullied, Naruto Uzumaki pesters the village with elaborate pranks and vandalism. Despite these antics, he works hard to achieve his dream: to become the Hokage and earn the acknowledgement of those who have mistreated him for his entire life. Naruto joins Team 7, a ninja squad made up of two of his peers—prodigy Sasuke Uchiha and clever Sakura Haruno.

Under the aloof Kakashi Hatake''s leadership, Team 7 takes on a series of difficult missions, forcing its members to grow in strength and comradery despite their many differences. Naruto strives to stand out in his rivalry with Sasuke and earn the romantic affection of Sakura. But as the trio brush against danger and death, their tragic pasts threaten to tear them apart.

[Written by MAL Rewrite]'),
(2022319, 'Tokyo Ghoul', '東京喰種-トーキョーグール-', 2, 3, '2014-07-04', 7.79, 10.0, 'A sinister threat is invading Tokyo: flesh-eating "ghouls" who appear identical to humans and blend into their population. Reserved college student Ken Kaneki buries his nose in books and avoids the news of the growing crisis. However, the appearance of an attractive woman named Rize Kamishiro shatters his solitude when she forwardly asks him on a date.

While walking Rize home, Kaneki discovers she isn''t as kind as she first appeared, and she has led him on with sinister intent. After a tragic struggle, he later awakens in a hospital to learn his life was saved by transplanting the now deceased Rize''s organs into his own body.

Kaneki''s body begins to change in horrifying ways, and he transforms into a human-ghoul hybrid. As he embarks on his new dreadful journey, Kaneki clings to his humanity in the evolving bloody conflict between society''s new monsters and the government agents who hunt them.

[Written by MAL Rewrite]'),
(2040748, 'Jujutsu Kaisen', '呪術廻戦', 2, 3, '2020-10-03', 8.5, 11.0, 'Idly indulging in baseless paranormal activities with the Occult Club, high schooler Yuuji Itadori spends his days at either the clubroom or the hospital, where he visits his bedridden grandfather. However, this leisurely lifestyle soon takes a turn for the strange when he unknowingly encounters a cursed item. Triggering a chain of supernatural occurrences, Yuuji finds himself suddenly thrust into the world of Curses—dreadful beings formed from human malice and negativity—after swallowing the said item, revealed to be a finger belonging to the demon Sukuna Ryoumen, the King of Curses.

Yuuji experiences first-hand the threat these Curses pose to society as he discovers his own newfound powers. Introduced to the Tokyo Prefectural Jujutsu High School, he begins to walk down a path from which he cannot return—the path of a Jujutsu sorcerer.

[Written by MAL Rewrite]'),
(2032281, 'Kimi no Na wa.', '君の名は。', 2, 3, '2016-08-26', 8.82, 12.0, 'Mitsuha Miyamizu, a high school girl, yearns to live the life of a boy in the bustling city of Tokyo—a dream that stands in stark contrast to her present life in the countryside. Meanwhile in the city, Taki Tachibana lives a busy life as a high school student while juggling his part-time job and hopes for a future in architecture.

One day, Mitsuha awakens in a room that is not her own and suddenly finds herself living the dream life in Tokyo—but in Taki''s body! Elsewhere, Taki finds himself living Mitsuha''s life in the humble countryside. In pursuit of an answer to this strange phenomenon, they begin to search for one another.

Kimi no Na wa. revolves around Mitsuha and Taki''s actions, which begin to have a dramatic impact on each other''s lives, weaving them into a fabric held together by fate and circumstance.

[Written by MAL Rewrite]'),
(2025777, 'Shingeki no Kyojin Season 2', '進撃の巨人 Season2', 2, 3, '2017-04-01', 8.54, 13.0, 'For centuries, humanity has been hunted by giant, mysterious predators known as the Titans. Three mighty walls—Wall Maria, Rose, and Sheena—provided peace and protection for humanity for over a hundred years. That peace, however, was shattered when the Colossal Titan and Armored Titan appeared and destroyed the outermost wall, Wall Maria. Forced to retreat behind Wall Rose, humanity waited with bated breath for the Titans to reappear and destroy their safe haven once more.

In Shingeki no Kyojin Season 2, Eren Yeager and others of the 104th Training Corps have just begun to become full members of the Survey Corps. As they ready themselves to face the Titans once again, their preparations are interrupted by the invasion of Wall Rose—but all is not as it seems as more mysteries are unraveled. As the Survey Corps races to save the wall, they uncover more about the invading Titans and the dark secrets of their own members.

[Written by MAL Rewrite]'),
(2009253, 'Steins;Gate', 'STEINS;GATE', 2, 3, '2011-04-06', 9.07, 14.0, 'Eccentric scientist Rintarou Okabe has a never-ending thirst for scientific exploration. Together with his ditzy but well-meaning friend Mayuri Shiina and his roommate Itaru Hashida, Okabe founds the Future Gadget Laboratory in the hopes of creating technological innovations that baffle the human psyche. Despite claims of grandeur, the only notable "gadget" the trio have created is a microwave that has the mystifying power to turn bananas into green goo.

However, when Okabe attends a conference on time travel, he experiences a series of strange events that lead him to believe that there is more to the "Phone Microwave" gadget than meets the eye. Apparently able to send text messages into the past using the microwave, Okabe dabbles further with the "time machine," attracting the ire and attention of the mysterious organization SERN.

Due to the novel discovery, Okabe and his friends find themselves in an ever-present danger. As he works to mitigate the damage his invention has caused to the timeline, Okabe fights a battle to not only save his loved ones but also to preserve his degrading sanity.

[Written by MAL Rewrite]'),
(2001735, 'Naruto: Shippuuden', NULL, 2, 3, '2007-02-15', 8.29, 15.0, 'It has been two and a half years since Naruto Uzumaki left Konohagakure, the Hidden Leaf Village, for intense training following events which fueled his desire to be stronger. Now Akatsuki, the mysterious organization of elite rogue ninja, is closing in on their grand plan which may threaten the safety of the entire shinobi world.
 
Although Naruto is older and sinister events loom on the horizon, he has changed little in personality—still rambunctious and childish—though he is now far more confident and possesses an even greater determination to protect his friends and home. Come whatever may, Naruto will carry on with the fight for what is important to him, even at the expense of his own body, in the continuation of the saga about the boy who wishes to become Hokage.

[Written by MAL Rewrite]'),
(2033486, 'Boku no Hero Academia 2nd Season', '僕のヒーローアカデミア', 2, 3, '2017-04-01', 8.05, 16.0, 'At UA Academy, not even a violent attack can disrupt their most prestigious event: the school sports festival. Renowned across Japan, this festival is an opportunity for aspiring heroes to showcase their abilities, both to the public and potential recruiters.

However, the path to glory is never easy, especially for Izuku Midoriya—whose quirk possesses great raw power but is also cripplingly inefficient. Pitted against his talented classmates, such as the fire and ice wielding Shouto Todoroki, Izuku must utilize his sharp wits and master his surroundings to achieve victory and prove to the world his worth.

[Written by MAL Rewrite]'),
(2000021, 'One Piece', 'ONE PIECE', 2, 3, '1999-10-20', 8.73, 17.0, 'Barely surviving in a barrel after passing through a terrible whirlpool at sea, carefree Monkey D. Luffy ends up aboard a ship under attack by fearsome pirates. Despite being a naive-looking teenager, he is not to be underestimated. Unmatched in battle, Luffy is a pirate himself who resolutely pursues the coveted One Piece treasure and the King of the Pirates title that comes with it.

The late King of the Pirates, Gol D. Roger, stirred up the world before his death by disclosing the whereabouts of his hoard of riches and daring everyone to obtain it. Ever since then, countless powerful pirates have sailed dangerous seas for the prized One Piece only to never return. Although Luffy lacks a crew and a proper ship, he is endowed with a superhuman ability and an unbreakable spirit that make him not only a formidable adversary but also an inspiration to many.

As he faces numerous challenges with a big smile on his face, Luffy gathers one-of-a-kind companions to join him in his ambitious endeavor, together embracing perils and wonders on their once-in-a-lifetime adventure.

[Written by MAL Rewrite]'),
(2035760, 'Shingeki no Kyojin Season 3', '進撃の巨人 Season3', 2, 3, '2018-07-23', 8.64, 18.0, 'Still threatened by the "Titans" that rob them of their freedom, mankind remains caged inside the two remaining walls. Efforts to eradicate these monsters continue; however, threats arise not only from the Titans beyond the walls, but from the humans within them as well.

After being rescued from the Colossal and Armored Titans, Eren Yaeger devotes himself to improving his Titan form. Krista Lenz struggles to accept the loss of her friend, Captain Levi chooses Eren and his friends to form his new personal squad, and Commander Erwin Smith recovers from his injuries. All seems well for the soldiers, until the government suddenly demands custody of Eren and Krista. The Survey Corps'' recent successes have drawn attention, and a familiar face from Levi''s past is sent to collect the wanted soldiers. Sought after by the government, Levi and his new squad must evade their adversaries in hopes of keeping Eren and Krista safe.

Eren and his fellow soldiers are not only fighting for their survival against the terrifying Titans, but also against the terror of a far more conniving foe: their fellow humans.

[Written by MAL Rewrite]'),
(2028851, 'Koe no Katachi', '聲の形', 2, 3, '2016-09-17', 8.93, 19.0, 'As a wild youth, elementary school student Shouya Ishida sought to beat boredom in the cruelest ways. When the deaf Shouko Nishimiya transfers into his class, Shouya and the rest of his class thoughtlessly bully her for fun. However, when her mother notifies the school, he is singled out and blamed for everything done to her. With Shouko transferring out of the school, Shouya is left at the mercy of his classmates. He is heartlessly ostracized all throughout elementary and middle school, while teachers turn a blind eye.

Now in his third year of high school, Shouya is still plagued by his wrongdoings as a young boy. Sincerely regretting his past actions, he sets out on a journey of redemption: to meet Shouko once more and make amends.

Koe no Katachi tells the heartwarming tale of Shouya''s reunion with Shouko and his honest attempts to redeem himself, all while being continually haunted by the shadows of his past.
 
[Written by MAL Rewrite]'),
(2038524, 'Shingeki no Kyojin Season 3 Part 2', '進撃の巨人 Season3 Part.2', 2, 3, '2019-04-29', 9.05, 20.0, 'Seeking to restore humanity''s diminishing hope, the Survey Corps embark on a mission to retake Wall Maria, where the battle against the merciless "Titans" takes the stage once again.

Returning to the tattered Shiganshina District that was once his home, Eren Yeager and the Corps find the town oddly unoccupied by Titans. Even after the outer gate is plugged, they strangely encounter no opposition. The mission progresses smoothly until Armin Arlert, highly suspicious of the enemy''s absence, discovers distressing signs of a potential scheme against them. 

Shingeki no Kyojin Season 3 Part 2 follows Eren as he vows to take back everything that was once his. Alongside him, the Survey Corps strive—through countless sacrifices—to carve a path towards victory and uncover the secrets locked away in the Yeager family''s basement.

[Written by MAL Rewrite]'),
(2019815, 'No Game No Life', 'ノーゲーム・ノーライフ', 2, 3, '2014-04-09', 8.03, 21.0, 'Sixteen sentient races inhabit Disboard, a world overseen by Tet, the One True God. The lowest of the sixteen—Imanity—consists of humans, a race with no affinity for magic. In a place where everything is decided through simple games, humankind seems to have no way out of their predicament—but the arrival of two outsiders poses a change.

On Earth, stepsiblings Sora and Shiro are two inseparable shut-ins who dominate various online games under the username "Blank." While notorious on the internet, the pair believe that life is merely another dull game. However, after responding to a message from an unknown user, they are suddenly transported to Disboard. The mysterious sender turns out to be Tet, who informs them about the world''s absolute rules. After Tet leaves, Sora and Shiro begin their search for more information and a place to stay, taking them to Elkia—Imanity''s only remaining kingdom.

There, the duo encounters Stephanie Dola, an emotional girl vying for the kingdom''s sovereignty. In desperation, she attempts to regain her father''s throne, but her foolhardiness makes her goal unachievable. Inspired by the girl''s motivation and passion, Sora and Shiro decide to aid Stephanie in getting Elkia back on its feet, ultimately aiming to become the new rulers of the enigmatic realm.

[Written by MAL Rewrite]'),
(2001575, 'Code Geass: Hangyaku no Lelouch', 'コードギアス 反逆のルルーシュ', 2, 3, '2006-10-06', 8.71, 22.0, 'In the year 2010, the Holy Empire of Britannia is establishing itself as a dominant military nation, starting with the conquest of Japan. Renamed to Area 11 after its swift defeat, Japan has seen significant resistance against these tyrants in an attempt to regain independence.

Lelouch Lamperouge, a Britannian student, unfortunately finds himself caught in a crossfire between the Britannian and the Area 11 rebel armed forces. He is able to escape, however, thanks to the timely appearance of a mysterious girl named C.C., who bestows upon him Geass, the "Power of Kings." Realizing the vast potential of his newfound "power of absolute obedience," Lelouch embarks upon a perilous journey as the masked vigilante known as Zero, leading a merciless onslaught against Britannia in order to get revenge once and for all.

[Written by MAL Rewrite]'),
(2031240, 'Re:Zero kara Hajimeru Isekai Seikatsu', 'Re:ゼロから始める異世界生活', 2, 3, '2016-04-04', 8.25, 23.0, 'When Subaru Natsuki leaves the convenience store, the last thing he expects is to be wrenched from his everyday life and dropped into a fantasy world. Things are not looking good for the bewildered teenager; however, not long after his arrival, he is attacked by some thugs. Armed with only a bag of groceries and a now useless cell phone, he is quickly beaten to a pulp. Fortunately, a mysterious beauty named Satella, in hot pursuit after the one who stole her insignia, happens upon Subaru and saves him. In order to thank the honest and kindhearted girl, Subaru offers to help in her search, and later that night, he even finds the whereabouts of that which she seeks. But unbeknownst to them, a much darker force stalks the pair from the shadows, and just minutes after locating the insignia, Subaru and Satella are brutally murdered.

However, Subaru immediately reawakens to a familiar scene—confronted by the same group of thugs, meeting Satella all over again—the enigma deepens as history inexplicably repeats itself.

[Written by MAL Rewrite]'),
(2023273, 'Shigatsu wa Kimi no Uso', '四月は君の嘘', 2, 3, '2014-10-10', 8.64, 24.0, 'Kousei Arima is a child prodigy known as the "Human Metronome" for playing the piano with precision and perfection. Guided by a strict mother and rigorous training, Kousei dominates every competition he enters, earning the admiration of his musical peers and praise from audiences. When his mother suddenly passes away, the subsequent trauma makes him unable to hear the sound of a piano, and he never takes the stage thereafter.

Nowadays, Kousei lives a quiet and unassuming life as a junior high school student alongside his friends Tsubaki Sawabe and Ryouta Watari. While struggling to get over his mother''s death, he continues to cling to music. His monochrome life turns upside down the day he encounters the eccentric violinist Kaori Miyazono, who thrusts him back into the spotlight as her accompanist. Through a little lie, these two young musicians grow closer together as Kaori tries to fill Kousei''s world with color.

[Written by MAL Rewrite]'),
(2036456, 'Boku no Hero Academia 3rd Season', '僕のヒーローアカデミア', 2, 3, '2018-04-07', 7.98, 25.0, 'As summer arrives for the students at UA Academy, each of these superheroes-in-training puts in their best efforts to become renowned heroes. They head off to a forest training camp run by UA''s pro heroes, where the students face one another in battle and go through dangerous tests, improving their abilities and pushing past their limits. However, their school trip is suddenly turned upside down when the League of Villains arrives, invading the camp with a mission to capture one of the students. 

Boku no Hero Academia 3rd Season follows Izuku "Deku" Midoriya, an ambitious student training to achieve his dream of becoming a hero similar to his role model—All Might. Being one of the students caught up amidst the chaos of the villain attack, Deku must take a stand with his classmates and fight for their survival.

[Written by MAL Rewrite]'),
(2004224, 'Toradora!', 'とらドラ！', 2, 3, '2008-10-02', 8.04, 26.0, 'Ryuuji Takasu is a gentle high school student with a love for housework; but in contrast to his kind nature, he has an intimidating face that often gets him labeled as a delinquent. On the other hand is Taiga Aisaka, a small, doll-like student, who is anything but a cute and fragile girl. Equipped with a wooden katana and feisty personality, Taiga is known throughout the school as the "Palmtop Tiger."

One day, an embarrassing mistake causes the two students to cross paths. Ryuuji discovers that Taiga actually has a sweet side: she has a crush on the popular vice president, Yuusaku Kitamura, who happens to be his best friend. But things only get crazier when Ryuuji reveals that he has a crush on Minori Kushieda—Taiga''s best friend!

Toradora! is a romantic comedy that follows this odd duo as they embark on a quest to help each other with their respective crushes, forming an unlikely alliance in the process.

[Written by MAL Rewrite]'),
(2032182, 'Mob Psycho 100', 'モブサイコ100', 2, 3, '2016-07-11', 8.49, 27.0, 'Eighth-grader Shigeo "Mob" Kageyama has tapped into his inner wellspring of psychic prowess at a young age. But the power quickly proves to be a liability when he realizes the potential danger in his skills. Choosing to suppress his power, Mob''s only present use for his ability is to impress his longtime crush, Tsubomi, who soon grows bored of the same tricks.

In order to effectuate control on his skills, Mob enlists himself under the wing of Arataka Reigen, a con artist claiming to be a psychic, who exploits Mob''s powers for pocket change. Now, exorcising evil spirits on command has become a part of Mob''s daily, monotonous life. However, the psychic energy he exerts is barely the tip of the iceberg; if his vast potential and unrestrained emotions run berserk, a cataclysmic event that would render him completely unrecognizable will be triggered. The progression toward Mob''s explosion is rising and attempting to stop it is futile.

[Written by MAL Rewrite]'),
(2020507, 'Noragami', 'ノラガミ', 2, 3, '2014-01-05', 7.94, 28.0, 'In times of need, if you look in the right place, you just may see a strange telephone number scrawled in red. If you call this number, you will hear a young man introduce himself as the Yato God.

Yato is a minor deity and a self-proclaimed "Delivery God," who dreams of having millions of worshippers. Without a single shrine dedicated to his name, however, his goals are far from being realized. He spends his days doing odd jobs for five yen apiece, until his weapon partner becomes fed up with her useless master and deserts him.

Just as things seem to be looking grim for the god, his fortune changes when a middle school girl, Hiyori Iki, supposedly saves Yato from a car accident, taking the hit for him. Remarkably, she survives, but the event has caused her soul to become loose and hence able to leave her body. Hiyori demands that Yato return her to normal, but upon learning that he needs a new partner to do so, reluctantly agrees to help him find one. And with Hiyori''s help, Yato''s luck may finally be turning around.

[Written by MAL Rewrite]'),
(2031043, 'Boku dake ga Inai Machi', '僕だけがいない街', 2, 3, '2016-01-08', 8.31, 29.0, 'When tragedy is about to strike, Satoru Fujinuma finds himself sent back several minutes before the accident occurs. The detached, 29-year-old manga artist has taken advantage of this powerful yet mysterious phenomenon, which he calls "Revival," to save many lives.
 
However, when he is wrongfully accused of murdering someone close to him, Satoru is sent back to the past once again, but this time to 1988, 18 years in the past. Soon, he realizes that the murder may be connected to the abduction and killing of one of his classmates, the solitary and mysterious Kayo Hinazuki, that took place when he was a child. This is his chance to make things right.
 
Boku dake ga Inai Machi follows Satoru in his mission to uncover what truly transpired 18 years ago and prevent the death of his classmate while protecting those he cares about in the present.

[Written by MAL Rewrite]'),
(2040028, 'Shingeki no Kyojin: The Final Season', '進撃の巨人 The Final Season', 2, 3, '2020-12-07', 8.79, 30.0, 'Gabi Braun and Falco Grice have been training their entire lives to inherit one of the seven Titans under Marley''s control and aid their nation in eradicating the Eldians on Paradis. However, just as all seems well for the two cadets, their peace is suddenly shaken by the arrival of Eren Yeager and the remaining members of the Survey Corps.

Having finally reached the Yeager family basement and learned about the dark history surrounding the Titans, the Survey Corps has at long last found the answer they so desperately fought to uncover. With the truth now in their hands, the group set out for the world beyond the walls.

In Shingeki no Kyojin: The Final Season, two utterly different worlds collide as each party pursues its own agenda in the long-awaited conclusion to Paradis'' fight for freedom.

[Written by MAL Rewrite]'),
(2022199, 'Akame ga Kill!', 'アカメが斬る！', 2, 3, '2014-07-07', 7.48, 31.0, 'Night Raid is the covert assassination branch of the Revolutionary Army, an uprising assembled to overthrow Prime Minister Honest, whose avarice and greed for power has led him to take advantage of the child emperor''s inexperience. Without a strong and benevolent leader, the rest of the nation is left to drown in poverty, strife, and ruin. Though the Night Raid members are all experienced killers, they understand that taking lives is far from commendable and that they will likely face retribution as they mercilessly eliminate anyone who stands in the revolution''s way.

This merry band of assassins'' newest member is Tatsumi, a naïve boy from a remote village who had embarked on a journey to help his impoverished hometown and was won over by not only Night Raid''s ideals, but also their resolve. Akame ga Kill! follows Tatsumi as he fights the Empire and comes face-to-face with powerful weapons, enemy assassins, challenges to his own morals and values, and ultimately, what it truly means to be an assassin with a cause.

[Written by MAL Rewrite]'),
(2024833, 'Ansatsu Kyoushitsu', '暗殺教室', 2, 3, '2015-01-10', 8.07, 32.0, 'Tucked in the mountains near the elite Kunugigaoka Middle School lies a small derelict building that houses the delinquents and dropouts of Class 3-E. Looked down upon by their peers, the students in this class appear to have little hope in advancing their academic careers. That is, until the national government tasks them with eliminating the greatest threat to their planet: their new teacher. 

Having already destroyed the moon, the octopus-like professor—dubbed "Koro-sensei"—has now threatened to destroy the Earth by March of the following year. In light of their mission, the students have found that killing him is easier said than done. Not only can Koro-sensei move at speeds of up to Mach 20, but he can also resist almost every earthly weapon. Ironically, he also proves to be one of the best teachers Class 3-E has ever had. Training the class to excel in both their studies as students and skills as assassins, Koro-sensei is confident that his students'' ingenuity and indomitable will could return them to the main campus. 

Through trial and error, Nagisa Shiota, as well as the other students of Class 3-E, must figure out Koro-sensei''s weaknesses—and fast, for the very fate of the world depends upon it.

[Written by MAL Rewrite]'),
(2023755, 'Nanatsu no Taizai', '七つの大罪', 2, 3, '2014-10-05', 7.6, 33.0, 'In a world similar to the European Middle Ages, the feared yet revered Holy Knights of Britannia use immensely powerful magic to protect the region of Britannia and its kingdoms. However, a small subset of the Knights supposedly betrayed their homeland and turned their blades against their comrades in an attempt to overthrow the ruler of Liones. They were defeated by the Holy Knights, but rumors continued to persist that these legendary knights, called the "Seven Deadly Sins," were still alive. Ten years later, the Holy Knights themselves staged a coup d’état, and thus became the new, tyrannical rulers of the Kingdom of Liones.

Based on the best-selling manga series of the same name, Nanatsu no Taizai follows the adventures of Elizabeth, the third princess of the Kingdom of Liones, and her search for the Seven Deadly Sins. With their help, she endeavors to not only take back her kingdom from the Holy Knights, but to also seek justice in an unjust world.
 
[Written by MAL Rewrite]'),
(2000269, 'Bleach', 'BLEACH - ブリーチ -', 2, 3, '2004-10-05', 7.99, 34.0, 'Ichigo Kurosaki is an ordinary high schooler—until his family is attacked by a Hollow, a corrupt spirit that seeks to devour human souls. It is then that he meets a Soul Reaper named Rukia Kuchiki, who gets injured while protecting Ichigo''s family from the assailant. To save his family, Ichigo accepts Rukia''s offer of taking her powers and becomes a Soul Reaper as a result.

However, as Rukia is unable to regain her powers, Ichigo is given the daunting task of hunting down the Hollows that plague their town. However, he is not alone in his fight, as he is later joined by his friends—classmates Orihime Inoue, Yasutora Sado, and Uryuu Ishida—who each have their own unique abilities. As Ichigo and his comrades get used to their new duties and support each other on and off the battlefield, the young Soul Reaper soon learns that the Hollows are not the only real threat to the human world.

[Written by MAL Rewrite]'),
(2006547, 'Angel Beats!', 'Angel Beats!（エンジェルビーツ!）', 2, 3, '2010-04-03', 8.05, 35.0, 'Death is one of many mysteries that has left humanity in the dark since the dawn of time. However, the burning question of what happens to the soul after one dies is soon answered to 17-year-old Yuzuru Otonashi. Waking up with no previous memories in a dimension between life and death, he discovers the unsettling truth of the afterlife.  

Taking the form of a high school, this bizarre dimension is designated to shelter those who died unwanted deaths. Feeling wronged by God during their earthly lives, the school''s residents have decided to form the Afterlife Battlefront—a rebellious faction determined to oppose their god-like student council president, Kanade "Angel" Tachibana. The group''s leader, Yuri Nakamura, recruits Otonashi in their fight against Angel in order to take control of their own lives. However, questioning the morality behind their actions, Otonashi takes a step behind the enemy lines to understand the opposing side of their common fate.

[Written by MAL Rewrite]'),
(2020583, 'Haikyuu!!', 'ハイキュー!!', 2, 3, '2014-04-06', 8.43, 36.0, 'Ever since having witnessed the "Little Giant" and his astonishing skills on the volleyball court, Shouyou Hinata has been bewitched by the dynamic nature of the sport. Even though his attempt to make his debut as a volleyball regular during a middle school tournament went up in flames, he longs to prove that his less-than-impressive height ceases to be a hindrance in the face of his sheer will and perseverance.

When Hinata enrolls in Karasuno High School, the Little Giant''s alma mater, he believes that he is one step closer to his goal of becoming a professional volleyball player. Although the school only retains a shadow of its former glory, Hinata''s conviction isn''t shaken until he learns that Tobio Kageyama—the prodigy who humiliated Hinata''s middle school volleyball team in a crushing defeat—is now his teammate.

To fulfill his desire of leaving a mark on the realm of volleyball—so often regarded as the domain of the tall and the strong—Hinata must smooth out his differences with Kageyama. Only when Hinata learns what it takes to be a part of a team will he be able to join the race to the top in earnest.

[Written by MAL Rewrite]'),
(2037779, 'Yakusoku no Neverland', '約束のネバーランド', 2, 3, '2019-01-11', 8.47, 37.0, 'Surrounded by a forest and a gated entrance, the Grace Field House is inhabited by orphans happily living together as one big family, looked after by their "Mama," Isabella. Although they are required to take tests daily, the children are free to spend their time as they see fit, usually playing outside, as long as they do not venture too far from the orphanage—a rule they are expected to follow no matter what. However, all good times must come to an end, as every few months, a child is adopted and sent to live with their new family, never to be heard from again.

However, the three oldest siblings have their suspicions about what is actually happening at the orphanage, and they are about to discover the cruel fate that awaits the children living at Grace Field, including the twisted nature of their beloved Mama.

[Written by MAL Rewrite]'),
(2030831, 'Kono Subarashii Sekai ni Shukufuku wo!', 'この素晴らしい世界に祝福を！', 2, 3, '2016-01-14', 8.09, 38.0, 'After dying a laughable and pathetic death on his way back from buying a game, high school student and recluse Kazuma Satou finds himself sitting before a beautiful but obnoxious goddess named Aqua. She provides the NEET with two options: continue on to heaven or reincarnate in every gamer''s dream—a real fantasy world! Choosing to start a new life, Kazuma is quickly tasked with defeating a Demon King who is terrorizing villages. But before he goes, he can choose one item of any kind to aid him in his quest, and the future hero selects Aqua. But Kazuma has made a grave mistake—Aqua is completely useless!

Unfortunately, their troubles don''t end here; it turns out that living in such a world is far different from how it plays out in a game. Instead of going on a thrilling adventure, the duo must first work to pay for their living expenses. Indeed, their misfortunes have only just begun!

[Written by MAL Rewrite]'),
(2010620, 'Mirai Nikki (TV)', '未来日記', 2, 3, '2011-10-09', 7.38, 39.0, 'Yukiteru Amano is a shy middle schooler who regularly keeps track of what he does in his daily life by writing down all of his activities on his phone—a digital diary. Despite having no friends at school, Yukiteru is frequently seen talking to his supposedly imaginary friends Deus Ex Machina, the god of time and space; and Deus'' servant, Mur Mur.

One day, Yukiteru wakes up and discovers that certain events of his day are preemptively displayed on his cellphone. While initially dismissing it as a coincidence, he slowly realizes that the incidents written in his phone actually take place in the near future. After spending the day benefiting from this new asset, Yukiteru learns that his classmate Yuno Gasai possesses a similar diary.

As the two team up to defeat an odd pursuer and head back to their respective homes, Deus Ex Machina explains that they—alongside 10 other contestants—have been drawn into a survival game whose victor will become the deity''s successor. With no other options, Yukiteru and Yuno must use their cellphones—now called "Future Diaries"—to survive this unforgiving battle royale.

[Written by MAL Rewrite]'),
(2021881, 'Sword Art Online II', 'ソードアート・オンライン II', 2, 3, '2014-07-05', 6.72, 40.0, 'A year after escaping Sword Art Online, Kazuto Kirigaya has been settling back into the real world. However, his peace is short-lived as a new incident occurs in a game called Gun Gale Online, where a player by the name of Death Gun appears to be killing people in the real world by shooting them in-game. Approached by officials to assist in investigating the murders, Kazuto assumes his persona of Kirito once again and logs into Gun Gale Online, intent on stopping the killer.

Once inside, Kirito meets Sinon, a highly skilled sniper afflicted by a traumatic past. She is soon dragged in his chase after Death Gun, and together they enter the Bullet of Bullets, a tournament where their target is sure to appear. Uncertain of Death Gun''s real powers, Kirito and Sinon race to stop him before he has the chance to claim another life. Not everything goes smoothly, however, as scars from the past impede their progress. In a high-stakes game where the next victim could easily be one of them, Kirito puts his life on the line in the virtual world once more.

[Written by MAL Rewrite]');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2000001, 'Cowboy Bebop', 'カウボーイビバップ', 2, 3, '1998-04-03', 8.75, 41.0, 'Crime is timeless. By the year 2071, humanity has expanded across the galaxy, filling the surface of other planets with settlements like those on Earth. These new societies are plagued by murder, drug use, and theft, and intergalactic outlaws are hunted by a growing number of tough bounty hunters.

Spike Spiegel and Jet Black pursue criminals throughout space to make a humble living. Beneath his goofy and aloof demeanor, Spike is haunted by the weight of his violent past. Meanwhile, Jet manages his own troubled memories while taking care of Spike and the Bebop, their ship. The duo is joined by the beautiful con artist Faye Valentine, odd child Edward Wong Hau Pepelu Tivrusky IV, and Ein, a bioengineered Welsh corgi.

While developing bonds and working to catch a colorful cast of criminals, the Bebop crew''s lives are disrupted by a menace from Spike''s past. As a rival''s maniacal plot continues to unravel, Spike must choose between life with his newfound family or revenge for his old wounds.

[Written by MAL Rewrite]'),
(2009919, 'Ao no Exorcist', '青の祓魔師', 2, 3, '2011-04-17', 7.47, 42.0, 'Humans and demons are two sides of the same coin, as are Assiah and Gehenna, their respective worlds. The only way to travel between the realms is by the means of possession, like in ghost stories. However, Satan, the ruler of Gehenna, cannot find a suitable host to possess and therefore, remains imprisoned in his world. In a desperate attempt to conquer Assiah, he sends his son instead, intending for him to eventually grow into a vessel capable of possession by the demon king.

Ao no Exorcist follows Rin Okumura who appears to be an ordinary, somewhat troublesome teenager—that is until one day he is ambushed by demons. His world turns upside down when he discovers that he is in fact the very son of Satan and that his demon father wishes for him to return so they can conquer Assiah together. Not wanting to join the king of Gehenna, Rin decides to begin training to become an exorcist so that he can fight to defend Assiah alongside his brother Yukio.

[Written by MAL Rewrite]'),
(2022535, 'Kiseijuu: Sei no Kakuritsu', '寄生獣 セイの格率', 2, 3, '2014-10-09', 8.32, 43.0, 'All of a sudden, they arrived: parasitic aliens that descended upon Earth and quickly infiltrated humanity by burrowing into the brains of vulnerable targets. These insatiable beings acquire full control of their host and are able to morph into a variety of forms in order to feed on unsuspecting prey.
 
Sixteen-year-old high school student Shinichi Izumi falls victim to one of these parasites, but it fails to take over his brain, ending up in his right hand instead. Unable to relocate, the parasite, now named Migi, has no choice but to rely on Shinichi in order to stay alive. Thus, the pair is forced into an uneasy coexistence and must defend themselves from hostile parasites that hope to eradicate this new threat to their species.

[Written by MAL Rewrite]'),
(2000030, 'Shinseiki Evangelion', '新世紀エヴァンゲリオン', 2, 3, '1995-10-04', 8.37, 44.0, 'Fifteen years after a cataclysmic event known as the Second Impact, the world faces a new threat: monstrous celestial beings called Angels invade Tokyo-3 one by one. Mankind is unable to defend themselves against the Angels despite utilizing their most advanced munitions and military tactics. The only hope for human salvation rests in the hands of NERV, a mysterious organization led by the cold Gendou Ikari. NERV operates giant humanoid robots dubbed "Evangelions" to combat the Angels with state-of-the-art advanced weaponry and protective barriers known as Absolute Terror Fields.

Years after being abandoned by his father, Shinji Ikari, Gendou''s 14-year-old son, returns to Tokyo-3. Shinji undergoes a perpetual internal battle against the deeply buried trauma caused by the loss of his mother and the emotional neglect he suffered at the hands of his father. Terrified to open himself up to another, Shinji''s life is forever changed upon meeting 29-year-old Misato Katsuragi, a high-ranking NERV officer who shows him a free-spirited maternal kindness he has never experienced.

A devastating Angel attack forces Shinji into action as Gendou reveals his true motive for inviting his son back to Tokyo-3: Shinji is the only child capable of efficiently piloting Evangelion Unit-01, a new robot that synchronizes with his biometrics. Despite the brutal psychological trauma brought about by piloting an Evangelion, Shinji defends Tokyo-3 against the angelic threat, oblivious to his father''s dark machinations.

[Written by MAL Rewrite]'),
(2000199, 'Sen to Chihiro no Kamikakushi', '千と千尋の神隠し', 2, 3, '2001-07-20', 8.77, 45.0, 'Stubborn, spoiled, and naïve, 10-year-old Chihiro Ogino is less than pleased when she and her parents discover an abandoned amusement park on the way to their new house. Cautiously venturing inside, she realizes that there is more to this place than meets the eye, as strange things begin to happen once dusk falls. Ghostly apparitions and food that turns her parents into pigs are just the start—Chihiro has unwittingly crossed over into the spirit world. Now trapped, she must summon the courage to live and work amongst spirits, with the help of the enigmatic Haku and the cast of unique characters she meets along the way.

Vivid and intriguing, Sen to Chihiro no Kamikakushi tells the story of Chihiro''s journey through an unfamiliar world as she strives to save her parents and return home.

[Written by MAL Rewrite]'),
(2033352, 'Violet Evergarden', 'ヴァイオレット・エヴァーガーデン', 2, 3, '2018-01-11', 8.69, 46.0, 'The Great War finally came to an end after four long years of conflict; fractured in two, the continent of Telesis slowly began to flourish once again. Caught up in the bloodshed was Violet Evergarden, a young girl raised for the sole purpose of decimating enemy lines. Hospitalized and maimed in a bloody skirmish during the War''s final leg, she was left with only words from the person she held dearest, but with no understanding of their meaning.

Recovering from her wounds, Violet starts a new life working at CH Postal Services after a falling out with her new intended guardian family. There, she witnesses by pure chance the work of an "Auto Memory Doll," amanuenses that transcribe people''s thoughts and feelings into words on paper. Moved by the notion, Violet begins work as an Auto Memory Doll, a trade that will take her on an adventure, one that will reshape the lives of her clients and hopefully lead to self-discovery.

[Written by MAL Rewrite]'),
(2044511, 'Chainsaw Man', 'チェンソーマン', 2, 3, '2022-10-12', 8.43, 47.0, 'Denji is robbed of a normal teenage life, left with nothing but his deadbeat father''s overwhelming debt. His only companion is his pet, the chainsaw devil Pochita, with whom he slays devils for money that inevitably ends up in the yakuza''s pockets. All Denji can do is dream of a good, simple life: one with delicious food and a beautiful girlfriend by his side. But an act of greedy betrayal by the yakuza leads to Denji''s brutal, untimely death, crushing all hope of him ever achieving happiness.

Remarkably, an old contract allows Pochita to merge with the deceased Denji and bestow devil powers on him, changing him into a hybrid able to transform his body parts into chainsaws. Because Denji''s new abilities pose a significant risk to society, the Public Safety Bureau''s elite devil hunter Makima takes him in, letting him live as long as he obeys her command. Guided by the promise of a content life alongside an attractive woman, Denji devotes everything and fights with all his might to make his naive dreams a reality.

[Written by MAL Rewrite]'),
(2037450, 'Seishun Buta Yarou wa Bunny Girl Senpai no Yume wo Minai', '青春ブタ野郎はバニーガール先輩の夢を見ない', 2, 3, '2018-10-04', 8.23, 48.0, 'The rare and inexplicable Puberty Syndrome is thought of as a myth. It is a rare disease which only affects teenagers, and its symptoms are so supernatural that hardly anyone recognizes it as a legitimate occurrence. However, high school student Sakuta Azusagawa knows from personal experience that it is very much real, and happens to be quite prevalent in his school.

Mai Sakurajima is a third-year high school student who gained fame in her youth as a child actress, but recently halted her promising career for reasons unknown to the public. With an air of unapproachability, she is well known throughout the school, but none dare interact with her—that is until Sakuta sees her wandering the library in a bunny girl costume. Despite the getup, no one seems to notice her, and after confronting her, he realizes that she is another victim of Puberty Syndrome. As Sakuta tries to help Mai through her predicament, his actions bring him into contact with more girls afflicted with the elusive disease.

[Written by MAL Rewrite]'),
(2038691, 'Dr. Stone', 'ドクターストーン', 2, 3, '2019-07-05', 8.26, 49.0, 'After five years of harboring unspoken feelings, high-schooler Taiju Ooki is finally ready to confess his love to Yuzuriha Ogawa. Just when Taiju begins his confession however, a blinding green light strikes the Earth and petrifies mankind around the world—turning every single human into stone.

Several millennia later, Taiju awakens to find the modern world completely nonexistent, as nature has flourished in the years humanity stood still. Among a stone world of statues, Taiju encounters one other living human: his science-loving friend Senkuu, who has been active for a few months. Taiju learns that Senkuu has developed a grand scheme—to launch the complete revival of civilization with science. Taiju''s brawn and Senkuu''s brains combine to forge a formidable partnership, and they soon uncover a method to revive those petrified.

However, Senkuu''s master plan is threatened when his ideologies are challenged by those who awaken. All the while, the reason for mankind''s petrification remains unknown.

[Written by MAL Rewrite]'),
(2002904, 'Code Geass: Hangyaku no Lelouch R2', 'コードギアス 反逆のルルーシュ R2', 2, 3, '2008-04-06', 8.92, 50.0, 'One year has passed since the Black Rebellion, a failed uprising against the Holy Britannian Empire led by the masked vigilante Zero, who is now missing. At a loss without their revolutionary leader, Area 11''s resistance group—the Black Knights—find themselves too powerless to combat the brutality inflicted upon the Elevens by Britannia, which has increased significantly in order to crush any hope of a future revolt. 

Lelouch Lamperouge, having lost all memory of his double life, is living peacefully alongside his friends as a high school student at Ashford Academy. His former partner C.C., unable to accept this turn of events, takes it upon herself to remind him of his past purpose, hoping that the mastermind Zero will rise once again to finish what he started.

[Written by MAL Rewrite]'),
(2037999, 'Kaguya-sama wa Kokurasetai: Tensai-tachi no Renai Zunousen', 'かぐや様は告らせたい～天才たちの恋愛頭脳戦～', 2, 3, '2019-01-12', 8.4, 51.0, 'At the renowned Shuchiin Academy, Miyuki Shirogane and Kaguya Shinomiya are the student body''s top representatives. Ranked the top student in the nation and respected by peers and mentors alike, Miyuki serves as the student council president. Alongside him, the vice president Kaguya—eldest daughter of the wealthy Shinomiya family—excels in every field imaginable. They are the envy of the entire student body, regarded as the perfect couple.

However, despite both having already developed feelings for the other, neither are willing to admit them. The first to confess loses, will be looked down upon, and will be considered the lesser. With their honor and pride at stake, Miyuki and Kaguya are both equally determined to be the one to emerge victorious on the battlefield of love!

[Written by MAL Rewrite]'),
(2028223, 'Death Parade', 'デス・パレード', 2, 3, '2015-01-10', 8.13, 52.0, 'After death, either Heaven or Hell awaits most humans. But for a select few, death brings them to Quindecim—a bar where only pairs of people who die at the same time can enter. Attending the bar is an enigmatic figure known as Decim, who also acts as the arbiter. He passes judgment on those who wind up at Quindecim by challenging them to a life-threatening game. These games determine if the patron''s soul will reincarnate into a new life, or be sent into the void, never to be seen again.

From darts and bowling to fighting games, the true nature of each patron slowly comes to light as they wager their souls. Though his methods remain unchanged, the sudden appearance of a black-haired amnesiac causes Decim to reevaluate his own rulings.

[Written by MAL Rewrite]'),
(2038408, 'Boku no Hero Academia 4th Season', '僕のヒーローアカデミア', 2, 3, '2019-10-12', 7.86, 53.0, 'After successfully passing his Provisional Hero License exam, Izuku "Deku" Midoriya seeks out an extracurricular internship with a professional hero agency. At the recommendation of his mentor All Might, Deku lands a position under All Might''s former sidekick, Sir Nighteye, now a famous hero in his own right.

As Deku''s classmates further their own abilities through various internships, up-and-coming villain Kai Chisaki utilizes his terrifying powers to gather favor in the criminal underworld. Known by the moniker Overhaul, Chisaki''s ambitions collide with the League of Villains and its leader, Tomura Shigaraki.

Through his work with Sir Nighteye, Deku discovers Chisaki''s crime syndicate and the villain''s hostile relationship with a mysterious young girl named Eri. Fearing for the child''s safety, Deku and his upperclassman Mirio Toogata must work together to put an end to Chisaki''s reign of terror.

[Written by MAL Rewrite]'),
(2034572, 'Black Clover', 'ブラッククローバー', 2, 3, '2017-10-03', 8.14, 54.0, 'Asta and Yuno were abandoned at the same church on the same day. Raised together as children, they came to know of the "Wizard King"—a title given to the strongest mage in the kingdom—and promised that they would compete against each other for the position of the next Wizard King. However, as they grew up, the stark difference between them became evident. While Yuno is able to wield magic with amazing power and control, Asta cannot use magic at all and desperately tries to awaken his powers by training physically.

When they reach the age of 15, Yuno is bestowed a spectacular Grimoire with a four-leaf clover, while Asta receives nothing. However, soon after, Yuno is attacked by a person named Lebuty, whose main purpose is to obtain Yuno''s Grimoire. Asta tries to fight Lebuty, but he is outmatched. Though without hope and on the brink of defeat, he finds the strength to continue when he hears Yuno''s voice. Unleashing his inner emotions in a rage, Asta receives a five-leaf clover Grimoire, a "Black Clover" giving him enough power to defeat Lebuty. A few days later, the two friends head out into the world, both seeking the same goal—to become the Wizard King!

[Written by MAL Rewrite]'),
(2027899, 'Tokyo Ghoul √A', '東京喰種√A', 2, 3, '2015-01-09', 7.03, 55.0, 'Ken Kaneki has finally come to accept the monstrous, flesh-craving part of himself that he has feared and despised for so long. After escaping captivity and torture, Kaneki joins Aogiri Tree—the very militant ghoul organization that had abducted him, leading his friends to question his true motive and loyalty.

As tension between the government and the ghouls continues to rise, the Commission of Counter Ghoul, the government''s specialized anti-ghoul agency, has intensified their efforts to completely purge Tokyo of ghouls. This threatens the transient peace of Kaneki''s friends and former comrades—the ghouls at the Anteiku coffee shop. Aware of the dangerous situation, Kaneki faces several battles that puts his precious fleeting humanity on the line.

[Written by MAL Rewrite]'),
(2050265, 'Spy x Family', 'SPY×FAMILY', 2, 3, '2022-04-09', 8.42, 56.0, 'Corrupt politicians, frenzied nationalists, and other warmongering forces constantly jeopardize the thin veneer of peace between neighboring countries Ostania and Westalis. In spite of their plots, renowned spy and master of disguise "Twilight" fulfills dangerous missions one after another in the hope that no child will have to experience the horrors of war.

In the bustling Ostanian city of Berlint, Twilight dons the alias of "Loid Forger," an esteemed psychiatrist. However, his true intention is to gather intelligence on prominent politician Donovan Desmond, who only appears rarely in public at his sons'' school: the prestigious Eden Academy. Enlisting the help of unmarried city hall clerk Yor Briar to act as his wife and adopting the curious six-year-old orphan Anya as his daughter, Loid enacts his master plan. He will enroll Anya in Eden Academy, where Loid hopes she will excel and give him the opportunity to meet Donovan without arousing suspicion. 

Unfortunately for Loid, even a man of his talents has trouble playing the figure of a loving father and husband. And just like Loid is hiding his true identity, Yor—who is an underground assassin known as "Thorn Princess"—and Anya—an esper who can read people''s minds—have no plans to disclose their own secrets either. Although this picture-perfect family is founded on deception, the Forgers gradually come to understand that the love they share for one another trumps all else.

[Written by MAL Rewrite]'),
(2034134, 'One Punch Man 2nd Season', 'ワンパンマン 2期', 2, 3, '2019-04-10', 7.53, 57.0, 'In the wake of defeating Boros and his mighty army, Saitama has returned to his unremarkable everyday life in Z-City. However, unbeknownst to him, the number of monsters appearing is still continuously on the rise, putting a strain on the Hero Association''s resources. Their top executives decide on the bold move of recruiting hoodlums in order to help in their battle. But during the first meeting with these potential newcomers, a mysterious man calling himself Garou makes his appearance. Claiming to be a monster, he starts mercilessly attacking the crowd.

The mysterious Garou continues his rampage against the Hero Association, crushing every hero he encounters. He turns out to be the legendary martial artist Silverfang''s best former disciple and seems driven by unknown motives. Regardless, this beast of a man seems unstoppable. Intrigued by this puzzling new foe and with an insatiable thirst for money, Saitama decides to seize the opportunity and joins the interesting martial arts competition.

As the tournament commences and Garou continues his rampage, a new great menace reveals itself, threatening the entire human world. Could this finally be the earth-shattering catastrophe predicted by the great seer Madame Shibabawa?

[Written by MAL Rewrite]'),
(2014719, 'JoJo no Kimyou na Bouken (TV)', 'ジョジョの奇妙な冒険', 2, 3, '2012-10-06', 7.87, 58.0, 'The year is 1868; English nobleman George Joestar and his son Jonathan become indebted to Dario Brando after being rescued from a carriage incident. What the Joestars don''t realize, however, is that Dario had no intention of helping them; he believed they were dead and was trying to ransack their belongings. After Dario''s death 12 years later, George—hoping to repay his debt—adopts his son, Dio. 

While he publicly fawns over his new father, Dio secretly plans to steal the Joestar fortune. His first step is to create a divide between George and Jonathan. By constantly outdoing his foster brother, Dio firmly makes his place in the Joestar family. But when Dio pushes Jonathan too far, Jonathan defeats him in a brawl. 

Years later, the two appear to be close friends to the outside world. But trouble brews again when George falls ill, as Jonathan suspects that Dio is somehow behind the incident—and it appears he has more tricks up his sleeve.

[Written by MAL Rewrite]'),
(2018679, 'Kill la Kill', 'キルラキル', 2, 3, '2013-10-04', 8.03, 59.0, 'After the murder of her father, Ryuuko Matoi has been wandering the land in search of his killer. Following her only lead—the missing half of his invention, the Scissor Blade—she arrives at the prestigious Honnouji Academy, a high school unlike any other. The academy is ruled by the imposing and cold-hearted student council president Satsuki Kiryuuin alongside her powerful underlings, the Elite Four. In the school''s brutally competitive hierarchy, Satsuki bestows upon those at the top special clothes called "Goku Uniforms," which grant the wearer unique superhuman abilities. 

Thoroughly beaten in a fight against one of the students in uniform, Ryuuko retreats to her razed home where she stumbles across Senketsu, a rare and sentient "Kamui," or God Clothes. After coming into contact with Ryuuko''s blood, Senketsu awakens, latching onto her and providing her with immense power. Now, armed with Senketsu and the Scissor Blade, Ryuuko makes a stand against the Elite Four, hoping to reach Satsuki and uncover the culprit behind her father''s murder once and for all. 

[Written by MAL Rewrite]'),
(2006702, 'Fairy Tail', 'FAIRY TAIL（フェアリーテイル）', 2, 3, '2009-10-12', 7.57, 60.0, 'In the enchanted Kingdom of Fiore, the lively Lucy Heartfilia has one wish: to join the renowned Fairy Tail—one of the many magical wizard guilds scattered around the continent. Luckily, a chance encounter with Natsu Dragneel, the "Salamander" of Fairy Tail, whisks her into the legendary guild.

From Natsu''s rivalrous antics with ice wizard Gray Fullbuster to the frightening presence of the unmatched combat goddess Erza Scarlet, Fairy Tail''s powerful mages have a slight penchant for trouble. Through all the lucrative odd jobs and adventures to save the world from destruction lies an absolute and unyielding trust stronger than family that has formed between each guild member.

Teaming up with Natsu, Gray, and Erza, Lucy finds herself amidst the guild''s most misfit wizards. But as they constantly stand in the eye of every danger, there is one name that never ceases to resurface: Zeref, the feared master of dark magic.

[Written by MAL Rewrite]'),
(2037521, 'Vinland Saga', 'ヴィンランド・サガ', 2, 3, '2019-07-08', 8.78, 61.0, 'Young Thorfinn grew up listening to the stories of old sailors that had traveled the ocean and reached the place of legend, Vinland. It''s said to be warm and fertile, a place where there would be no need for fighting—not at all like the frozen village in Iceland where he was born, and certainly not like his current life as a mercenary. War is his home now. Though his father once told him, "You have no enemies, nobody does. There is nobody who it''s okay to hurt," as he grew, Thorfinn knew that nothing was further from the truth.

The war between England and the Danes grows worse with each passing year. Death has become commonplace, and the viking mercenaries are loving every moment of it. Allying with either side will cause a massive swing in the balance of power, and the vikings are happy to make names for themselves and take any spoils they earn along the way. Among the chaos, Thorfinn must take his revenge and kill Askeladd, the man who murdered his father. The only paradise for the vikings, it seems, is the era of war and death that rages on.

[Written by MAL Rewrite]'),
(2035849, 'Darling in the FranXX', 'ダーリン・イン・ザ・フランキス', 2, 3, '2018-01-13', 7.2, 62.0, 'In the distant future, humanity has been driven to near-extinction by giant beasts known as Klaxosaurs, forcing the surviving humans to take refuge in massive fortress cities called Plantations. Children raised here are trained to pilot giant mechas known as FranXX—the only weapons known to be effective against the Klaxosaurs—in boy-girl pairs. Bred for the sole purpose of piloting these machines, these children know nothing of the outside world and are only able to prove their existence by defending their race.  

Hiro, an aspiring FranXX pilot, has lost his motivation and self-confidence after failing an aptitude test. Skipping out on his class'' graduation ceremony, Hiro retreats to a forest lake, where he encounters a mysterious girl with two horns growing out of her head. She introduces herself by her codename Zero Two, which is known to belong to an infamous FranXX pilot known as the "Partner Killer." Before Hiro can digest the encounter, the Plantation is rocked by a sudden Klaxosaur attack. Zero Two engages the creature in her FranXX, but it is heavily damaged in the skirmish and crashes near Hiro. Finding her partner dead, Zero Two invites Hiro to pilot the mecha with her, and the duo easily defeats the Klaxosaur in the ensuing fight. With a new partner by his side, Hiro has been given a chance at redemption for his past failures, but at what cost?

[Written by MAL Rewrite]'),
(2011111, 'Another', 'アナザー', 2, 3, '2012-01-10', 7.46, 63.0, 'In class 3-3 of Yomiyama North Junior High, transfer student Kouichi Sakakibara makes his return after taking a sick leave for the first month of school. Among his new classmates, he is inexplicably drawn toward Mei Misaki—a reserved girl with an eyepatch whom he met in the hospital during his absence. But none of his classmates acknowledge her existence; they warn him not to acquaint himself with things that do not exist. Against their words of caution, Kouichi befriends Mei—soon learning of the sinister truth behind his friends'' apprehension.

The ominous rumors revolve around a former student of the class 3-3. However, no one will share the full details of the grim event with Kouichi. Engrossed in the curse that plagues his class, Kouichi sets out to discover its connection to his new friend. As a series of tragedies arise around them, it is now up to Kouichi, Mei, and their classmates to unravel the eerie mystery—but doing so will come at a hefty price.

[Written by MAL Rewrite]'),
(2040456, 'Kimetsu no Yaiba Movie: Mugen Ressha-hen', '劇場版 鬼滅の刃 無限列車編', 2, 3, '2020-10-16', 8.54, 64.0, 'After a string of mysterious disappearances begin to plague a train, the Demon Slayer Corps'' multiple attempts to remedy the problem prove fruitless. To prevent further casualties, the Flame Pillar, Kyoujurou Rengoku, takes it upon himself to eliminate the threat. Accompanying him are some of the Corps'' most promising new blood: Tanjirou Kamado, Zenitsu Agatsuma, and Inosuke Hashibira, who all hope to witness the fiery feats of this model demon slayer firsthand.

Unbeknownst to them, the demonic forces responsible for the disappearances have already put their sinister plan in motion. Under this demonic presence, the group must muster every ounce of their willpower and draw their swords to save all two hundred passengers onboard. As things begin to spiral out of control, Tanjirou''s resolve and commitment to duty are put to the test.

[Written by MAL Rewrite]'),
(2003588, 'Soul Eater', 'ソウルイーター', 2, 3, '2008-04-07', 7.86, 65.0, 'Death City is home to the famous Death Weapon Meister Academy (Shibusen), a technical academy headed by the Shinigami—Lord Death himself. Its mission: to raise Death Scythes for the Shinigami to wield against the many evils of their fantastical world. These Death Scythes, however, are not made from physical weapons; rather, they are born from human hybrids who have the ability to transform their bodies into Demon Weapons, and only after they have consumed the souls of 99 evil beings and one witch''s soul.

Soul Eater Evans, a Demon Scythe who only seems to care about what''s cool, aims to become a Death Scythe with the help of his straight-laced wielder, or meister, Maka Albarn. The contrasting duo work and study alongside the hot headed Black☆Star and his caring weapon Tsubaki, as well as the Shinigami''s own son, Death the Kid, an obsessive-compulsive dual wielder of twin pistols Patty and Liz.

As they take on missions to collect souls and protect the city from the world''s threats, the Shibusen students work together under the snickering sun to become sounder in mind, body, and soul.

[Written by MAL Rewrite]'),
(2002001, 'Tengen Toppa Gurren Lagann', '天元突破グレンラガン', 2, 3, '2007-04-01', 8.64, 66.0, 'Simon and Kamina were born and raised in a deep, underground village, hidden from the fabled surface. Kamina is a free-spirited loose cannon bent on making a name for himself, while Simon is a timid young boy with no real aspirations. One day while excavating the earth, Simon stumbles upon a mysterious object that turns out to be the ignition key to an ancient artifact of war, which the duo dubs Lagann. Using their new weapon, Simon and Kamina fend off a surprise attack from the surface with the help of Yoko Littner, a hot-blooded redhead wielding a massive gun who wanders the world above.

In the aftermath of the battle, the sky is now in plain view, prompting Simon and Kamina to set off on a journey alongside Yoko to explore the wastelands of the surface. Soon, they join the fight against the "Beastmen," humanoid creatures that terrorize the remnants of humanity in powerful robots called "Gunmen." Although they face some challenges and setbacks, the trio bravely fights these new enemies alongside other survivors to reclaim the surface, while slowly unraveling a galaxy-sized mystery.

[Written by MAL Rewrite]'),
(2035790, 'Tate no Yuusha no Nariagari', '盾の勇者の成り上がり', 2, 3, '2019-01-09', 7.9, 67.0, 'The Four Cardinal Heroes are a group of ordinary men from modern-day Japan summoned to the kingdom of Melromarc to become its saviors. Melromarc is a country plagued by the Waves of Catastrophe that have repeatedly ravaged the land and brought disaster to its citizens for centuries. The four heroes are respectively bestowed a sword, spear, bow, and shield to vanquish these Waves. Naofumi Iwatani, an otaku, becomes cursed with the fate of being the "Shield Hero." Armed with only a measly shield, Naofumi is belittled and ridiculed by his fellow heroes and the kingdom''s people due to his weak offensive capabilities and lackluster personality.

When the heroes are provided with resources and comrades to train with, Naofumi sets out with the only person willing to train alongside him, Malty Melromarc. He is soon betrayed by her, however, and becomes falsely accused of taking advantage of her. Naofumi then becomes heavily discriminated against and hated by the people of Melromarc for something he didn''t do. With a raging storm of hurt and mistrust in his heart, Naofumi begins his journey of strengthening himself and his reputation. Further along however, the difficulty of being on his own sets in, so Naofumi buys a demi-human slave on the verge of death named Raphtalia to accompany him on his travels.

As the Waves approach the kingdom, Naofumi and Raphtalia must fight for the survival of the kingdom and protect the people of Melromarc from their ill-fated future.

[Written by MAL Rewrite]'),
(2028999, 'Charlotte', 'Charlotte（シャーロット）', 2, 3, '2015-07-05', 7.76, 68.0, 'If not for his ability to take over people''s mind and body, Yuu Otosaka would be an ordinary high school student. Though it only lasts for five seconds at a time, Yuu''s mysterious power allowed him to cheat his way to the top of his class and  enter a prestigious high school, where he continues his dishonest acts.

His shenanigans are eventually stopped by Nao Tomori—the headstrong student council president from Hoshinoumi Academy—who sees through his deceit. Through coercion, Nao convinces Yuu to transfer to Hoshinoumi and join the student council. Hoshinoumi Academy is secretly an institution created for adolescents who possess supernatural abilities—with the student council serving as a means of locating those who abuse their powers.

With Yuu begrudgingly assisting in council affairs, the group sets out to find and protect new ability users from harm. However, as they further investigate the abilities, their findings entangle them in far more complicated matters than they could ever imagine.

[Written by MAL Rewrite]'),
(2029803, 'Overlord', 'オーバーロード', 2, 3, '2015-07-07', 7.9, 69.0, 'The final hour of the popular virtual reality game Yggdrasil has come. However, Momonga, a powerful wizard and master of the dark guild Ainz Ooal Gown, decides to spend his last few moments in the game as the servers begin to shut down. To his surprise, despite the clock having struck midnight, Momonga is still fully conscious as his character and, moreover, the non-player characters appear to have developed personalities of their own!

Confronted with this abnormal situation, Momonga commands his loyal servants to help him investigate and take control of this new world, with the hopes of figuring out what has caused this development and if there may be others in the same predicament.

[Written by MAL Rewrite]'),
(2013601, 'Psycho-Pass', 'サイコパス', 2, 3, '2012-10-12', 8.33, 70.0, 'Justice, and the enforcement of it, has changed. In the 22nd century, Japan enforces the Sibyl System, an objective means of determining the threat level of each citizen by examining their mental state for signs of criminal intent, known as their Psycho-Pass. Inspectors uphold the law by subjugating, often with lethal force, anyone harboring the slightest ill-will; alongside them are Enforcers, citizens that have become latent criminals, granted relative freedom in exchange for carrying out the Inspectors'' dirty work.

Into this world steps Akane Tsunemori, a young woman with an honest desire to uphold justice. However, as she works alongside veteran Enforcer Shinya Kougami, she soon learns that the Sibyl System''s judgments are not as perfect as her fellow Inspectors assume. With everything she has known turned on its head, Akane wrestles with the question of what justice truly is, and whether it can be upheld through the use of a system that may already be corrupt.

[Written by MAL Rewrite]'),
(2028171, 'Shokugeki no Souma', '食戟のソーマ', 2, 3, '2015-04-04', 8.11, 71.0, 'Souma Yukihira has been cooking alongside his father Jouichirou for as long as he can remember. As a sous chef at his father''s restaurant, he has spent years developing his culinary expertise and inventing new dishes to amaze their customers. He aspires to exceed his father''s skill and take over the restaurant one day, but he is shocked to learn that Jouichirou is closing up the shop to take a job in New York.

Rather than tagging along with his father, Souma finds himself enrolling at the prestigious Tootsuki Culinary Academy, where only 10 percent of its students end up graduating. The school is famous for its "Shokugeki"—intense cooking competitions between students often used to settle debates and arguments. Jouichirou tells Souma that, to surpass him, he must survive the next three years at Tootsuki and graduate there.

The academy''s brutal curriculum and fiercely competitive student body await the young chef, who must learn to navigate the treacherous environment if he wants to stand a chance at realizing his dreams. But is skill alone enough to let him rise to the top?

[Written by MAL Rewrite]'),
(2047778, 'Kimetsu no Yaiba: Yuukaku-hen', '鬼滅の刃 遊郭編', 2, 3, '2021-12-05', 8.69, 72.0, 'The devastation of the Mugen Train incident still weighs heavily on the members of the Demon Slayer Corps. Despite being given time to recover, life must go on, as the wicked never sleep: a vicious demon is terrorizing the alluring women of the Yoshiwara Entertainment District. The Sound Hashira, Tengen Uzui, and his three wives are on the case. However, when he soon loses contact with his spouses, Tengen fears the worst and enlists the help of Tanjirou Kamado, Zenitsu Agatsuma, and Inosuke Hashibira to infiltrate the district''s most prominent houses and locate the depraved Upper Rank Demon.

[Written by MAL Rewrite]'),
(2037510, 'Mob Psycho 100 II', 'モブサイコ100 II', 2, 3, '2019-01-07', 8.78, 73.0, 'Shigeo "Mob" Kageyama is now maturing and understanding his role as a supernatural psychic that has the power to drastically affect the livelihood of others. He and his mentor Reigen Arataka continue to deal with supernatural requests from clients, whether it be exorcizing evil spirits or tackling urban legends that haunt the citizens.

While the workflow remains the same, Mob isn''t just blindly following Reigen around anymore. With all his experiences as a ridiculously strong psychic, Mob''s supernatural adventures now have more weight to them. Things take on a serious and darker tone as the dangers Mob and Reigen face are much more tangible and unsettling than ever before.

[Written by MAL Rewrite]'),
(2009989, 'Ano Hi Mita Hana no Namae wo Bokutachi wa Mada Shiranai.', 'あの日見た花の名前を僕達はまだ知らない。', 2, 3, '2011-04-15', 8.29, 74.0, 'Jinta Yadomi is peacefully living as a recluse, spending his days away from school and playing video games at home instead. One hot summer day, his childhood friend, Meiko "Menma" Honma, appears and pesters him to grant a forgotten wish. He pays her no mind, which annoys her, but he doesn''t really care. After all, Menma already died years ago.

At first, Jinta thinks that he is merely hallucinating due to the summer heat, but he is later on convinced that what he sees truly is the ghost of Menma. Jinta and his group of childhood friends grew apart after her untimely death, but they are drawn together once more as they try to lay Menma''s spirit to rest. Re-living their pain and guilt, will they be able to find the strength to help not only Menma move on—but themselves as well?

[Written by MAL Rewrite]'),
(2015809, 'Hataraku Maou-sama!', 'はたらく魔王さま!', 2, 3, '2013-04-04', 7.7, 75.0, 'Striking fear into the hearts of mortals, the Demon Lord Satan begins to conquer the land of Ente Isla with his vast demon armies. However, while embarking on this brutal quest to take over the continent, his efforts are foiled by the hero Emilia, forcing Satan to make his swift retreat through a dimensional portal only to land in the human world. Along with his loyal general Alsiel, the demon finds himself stranded in modern-day Tokyo and vows to return and complete his subjugation of Ente Isla—that is, if they can find a way back!

Powerless in a world without magic, Satan assumes the guise of a human named Sadao Maou and begins working at MgRonald''s—a local fast-food restaurant—to make ends meet. He soon realizes that his goal of conquering Ente Isla is just not enough as he grows determined to climb the corporate ladder and become the ruler of Earth, one satisfied customer at a time!

Whether it''s part-time work, household chores, or simply trying to pay the rent on time, Hataraku Maou-sama! presents a hilarious view of the most mundane aspects of everyday life, all through the eyes of a hapless demon lord.

[Written by MAL Rewrite]'),
(2032937, 'Kono Subarashii Sekai ni Shukufuku wo! 2', 'この素晴らしい世界に祝福を！ 2', 2, 3, '2017-01-12', 8.24, 76.0, 'When Kazuma Satou died, he was given two choices: pass on to heaven or be revived in a fantasy world. After choosing the new world, the goddess Aqua tasked him with defeating the Demon King, and let him choose any weapon to aid him. Unfortunately, Kazuma chose to bring Aqua herself and has regretted the decision ever since then.

Not only is he stuck with a useless deity turned party archpriest, the pair also has to make enough money for living expenses. To add to their problems, their group continued to grow as more problematic adventurers joined their ranks. Their token spellcaster, Megumin, is an explosion magic specialist who can only cast one spell once per day and refuses to learn anything else. There is also their stalwart crusader, Lalatina Ford "Darkness" Dustiness, a helpless masochist who makes Kazuma look pure in comparison.

Kono Subarashii Sekai ni Shukufuku wo! 2 continues to follow Kazuma and the rest of his party through countless more adventures as they struggle to earn money and have to deal with one another''s problematic personalities. However, things rarely go as planned, and they are often sidetracked by their own idiotic tendencies.

[Written by MAL Rewrite]'),
(2028121, 'Dungeon ni Deai wo Motomeru no wa Machigatteiru Darou ka', 'ダンジョンに出会いを求めるのは間違っているだろうか', 2, 3, '2015-04-04', 7.53, 77.0, 'Life in the bustling city of Orario is never dull, especially for Bell Cranel, a naive young man who hopes to become the greatest adventurer in the land. After a chance encounter with the lonely goddess, Hestia, his dreams become a little closer to reality. With her support, Bell embarks on a fantastic quest as he ventures deep within the city''s monster-filled catacombs, known only as the "Dungeon." Death lurks around every corner in the cavernous depths of this terrifying labyrinth, and a mysterious power moves amidst the shadows.

Even on the surface, survival is a hard-earned privilege. Indeed, nothing is ever certain in a world where gods and humans live and work together, especially when they often struggle to get along. One thing is for sure, though: a myriad of blunders, triumphs and friendships awaits the dauntlessly optimistic protagonist of this herculean tale.

[Written by MAL Rewrite]'),
(2037430, 'Tensei shitara Slime Datta Ken', '転生したらスライムだった件', 2, 3, '2018-10-02', 8.13, 78.0, 'Thirty-seven-year-old Satoru Mikami is a typical corporate worker, who is perfectly content with his monotonous lifestyle in Tokyo, other than failing to nail down a girlfriend even once throughout his life. In the midst of a casual encounter with his colleague, he falls victim to a random assailant on the streets and is stabbed. However, while succumbing to his injuries, a peculiar voice echoes in his mind, and recites a bunch of commands which the dying man cannot make sense of.

When Satoru regains consciousness, he discovers that he has reincarnated as a goop of slime in an unfamiliar realm. In doing so, he acquires newfound skills—notably, the power to devour anything and mimic its appearance and abilities. He then stumbles upon the sealed Catastrophe-level monster "Storm Dragon" Veldora who had been sealed away for the past 300 years for devastating a town to ashes. Sympathetic to his predicament, Satoru befriends him, promising to assist in destroying the seal. In return, Veldora bestows upon him the name Rimuru Tempest to grant him divine protection. 

Now, liberated from the mundanities of his past life, Rimuru embarks on a fresh journey with a distinct goal in mind. As he grows accustomed to his new physique, his gooey antics ripple throughout the world, gradually altering his fate.

[Written by MAL Rewrite]'),
(2042897, 'Horimiya', 'ホリミヤ', 2, 3, '2021-01-10', 8.18, 79.0, 'On the surface, the thought of Kyouko Hori and Izumi Miyamura getting along would be the last thing in people''s minds. After all, Hori has a perfect combination of beauty and brains, while Miyamura appears meek and distant to his fellow classmates. However, a fateful meeting between the two lays both of their hidden selves bare. Even though she is popular at school, Hori has little time to socialize with her friends due to housework. On the other hand, Miyamura lives under the noses of his peers, his body bearing secret tattoos and piercings that make him look like a gentle delinquent.

Having opposite personalities yet sharing odd similarities, the two quickly become friends and often spend time together in Hori''s home. As they both emerge from their shells, they share with each other a side of themselves concealed from the outside world.

[Written by MAL Rewrite]'),
(2034933, 'Kakegurui', '賭ケグルイ', 2, 3, '2017-07-01', 7.21, 80.0, 'Unlike many schools, attending Hyakkaou Private Academy prepares students for their time in the real world. Since many of the students are the children of the richest people in the world, the academy has its quirks that separate it from all the others. By day, it is a normal school, educating its pupils in history, languages, and the like. But at night, it turns into a gambling den, educating them in the art of dealing with money and manipulating people. Money is power; those who come out on top in the games stand at the top of the school.

Yumeko Jabami, a seemingly naive and beautiful transfer student, is ready to try her hand at Hyakkaou''s special curriculum. Unlike the rest, she doesn''t play to win, but for the thrill of the gamble, and her borderline insane way of gambling might just bring too many new cards to the table.

[Written by MAL Rewrite]');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2000226, 'Elfen Lied', 'エルフェンリート', 2, 3, '2004-07-25', 7.46, 81.0, 'Lucy is a special breed of human referred to as Diclonius, born with a short pair of horns and invisible telekinetic hands that lands her as a victim of inhumane scientific experimentation by the government. However, once circumstances present her an opportunity to escape, Lucy, corrupted by the confinement and torture, unleashes a torrent of bloodshed as she escapes her captors.

During her breakout, she receives a crippling head injury that leaves her with a split personality: someone with the mentality of a harmless child possessing limited speech capacity. In this state of instability, she stumbles upon two college students, Kouta and his cousin Yuka, who unknowingly take an injured fugitive into their care, unaware of her murderous tendencies. This act of kindness will change their lives, as they soon find themselves dragged into the shadowy world of government secrecy and conspiracy.

[Written by MAL Rewrite]'),
(2008074, 'Highschool of the Dead', '学園黙示録 HIGHSCHOOL OF THE DEAD', 2, 3, '2010-07-05', 7.06, 82.0, 'It happened suddenly: The dead began to rise and Japan was thrown into total chaos. As these monsters begin terrorizing a high school, Takashi Kimuro is forced to kill his best friend when he gets bitten and joins the ranks of the walking dead. Vowing to protect Rei Miyamoto, the girlfriend of the man he just executed, they narrowly escape their death trap of a school, only to be greeted with a society that has already fallen.

Soon, Takashi and Rei band together with other students on a journey to find their family members and uncover what caused this overwhelming pandemic. Joining them is Saeko Busujima, the beautiful president of the Kendo Club; Kouta Hirano, an otaku with a fetish for firearms; Saya Takagi, the daughter of an influential politician; and Shizuka Marikawa, their hot school nurse. But will the combined strength of these individuals be enough to conquer this undead apocalypse?

[Written by MAL Rewrite]'),
(2010087, 'Fate/Zero', 'フェイト/ゼロ', 2, 3, '2011-10-02', 8.26, 83.0, 'With the promise of granting any wish, the omnipotent Holy Grail triggered three wars in the past, each too cruel and fierce to leave a victor. In spite of that, the wealthy Einzbern family is confident that the Fourth Holy Grail War will be different; namely, with a vessel of the Holy Grail now in their grasp. Solely for this reason, the much hated "Magus Killer" Kiritsugu Emiya is hired by the Einzberns, with marriage to their only daughter Irisviel as binding contract.

Kiritsugu now stands at the center of a cutthroat game of survival, facing off against six other participants, each armed with an ancient familiar, and fueled by unique desires and ideals. Accompanied by his own familiar, Saber, the notorious mercenary soon finds his greatest opponent in Kirei Kotomine, a priest who seeks salvation from the emptiness within himself in pursuit of Kiritsugu.

Based on the light novel written by Gen Urobuchi, Fate/Zero depicts the events of the Fourth Holy Grail War—10 years prior to Fate/stay night. Witness a battle royale in which no one is guaranteed to survive.

[Written by MAL Rewrite]'),
(2039535, 'Mushoku Tensei: Isekai Ittara Honki Dasu', '無職転生 ～異世界行ったら本気だす～', 2, 3, '2021-01-11', 8.33, 84.0, 'Despite being bullied, scorned, and oppressed all of his life, a 34-year-old shut-in still found the resolve to attempt something heroic—only for it to end in a tragic accident. But in a twist of fate, he awakens in another world as Rudeus Greyrat, starting life again as a baby born to two loving parents.

Preserving his memories and knowledge from his previous life, Rudeus quickly adapts to his new environment. With the mind of a grown adult, he starts to display magical talent that exceeds all expectations, honing his skill with the help of a mage named Roxy Migurdia. Rudeus learns swordplay from his father, Paul, and meets Sylphiette, a girl his age who quickly becomes his closest friend.

As Rudeus'' second chance at life begins, he tries to make the most of his new opportunity while conquering his traumatic past. And perhaps, one day, he may find the one thing he could not find in his old world—love.

[Written by MAL Rewrite]'),
(2030654, 'Ansatsu Kyoushitsu 2nd Season', '暗殺教室　第２期', 2, 3, '2016-01-08', 8.47, 86.0, 'Returning from their summer vacation, the students of Class 3-E at the prestigious Kunugigaoka Middle School find themselves up against unbeatable odds. Faced with the possibility of world annihilation, the students must come up with increasingly elaborate and creative ways to kill their teacher, the cunning yet optimistic and helpful Koro-sensei.
 
However, eliminating Koro-sensei is not the only objective the students need to worry about. Gakuhou Asano, the academy''s merciless and cruel principal, seeks to prevent Class 3-E''s success by brainwashing his other hard-working pupils into ruthlessly competitive studying machines. Hostility begins to linger in the air as traitors and killers alike attempt to claim the bounty on Koro-sensei''s head for themselves.
 
Nagisa Shiota, one of Class 3-E''s most skilled assassins, finds himself in the middle of the conflict. While he works to maintain his academic standing and prevent the end of the world, domestic affairs jeopardize his place in Class 3-E. Together with his dedicated classmates, he must now face the threats head-on.

[Written by MAL Rewrite]'),
(2014813, 'Yahari Ore no Seishun Love Comedy wa Machigatteiru.', 'やはり俺の青春ラブコメはまちがっている。', 2, 3, '2013-04-05', 8.0, 85.0, 'Hachiman Hikigaya is an apathetic high school student with narcissistic and semi-nihilistic tendencies. He firmly believes that joyful youth is nothing but a farce, and everyone who says otherwise is just lying to themselves. 

In a novel punishment for writing an essay mocking modern social relationships, Hachiman''s teacher forces him to join the Volunteer Service Club, a club that aims to extend a helping hand to any student who seeks their support in achieving their goals. With the only other club member being the beautiful ice queen Yukino Yukinoshita, Hachiman finds himself on the front line of other people''s problems—a place he never dreamed he would be. As Hachiman and Yukino use their wits to solve many students'' problems, will Hachiman''s rotten view of society prove to be a hindrance or a tool he can use to his advantage?

[Written by MAL Rewrite]'),
(2028891, 'Haikyuu!! Second Season', 'ハイキュー!! セカンドシーズン', 2, 3, '2015-10-04', 8.62, 87.0, 'Following their participation at the Inter-High, the Karasuno High School volleyball team attempts to refocus their efforts, aiming to conquer the Spring tournament instead. 

When they receive an invitation from long-standing rival Nekoma High, Karasuno agrees to take part in a large training camp alongside many notable volleyball teams in Tokyo and even some national level players. By playing with some of the toughest teams in Japan, they hope not only to sharpen their skills, but also come up with new attacks that would strengthen them. Moreover, Hinata and Kageyama attempt to devise a more powerful weapon, one that could possibly break the sturdiest of blocks. 

Facing what may be their last chance at victory before the senior players graduate, the members of Karasuno''s volleyball team must learn to settle their differences and train harder than ever if they hope to overcome formidable opponents old and new—including their archrival Aoba Jousai and its world-class setter Tooru Oikawa.

[Written by MAL Rewrite]'),
(2048583, 'Shingeki no Kyojin: The Final Season Part 2', '進撃の巨人 The Final Season Part 2', 2, 3, '2022-01-10', 8.77, 88.0, 'Turning against his former allies and enemies alike, Eren Yeager sets a disastrous plan in motion. Under the guidance of the Beast Titan, Zeke, Eren takes extreme measures to end the ancient conflict between Marley and Eldia—but his true intentions remain a mystery. Delving deep into his family''s past, Eren fights to control his own destiny.

Meanwhile, the long-feuding nations of Marley and Eldia utilize both soldiers and Titans in a brutal race to eliminate the other. Reiner Braun uses his own powers in a desperate bid to hold off Eren''s own militaristic force, and his fellow Eldians—children Falco Grice and Gabi Braun—struggle to survive in the unfolding chaos.

Elsewhere, Eren''s childhood friends Mikasa Ackerman and Armin Arlert remain imprisoned alongside Eren''s former Survey Corps companions, all disturbed by Eren''s monstrous transformation. Under the blind belief that Eren still secretly harbors good intentions, Mikasa and the others enter the fray in an attempt to save their friend''s very soul.

[Written by MAL Rewrite]'),
(2000121, 'Fullmetal Alchemist', '鋼の錬金術師', 2, 3, '2003-10-04', 8.12, 89.0, 'Edward Elric, a young, brilliant alchemist, has lost much in his twelve-year life: when he and his brother Alphonse try to resurrect their dead mother through the forbidden act of human transmutation, Edward loses his brother as well as two of his limbs. With his supreme alchemy skills, Edward binds Alphonse''s soul to a large suit of armor.

A year later, Edward, now promoted to the fullmetal alchemist of the state, embarks on a journey with his younger brother to obtain the Philosopher''s Stone. The fabled mythical object is rumored to be capable of amplifying an alchemist''s abilities by leaps and bounds, thus allowing them to override the fundamental law of alchemy: to gain something, an alchemist must sacrifice something of equal value. Edward hopes to draw into the military''s resources to find the fabled stone and restore his and Alphonse''s bodies to normal. However, the Elric brothers soon discover that there is more to the legendary stone than meets the eye, as they are led to the epicenter of a far darker battle than they could have ever imagined.

[Written by MAL Rewrite]'),
(2030503, 'Noragami Aragoto', 'ノラガミ ARAGOTO', 2, 3, '2015-10-03', 8.14, 90.0, 'Yato and Yukine have finally mended their relationship as god and Regalia. As a minor and unknown deity, Yato continues to take odd jobs for five yen apiece in hopes of one day having millions of worshippers and his own grand shrine. He has yet to fix Hiyori Iki''s loose soul, but she cheerily prepares for high school nonetheless.

While things are seemingly back to normal, the complicated history between Yato and Bishamon—goddess of war and warriors—resurfaces. Bishamon holds a mysterious old grudge against Yato, which results in violent clashes between them. To further complicate matters, Bishamon''s most trusted Regalia, Kazuma, is indebted to Yato. When lives are on the line, unraveling these secrets is possibly the only way to correct mistakes of the past.

[Written by MAL Rewrite]'),
(2031478, 'Bungou Stray Dogs', '文豪ストレイドッグス', 2, 3, '2016-04-07', 7.8, 91.0, 'For weeks, Atsushi Nakajima''s orphanage has been plagued by a mystical tiger that only he seems to be unaware of. Suspected to be behind the strange incidents, the 18-year-old is abruptly kicked out of the orphanage and left hungry, homeless, and wandering through the city.

While starving on a riverbank, Atsushi saves a rather eccentric man named Osamu Dazai from drowning. Whimsical suicide enthusiast and supernatural detective, Dazai has been investigating the same tiger that has been terrorizing the boy. Together with Dazai''s partner Doppo Kunikida, they solve the mystery, but its resolution leaves Atsushi in a tight spot. As various odd events take place, Atsushi is coerced into joining their firm of supernatural investigators, taking on unusual cases the police cannot handle, alongside his numerous enigmatic co-workers.

[Written by MAL Rewrite]'),
(2034599, 'Made in Abyss', 'メイドインアビス', 2, 3, '2017-07-07', 8.62, 92.0, 'The Abyss—a gaping chasm stretching down into the depths of the earth, filled with mysterious creatures and relics from a time long past. How did it come to be? What lies at the bottom? Countless brave individuals, known as Divers, have sought to solve these mysteries of the Abyss, fearlessly descending into its darkest realms. The best and bravest of the Divers, the White Whistles, are hailed as legends by those who remain on the surface.

Riko, daughter of the missing White Whistle Lyza the Annihilator, aspires to become like her mother and explore the furthest reaches of the Abyss. However, just a novice Red Whistle herself, she is only permitted to roam its most upper layer. Even so, Riko has a chance encounter with a mysterious robot with the appearance of an ordinary young boy. She comes to name him Reg, and he has no recollection of the events preceding his discovery. Certain that the technology to create Reg must come from deep within the Abyss, the two decide to venture forth into the chasm to recover his memories and see the bottom of the great pit with their own eyes. However, they know not of the harsh reality that is the true existence of the Abyss.

[Written by MAL Rewrite]'),
(2038671, 'Enen no Shouboutai', '炎炎ノ消防隊', 2, 3, '2019-07-06', 7.72, 93.0, 'Spontaneous Human Combustion: a chaotic phenomenon that has plagued humanity for years, randomly transforming ordinary people into flaming, violent creatures known as Infernals. While Infernals make up the first-generation accounts of Human Combustion, the second and third generations became known as pyrokinetics—people gifted with the ability to manipulate and control their flames while remaining human. To combat the Infernal threat and discover the cause, the Tokyo Armed Forces, Fire Defense Agency, and Holy Church of Sol produced their answer: the Special Fire Force.

Young and eager third-generation pyrokinetic Shinra Kusakabe, nicknamed Devil''s Footprints for his explosive ability to ignite his feet at will, becomes a member of the lively Special Fire Force Company 8. Upholding the brigade''s duty to extinguish the blazing Infernals and lay their souls to rest, Shinra is determined to become a hero who will save the lives of those threatened by the flame terror.

However, this is not the hero''s game Shinra imagined. The Fire Force is a fractured mess of feuding brigades, abnormal Infernal sightings are increasing all over Tokyo, and a shadowy group is claiming to have answers to the strange fire that caused the death of Shinra''s family 12 years ago. Faced with many obstacles within and outside the Fire Force, Shinra fights to uncover the truth behind the burning mysteries that have kept him in the dark.

[Written by MAL Rewrite]'),
(2011617, 'High School DxD', 'ハイスクールD×D', 2, 3, '2012-01-06', 7.32, 94.0, 'High school student Issei Hyoudou is your run-of-the-mill pervert who does nothing productive with his life, peeping on women and dreaming of having his own harem one day. Things seem to be looking up for Issei when a beautiful girl asks him out on a date, although she turns out to be a fallen angel who brutally kills him! However, he gets a second chance at life when beautiful senior student Rias Gremory, who is a top-class devil, revives him as her servant, recruiting Issei into the ranks of the school''s Occult Research club.

Slowly adjusting to his new life, Issei must train and fight in order to survive in the violent world of angels and devils. Each new adventure leads to many hilarious (and risqué) moments with his new comrades, all the while keeping his new life a secret from his friends and family in High School DxD!

[Written by MAL Rewrite]'),
(2002167, 'Clannad', 'CLANNAD', 2, 3, '2007-10-05', 7.99, 95.0, 'Tomoya Okazaki is a delinquent who finds life dull and believes he''ll never amount to anything. Along with his friend Youhei Sunohara, he skips school and plans to waste his high school days away.

One day while walking to school, Tomoya passes a young girl muttering quietly to herself. Without warning she exclaims "Anpan!" (a popular Japanese food) which catches Tomoya''s attention. He soon discovers the girl''s name is Nagisa Furukawa and that she exclaims things she likes in order to motivate herself. Nagisa claims they are now friends, but Tomoya walks away passing the encounter off as nothing.

However, Tomoya finds he is noticing Nagisa more and more around school. Eventually he concedes and befriends her. Tomoya learns Nagisa has been held back a year due to a severe illness and that her dream is to revive the school''s drama club. Claiming he has nothing better to do, he decides to help her achieve this goal along with the help of four other girls.

As Tomoya spends more time with the girls, he learns more about them and their problems. As he attempts to help each girl overcome her respective obstacle, he begins to realize life isn''t as dull as he once thought.

[Written by MAL Rewrite]'),
(2040591, 'Kaguya-sama wa Kokurasetai? Tensai-tachi no Renai Zunousen', 'かぐや様は告らせたい？～天才たちの恋愛頭脳戦～', 2, 3, '2020-04-11', 8.61, 96.0, 'After a slow but eventful summer vacation, Shuchiin Academy''s second term is now starting in full force. As August transitions into September, Miyuki Shirogane''s birthday looms ever closer, leaving Kaguya Shinomiya in a serious predicament as to how to celebrate it. Furthermore, the tenure of the school''s 67th student council is coming to an end. Due to the council members being in different classes, the only time Kaguya and Miyuki have to be together will soon disappear, putting all of their cunning plans at risk.

A long and difficult election that will decide the fate of the new student council awaits, as multiple challengers fight for the coveted title of president.

[Written by MAL Rewrite]'),
(2006746, 'Durarara!!', 'デュラララ!!', 2, 3, '2010-01-08', 8.09, 97.0, 'In Tokyo''s downtown district of Ikebukuro, amidst many strange rumors and warnings of anonymous gangs and dangerous occupants, one urban legend stands out above the rest—the existence of a headless "Black Rider" who is said to be seen driving a jet-black motorcycle through the city streets.

Mikado Ryuugamine has always longed for the excitement of the city life, and an invitation from a childhood friend convinces him to move to Tokyo. Witnessing the Black Rider on his first day in the city, his wishes already seem to have been granted. But as supernatural events begin to occur, ordinary citizens like himself, along with Ikebukuro''s most colorful inhabitants, are mixed up in the commotion breaking out in their city.

[Written by MAL Rewrite]'),
(2005081, 'Bakemonogatari', '化物語', 2, 3, '2009-07-03', 8.32, 98.0, 'Koyomi Araragi, a third-year high school student, manages to survive a vampire attack with the help of Meme Oshino, a strange man residing in an abandoned building. Though being saved from vampirism and now a human again, several side effects such as superhuman healing abilities and enhanced vision still remain. Regardless, Araragi tries to live the life of a normal student, with the help of his friend and the class president, Tsubasa Hanekawa.

When fellow classmate Hitagi Senjougahara falls down the stairs and is caught by Araragi, the boy realizes that the girl is unnaturally weightless. Despite Senjougahara''s protests, Araragi insists he help her, deciding to enlist the aid of Oshino, the very man who had once helped him with his own predicament.

Through several tales involving demons and gods, Bakemonogatari follows Araragi as he attempts to help those who suffer from supernatural maladies.

[Written by MAL Rewrite]'),
(2000431, 'Howl no Ugoku Shiro', 'ハウルの動く城', 2, 3, '2004-11-20', 8.67, 99.0, 'That jumbled piece of architecture, that cacophony of hissing steam and creaking joints, with smoke billowing from it as it moves on its own... That castle is home to the magnificent wizard Howl, infamous for both his magical prowess and for being a womanizer—or so the rumor goes in Sophie Hatter''s small town. Sophie, as the plain daughter of a hatmaker, does not expect much from her future and is content with working hard in the shop. 

However, Sophie''s simple life takes a turn for the exciting when she is ensnared in a disturbing situation, and the mysterious wizard appears to rescue her. Unfortunately, this encounter, brief as it may be, spurs the vain and vengeful Witch of the Waste—in a fit of jealousy caused by a past discord with Howl—to put a curse on the maiden, turning her into an old woman.

In an endeavor to return to normal, Sophie must accompany Howl and a myriad of eccentric companions—ranging from a powerful fire demon to a hopping scarecrow—in his living castle, on a dangerous adventure as a raging war tears their kingdom apart.

[Written by MAL Rewrite]'),
(2012189, 'Hyouka', '氷菓', 2, 3, '2012-04-23', 8.05, 100.0, 'High school freshman Houtarou Oreki has but one goal: to lead a gray life while conserving as much energy as he can. Unfortunately, his peaceful days come to an end when his older sister, Tomoe, forces him to save the memberless Classics Club from disbandment.

Luckily, Oreki''s predicament seems to be over when he heads to the clubroom and discovers that his fellow first-year, Eru Chitanda, has already become a member. However, despite his obligation being fulfilled, Oreki finds himself entangled by Chitanda''s curious and bubbly personality, soon joining the club of his own volition.

Soon enough, the club''s membership grows to four, as Oreki''s friends Satoshi Fukube and Mayaka Ibara join. Driven by Chitanda''s insatiable curiosity, the members of the Classics Club solve the trivial yet intriguing mysteries that permeate their daily lives.

[Written by MAL Rewrite]'),
(2035507, 'Youkoso Jitsuryoku Shijou Shugi no Kyoushitsu e', 'ようこそ実力至上主義の教室へ', 2, 3, '2017-07-12', 7.83, 101.0, 'On the surface, Koudo Ikusei Senior High School is a utopia. The students enjoy an unparalleled amount of freedom, and it is ranked highly in Japan. However, the reality is less than ideal. Four classes, A through D, are ranked in order of merit, and only the top classes receive favorable treatment.

Kiyotaka Ayanokouji is a student of Class D, where the school dumps its worst. There he meets the unsociable Suzune Horikita, who believes she was placed in Class D by mistake and desires to climb all the way to Class A, and the seemingly amicable class idol Kikyou Kushida, whose aim is to make as many friends as possible.

While class membership is permanent, class rankings are not; students in lower ranked classes can rise in rankings if they score better than those in the top ones. Additionally, in Class D, there are no bars on what methods can be used to get ahead. In this cutthroat school, can they prevail against the odds and reach the top?

[Written by MAL Rewrite]'),
(2014741, 'Chuunibyou demo Koi ga Shitai!', '中二病でも恋がしたい!', 2, 3, '2012-10-04', 7.7, 102.0, 'Everybody has had that stage in their life where they have thought themselves to be special, different from the masses of ordinary humans. They might go as far as seeing themselves capable of wielding mystical powers, or maybe even believe themselves to have descended from a fantasy realm. This "disease" is known as "chuunibyou" and is often the source of some of the most embarrassing moments of a person''s life.

For Yuuta Togashi, the scars that his chuunibyou has left behind are still fresh. Having posed as the "Dark Flame Master" during his middle school years, he looks back at those times with extreme embarrassment, so much so that he decides to attend a high school far away where nobody will recognize him. Putting his dark history behind him, he longs to live a normal high school life.

Unfortunately, he hasn''t escaped his past yet: enter Rikka Takanashi, Yuuta''s new classmate and self-declared vessel of the "Wicked Eye." As this eccentric young girl crashes into Yuuta''s life, his dream of an ordinary, chuunibyou-free life quickly crumbles away. In this hilarious and heartwarming story of a boy who just wants to leave his embarrassing memories behind, the delusions of old are far from a thing of the past.

[Written by MAL Rewrite]'),
(2026243, 'Owari no Seraph', '終わりのセラフ', 2, 3, '2015-04-04', 7.49, 103.0, 'With the appearance of a mysterious virus that kills everyone above the age of 13, mankind becomes enslaved by previously hidden, power-hungry vampires who emerge in order to subjugate society with the promise of protecting the survivors, in exchange for donations of their blood.

Among these survivors are Yuuichirou and Mikaela Hyakuya, two young boys who are taken captive from an orphanage, along with other children whom they consider family. Discontent with being treated like livestock under the vampires'' cruel reign, Mikaela hatches a rebellious escape plan that is ultimately doomed to fail. The only survivor to come out on the other side is Yuuichirou, who is found by the Moon Demon Company, a military unit dedicated to exterminating the vampires in Japan.

Many years later, now a member of the Japanese Imperial Demon Army, Yuuichirou is determined to take revenge on the creatures that slaughtered his family, but at what cost?

[Written by MAL Rewrite]'),
(2052991, 'Sousou no Frieren', '葬送のフリーレン', 2, 3, '2023-09-29', 9.27, 104.0, 'During their decade-long quest to defeat the Demon King, the members of the hero''s party—Himmel himself, the priest Heiter, the dwarf warrior Eisen, and the elven mage Frieren—forge bonds through adventures and battles, creating unforgettable precious memories for most of them.

However, the time that Frieren spends with her comrades is equivalent to merely a fraction of her life, which has lasted over a thousand years. When the party disbands after their victory, Frieren casually returns to her "usual" routine of collecting spells across the continent. Due to her different sense of time, she seemingly holds no strong feelings toward the experiences she went through.

As the years pass, Frieren gradually realizes how her days in the hero''s party truly impacted her. Witnessing the deaths of two of her former companions, Frieren begins to regret having taken their presence for granted; she vows to better understand humans and create real personal connections. Although the story of that once memorable journey has long ended, a new tale is about to begin.

[Written by MAL Rewrite]'),
(2009756, 'Mahou Shoujo Madoka★Magica', '魔法少女まどか★マギカ', 2, 3, '2011-01-07', 8.39, 105.0, 'Madoka Kaname and Sayaka Miki are regular middle school girls with regular lives, but all that changes when they encounter Kyuubey, a cat-like magical familiar, and Homura Akemi, the new transfer student.

Kyuubey offers them a proposition: he will grant any one of their wishes and in exchange, they will each become a magical girl, gaining enough power to fulfill their dreams. However, Homura Akemi, a magical girl herself, urges them not to accept the offer, stating that everything is not what it seems.

A story of hope, despair, and friendship, Mahou Shoujo Madoka★Magica deals with the difficulties of being a magical girl and the price one has to pay to make a dream come true.

[Written by MAL Rewrite]'),
(2042249, 'Tokyo Revengers', '東京リベンジャーズ', 2, 3, '2021-04-11', 7.82, 106.0, 'Takemichi Hanagaki''s second year of middle school was the highest point in his life. He had respect, a gang of friends he could count on, and even a girlfriend. But that was twelve years ago. Today, he''s a nobody: a washed-up nonentity made fun of by children and always forced to apologize to his younger boss. A sudden news report on the Tokyo Manji Gang''s cruel murder of the only girlfriend he ever had alongside her brother only adds insult to injury. Half a second before a train ends his pitiful life for good, Takemichi flashes back to that same day 12 years ago, when he was still dating Hinata Tachibana.

After being forced to relive the very same day that began his downward spiral, Takemichi meets Hinata''s younger brother. Without thinking, he admits to his seeming death before flashing back to the past. Takemichi urges him to protect his sister before inexplicably returning to the future. Miraculously, he is not dead. Stranger still, the future has changed. It seems as though Takemichi can alter the flow of time. Given the chance to prevent his ex-girlfriend''s tragic death at the hands of the Tokyo Manji Gang, Takemichi decides to fly through time to change the course of the future.

[Written by MAL Rewrite]'),
(2051009, 'Jujutsu Kaisen 2nd Season', '呪術廻戦 懐玉・玉折／渋谷事変', 2, 3, '2023-07-06', 8.7, 107.0, 'The year is 2006, and the halls of Tokyo Prefectural Jujutsu High School echo with the endless bickering and intense debate between two inseparable best friends. Exuding unshakeable confidence, Satoru Gojou and Suguru Getou believe there is no challenge too great for young and powerful Special Grade sorcerers such as themselves. They are tasked with safely delivering a sensible girl named Riko Amanai to the entity whose existence is the very essence of the jujutsu world. However, the mission plunges them into an exhausting swirl of moral conflict that threatens to destroy the already feeble amity between sorcerers and ordinary humans.

Twelve years later, students and sorcerers are the frontline defense against the rising number of high-level curses born from humans'' negative emotions. As the entities grow in power, their self-awareness and ambition increase too. The curses unite for the common goal of eradicating humans and creating a world of only cursed energy users, led by a dangerous, ancient cursed spirit. To dispose of their greatest obstacle—the strongest sorcerer, Gojou—they orchestrate an attack at Shibuya Station on Halloween. Dividing into teams, the sorcerers enter the fight prepared to risk everything to protect the innocent and their own kind.

[Written by MAL Rewrite]'),
(2000164, 'Mononoke Hime', 'もののけ姫', 2, 3, '1997-07-12', 8.67, 108.0, 'When an Emishi village is attacked by a fierce demon boar, the young prince Ashitaka puts his life at stake to defend his tribe. With its dying breath, the beast curses the prince''s arm, granting him demonic powers while gradually siphoning his life away. Instructed by the village elders to travel westward for a cure, Ashitaka arrives at Tatara, the Iron Town, where he finds himself embroiled in a fierce conflict: Lady Eboshi of Tatara, promoting constant deforestation, stands against Princess San and the sacred spirits of the forest, who are furious at the destruction brought by the humans. As the opposing forces of nature and mankind begin to clash in a desperate struggle for survival, Ashitaka attempts to seek harmony between the two, all the while battling the latent demon inside of him. Princess Mononoke is a tale depicting the connection of technology and nature, while showing the path to harmony that could be achieved by mutual acceptance.

[Written by MAL Rewrite]'),
(2037520, 'Dororo', 'どろろ', 2, 3, '2019-01-07', 8.26, 109.0, 'The greedy samurai lord Daigo Kagemitsu''s land is dying, and he would do anything for power, even renounce Buddha and make a pact with demons. His prayers are answered by 12 demons who grant him the power he desires by aiding his prefecture''s growth, but at a price. When Kagemitsu''s first son is born, the boy has no limbs, no nose, no eyes, no ears, nor even skin—yet still, he lives.

This child is disposed of in a river and forgotten. But as luck would have it, he is saved by a medicine man who provides him with prosthetics and weapons, allowing for him to survive and fend for himself. The boy lives and grows, and although he cannot see, hear, or feel anything, he must defeat the demons that took him as sacrifice. With the death of each one, he regains a part of himself that is rightfully his. For many years he wanders alone, until one day an orphan boy, Dororo, befriends him. The unlikely pair of castaways now fight for their survival and humanity in an unforgiving, demon-infested world.

[Written by MAL Rewrite]'),
(2020899, 'JoJo no Kimyou na Bouken Part 3: Stardust Crusaders', 'ジョジョの奇妙な冒険 スターダストクルセイダース', 2, 3, '2014-04-05', 8.11, 110.0, 'Years after an ancient evil was salvaged from the depths of the sea, Joutarou Kuujou sits peacefully within a Japanese jail cell. He''s committed no crime yet demands he not be released, believing he''s been possessed by an evil spirit capable of harming those around him. Concerned for her son, Holy Kuujou asks her father, Joseph Joestar, to convince Joutarou to leave the prison. Joseph informs his grandson that the "evil spirit" is in fact something called a "Stand," the physical manifestation of one''s fighting spirit which can adopt a variety of deadly forms. After a fiery brawl with Joseph''s friend Muhammad Avdol, Joutarou is forced out of his cell and begins learning how to control the power of his Stand.

However, when a Stand awakens within Holy and threatens to consume her in 50 days, Joutarou, his grandfather, and their allies must seek out and destroy the immortal vampire responsible for her condition. They must travel halfway across the world to Cairo, Egypt and along the way, do battle with ferocious Stand users set on thwarting them. If Joutarou and his allies fail in their mission, humanity is destined for a grim fate.

[Written by MAL Rewrite]'),
(2041587, 'Boku no Hero Academia 5th Season', '僕のヒーローアカデミア', 2, 3, '2021-03-27', 7.35, 111.0, 'UA Academy''s Class 1-A has been the focus of a substantial amount of public attention due to the multiple villain attacks they have faced over the past school year. This attention has left Class 1-A''s rivals, Class 1-B, feeling quite bitter. Desiring to prove their skills, they look forward to the opportunity that has been given to them: a set of mock battles between the students of each class.

The classes are split into squads of four, each of which is tasked with capturing the other group members. The winner is the group who first secures all of the opposing team. While this sounds simple, a curveball is thrown into the mix with the inclusion of General Course Student Hitoshi Shinsou, who wishes to transfer into the Hero Course. Despite using his training with Class 1-A''s homeroom teacher Shouta "Eraserhead" Aizawa to prove that he''s capable of being a real hero, he is still far behind the others due to his lack of experience. However, Shinsou is determined to overcome this challenge.

Thus begins the fiery competition between Class 1-A and 1-B as each tries to prove that they are superior to the other.

[Written by MAL Rewrite]'),
(2000205, 'Samurai Champloo', 'サムライチャンプルー', 2, 3, '2004-05-20', 8.52, 112.0, 'Fuu Kasumi is a young and clumsy waitress who spends her days peacefully working in a small teahouse. That is, until she accidentally spills a drink all over one of her customers! With a group of samurai now incessantly harassing her, Fuu desperately calls upon another samurai in the shop, Mugen, who quickly defeats them with his wild fighting technique, utilizing movements reminiscent to that of breakdancing. Unfortunately, Mugen decides to pick a fight with the unwilling ronin Jin, who wields a more precise and traditional style of swordfighting, and the latter proves to be a formidable opponent. The only problem is, they end up destroying the entire shop as well as accidentally killing the local magistrate''s son.

For their crime, the two samurai are captured and set to be executed. However, they are rescued by Fuu, who hires the duo as her bodyguards. Though she no longer has a place to return to, the former waitress wishes to find a certain samurai who smells of sunflowers and enlists the help of the now exonerated pair to do so. Despite initially disapproving of this idea, the two eventually agree to assist the girl in her quest; thus, the trio embark upon an adventure to find this mysterious warrior—that is, if Fuu can keep Mugen and Jin from killing each other.

Set in an alternate Edo Period of Japan, Samurai Champloo follows the journey of these three eccentric individuals in an epic quest full of action, comedy, and dynamic sword fighting, all set to the beat of a unique hip-hop infused soundtrack.

[Written by MAL Rewrite]'),
(2007054, 'Kaichou wa Maid-sama!', '会長はメイド様!', 2, 3, '2010-04-02', 7.99, 113.0, 'Misaki Ayuzawa is a unique phenomenon within Seika High School. In a predominantly male institution, she became the first-ever female student council president through her honesty and diligence. Ever since Misaki got promoted to the position, she has been working tirelessly to ensure a better school life for all girls. Despite that, Misaki is very strict with the boys, which has earned her the title "Demon President." 

One day, after hearing a girl cry in the hallway, Misaki encounters Takumi Usui—the most popular boy in the school—as he rejects a love confession. Enraged at what she is seeing, Misaki reprimands him for making the girl cry. However, Usui is indifferent and brushes it off as nothing.

Unexpectedly, Misaki soon runs into Usui again, but this time when she is working at a maid cafe! Embarrassed that someone has found out about her secret occupation, Misaki promises herself not to let Usui destroy her reputation. However, the mysterious boy now begins to visit the same cafe regularly to observe and tease Misaki. When push comes to shove, will Usui still be able to keep the president''s secret?

[Written by MAL Rewrite]'),
(2033206, 'Kobayashi-san Chi no Maid Dragon', '小林さんちのメイドラゴン', 2, 3, '2017-01-12', 7.9, 114.0, 'As Kobayashi sets off for another day at work, she opens her apartment door only to be met by an unusually frightening sight—the head of a dragon, staring at her from across the balcony. The dragon immediately transforms into a cute, busty, and energetic young girl dressed in a maid outfit, introducing herself as Tooru.

It turns out that the stoic programmer had come across the dragon the previous night on a drunken excursion to the mountains, and since the mythical beast had nowhere else to go, she had offered the creature a place to stay in her home. Thus, Tooru had arrived to cash in on the offer, ready to repay her savior''s kindness by working as her personal maidservant. Though deeply regretful of her words and hesitant to follow through on her promise, a mix of guilt and Tooru''s incredible dragon abilities convinces Kobayashi to take the girl in.

Despite being extremely efficient at her job, the maid''s unorthodox methods of housekeeping often end up horrifying Kobayashi and at times bring more trouble than help. Furthermore, the circumstances behind the dragon''s arrival on Earth seem to be much more complicated than at first glance, as Tooru bears some heavy emotions and painful memories. To top it all off, Tooru''s presence ends up attracting several other mythical beings to her new home, bringing in a host of eccentric personalities. Although Kobayashi makes her best effort to handle the crazy situation that she has found herself in, nothing has prepared her for this new life with a dragon maid.

[Written by MAL Rewrite]'),
(2000019, 'Monster', 'モンスター', 2, 3, '2004-04-07', 8.89, 115.0, 'Dr. Kenzou Tenma, an elite neurosurgeon recently engaged to his hospital director''s daughter, is well on his way to ascending the hospital hierarchy. That is until one night, a seemingly small event changes Dr. Tenma''s life forever. While preparing to perform surgery on someone, he gets a call from the hospital director telling him to switch patients and instead perform life-saving brain surgery on a famous performer. His fellow doctors, fiancée, and the hospital director applaud his accomplishment; but because of the switch, a poor immigrant worker is dead, causing Dr. Tenma to have a crisis of conscience.

So when a similar situation arises, Dr. Tenma stands his ground and chooses to perform surgery on the young boy Johan Liebert instead of the town''s mayor. Unfortunately, this choice leads to serious ramifications for Dr. Tenma—losing his social standing being one of them. However, with the mysterious death of the director and two other doctors, Dr. Tenma''s position is restored. With no evidence to convict him, he is released and goes on to attain the position of hospital director. 

Nine years later when Dr. Tenma saves the life of a criminal, his past comes back to haunt him—once again, he comes face to face with the monster he operated on. He must now embark on a quest of pursuit to make amends for the havoc spread by the one he saved.

[Written by MAL Rewrite]'),
(2032935, 'Haikyuu!! Karasuno Koukou vs. Shiratorizawa Gakuen Koukou', 'ハイキュー!! 烏野高校 VS 白鳥沢学園高校', 2, 3, '2016-10-08', 8.77, 116.0, 'After the victory against Aoba Jousai High, Karasuno High School, once called “a fallen powerhouse, a crow that can’t fly,” has finally reached the climax of the heated Spring tournament. Now, to advance to nationals, the Karasuno team has to defeat the powerhouse Shiratorizawa Academy. Karasuno’s greatest hurdle is their adversary’s ace, Wakatoshi Ushijima, the number one player in the Miyagi Prefecture, and one of the country’s top three aces.

Only the strongest team will make it to the national tournament. Since this match is the third-year players’ last chance to qualify for nationals, Karasuno has to use everything they learned during the training camp and prior matches to attain victory. Filled with restlessness and excitement, both teams are determined to come out on top in the third season of Haikyuu!!.

[Written by MAL Rewrite]'),
(2000813, 'Dragon Ball Z', 'ドラゴンボールZ', 2, 3, '1989-04-26', 8.21, 117.0, 'Five years after winning the World Martial Arts tournament, Gokuu is now living a peaceful life with his wife and son. This changes, however, with the arrival of a mysterious enemy named Raditz who presents himself as Gokuu''s long-lost brother. He reveals that Gokuu is a descendant of the once powerful but now virtually extinct Saiyan race, whose homeworld was annihilated. When he was sent to Earth as a baby, Gokuu''s sole purpose was to conquer and destroy the planet; but after suffering amnesia from a head injury, his violent and savage nature changed, and instead was raised as a kind and well-mannered boy, now fighting to protect others.

With his failed attempt at forcibly recruiting Gokuu as an ally, Raditz warns Gokuu''s friends of a new threat that''s rapidly approaching Earth—one that could plunge Earth into an intergalactic conflict and cause the heavens themselves to shake. A war will soon be fought over the seven mystical Dragon Balls, magic objects that can grant any wish. Only the strongest will survive.

[Written by MAL Rewrite]'),
(2048736, 'Sono Bisque Doll wa Koi wo Suru', 'その着せ替え人形は恋をする', 2, 3, '2022-01-09', 8.13, 118.0, 'High school student Wakana Gojou spends his days perfecting the art of making hina dolls, hoping to eventually reach his grandfather''s level of expertise. While his fellow teenagers busy themselves with pop culture, Gojou finds bliss in sewing clothes for his dolls. Nonetheless, he goes to great lengths to keep his unique hobby a secret, as he believes that he would be ridiculed were it revealed. 

Enter Marin Kitagawa, an extraordinarily pretty girl whose confidence and poise are in stark contrast to Gojou''s meekness. It would defy common sense for the friendless Gojou to mix with the likes of Kitagawa, who is always surrounded by her peers. However, the unimaginable happens when Kitagawa discovers Gojou''s prowess with a sewing machine and brightly confesses to him about her own hobby: cosplay. Because her sewing skills are pitiable, she decides to enlist his help.

As Gojou and Kitagawa work together on one cosplay outfit after another, they cannot help but grow close—even though their lives are worlds apart.

[Written by MAL Rewrite]'),
(2013759, 'Sakura-sou no Pet na Kanojo', 'さくら荘のペットな彼女', 2, 3, '2012-10-09', 8.04, 119.0, 'At Suimei High, the Sakura-sou dormitory is infamous for housing the school''s most notorious delinquents. Thus, when the relatively tame Sorata Kanda is transferred to the dorm, escaping this insane asylum becomes his foremost goal. Trapped there for the time being, he must learn how to deal with his fellow residents, including bubbly animator Misaki Kamiigusa, charming playboy writer Jin Mitaka, and the ever-reclusive Ryuunosuke Akasaka. Surrounded by weirdness, Sorata frequently finds respite in his interactions with his one "normal" friend, aspiring voice actress Nanami Aoyama.

When Mashiro Shiina—a new foreign exchange student—joins the dormitory, Sorata is instantly enraptured by her beauty. Underneath her otherworldly appearance, Mashiro is an autistic savant, capable of world-renowned brilliance in her art, yet unable to perform simple daily tasks. After Sorata ends up in charge of taking care of Mashiro, the two inevitably grow closer, with Sorata''s initial desire to escape the dormitory becoming a forgotten goal.

Despite their eccentricities, every resident is incredible in their own field, leaving Sorata to contend with his own lack of any particular skill. With brilliance all around him, he thus strives to become an equal to their talent. Revolving around the hardships and joys of its colorful cast, Sakura-sou no Pet na Kanojo is a heartwarming coming-of-age tale of friendship, love, ambition, and heartbreak—through the lens of an ordinary person surrounded by the extraordinary.

[Written by MAL Rewrite]'),
(2006880, 'Deadman Wonderland', 'デッドマン・ワンダーランド', 2, 3, '2011-04-17', 7.13, 120.0, 'It looked like it would be a normal day for Ganta Igarashi and his classmates—they were preparing to go on a class field trip to a certain prison amusement park called Deadman Wonderland, where the convicts perform dangerous acts for the onlookers'' amusement. However, Ganta''s life is quickly turned upside down when his whole class gets massacred by a mysterious man in red. Framed for the incident and sentenced to death, Ganta is sent to the very jail he was supposed to visit. 

But Ganta''s nightmare is only just beginning. 

The young protagonist is thrown into a world of sadistic inmates and enigmatic powers, to live in constant fear of the lethal collar placed around his neck that is slowed only by winning in the prison''s deathly games. Ganta must bet his life to survive in a ruthless place where it isn''t always easy to tell friend from foe, all while trying to find the mysterious "Red Man" and clear his name, in Deadman Wonderland.

[Written by MAL Rewrite]');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2011771, 'Kuroko no Basket', '黒子のバスケ', 2, 3, '2012-04-08', 8.04, 121.0, 'For the last three years, Teikou Middle School has dominated the national basketball scene with its legendary lineup: the "Generation of Miracles." It consisted of five prodigies who excelled at the sport, but a "Phantom Sixth Man" lurked in the shadows and helped earn the team their revered status. Eventually, their monstrous growth jaded them from the sport they loved and made them go their separate ways in high school.

In search of new members, the Seirin High School basketball team recruits Taiga Kagami and Tetsuya Kuroko, two freshmen who seem to have significant differences in abilities. Having returned recently from America, Kagami has both a natural aptitude and relentless love for the sport. Meanwhile, Kuroko lacks presence and exhibits no outstanding athletic talent. However, it is later revealed that he is Teikou''s Phantom Sixth Man—the player once part of the Generation of Miracles.

Kuroko wants to prove to the Seirin team that he is strong in his own way. Seeing his conviction, Kagami forms a dynamic partnership with Kuroko, the latter promising to support Kagami''s "light" as his "shadow." Alongside their new Seirin teammates, they aim to conquer the upcoming Interhigh championship, but the reappearance of Kuroko''s former teammates complicates their plan.

[Written by MAL Rewrite]'),
(2036511, 'Tokyo Ghoul:re', '東京喰種トーキョーグール：re', 2, 3, '2018-04-03', 6.37, 122.0, 'Two years have passed since the CCG''s raid on Anteiku. Although the atmosphere in Tokyo has changed drastically due to the increased influence of the CCG, ghouls continue to pose a problem as they have begun taking caution, especially the terrorist organization Aogiri Tree, who acknowledge the CCG''s growing threat to their existence.

The creation of a special team, known as the Quinx Squad, may provide the CCG with the push they need to exterminate Tokyo''s unwanted residents. As humans who have undergone surgery in order to make use of the special abilities of ghouls, they participate in operations to eradicate the dangerous creatures. The leader of this group, Haise Sasaki, is a half-ghoul, half-human who has been trained by famed special class investigator, Kishou Arima. However, there''s more to this young man than meets the eye, as unknown memories claw at his mind, slowly reminding him of the person he used to be.

[Written by MAL Rewrite]'),
(2004181, 'Clannad: After Story', 'CLANNAD〜AFTER STORY〜 クラナド アフターストーリー', 2, 3, '2008-10-03', 8.93, 123.0, 'Tomoya Okazaki and Nagisa Furukawa have graduated from high school, and together, they experience the emotional rollercoaster of growing up. Unable to decide on a course for his future, Tomoya learns the value of a strong work ethic and discovers the strength of Nagisa''s support. Through the couple''s dedication and unity of purpose, they push forward to confront their personal problems, deepen their old relationships, and create new bonds.

Time also moves on in the Illusionary World. As the plains grow cold with the approach of winter, the Illusionary Girl and the Garbage Doll are presented with a difficult situation that reveals the World''s true purpose.

[Written by MAL Rewrite]'),
(2039587, 'Re:Zero kara Hajimeru Isekai Seikatsu 2nd Season', 'Re：ゼロから始める異世界生活 2', 2, 3, '2020-07-08', 8.33, 124.0, 'A reunion that was supposed to spell the arrival of peaceful times is quickly shattered when Subaru Natsuki and Emilia return to Irlam village. Witnessing the devastation left behind by the calamities known as Sin Archbishops, Subaru sinks into the depths of despair as his ability to redo proves futile.

As the group makes their way to the Sanctuary in search of answers, Subaru has an unexpected encounter with the Witch of Greed—Echidna. Subjected to her untamed rhythm, he is forced to dive into the spirals of the past and future. At the same time, several mysterious threats set their sights on the Sanctuary, heralding a horrific fate for the hapless people trapped within.

Everlasting contracts, past sins, and unrequited love will clash and submerge into a river of blood in the second season of Re:Zero kara Hajimeru Isekai Seikatsu. Pushed to the brink of hopelessness, how long will Subaru''s resolve to save his loved ones last?

[Written by MAL Rewrite]'),
(2023283, 'Zankyou no Terror', '残響のテロル', 2, 3, '2014-07-11', 8.08, 125.0, 'Painted in red, the word "VON" is all that is left behind after a terrorist attack on a nuclear facility in Japan. The government is shattered by their inability to act, and the police are left frantically searching for ways to crack down the perpetrators. The public are clueless—until, six months later, a strange video makes its way onto the internet. In it, two teenage boys who identify themselves only as "Sphinx" directly challenge the police, threatening to cause destruction and mayhem across Tokyo. Unable to stop the mass panic quickly spreading through the city and desperate for any leads in their investigation, the police struggle to act effectively against these terrorists, with Detective Kenjirou Shibazaki caught in the middle of it all.

Zankyou no Terror tells the story of Nine and Twelve, the two boys behind the masked figures of Sphinx. They should not exist, yet they stand strong in a world of deception and secrets while they make the city fall around them, all in the hopes of burying their own tragic truth.

[Written by MAL Rewrite]'),
(2010793, 'Guilty Crown', 'ギルティクラウン', 2, 3, '2011-10-14', 7.39, 126.0, 'On December 24, 2029—the day colloquially known as the "Lost Christmas"—the Apocalypse Virus spread across Japan, bringing death to its citizens and plunging the country into utter chaos. In an effort to establish order, the United Nations sends the GHQ to assist with the crisis by containing the outbreak while removing all political autonomy in the process. A decade later, the country still lives under their control, unable to break free from their draconian rule.

Frustrated with the state of the nation, a resistance group named the Funeral Parlor aims to liberate Japan from the GHQ. Led by the charismatic Gai Tsutsugami, the group plots to steal a vial containing the "Void Genome" to further their goals. The vial falls into the hands of internet vocalist Inori Yuzuriha, who ends up being hunted by the GHQ''s Anti-Bodies forces. Having nowhere to go, she seeks refuge in a warehouse where she meets Shuu Ouma—a socially awkward high school student who is a huge fan of her music.

Shuu gets dragged into the conflict the moment he rescues Inori, and the Void Genome shatters in his hand, granting him the "Power of the Kings." While learning how to control his grand new ability, Shuu must now fight to liberate Japan from its cruel oppressors.

[Written by MAL Rewrite]'),
(2035120, 'Devilman: Crybaby', 'DEVILMAN crybaby', 2, 3, '2018-01-05', 7.74, 127.0, 'Devils cannot take form without a living host. However, if the will of an individual is strong enough, they can overcome the demon and make its power their own, becoming a Devilman.

Weak and unassuming, Akira Fudou has always had a bleeding heart. So when his childhood friend Ryou Asuka asks for his help in uncovering devils, Akira accepts without hesitation. However, to Akira''s surprise, the place they go to is Sabbath: an immoral party of debauchery and degeneracy. Amidst bloodshed and death, demons possess the partiers, turning their bodies into grotesque monsters, and begin wreaking havoc. In a reckless attempt to save his best friend, Akira unwittingly merges with the devil Amon and becomes a Devilman, gaining the power to defeat the remaining demons.

Though it grants him great power, this new partnership awakens an insatiable and primeval part of Akira. Having the body of a devil but the same crybaby heart, Akira works alongside Ryou, destroying those that harm humanity and his loved ones.

[Written by MAL Rewrite]'),
(2004898, 'Kuroshitsuji', '黒執事', 2, 3, '2008-10-03', 7.65, 128.0, 'Young Ciel Phantomhive is known as "the Queen''s Guard Dog," taking care of the many unsettling events that occur in Victorian England for Her Majesty. Aided by Sebastian Michaelis, his loyal butler with seemingly inhuman abilities, Ciel uses whatever means necessary to get the job done. But is there more to this black-clad butler than meets the eye?

In Ciel''s past lies a secret tragedy that enveloped him in perennial darkness—during one of his bleakest moments, he formed a contract with Sebastian, a demon, bargaining his soul in exchange for vengeance upon those who wronged him. Today, not only is Sebastian one hell of a butler, but he is also the perfect servant to carry out his master''s orders—all the while anticipating the delicious meal he will eventually make of Ciel''s soul. As the two work to unravel the mystery behind Ciel''s chain of misfortunes, a bond forms between them that neither heaven nor hell can tear apart.

[Written by MAL Rewrite]'),
(2031933, 'JoJo no Kimyou na Bouken Part 4: Diamond wa Kudakenai', 'ジョジョの奇妙な冒険 ダイヤモンドは砕けない', 2, 3, '2016-04-02', 8.51, 129.0, 'The year is 1999. Morioh, a normally quiet and peaceful town, has recently become a hotbed of strange activity. Joutarou Kuujou, now a marine biologist, heads to the mysterious town to meet Jousuke Higashikata. While the two may seem like strangers at first, Jousuke is actually the illegitimate child of Joutarou''s grandfather, Joseph Joestar. When they meet, Joutarou realizes that he may have more in common with Jousuke than just a blood relation.

Along with the mild-mannered Kouichi Hirose and the boisterous Okuyasu Nijimura, the group dedicates themselves to investigating recent disappearances and other suspicious occurrences within Morioh. Aided by the power of Stands, the four men will encounter danger at every street corner, as it is up to them to unravel the town''s secrets, before another occurs.

[Written by MAL Rewrite]'),
(2048561, 'Jujutsu Kaisen 0 Movie', '劇場版 呪術廻戦 0', 2, 3, '2021-12-24', 8.37, 130.0, 'Violent misfortunes frequently occur around 16-year-old Yuuta Okkotsu, a timid victim of high school bullying. Yuuta is saddled with a monstrous curse, a power that dishes out brutal revenge against his bullies. Rika Orimoto, Yuuta''s curse, is a shadow from his tragic childhood and a potentially lethal threat to anyone who dares wrong him.

Yuuta''s unique situation catches the attention of Satoru Gojou, a powerful sorcerer who teaches at Tokyo Prefectural Jujutsu High School. Gojou sees immense potential in Yuuta, and he hopes to help the boy channel his deadly burden into a force for good. Yet Yuuta struggles to find his place among his talented classmates: the selectively mute Toge Inumaki, weapons expert Maki Zenin, and Panda.

Yuuta clumsily utilizes Rika on missions with the other first-year students, but the grisly aftermath of Rika''s tremendous displays of power draws the interest of the calculating curse user Suguru Getou. As Getou strives to claim Rika''s strength and use it to eliminate all non-jujutsu users from the world, Yuuta fights alongside his friends to stop the genocidal plot.

[Written by MAL Rewrite]'),
(2033255, 'Saiki Kusuo no Ψ-nan', '斉木楠雄のΨ難', 2, 3, '2016-07-04', 8.41, 131.0, 'To the average person, psychic abilities might seem a blessing; for Kusuo Saiki, however, this could not be further from the truth. Gifted with a wide assortment of supernatural abilities ranging from telepathy to x-ray vision, he finds this so-called blessing to be nothing but a curse. As all the inconveniences his powers cause constantly pile up, all Kusuo aims for is an ordinary, hassle-free life—a life where ignorance is bliss.

Unfortunately, the life of a psychic is far from quiet. Though Kusuo tries to stay out of the spotlight by keeping his powers a secret from his classmates, he ends up inadvertently attracting the attention of many odd characters, such as the empty-headed Riki Nendou and the delusional Shun Kaidou. Forced to deal with the craziness of the people around him, Kusuo comes to learn that the ordinary life he has been striving for is a lot more difficult to achieve than expected.

[Written by MAL Rewrite]'),
(2026055, 'JoJo no Kimyou na Bouken Part 3: Stardust Crusaders - Egypt-hen', 'ジョジョの奇妙な冒険 スターダストクルセイダース エジプト編', 2, 3, '2015-01-10', 8.44, 132.0, 'Joutarou Kuujou and his allies have finally made it to Egypt, where the immortal Dio awaits. Upon their arrival, the group gains a new comrade: Iggy, a mutt who wields the Stand "The Fool." It''s not all good news however, as standing in their path is a new group of Stand users who serve Dio, each with a Stand representative of an ancient Egyptian god. As their final battle approaches, it is a race against time to break Joutarou''s mother free from her curse and end Dio''s reign of terror over the Joestar family once and for all.

[Written by MAL Rewrite]'),
(2018897, 'Nisekoi', 'ニセコイ', 2, 3, '2014-01-11', 7.55, 133.0, 'Raku Ichijou, a first-year student at Bonyari High School, is the sole heir to an intimidating yakuza family. Ten years ago, Raku made a promise to his childhood friend. Now, all he has to go on is a pendant with a lock, which can only be unlocked with the key which the girl took with her when they parted.

Now, years later, Raku has grown into a typical teenager, and all he wants is to remain as uninvolved in his yakuza background as possible while spending his school days alongside his middle school crush Kosaki Onodera. However, when the American Bee Hive Gang invades his family''s turf, Raku''s idyllic romantic dreams are sent for a toss as he is dragged into a frustrating conflict: Raku is to pretend that he is in a romantic relationship with Chitoge Kirisaki, the beautiful daughter of the Bee Hive''s chief, so as to reduce the friction between the two groups. Unfortunately, reality could not be farther from this whopping lie—Raku and Chitoge fall in hate at first sight, as the girl is convinced he is a pathetic pushover, and in Raku''s eyes, Chitoge is about as attractive as a savage gorilla. 

Nisekoi follows the daily antics of this mismatched couple who have been forced to get along for the sake of maintaining the city''s peace. With many more girls popping up his life, all involved with Raku''s past somehow, his search for the girl who holds his heart and his promise leads him in more unexpected directions than he expects.

[Written by MAL Rewrite]'),
(2018153, 'Kyoukai no Kanata', '境界の彼方', 2, 3, '2013-10-03', 7.71, 134.0, 'Mirai Kuriyama is the sole survivor of a clan of Spirit World warriors with the power to employ their blood as weapons. As such, Mirai is tasked with hunting down and killing "youmu"—creatures said to be the manifestation of negative human emotions. One day, while deep in thought on the school roof, Mirai comes across Akihito Kanbara, a rare half-breed of youmu in human form. In a panicked state, she plunges her blood saber into him only to realize that he''s an immortal being. From then on, the two form an impromptu friendship that revolves around Mirai constantly trying to kill Akihito, in an effort to boost her own wavering confidence as a Spirit World warrior. Eventually, Akihito also manages to convince her to join the Literary Club, which houses two other powerful Spirit World warriors, Hiroomi and Mitsuki Nase.

As the group''s bond strengthens, however, so does the tenacity of the youmu around them. Their misadventures will soon turn into a fight for survival as the inevitable release of the most powerful youmu, Beyond the Boundary, approaches.

[Written by MAL Rewrite]'),
(2037349, 'Goblin Slayer', 'ゴブリンスレイヤー', 2, 3, '2018-10-07', 7.42, 135.0, 'Goblins are known for their ferocity, cunning, and rapid reproduction, but their reputation as the lowliest of monsters causes their threat to be overlooked. Raiding rural civilizations to kidnap females of other species for breeding, these vile creatures are free to continue their onslaught as adventurers turn a blind eye in favor of more rewarding assignments with larger bounties.

To commemorate her first day as a Porcelain-ranked adventurer, the 15-year-old Priestess joins a band of young, enthusiastic rookies to investigate a tribe of goblins responsible for the disappearance of several village women. Unprepared and inexperienced, the group soon faces its inevitable demise from an ambush while exploring a cave. With no one else left standing, the terrified Priestess accepts her fate—until the Goblin Slayer unexpectedly appears to not only rescue her with little effort, but destroy the entire goblin nest. 

As a holder of the prestigious Silver rank, the Goblin Slayer allows her to accompany him as he assists the Adventurer''s Guild in all goblin-related matters. Together with the Priestess, High Elf, Dwarf, and Lizardman, the armored warrior will not rest until every single goblin in the frontier lands has been eradicated for good.

[Written by MAL Rewrite]'),
(2000853, 'Ouran Koukou Host Club', '桜蘭高校ホスト部', 2, 3, '2006-04-05', 8.16, 136.0, 'Haruhi Fujioka is a studious girl who has recently enrolled at the prestigious Ouran Academy. One day, while looking for a quiet and peaceful place to study, she stumbles across a seemingly unused music room. Upon entering, Haruhi is welcomed by the members of the well-known Host Club: a club in which attractive boys amuse girls from across the entire school. However, when Tamaki Suou—the founder and president of the club—startles the bright scholarship student, she accidentally breaks an expensive vase.

With repayment looking difficult for Haruhi, the Host Club members come up with the perfect solution to the girl''s problem: work for the club and ultimately become a Host herself! Mistaken for a boy by her peers, Haruhi has to entertain various female students while coping with her fellow Hosts'' extravagant personalities.

[Written by MAL Rewrite]'),
(2034577, 'Nanatsu no Taizai: Imashime no Fukkatsu', '七つの大罪 戒めの復活', 2, 3, '2018-01-13', 7.53, 137.0, 'The fierce battle between Meliodas, the captain of the Seven Deadly Sins, and the Great Holy Knight Hendrickson has devastating consequences. Armed with the fragments necessary for the revival of the Demon Clan, Hendrickson breaks the seal, allowing the Commandments to escape, all of whom are mighty warriors working directly under the Demon King himself. Through a mysterious connection, Meliodas instantly identifies them; likewise, the 10 Commandments, too, seem to sense his presence.

As the demons leave a path of destruction in their wake, the Seven Deadly Sins must find a way to stop them before the Demon Clan drowns Britannia in blood and terror.

[Written by MAL Rewrite]'),
(2032282, 'Shokugeki no Souma: Ni no Sara', '食戟のソーマ 弍ノ皿', 2, 3, '2016-07-02', 8.06, 138.0, 'The qualifiers of the Autumn Elections are now over, and only eight talented chefs remain. Now, they face off in one-on-one food wars, each with their own unique themes. Met with both new judges and new opponents all with their own specialties, Souma must stay on his toes if he hopes to make it to the top of both the Autumn Elections and Tootsuki Culinary Academy.

[Written by MAL Rewrite]'),
(2040852, 'Dr. Stone: Stone Wars', 'ドクターストーン STONE WARS', 2, 3, '2021-01-14', 8.15, 139.0, 'Senkuu has made it his goal to bring back two million years of human achievement and revive the entirety of those turned to statues. However, one man stands in his way: Tsukasa Shishiou, who believes that only the fittest of those petrified should be revived.

As the snow melts and spring approaches, Senkuu and his allies in Ishigami Village finish the preparations for their attack on the Tsukasa Empire. With a reinvented cell phone model now at their disposal, the Kingdom of Science is ready to launch its newest scheme to recruit the sizable numbers of Tsukasa''s army to their side. However, it is a race against time; for every day the Kingdom of Science spends perfecting their inventions, the empire rapidly grows in number.

Reuniting with old friends and gaining new allies, Senkuu and the Kingdom of Science must stop Tsukasa''s forces in order to fulfill their goal of restoring humanity and all its creations. With the two sides each in pursuit of their ideal world, the Stone Wars have now begun!

[Written by MAL Rewrite]'),
(2011741, 'Fate/Zero 2nd Season', 'フェイト/ゼロ 2ndシーズン', 2, 3, '2012-04-08', 8.54, 140.0, 'As the Fourth Holy Grail War rages on with no clear victor in sight, the remaining Servants and their Masters are called upon by Church supervisor Risei Kotomine, in order to band together and confront an impending threat that could unravel the Grail War and bring about the destruction of Fuyuki City. The uneasy truce soon collapses as Masters demonstrate that they will do anything in their power, no matter how despicable, to win.

Seeds of doubt are sown between Kiritsugu Emiya and Saber, his Servant, as their conflicting ideologies on heroism and chivalry clash. Meanwhile, an ominous bond forms between Kirei Kotomine, who still seeks to find his purpose in life, and one of the remaining Servants. As the countdown to the end of the war reaches zero, the cost of winning begins to blur the line between victory and defeat.

[Written by MAL Rewrite]'),
(2017265, 'Log Horizon', 'ログ・ホライズン', 2, 3, '2013-10-05', 7.9, 141.0, 'In the blink of an eye, thirty thousand bewildered Japanese gamers are whisked from their everyday lives into the world of the popular MMORPG, Elder Tale, after the game''s latest update—unable to log out. Among them is the socially awkward college student Shiroe, whose confusion and shock lasts only a moment as, a veteran of the game, he immediately sets out to explore the limits of his new reality.

Shiroe must learn to live in this new world, leading others and negotiating with the NPC "natives" in order to bring stability to the virtual city of Akihabara. He is joined by his unfortunate friend Naotsugu, having logged in for the first time in years only to find himself trapped, and Akatsuki, a petite but fierce assassin who labels Shiroe as her master. A tale of fantasy, adventure, and politics, Log Horizon explores the elements of gaming through the eyes of a master strategist who attempts to make the best of a puzzling situation.

[Written by MAL Rewrite]'),
(2022297, 'Fate/stay night: Unlimited Blade Works', 'Fate/stay night [Unlimited Blade Works]', 2, 3, '2014-10-12', 8.18, 142.0, 'The Holy Grail War is a battle royale among seven magi who serve as Masters. Masters, through the use of the command seals they are given when they enter the war, command Heroic Spirits known as Servants to fight for them in battle. In the Fifth Holy Grail War, Rin Toosaka is among the magi entering the competition. With her Servant, Archer, she hopes to obtain the ultimate prize—the Holy Grail, a magical artifact capable of granting its wielder any wish.
 
One of Rin''s classmates, Shirou Emiya, accidentally enters the competition and ends up commanding a Servant of his own known as Saber. As they find themselves facing mutual enemies, Rin and Shirou decide to form a temporary alliance as they challenge their opponents in the Holy Grail War. 

[Written by MAL Rewrite]'),
(2037991, 'JoJo no Kimyou na Bouken Part 5: Ougon no Kaze', 'ジョジョの奇妙な冒険 黄金の風', 2, 3, '2018-10-06', 8.58, 143.0, 'In the coastal city of Naples, corruption is teeming—the police blatantly conspire with outlaws, drugs run rampant around the youth, and the mafia governs the streets with an iron fist. However, various fateful encounters will soon occur.

Enter Giorno Giovanna, a 15-year-old boy with an eccentric connection to the Joestar family, who makes a living out of part-time jobs and pickpocketing. Furthermore, he is gifted with the unexplained Stand ability to give and create life—growing plants from the ground and turning inanimate objects into live animals, an ability he has dubbed "Gold Experience." Fascinated by the might of local gangsters, Giorno has dreamed of rising up in their ranks and becoming a "Gang-Star," a feat made possible by his encounter with Bruno Bucciarati, a member of the Passione gang with his own sense of justice.

JoJo no Kimyou na Bouken: Ougon no Kaze follows the endeavors of Giorno after joining Bruno''s team while working under Passione, fending off other gangsters and secretly plotting to overthrow their mysterious boss.

[Written by MAL Rewrite]'),
(2014227, 'Tonari no Kaibutsu-kun', 'となりの怪物くん', 2, 3, '2012-10-02', 7.45, 144.0, 'Shizuku Mizutani is apathetic toward her classmates, only caring about her grades. However, her cold view of life begins to change when she meets Haru Yoshida, a violent troublemaker who stopped attending class after getting into a fight early in the school year. He is not much different from her, though—he too understands little about human nature and does not have any friends. Much to Shizuku''s surprise, he proclaims that she will be his friend and immediately confesses his feelings toward her upon meeting her.
 
Because of her lack of friends and social interaction, Shizuku has a hard time understanding her relationship with Haru. But slowly, their friendship begins to progress, and she discovers that there is more to Haru than violence. She begins to  develop feelings for him, but is unsure what kind of emotions she is experiencing. Together, Shizuku and Haru explore the true nature of their relationship and emotions.

[Written by MAL Rewrite]'),
(2000523, 'Tonari no Totoro', 'となりのトトロ', 2, 3, '1988-04-16', 8.25, 145.0, 'In 1950s Japan, Tatsuo Kusakabe relocates himself and his two daughters, Satsuki and Mei, to the countryside to be closer to their mother, who is hospitalized due to long-term illness. As the girls grow acquainted with rural life, Mei encounters a small, bunny-like creature in the yard one day. Chasing it into the forest, she finds "Totoro"—a giant, mystical forest spirit whom she soon befriends. Before long, Satsuki too meets Totoro, and the two girls suddenly find their lives filled with magical adventures in nature and fantastical creatures of the woods.

[Written by MAL Rewrite]'),
(2023847, 'Yahari Ore no Seishun Love Comedy wa Machigatteiru. Zoku', 'やはり俺の青春ラブコメはまちがっている。続', 2, 3, '2015-04-03', 8.2, 146.0, 'With the Volunteer Service Club now firmly established, it is receiving more requests from students in search of solutions to their various issues. However, the club members often struggle to see eye to eye when it comes to their problem-solving ideals. The suggestions that Hachiman Hikigaya recommends frequently clash with those of Yukino Yukinoshita, fracturing the relationships within the club. 

Despite their differences, with the trio constantly trying to find common ground, they may soon reach a point where they discover something genuine.

[Written by MAL Rewrite]'),
(2000918, 'Gintama', '銀魂', 2, 3, '2006-04-04', 8.93, 147.0, 'Edo is a city that was home to the vigor and ambition of samurai across the country. However, following feudal Japan''s surrender to powerful aliens known as the "Amanto," those aspirations now seem unachievable. With the once-influential shogunate rebuilt as a puppet government, a new law is passed that promptly prohibits all swords in public. 

Enter Gintoki Sakata, an eccentric silver-haired man who always carries around a wooden sword and maintains his stature as a samurai despite the ban. As the founder of Yorozuya, a small business for odd jobs, Gintoki often embarks on endeavors to help other people—though usually in rather strange and unforeseen ways. 

Assisted by Shinpachi Shimura, a boy with glasses supposedly learning the way of the samurai; Kagura, a tomboyish girl with superhuman strength and an endless appetite; and Sadaharu, their giant pet dog who loves biting on people''s heads, the Yorozuya encounter anything from alien royalty to scuffles with local gangs in the ever-changing world of Edo.

[Written by MAL Rewrite]'),
(2020785, 'Mahouka Koukou no Rettousei', '魔法科高校の劣等生', 2, 3, '2014-04-06', 7.36, 148.0, 'In the dawn of the 21st century, magic, long thought to be folklore and fairy tales, has become a systematized technology and is taught as a technical skill. In First High School, the institution for magicians, students are segregated into two groups based on their entrance exam scores: "Blooms," those who receive high scores, are assigned to the First Course, while "Weeds" are reserve students assigned to the Second Course.

Mahouka Koukou no Rettousei follows the siblings, Tatsuya and Miyuki Shiba, who are enrolled in First High School. Upon taking the exam, the prodigious Miyuki is placed in the First Course, while Tatsuya is relegated to the Second Course. Though his practical test scores and status as a "Weed" show him to be magically inept, he possesses extraordinary technical knowledge, physical combat capabilities, and unique magic techniques—making Tatsuya the irregular at a magical high school.

[Written by MAL Rewrite]'),
(2036474, 'Sword Art Online: Alicization', 'ソードアート・オンライン アリシゼーション', 2, 3, '2018-10-07', 7.58, 149.0, 'The Soul Translator is a state-of-the-art full-dive interface which interacts with the user''s Fluctlight—the technological equivalent of a human soul—and fundamentally differs from the orthodox method of sending signals to the brain. The private institute Rath aims to perfect their creation by enlisting the aid of Sword Art Online survivor Kazuto Kirigaya. He works there as a part-time employee to test the system''s capabilities in the Underworld: the fantastical realm generated by the Soul Translator. As per the confidentiality contract, any memories created by the machine in the virtual world are wiped upon returning to the real world. Kazuto can only vaguely recall a single name, Alice, which provokes a sense of unease when mentioned in reality.

When Kazuto escorts Asuna Yuuki home one evening, they chance upon a familiar foe. Kazuto is mortally wounded in the ensuing fight and loses consciousness. When he comes to, he discovers that he has made a full-dive into the Underworld with seemingly no way to escape. He sets off on a quest, seeking a way back to the physical world once again.

[Written by MAL Rewrite]'),
(2030015, 'ReLIFE', 'ReLIFE', 2, 3, '2016-07-02', 7.96, 150.0, 'Dismissed as a hopeless loser by those around him, 27-year-old Arata Kaizaki bounces around from one job to another after quitting his first company. His unremarkable existence takes a sharp turn when he meets Ryou Yoake, a member of the ReLife Research Institute, who offers Arata the opportunity to change his life for the better with the help of a mysterious pill. Taking it without a second thought, Arata awakens the next day to find that his appearance has reverted to that of a 17-year-old.

Arata soon learns that he is now the subject of a unique experiment and must attend high school as a transfer student for one year. Though he initially believes it will be a cinch due to his superior life experience, Arata is proven horribly wrong on his first day: he flunks all his tests, is completely out of shape, and can''t keep up with the new school policies that have cropped up in the last 10 years. Furthermore, Ryou has been assigned to observe him, bringing Arata endless annoyance. ReLIFE follows Arata''s struggle to adjust to his hectic new lifestyle and avoid repeating his past mistakes, all while slowly discovering more about his fellow classmates.

[Written by MAL Rewrite]'),
(2000223, 'Dragon Ball', 'ドラゴンボール', 2, 3, '1986-02-26', 7.98, 151.0, 'Gokuu Son is a young boy who lives in the woods all alone—that is, until a girl named Bulma runs into him in her search for a set of magical objects called the "Dragon Balls." Since the artifacts are said to grant one wish to whoever collects all seven, Bulma hopes to gather them and wish for a perfect boyfriend. Gokuu happens to be in possession of a dragon ball, but unfortunately for Bulma, he refuses to part ways with it, so she makes him a deal: he can tag along on her journey if he lets her borrow the dragon ball''s power. With that, the two set off on the journey of a lifetime.

They don''t go on the journey alone. On the way, they meet the old Muten-Roshi and wannabe disciple Kuririn, with whom Gokuu trains to become a stronger martial artist for the upcoming World Martial Arts Tournament. However, it''s not all fun and games; the ability to make any wish come true is a powerful one, and there are others who would do much worse than just wishing for a boyfriend. To stop those who would try to abuse the legendary power, they train to become stronger fighters, using their newfound strength to help the people around them along the way.

[Written by MAL Rewrite]'),
(2052299, 'Ore dake Level Up na Ken', '俺だけレベルアップな件', 2, 3, '2024-01-07', 8.16, 152.0, 'Humanity was caught at a precipice a decade ago when the first gates—portals linked with other dimensions that harbor monsters immune to conventional weaponry—emerged around the world. Alongside the appearance of the gates, various humans were transformed into hunters and bestowed superhuman abilities. Responsible for entering the gates and clearing the dungeons within, many hunters chose to form guilds to secure their livelihoods.

Sung Jin-Woo is an E-rank hunter dubbed as the weakest hunter of all mankind. While exploring a supposedly safe dungeon, he and his party encounter an unusual tunnel leading to a deeper area. Enticed by the prospect of treasure, the group presses forward, only to be confronted with horrors beyond their imagination. Miraculously, Jin-Woo survives the incident and soon finds that he now has access to an interface visible only to him. This mysterious system promises him the power he has long dreamed of—but everything comes at a price.

[Written by MAL Rewrite]'),
(2017895, 'Golden Time', 'ゴールデンタイム', 2, 3, '2013-10-04', 7.74, 153.0, 'Due to a tragic accident, Banri Tada is struck with amnesia, dissolving the memories of his hometown and past. However, after befriending Mitsuo Yanagisawa, he decides to move on and begin a new life at law school in Tokyo. But just as he is beginning to adjust to his college life, the beautiful Kouko Kaga dramatically barges into Banri''s life, and their chance meeting marks the beginning of an unforgettable year. 

After having a glimpse of college life, Banri learns that he is in a new place and a new world—a place where he can be reborn, have new friends, fall in love, make mistakes, and grow. And as he begins to discover who he was, the path he has chosen leads him towards a blindingly bright life that he will never want to forget.

[Written by MAL Rewrite]'),
(2050602, 'Spy x Family Part 2', 'SPY×FAMILY', 2, 3, '2022-10-01', 8.2, 154.0, 'With Anya Forger successfully enrolled at the renowned Eden Academy, Operation Strix advances to its second phase. To investigate Ostanian politician Donovan Desmond, Anya must either befriend his son Damian or collect eight Stella Stars to become an Imperial Scholar. Fortunately, Anya has already acquired her first star. In celebration, her adoptive father, Loid, decides to fulfill her wish to adopt a dog.

During their canine search, Loid receives new orders from his superiors, who have found that a band of Berlint University students is plotting to assassinate Westalis'' Minister Brantz using bombs worn by trained dogs. While Loid tries to stop their plans, Anya stumbles upon the terrorists'' base of operations. There, she befriends a kindhearted, clairvoyant dog who the family later names Bond.

Although the Forgers continue to lead their individual lives in secrecy, the family—with a new fluffy addition—remains united through all of the unusual obstacles thrown their way.

[Written by MAL Rewrite]'),
(2035073, 'Overlord II', 'オーバーロードⅡ', 2, 3, '2018-01-09', 7.75, 155.0, 'Ainz Ooal Gown, the undead sorcerer formerly known as Momonga, has accepted his place in this new world. Though it bears similarities to his beloved virtual reality game Yggdrasil, it still holds many mysteries which he intends to uncover, by utilizing his power as ruler of the Great Tomb of Nazarick. However, ever since the disastrous brainwashing of one of his subordinates, Ainz has become wary of the impending dangers of the Slane Theocracy, as well as the possible existence of other former Yggdrasil players. Meanwhile, Albedo, Demiurge and the rest of Ainz''s loyal guardians set out to prepare for the next step in their campaign: Nazarick''s first war…

Overlord II picks up immediately after its prequel, continuing the story of Ainz Ooal Gown, his eclectic army of human-hating guardians, and the many hapless humans affected by the Overlord''s arrival.

[Written by MAL Rewrite]'),
(2038826, 'Tenki no Ko', '天気の子', 2, 3, '2019-07-19', 8.27, 156.0, 'Tokyo is currently experiencing rain showers that seem to disrupt the usual pace of everyone living there to no end. Amidst this seemingly eternal downpour arrives the runaway high school student Hodaka Morishima, who struggles to financially support himself—ending up with a job at a small-time publisher. At the same time, the orphaned Hina Amano also strives to find work to sustain herself and her younger brother.

Both fates intertwine when Hodaka attempts to rescue Hina from shady men, deciding to run away together. Subsequently, Hodaka discovers that Hina has a strange yet astounding power: the ability to call out the sun whenever she prays for it. With Tokyo''s unusual weather in mind, Hodaka sees the potential of this ability. He suggests that Hina should become a "sunshine girl"—someone who will clear the sky for people when they need it the most.

Things begin looking up for them at first. However, it is common knowledge that power always comes with a hefty price...

[Written by MAL Rewrite]'),
(2005680, 'K-On!', 'けいおん!', 2, 3, '2009-04-03', 7.87, 157.0, 'A fresh high school year always means much to come, and one of those things is joining a club. Being in a dilemma about which club to join, Yui Hirasawa stumbles upon and applies for the Light Music Club, which she misinterprets to be about playing simple instruments, such as castanets. Unable to play an instrument, she decides to visit to apologize and quit.

Meanwhile, the Light Music Club faces disbandment due to a lack of members. This causes the club members to offer anything, from food to slacking off during club time, in order to convince Yui to join. Despite their efforts, Yui insists on leaving due to her lack of musical experience. As a last resort, they play a piece for Yui, which sparks her fiery passion and finally convinces her to join the club.

From then onward, it is just plain messing around with bits and pieces of practice. The members of the Light Music Club are ready to make their time together a delightful one!

[Written by MAL Rewrite]'),
(2014513, 'Magi: The Labyrinth of Magic', 'マギ The labyrinth of magic', 2, 3, '2012-10-07', 8.01, 158.0, 'A Magi is a magician whose inclination toward magic is so immense that they can be said to shape the world. With their significant influence, each Magi chooses a worthy candidate to become a king, then helps them conquer strange labyrinths called "Dungeons" and acquire the power of mythical djinns within. Above all else, the Magi supervises their elected representative as they build a country that might one day bring the world to its knees.

Aladdin is a young Magi wandering the world in search of his true self. However, his journey is not a lonely one, as he is accompanied by his friend and mentor Ugo—a djinn he summons using his flute. In his travels, Aladdin also befriends Alibaba Saluja and guides him to a nearby Dungeon. With this newfound friendship, they begin an epic adventure across the world, witnessing various irregularities that seem more frequent than ever.

[Written by MAL Rewrite]'),
(2045576, 'Mushoku Tensei: Isekai Ittara Honki Dasu Part 2', '無職転生 ～異世界行ったら本気だす～ 第2クール', 2, 3, '2021-10-04', 8.61, 159.0, 'After the mysterious mana calamity, Rudeus Greyrat and his fierce student Eris Boreas Greyrat are teleported to the Demon Continent. There, they team up with their newfound companion Ruijerd Supardia—the former leader of the Superd''s Warrior group—to form "Dead End," a successful adventurer party. Making a name for themselves, the trio journeys across the continent to make their way back home to Fittoa.

Following the advice he received from the faceless god Hitogami, Rudeus saves Kishirika Kishirisu, the Great Emperor of the Demon World, who rewards him by granting him a strange power. Now, as Rudeus masters the powerful ability that offers a number of new opportunities, it might prove to be more than what he bargained for when unexpected dangers threaten to hinder their travels.

[Written by MAL Rewrite]'),
(2036098, 'Kimi no Suizou wo Tabetai', '君の膵臓をたべたい', 2, 3, '2018-09-01', 8.56, 160.0, 'The aloof protagonist: a bookworm who is deeply detached from the world he resides in. He has no interest in others and is firmly convinced that nobody has any interest in him either. His story begins when he stumbles across a handwritten book, titled Living with Dying. He soon identifies it as a secret diary belonging to his popular, bubbly classmate Sakura Yamauchi. She then confides in him about the pancreatic disease she is suffering from and that her time left is finite. Only her family knows about her terminal illness; not even her best friends are aware. Despite this revelation, he shows zero sympathy for her plight, but caught in the waves of Sakura''s persistent buoyancy, he eventually concedes to accompanying her for her remaining days.

As the pair of polar opposites interact, their connection strengthens, interweaving through their choices made with each passing day. Her apparent nonchalance and unpredictability disrupts the protagonist''s impassive flow of life, gradually opening his heart as he discovers and embraces the true meaning of living.

[Written by MAL Rewrite]');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2015583, 'Date A Live', 'デート・ア・ライブ', 2, 3, '2013-04-06', 7.14, 161.0, 'Thirty years ago, the Eurasian continent was devastated by a supermassive "spatial quake"—a phenomenon involving space vibrations of unknown origin—resulting in the deaths of over 150 million people. Since then, these quakes have been plaguing the world intermittently, albeit on a lighter scale.

Shidou Itsuka is a seemingly average high school student who lives with his younger sister, Kotori. When an imminent spatial quake threatens the safety of Tengu City, he rushes to save her, only to be caught in the resulting eruption. He discovers a mysterious girl at its source, who is revealed to be a "Spirit," an otherworldly entity whose appearance triggers a spatial quake. Soon after, he becomes embroiled in a skirmish between the girl and the Anti-Spirit Team, a ruthless strike force with the goal of annihilating Spirits.

However, there is a third party that  believes in saving the spirits: "Ratatoskr," which surprisingly is commanded by Shidou''s little sister!  Kotori forcibly recruits Shidou after the clash, presenting to him an alternative method of dealing with the danger posed by the Spirits—make them fall in love with him. Now, the fate of the world rests on his dating prowess, as he seeks out Spirits in order to charm them.

[Written by MAL Rewrite]'),
(2051019, 'Kimetsu no Yaiba: Katanakaji no Sato-hen', '鬼滅の刃 刀鍛冶の里編', 2, 3, '2023-04-09', 8.15, 162.0, 'For centuries, the Demon Slayer Corps has sacredly kept the location of Swordsmith Village a secret. As the village of the greatest forgers, it provides Demon Slayers with the finest weapons, which allow them to fight night-crawling fiends and ensure the safety of humans. After his sword was chipped and deemed useless, Tanjirou Kamado, along with his precious little sister Nezuko, is escorted to the village to receive a new one.

Meanwhile, the death of an Upper Rank Demon disturbs the idle order in the demon world. As Tanjirou becomes acquainted with Mist Hashira Muichirou Tokitou and Love Hashira Mitsuri Kanroji, ferocious powers creep from the shadows and threaten to shatter the Demon Slayers'' greatest line of defense.

[Written by MAL Rewrite]'),
(2039551, 'Tensei shitara Slime Datta Ken 2nd Season', '転生したらスライムだった件', 2, 3, '2021-01-12', 8.34, 163.0, 'Taking a break from his time as a teacher, the powerful slime Rimuru Tempest returns to his kingdom, eponymously named Tempest, just in time to begin negotiations with a nearby nation—the Kingdom of Eurazania. While the negotiations are anything but peaceful, they do end successfully, allowing Rimuru to return and finish teaching. When trying to again return to Tempest, this time permanently, Rimuru is stopped by a mysterious figure who is somehow able to constrain the many magical abilities he has at his disposal. 

In Tempest, the situation is even worse. A group of unknown humans has invaded the land and are assaulting its citizens, both influential and innocent. They are not just trying to bring harm either—they have the intent to kill. Can Rimuru overcome his powerful and dangerous foe and return to Tempest before it is too late?  

[Written by MAL Rewrite]'),
(2043608, 'Kaguya-sama wa Kokurasetai: Ultra Romantic', 'かぐや様は告らせたい-ウルトラロマンティック-', 2, 3, '2022-04-09', 8.95, 164.0, 'The elite members of Shuchiin Academy''s student council continue their competitive day-to-day antics. Council president Miyuki Shirogane clashes daily against vice-president Kaguya Shinomiya, each fighting tooth and nail to trick the other into confessing their romantic love. Kaguya struggles within the strict confines of her wealthy, uptight family, rebelling against her cold default demeanor as she warms to Shirogane and the rest of her friends.

Meanwhile, council treasurer Yuu Ishigami suffers under the weight of his hopeless crush on Tsubame Koyasu, a popular upperclassman who helps to instill a new confidence in him. Miko Iino, the newest student council member, grows closer to the rule-breaking Ishigami while striving to overcome her own authoritarian moral code.

As love further blooms at Shuchiin Academy, the student council officers drag their outsider friends into increasingly comedic conflicts.

[Written by MAL Rewrite]'),
(2000889, 'Black Lagoon', 'BLACK LAGOON', 2, 3, '2006-04-09', 8.04, 165.0, 'Salaryman Rokurou Okajima spends his days trying to climb his company''s corporate ladder, until one day when a business negotiation in Thailand goes awry. During the botched deal, he falls hostage to the Lagoon Company—a band of ruthless pirate mercenaries. Left to the whims of his captors after his managers refuse to pay his ransom, Rokurou does the unthinkable: instead of begging for his life, he joins the very crew who kidnapped him.

Now a member of the group, Rokurou must adjust to his new residence in the dissolute hellscape known as Roanapur, a city where corruption and crime run rampant, and even the smallest slipup could cost him his life. If not for one of the many crime syndicates on the island, Rokurou also constantly finds himself at odds with his brash, gunslinging colleague, Revy. 

As Rokurou struggles to abandon his past—and with more than just the profits from the Lagoon Company''s illegal trading on the line—he must quickly find the resolve to make tough decisions in high-stress situations while keeping his humanity intact.

[Written by MAL Rewrite]'),
(2035968, 'Wotaku ni Koi wa Muzukashii', 'ヲタクに恋は難しい', 2, 3, '2018-04-13', 7.92, 166.0, 'Having slept through all four of her alarms, the energetic Narumi Momose finds herself running late for her first day of work at a new office. As she races to catch her train, she makes a promise to herself that none of her coworkers will find out about her dark secret: that she is an otaku and a fujoshi. Her plan goes instantly awry, though, when she runs into Hirotaka Nifuji, an old friend from middle school. Although she tries to keep her secret by inviting him out for drinks after work, her cover is blown when he casually asks her whether or not she will be attending the upcoming Summer Comiket. Luckily for her, the only witnesses—Hanako Koyanagi and Tarou Kabakura—are otaku as well.
            
Later that night, the pair go out for drinks so that they can catch up after all the years apart. After Narumi complains about her previous boyfriend breaking up with her because he refused to date a fujoshi, Hirotaka suggests that she try dating a fellow otaku, specifically himself. He makes a solemn promise to always be there for her, to support her, and to help her farm for rare drops in Monster Hunter. Blown away by the proposal, Narumi agrees immediately. Thus the two otaku start dating, and their adorably awkward romance begins.

[Written by MAL Rewrite]'),
(2030240, 'Prison School', '監獄学園〈プリズンスクール〉', 2, 3, '2015-07-11', 7.59, 167.0, 'Located on the outskirts of Tokyo, Hachimitsu Private Academy is a prestigious all-girls boarding school, famous for its high-quality education and disciplined students. However, this is all about to change due to the revision of the school''s most iconic policy, as boys are now able to enroll as well.
 
At the start of the first semester under this new decree, a mere five boys have been accepted, effectively splitting the student body into a ratio of two hundred girls to one boy. Kiyoshi, Gakuto, Shingo, Andre, and Jo are quickly cast away without having a chance to make any kind of a first impression. Unable to communicate with their fellow female students, the eager boys set their sights on a far more dangerous task: peeping into the girls'' bath!
 
It is only after their plan is thoroughly decimated by the infamous Underground Student Council that the motley crew find their freedom abruptly taken from them, as they are thrown into the school''s prison with the sentence of an entire month as punishment. Thus begins the tale of the boys'' harsh lives in Prison School, a righteous struggle that will ultimately test the bonds of friendship and perverted brotherhood.

[Written by MAL Rewrite]'),
(2040839, 'Kanojo, Okarishimasu', '彼女、お借りします', 2, 3, '2020-07-11', 6.83, 168.0, 'Kazuya Kinoshita is a 20-year-old college student who has a wonderful girlfriend: the bright and sunny Mami Nanami. But suddenly, he does not. Without warning, Mami breaks up with him, leaving him utterly heartbroken and lonely. Seeking to soothe the pain, he hires a rental girlfriend through an online app. His partner is Chizuru Mizuhara, who through her unparalleled beauty and cute demeanor, manages to gain Kazuya''s affection.

But after reading similar experiences other customers had had with Chizuru, Kazuya believes her warm smile and caring personality were all just an act to toy with his heart, and he rates her poorly. Aggravated, Chizuru lambastes him for his shameless hypocrisy, revealing her true pert and hot-tempered self. This one-sided exchange is cut short, however, when Kazuya finds out that his grandmother has collapsed.

They dash toward the hospital and find Kazuya''s grandmother already in good condition. Baffled by Chizuru''s presence, she asks who this girl might be. On impulse, Kazuya promptly declares that they are lovers, forcing Chizuru to play the part. But with Kazuya still hung up on his previous relationship with Mami, how long can this difficult client and reluctant rental girlfriend keep up their act?

[Written by MAL Rewrite]'),
(2022043, 'Fairy Tail (2014)', 'FAIRY TAIL（フェアリーテイル）', 2, 3, '2014-04-05', 7.66, 169.0, 'The Grand Magic Games reaches its climax following Natsu Dragneel and Gajeel Redfox''s stunning victory over Sting Eucliffe and Rogue Cheney of the Sabertooth guild. This success pushes the Fairy Tail guild closer to being crowned the overall champions, but obtaining victory is not the only challenge they face. A mystery still surrounds a hooded stranger and the ominous Eclipse Gate, leaving more questions than answers.

More crazy adventures are on the horizon for Fairy Tail as their destructive antics and joyful rowdiness continue unabated. Their greatest trial is quickly approaching, but united as a family, the guild will always be ready to face any threat that comes their way.

[Written by MAL Rewrite]'),
(2006045, 'Kimi ni Todoke', '君に届け', 2, 3, '2009-10-07', 8.01, 170.0, 'Known for her semblance to the Sadako character of The Ring series, Sawako Kuronuma is given the nickname "Sadako" and misunderstood to be frightening and malicious like her fictional counterpart, despite having a timid and sweet nature. Longing to make friends and live a normal life, Sawako is naturally drawn to the cheerful and friendly Shouta Kazehaya, the most popular boy in her class. From their first meeting, Sawako has admired Kazehaya''s ability to be the center of attention and aspires to be like him.

When Kazehaya organizes a test of courage for the entire class and encourages her to attend, Sawako sees this as an opportunity to get along with her classmates, starting with Ayane Yano and Chizuru Yoshida. Through each new encounter and emotion she experiences, Sawako believes that meeting Kazehaya has changed her for the better. Little does Sawako know, her presence has also changed Kazehaya.

[Written by MAL Rewrite]'),
(2042203, 'Re:Zero kara Hajimeru Isekai Seikatsu 2nd Season Part 2', 'Re：ゼロから始める異世界生活 2 part 2', 2, 3, '2021-01-06', 8.42, 171.0, 'After a stern yet compelling speech by Otto Suwen, Subaru Natsuki solemnly swears that he will successfully make it through this timeline and save everyone he can along the way. The first step toward achieving this goal is to help Emilia work through her past; however, that is easier said than done. Feeling as if she has been lied to by everyone around her, it will be difficult for Emilia to trust anyone, even Subaru, her self-proclaimed knight.

Re:Zero kara Hajimeru Isekai Seikatsu 2nd Season Part 2 presents the culmination of Subaru''s experiences with the Sanctuary and its people, along with his unwillingness to give up hope on saving them.

[Written by MAL Rewrite]'),
(2038101, '5-toubun no Hanayome', '五等分の花嫁', 2, 3, '2019-01-11', 7.62, 172.0, 'Fuutarou Uesugi is an ace high school student, but leads an otherwise tough life. His standoffish personality and reclusive nature have left him friendless, and his father is debt-ridden, forcing his family to scrape by.

One day during his lunch break, Uesugi argues with a female transfer student who has claimed "his seat," leading both of them to dislike each other. That same day, he is presented with a golden opportunity to clear his family''s debt: a private tutoring gig for a wealthy family''s daughter, with a wage of five times the market price. He accepts the proposal, but is horrified to discover that the client, Itsuki Nakano, is the girl he confronted earlier! 

After unsuccessfully trying to get back on Itsuki''s good side, Uesugi finds out that his problems don''t end there: Itsuki is actually a quintuplet, so in addition to her, he must also tutor her sisters—Miku, Yotsuba, Nino, and Ichika—who, despite the very real threat of flunking, want nothing to do with a tutor. However, his family''s livelihood is on the line so Uesugi pushes on, adamant in his resolve to rid the sisters of their detest for studying and successfully lead them to graduation.

[Written by MAL Rewrite]'),
(2040221, 'Kami no Tou', '神之塔 -Tower of God-', 2, 3, '2020-04-02', 7.55, 173.0, 'There is a tower that summons chosen people called "Regulars" with the promise of granting their deepest desires. Whether it be wealth, fame, authority, or something that surpasses them all—everything awaits those who reach the top.

Twenty-Fifth Bam is a boy who had only known a dark cave, a dirty cloth, and an unreachable light his entire life. So when a girl named Rachel came to him through the light, his entire world changed. Becoming close friends with Rachel, he learned various things about the outside world from her. But when Rachel says she must leave him to climb the Tower, his world shatters around him. Vowing to follow after her no matter what it takes, he sets his sight on the tower, and a miracle occurs.

Thus begins the journey of Bam, a young boy who was not chosen by the Tower but opened its gates by himself. They call his kind "Irregulars"—beings that have shaken the very foundation of the Tower each time they set foot inside it.

[Written by MAL Rewrite]'),
(2042310, 'Cyberpunk: Edgerunners', 'サイバーパンク エッジランナーズ', 2, 3, '2022-09-13', 8.62, 174.0, 'Dreams are doomed to die in Night City, a futuristic Californian metropolis. As a teenager living in the city''s slums, David Martinez is trying to fulfill his mother''s lifelong wish for him to reach the top of Arasaka, the world''s leading security corporation. To this end, he attends the prestigious Arasaka Academy while his mother works tirelessly to keep their family afloat.

When an incident with a street gang leaves David''s life in tatters, he stumbles upon Sandevistan cyberware—a prosthetic that grants its wearer superhuman speed. Fueled by rage, David implants the device in his back, using it to exact revenge on one of his tormentors. This gets him expelled from the academy, shattering his hopes of ever making his mother proud.

After witnessing David''s newfound abilities, the beautiful data thief Lucyna "Lucy" Kushinada offers to team up with him, handing him a ticket to salvation. However, associating with Lucy introduces David to the world of Edgerunners—cyborg criminals who will break any law for money. Edgerunners often lose their lives, if the cyberware does not break their minds first; but in his fight for survival inside a corrupt system, David is ready to risk it all.

[Written by MAL Rewrite]'),
(2038883, 'Haikyuu!! To the Top', 'ハイキュー!! TO THE TOP', 2, 3, '2020-01-11', 8.37, 175.0, 'After their triumphant victory over Shiratorizawa Academy, the Karasuno High School volleyball team has earned their long-awaited ticket to nationals. As preparations begin, genius setter Tobio Kageyama is invited to the All-Japan Youth Training Camp to play alongside fellow nationally recognized players. Meanwhile, Kei Tsukishima is invited to a special rookie training camp for first-years within the Miyagi Prefecture. Not receiving any invitations himself, the enthusiastic Shouyou Hinata feels left behind.

However, Hinata does not back down. Transforming his frustration into self-motivation, he boldly decides to sneak himself into the same rookie training camp as Tsukishima. Even though Hinata only lands himself a job as the ball boy, he comes to see this as a golden opportunity. He begins to not only reflect on his skills as a volleyball player but also analyze the plethora of information available on the court and how he can apply it.

As the much-anticipated national tournament approaches, the members of Karasuno''s volleyball team attempt to overcome their weak points and refine their skills, all while aiming for the top!

[Written by MAL Rewrite]'),
(2052034, '[Oshi no Ko]', '【推しの子】', 2, 3, '2023-04-12', 8.53, 176.0, 'In the entertainment world, celebrities often show exaggerated versions of themselves to the public, concealing their true thoughts and struggles beneath elaborate lies. Fans buy into these fabrications, showering their idols with undying love and support, until something breaks the illusion. Sixteen-year-old rising star Ai Hoshino of pop idol group B Komachi has the world captivated; however, when she announces a hiatus due to health concerns, the news causes many to become worried.

As a huge fan of Ai, gynecologist Gorou Amemiya cheers her on from his countryside medical practice, wishing he could meet her in person one day. His wish comes true when Ai shows up at his hospital—not sick, but pregnant with twins! While the doctor promises Ai to safely deliver her children, he wonders if this encounter with the idol will forever change the nature of his relationship with her.

[Written by MAL Rewrite]'),
(2032615, 'Youjo Senki', '幼女戦記', 2, 3, '2017-01-06', 7.96, 177.0, 'Tanya Degurechaff is a young soldier infamous for predatorial-like ruthlessness and an uncanny, tactical aptitude, earning her the nickname of the "Devil of the Rhine." Underneath her innocuous appearance, however, lies the soul of a man who challenged Being X, the self-proclaimed God, to a battle of wits—which resulted in him being reincarnated as a little girl into a world of magical warfare. Hellbent on defiance, Tanya resolves to ascend the ranks of her country''s military as it slowly plunges into world war, with only Being X proving to be the strongest obstacle in recreating the peaceful life she once knew. But her perceptive actions and combat initiative have an unintended side effect: propelling the mighty Empire into becoming one of the most powerful nations in mankind''s history.

[Written by MAL Rewrite]'),
(2000032, 'Shinseiki Evangelion Movie: Air/Magokoro wo, Kimi ni', '新世紀エヴァンゲリオン劇場版 Air / まごころを, 君に', 2, 3, '1997-07-19', 8.57, 178.0, 'Shinji Ikari is left emotionally comatose after the death of a dear friend. With his son mentally unable to pilot the humanoid robot Evangelion Unit-01, Gendou Ikari''s NERV races against the shadow organization SEELE to see who can enact their ultimate plan first. SEELE desires to create a godlike being by fusing their own souls into an Evangelion unit, while Gendou wishes to revert all of humanity into one primordial being so that he can be reunited with Yui, his deceased wife.

SEELE unleashes its military forces in a lethal invasion of NERV headquarters. As SEELE''s forces cut down NERV''s scientists and security personnel, Asuka Langley Souryuu pilots Evangelion Unit-02 in a desperate last stand against SEELE''s heaviest weaponry.

The battle rages on, and a depressed Shinji hides deep within NERV''s headquarters. With the fate of the world resting in Shinji''s hands, Captain Misato Katsuragi hunts for the teenage boy as society crumbles around them.

[Written by MAL Rewrite]'),
(2035788, 'Shokugeki no Souma: San no Sara', '食戟のソーマ 餐ノ皿', 2, 3, '2017-10-04', 7.97, 179.0, 'The Moon Festival is Tootsuki Academy''s annual gourmet gala, where students compete against each other to earn the most profit through selling their cuisine of choice. But for Souma Yukihira, it is also his first opportunity to challenge the Elite Ten, the supreme council that rules over the academy.  

However, this is only the beginning of Souma''s war against the Elite Ten; a nefarious plot is underway that will provide Souma with the challenge he desires but will also shake the very foundations of Tootsuki Academy itself.

[Written by MAL Rewrite]'),
(2030296, 'Rakudai Kishi no Cavalry', '落第騎士の英雄譚《キャバルリィ》', 2, 3, '2015-10-03', 7.41, 180.0, 'There exist few humans in this world with the ability to manipulate their souls to form powerful weapons. Dubbed "Blazers," these people study and train at the prestigious Hagun Academy to become Mage-Knights; among the students is so-called failure Ikki Kurogane, the sole F-rated Blazer. However, when the worst student in the academy sees Stella Vermillion, an A-ranked Blazer who also happens to be a princess, naked, she challenges him to a duel with dire stakes—the loser becomes the slave of the winner. There''s no possible way that Stella can lose, right?

As he tries to prove his strength to a world that believes him to be the weakest, Ikki gains new friends, wisdom, and experience.

[Written by MAL Rewrite]'),
(2027775, 'Plastic Memories', 'プラスティック・メモリーズ', 2, 3, '2015-04-05', 7.92, 181.0, 'Eighteen-year-old Tsukasa Mizugaki has failed his college entrance exams, but after pulling some strings, he manages to land a job at the Sion Artificial Intelligence Corporation. SAI Corp is responsible for the creation of "Giftias"—highly advanced androids which are almost indiscernible from normal humans. However, unlike humans, Giftias have a maximum lifespan of 81,920 hours, or around nine years and four months. Terminal Service One, the station Tsukasa was assigned to, is responsible for collecting Giftias that have met their expiration date, before they lose their memories and become hostile.

Promptly after joining Terminal Service One, Tsukasa is partnered with a beautiful Giftia named Isla. She is a Terminal Service veteran and considered the best in Giftia retrievals, contrary to her petite figure and placid nature. Time is fleeting though, and Tsukasa must come to terms with his feelings for Isla before her time is up. No matter how much someone desires it, nothing lasts forever.

[Written by MAL Rewrite]'),
(2000777, 'Hellsing Ultimate', 'HELLSING OVA', 2, 3, '2006-02-10', 8.34, 182.0, 'There exist creatures of darkness and evil that plague the night, devouring any human unfortunate enough to be caught in their grasp. On the other side is Hellsing, an organization dedicated to destroying these supernatural forces that threaten the very existence of humanity. At its head is Integra Fairbrook Wingates Hellsing, who commands a powerful military and spends her life fighting the undead.

Integra''s vast army, however, pales in comparison with her ultimate weapon: the vampire Alucard, who works against his own kind as an exterminator for Hellsing. With his new vampire servant, Seras Victoria, at his side, Alucard must battle not only monsters, but all those who stand to oppose Hellsing, be they in the guise of good or evil.

In a battle for mankind''s survival, Hellsing Ultimate proves that appearances are not all they may seem, and sometimes the greatest weapon can come in the form of one''s worst nightmare.

[Written by MAL Rewrite]'),
(2035062, 'Mahoutsukai no Yome', '魔法使いの嫁', 2, 3, '2017-10-08', 8.05, 183.0, 'Chise Hatori, a 15-year-old Japanese girl, was sold for five million pounds at an auction to a tall masked gentleman. Abandoned at a young age and ridiculed by her peers for her unconventional behavior, she was ready to give herself to any buyer if it meant having a place to go home to. In chains and on her way to an unknown fate, she hears whispers from robed men along her path, gossiping and complaining that such a buyer got his hands on a rare Sleigh Beggy.

Ignoring the murmurs, the mysterious man leads the girl to a study, where he reveals himself to be Elias Ainsworth—a magus. After a brief confrontation and a bit of teleportation magic, the two open their eyes to Elias'' picturesque cottage in rural England. Greeted by fairies and surrounded by weird and wonderful beings upon her arrival, these events mark the beginning of Chise''s story as the apprentice and supposed bride of the ancient magus.

[Written by MAL Rewrite]'),
(2001689, 'Byousoku 5 Centimeter', '秒速５センチメートル', 2, 3, '2007-03-03', 7.55, 184.0, 'What happens when two people love each other but just aren''t meant to be together? Takaki Toono and Akari Shinohara are childhood friends, but circumstances beyond their control tear them apart. They promise to stay in contact, and although the progression of time widens the distance between them, the chain of memories remains ever-present.

Byousoku 5 Centimeter is a romantic drama that focuses on the mundane and harsh reality of long-distance relationships. Stuck in the past and unable to make any new memories, Takaki and Akari cling to the hope of seeing each other again. They live their everyday lives half-heartedly, both hurting themselves and the people around them.

[Written by MAL Rewrite]'),
(2021995, 'Ao Haru Ride', 'アオハライド', 2, 3, '2014-07-08', 7.63, 185.0, 'While most young girls make an effort to show off their feminine charms, Futaba Yoshioka deliberately behaves like she wants to repel anyone who might be attracted to her. Ostracized by her female classmates in middle school for being a little too popular with the boys, she desperately strives to avoid a similar situation in high school by being unnecessarily noisy and graceless.

Nevertheless, scattered among Futaba''s unpleasant memories are the treasured moments with the boy she had a crush on, Kou Tanaka. Unfortunately, that spell abruptly ended on a sour note when he suddenly stopped attending school and never came back. When Futaba finds out that Kou has returned—with a different last name this time—she can already feel the butterflies in her stomach. However, Kou Mabuchi is not the warm boy that she remembers from her days in middle school; he is now taller, more charismatic and withdrawn—making him far less approachable.

Futaba believes that if she returns to her former self, Kou will begin to take notice of her again. But is she prepared to sacrifice her bubble of normalcy and risk losing her friends in the process?

[Written by MAL Rewrite]'),
(2048926, 'Komi-san wa, Comyushou desu.', '古見さんは、コミュ症です。', 2, 3, '2021-10-07', 7.78, 186.0, 'Hitohito Tadano is an ordinary boy who heads into his first day of high school with a clear plan: to avoid trouble and do his best to blend in with others. Unfortunately, he fails right away when he takes the seat beside the school''s  madonna—Shouko Komi. His peers now recognize him as someone to eliminate for a chance to sit next to the most beautiful girl in class.

Gorgeous and graceful with long, dark hair, Komi is universally adored and immensely popular despite her mysterious persona. However, unbeknownst to everyone, she has crippling anxiety and a communication disorder which prevents her from wholeheartedly socializing with her classmates.

When left alone in the classroom, a chain of events forces Komi to interact with Tadano through writing on the blackboard, as if in a one-way conversation. Being the first person to realize she cannot communicate properly, Tadano picks up the chalk and begins to write as well. He eventually discovers that Komi''s goal is to make one hundred friends during her time in high school. To this end, he decides to lend her a helping hand, thus also becoming her first-ever friend.

[Written by MAL Rewrite]'),
(2037675, 'Overlord III', 'オーバーロードⅢ', 2, 3, '2018-07-10', 7.91, 187.0, 'Following the horrific assault on the Re-Estize capital city, the Guardians of the Great Tomb of Nazarick return home to their master Ainz Ooal Gown. After months of laying the groundwork, they are finally ready to set their plans of world domination into action.

As Ainz''s war machine gathers strength, the rest of the world keeps moving. The remote Carne Village, which Ainz once saved from certain doom, continues to prosper despite the many threats on its doorstep. And in the northeastern Baharuth Empire, a certain Bloody Emperor sets his sights on the rising power of Nazarick.

Blood is shed, heroes fall, and nations rise. Can anyone, or anything, challenge the supreme power of Ainz Ooal Gown?

[Written by MAL Rewrite]'),
(2016592, 'Danganronpa: Kibou no Gakuen to Zetsubou no Koukousei The Animation', 'ダンガンロンパ 希望の学園と絶望の高校生 THE ANIMATION', 2, 3, '2013-07-05', 7.19, 188.0, 'Makoto Naegi, a teenager with no remarkable talent, is surprised to learn that he has been accepted into Hope''s Peak Private Academy: an elite school that gathers the best students from various fields. Despite believing his admission was just a fluke, Naegi is delighted to attend an institution known for ensuring success to those who graduate. Determined, he enters the front doors of the prestigious academy.

However, after losing consciousness inside, Naegi wakes up in a seemingly abandoned classroom. Failing to comprehend how he got there, Naegi begins to explore, and to his surprise, finds his classmates assembled in the gym. While everyone is trying to figure out what happened, they are confronted by the school principal—Monokuma, a robotic teddy bear. The mysterious toy explains that the freshmen are trapped inside the school with only one means of escape—kill a classmate without being discovered.

Tension fills the air as Naegi and his classmates realize that they are faced with two choices: participate in Monokuma''s killing game, or reside together in the school for the rest of their lives.

[Written by MAL Rewrite]'),
(2002025, 'Darker than Black: Kuro no Keiyakusha', 'Darker than BLACK -黒の契約者-', 2, 3, '2007-04-06', 8.04, 189.0, 'It has been 10 years since Heaven''s Gate appeared in South America and Hell''s Gate appeared in Japan, veiling the once familiar night sky with an oppressive skyscape. Their purposes unknown, these Gates are spaces in which the very laws of physics are ignored. With the appearance of the Gates emerged Contractors, who, in exchange for their humanity, are granted supernatural abilities.

In the Japanese city surrounding Hell''s Gate, Section 4 Chief Misaki Kirihara finds herself at odds with an infamous Contractor codenamed Hei. Called "Black Reaper" in the underground world, Hei, like his associates, undertakes missions for the mysterious and ruthless Syndicate while slowly peeling back the dark layers covering a nefarious plot that threatens the very existence of Contractors.

From the mind of Tensai Okamura comes a sci-fi thriller taking the form of a subtle exposé on a war in which political positions and justice have no sway—a war waged exclusively in the shadows.

[Written by MAL Rewrite]'),
(2000356, 'Fate/stay night', 'Fate/stay night', 2, 3, '2006-01-07', 7.27, 190.0, 'After a mysterious inferno kills his family, Shirou is saved and adopted by Kiritsugu Emiya, who teaches him the ways of magic and justice.

One night, years after Kiritsugu''s death, Shirou is cleaning at school, when he finds himself caught in the middle of a deadly encounter between two superhumans known as Servants. During his attempt to escape, the boy is caught by one of the Servants and receives a life-threatening injury. Miraculously, he survives, but the same Servant returns to finish what he started. In desperation, Shirou summons a Servant of his own, a knight named Saber. The two must now participate in the Fifth Holy Grail War, a battle royale of seven Servants and the mages who summoned them, with the grand prize being none other than the omnipotent Holy Grail itself.

Fate/stay night follows Shirou as he struggles to find the fine line between a hero and a killer, his ideals clashing with the harsh reality around him. Will the boy become a hero like his foster father, or die trying?

[Written by MAL Rewrite]'),
(2041353, 'The God of High School', 'THE GOD OF HIGH SCHOOL ゴッド・オブ・ハイスクール', 2, 3, '2020-07-06', 7.07, 191.0, 'The "God of High School" tournament has begun, seeking out the greatest fighter among Korean high school students! All martial arts styles, weapons, means, and methods of attaining victory are permitted. The prize? One wish for anything desired by the winner.

Taekwondo expert Jin Mo-Ri is invited to participate in the competition. There he befriends karate specialist Han Dae-Wi and swordswoman Yu Mi-Ra, who both have entered for their own personal reasons. Mo-Ri knows that no opponent will be the same and that the matches will be the most ruthless he has ever fought in his life. But instead of being worried, this prospect excites him beyond belief.

A secret lies beneath the facade of a transparent test of combat prowess the tournament claims to be—one that has Korean political candidate Park Mu-Jin watching every fight with expectant, hungry eyes. Mo-Ri, Dae-Wi, and Mi-Ra are about to discover what it really means to become the God of High School.

[Written by MAL Rewrite]'),
(2039617, 'Yakusoku no Neverland 2nd Season', '約束のネバーランド', 2, 3, '2021-01-08', 5.24, 192.0, 'Emma, Ray, and the rest of the older children have escaped the confines of the Grace Field House. However, with relentless demons set on capturing them, their arduous battle for freedom has only just begun.

Despite venturing into the treacherous wilderness, the children remain optimistic due to their possession of books written by William Minerva. Coded within his books are messages detailing the world outside the farm—information that can help them survive with the limited resources they have. But when their pursuers draw near, the children soon encounter their most dreadful situation yet. 

In Yakusoku no Neverland 2nd Season, the children struggle to survive in the strange ruthless world, striving to find a sanctuary they can truly call home.

[Written by MAL Rewrite]'),
(2041025, 'Fumetsu no Anata e', '不滅のあなたへ', 2, 3, '2021-04-12', 8.35, 193.0, 'An Orb, known only as It, is cast to Earth to be observed from afar. Capable of changing forms from beings whose reflections It captures, It first becomes a rock and then, due to the rising temperature, moss.

It does not move until one snowy day, a wolf at death''s door barely crosses by. When It takes the animal''s form, It attains awareness of its consciousness and starts to wander with an unclear destination in mind. Soon, It comes across the wolf''s master—a young boy waiting for his tribe to return from a paradise abundant with fish and fruit in the south. Although the boy is lonely, he still hopes those whom he holds dear in his memories have not forgotten him and that he will reunite with them one day.

The boy wants to explore new surroundings and decides to abandon his home with It to find the paradise using the traces his tribe left behind. However, with a heavily injured body and no sight of his elder comrades, what will become of the boy?

Fumetsu no Anata e illustrates the story of an immortal being experiencing humanity, meeting all types of people in many places throughout time.

[Written by MAL Rewrite]'),
(2023289, 'Gekkan Shoujo Nozaki-kun', '月刊少女野崎くん', 2, 3, '2014-07-07', 7.81, 194.0, 'Chiyo Sakura is a cheerful high school girl who has fallen head over heels for the oblivious Umetarou Nozaki. Much to Chiyo''s confusion, when she confesses to her beloved Nozaki, he hands her an unfamiliar autograph. As it turns out, the stoic teenage boy is actually a respected shoujo manga artist, publishing under the pen name Sakiko Yumeno! A series of misunderstandings leads to Chiyo becoming one of Nozaki''s manga assistants.

Throughout the hilarious events that ensue, she befriends many of her quirky schoolmates, including her seemingly shameless fellow assistant, Mikoto Mikoshiba, and the "Prince of the School," Yuu Kashima. Gekkan Shoujo Nozaki-kun follows Chiyo as she strives to help Nozaki with his manga and hopes that he will eventually notice her feelings.

[Written by MAL Rewrite]'),
(2037799, 'Tokyo Ghoul:re 2nd Season', '東京喰種トーキョーグール：re 第2期', 2, 3, '2018-10-09', 6.47, 195.0, 'After the conclusion of the Tsukiyama Family Extermination Operation, the members of the Commission of Counter Ghouls (CCG) have grown exponentially in power and continue to pursue their goal of exterminating every ghoul in Japan. Having resigned from Quinx Squad, the now seemingly emotionless Haise Sasaki begins taking on more and more tasks from the CCG with no regard to the difficulty. Despite his vacant expressions, Ken Kaneki''s memories are resurfacing in Haise, leaving him in a state of internal conflict. Meanwhile, his new coldhearted behavior is affecting the people around him. Quinx Squad are left in shambles, having to cope with the death of one of their members without the support of their former mentor.

Amidst this turmoil, both Quinx Squad and Haise must continue to fulfill their duties to the CCG, whether willingly or not. However, the presence of a mysterious group behind the CCG has been made known to Haise, and certain whispers of corruption have not gone unheard by the Quinx Squad as well.

[Written by MAL Rewrite]'),
(2010165, 'Nichijou', '日常', 2, 3, '2011-04-03', 8.47, 196.0, 'Nichijou primarily focuses on the daily antics of a trio of childhood friends—high school girls Mio Naganohara, Yuuko Aioi and Mai Minakami—whose stories soon intertwine with the young genius Hakase Shinonome, her robot caretaker Nano, and their talking cat Sakamoto. With every passing day, the lives of these six, as well as of the many people around them, experience both the calms of normal life and the insanity of the absurd. Walking to school, being bitten by a talking crow, spending time with friends, and watching the principal suplex a deer: they are all in a day''s work in the extraordinary everyday lives of those in Nichijou. 

[Written by MAL Rewrite]'),
(2000849, 'Suzumiya Haruhi no Yuuutsu', '涼宮ハルヒの憂鬱', 2, 3, '2006-04-03', 7.82, 197.0, 'If a survey were conducted to see if people believed in aliens, time travelers, or maybe espers, most would say they do not; average high school student Kyon considers himself among the non-believers. However, on his first day of school, he meets a girl who soon turns his world upside down.

During class introductions, the beautiful Haruhi Suzumiya boldly announces her boredom with "normal" people and her intention of meeting supernatural beings. Dumbfounded, Kyon learns of her frustration with the lack of paranormal-focused clubs at their school and unwittingly inspires her to start her own club. She creates the Spreading Fun all Over the World with Haruhi Suzumiya Brigade, otherwise known as the SOS Brigade.

Following the SOS Brigade''s founding, Haruhi manages to recruit Kyon and three other members: quiet bookworm Yuki Nagato, shy upperclassman Mikuru Asahina, and perpetually positive Itsuki Koizumi. Despite their normal appearance, the new members of the SOS Brigade each carry their own secrets related to Haruhi. Caught up in the mystery surrounding the eccentric club leader, Kyon is whisked away on a series of misadventures by Haruhi and the SOS Brigade, each one bringing him closer to the truth about who and what she is.

[Written by MAL Rewrite]'),
(2049926, 'Kimetsu no Yaiba: Mugen Ressha-hen', '鬼滅の刃 無限列車編', 2, 3, '2021-10-10', 8.34, 198.0, 'A mysterious string of disappearances on a certain train has caught the attention of the Demon Slayer Corps, and they have sent one of their best to exterminate what can only be a demon responsible. However, the plan to board the Mugen Train is delayed by a lesser demon who is terrorizing the mechanics and targeting a kind, elderly woman and her granddaughter. Kyoujurou Rengoku, the Flame Hashira, must eliminate the threat before boarding the train.

Sent to assist the Hashira, Tanjirou Kamado, Inosuke Hashira, and Zenitsu Agatsuma enter the train prepared to fight. But their monstrous target already has a devious plan in store for them and the two hundred passengers: by delving deep into their consciousness, the demon intends to obliterate everyone in a stunning display of the power held by the Twelve Kizuki. 

[Written by MAL Rewrite]'),
(2033487, 'Masamune-kun no Revenge', '政宗くんのリベンジ', 2, 3, '2017-01-05', 6.75, 199.0, 'When Masamune Makabe was a child, he was rejected by a rich, beautiful girl named Aki Adagaki, who gave him the nickname ''''Piggy'''' for being overweight. Devastated, Masamune put great effort into working out to improve his appearance. Now a handsome yet narcissistic high school student, Masamune is determined to exact revenge—he will have Aki fall madly in love with him and ultimately reject her the next time they meet.

To his surprise, Masamune discovers he has transferred into Aki''s school. Setting his plan into motion, Masamune first begins to form a relationship with the ''''Brutal Princess'''' but, despite his efforts, fails miserably at his initial attempts. Shockingly, when Masamune finally progresses towards his vengeance, he receives a mysterious letter addressing him by his old nickname. Unless Masamune discovers the sender''s identity, his plan is doomed before it even starts!

[Written by MAL Rewrite]'),
(2041457, '86', '86―エイティシックス―', 2, 3, '2021-04-11', 8.35, 200.0, 'According to the Republic of San Magnolia, their ongoing war against the Giadian Empire has no casualties—however, that is mere propaganda. While the silver-haired Alba of the Republic''s eighty-five sectors live safely behind protective walls, those of different appearances are interned in a secret eighty-sixth faction. Known within the military as the Eighty-Six, they are forced to fight against the Empire''s autonomous Legion under the command of the Republican "Handlers."

Vladilena Milizé is assigned to the Spearhead squadron to replace their previous Handler. Shunned by her peers for being a fellow Eighty-Six supporter, she continues to fight against their inhumane discrimination. Shinei Nouzen is the captain of the Spearhead squadron. Infamous for being the sole survivor of every squadron he''s been in, he insists on shouldering the names and wishes of his fallen comrades. When the fates of these young souls from two different worlds collide, will it ignite the spark that lights their path to salvation, or will they burn themselves in the flames of despair?

[Written by MAL Rewrite]');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2057334, 'Dandadan', 'ダンダダン', 2, 3, '2024-10-04', 8.41, 201.0, 'Reeling from her recent breakup, Momo Ayase, a popular high schooler, shows kindness to her socially awkward schoolmate, Ken Takakura, by standing up to his bullies. Takakura misunderstands her intentions, believing he has made a new friend who shares his obsession with aliens and UFOs. However, Momo''s own eccentric occult beliefs lie in the supernatural realm; she thinks aliens do not exist. A rivalry quickly brews as each becomes determined to prove the other wrong.

Despite their initial clash over their opposing beliefs, Momo and Takakura form an unexpected but intimate friendship, a bond forged in a series of supernatural battles and bizarre encounters with urban legends and paranormal entities. As both develop unique superhuman abilities, they learn to supplement each other''s weaknesses, leading them to wonder if their newfound partnership may be about more than just survival.

[Written by MAL Rewrite]'),
(2015451, 'High School DxD New', 'ハイスクールD×D NEW', 2, 3, '2013-07-07', 7.46, 202.0, 'The misadventures of Issei Hyoudou, high school pervert and aspiring Harem King, continue on in High School DxD New. As the members of the Occult Research Club carry out their regular activities, it becomes increasingly obvious that there is something wrong with their Knight, the usually composed and alert Yuuto Kiba. Soon, Issei learns of Kiba''s dark, bloody past and its connection to the mysterious Holy Swords. Once the subject of a cruel experiment, Kiba now seeks revenge on all those who wronged him.

With the return of an old enemy, as well as the appearance of two new, Holy Sword-wielding beauties, it isn''t long before Issei and his Devil comrades are plunged into a twisted plot once more.

[Written by MAL Rewrite]'),
(2020787, 'Black Bullet', 'ブラック・ブレット　BLACK BULLET　［黒の銃弾］', 2, 3, '2014-04-08', 7.07, 203.0, 'In the year 2021, a parasitic virus known as "Gastrea" infects humans and turns them into monsters. What is left of mankind now lives within the Monolith walls, walls that are made of Varanium, the only material that can hurt Gastrea.

To counter the threat that the Gastrea pose, "Cursed Children"—female children whose bodies contain trace amounts of the virus which grant them superhuman abilities—officially called Initiators by the Tendo Civil Security, are given partners called Promoters, people who work to guide and protect the young Initiators. These teams of two are sent out on missions to fight the monsters created by the Gastrea virus and keep them at bay. 

Black Bullet revolves around the team of Enju Aihara, an Initiator, and Satomi Rentaro, a Promoter, as they go on missions to fight the growing threat of Gastrea in their hometown of Tokyo.

[Written by MAL Rewrite]'),
(2036649, 'Banana Fish', 'BANANA FISH', 2, 3, '2018-07-06', 8.45, 204.0, 'Aslan Jade Callenreese, known as Ash Lynx, was a runaway picked off the streets of New York City and raised by the infamous godfather of the mafia, Dino Golzine. Now 17 years old and the boss of his own gang, Ash begins investigating the mysterious "Banana Fish"—the same two words his older brother, Griffin, has muttered since his return from the Iraq War. However, his inquiries are hindered when Dino sends his men after Ash at an underground bar he uses as a hideout.

At the bar, Skip, Ash''s friend, introduces him to Shunichi Ibe and his assistant, Eiji Okumura, who are Japanese photographers reporting on American street gangs. However, their conversation is interrupted when Shorter Wong, one of Ash''s allies, calls to warn him about Dino. Soon, Dino''s men storm the bar, and in the ensuing chaos kidnap Skip and Eiji. Now, Ash must find a way to rescue them and continue his investigation into Banana Fish, but will his history with the mafia prevent him from succeeding?

[Written by MAL Rewrite]'),
(2039195, 'Beastars', 'BEASTARS', 2, 3, '2019-10-10', 7.78, 206.0, 'In a civilized society of anthropomorphic animals, an uneasy tension exists between carnivores and herbivores. At Cherryton Academy, this mutual distrust peaks after a predation incident results in the death of Tem, an alpaca in the school''s drama club. Tem''s friend Legoshi, a grey wolf in the stage crew, has been an object of fear and suspicion for his whole life. In the immediate aftermath of the tragedy, he continues to lay low and hide his menacing traits, much to the disapproval of Louis, a red deer and the domineering star actor of the drama club.

When Louis sneaks into the auditorium to train Tem''s replacement for an upcoming play, he assigns Legoshi to lookout duty. That very night, Legoshi has a fateful encounter with Haru, a white dwarf rabbit scorned by her peers. His growing feelings for Haru, complicated by his predatory instincts, force him to confront his own true nature, the circumstances surrounding the death of his friend, and the undercurrent of violence plaguing the world around him.

[Written by MAL Rewrite]'),
(2002251, 'Baccano!', 'バッカーノ！', 2, 3, '2007-07-27', 8.35, 205.0, 'During the early 1930s in Chicago, the transcontinental train, Flying Pussyfoot, is starting its legendary journey that will leave a trail of blood all over the country. At the same time in New York, the ambitious scientist Szilard and his unwilling aide Ennis are looking for missing bottles of the immortality elixir. In addition, a war between the mafia groups is getting worse. On board the Advena Avis, in 1711, alchemists are about to learn the price of immortality.

Based on the award-winning light novels of the same name, Baccano! follows several events that initially seem unrelated, both in time and place, but are part of a much bigger story—one of alchemy, survival, and immortality. Merging these events together are the kindhearted would-be thieves, Isaac and Miria, connecting various people, all of them with their own hidden ambitions and agendas, and creating lifelong bonds and consequences for everyone involved.

[Written by MAL Rewrite]'),
(2030484, 'Steins;Gate 0', 'シュタインズ・ゲート ゼロ', 2, 3, '2018-04-12', 8.55, 207.0, 'The eccentric, self-proclaimed mad scientist Rintarou Okabe has become a shell of his former self. Depressed and traumatized after failing to rescue his friend Makise Kurisu, he has decided to forsake his mad scientist alter ego and live as an ordinary college student. Surrounded by friends who know little of his time travel experiences, Okabe spends his days trying to forget the horrors of his adventures alone. 

While working as a receptionist at a college technology forum, Okabe meets the short, spunky Maho Hiyajo, who 
later turns out to be the interpreter at the forum''s presentation, conducted by Professor Alexis Leskinen. In front of a stunned crowd, Alexis and Maho unveil Amadeus—a revolutionary AI capable of storing a person''s memories and creating a perfect simulation of that person complete with their personality and quirks. Meeting with Maho and Alexis after the presentation, Okabe learns that the two were Kurisu''s colleagues in university, and that they have simulated her in Amadeus. Hired by Alexis to research the simulation''s behavior, Okabe is given the chance to interact with the shadow of a long-lost dear friend. Dangerously tangled in the past, Okabe must face the harsh reality and carefully maneuver around the disastrous consequences that come with disturbing the natural flow of time.

[Written by MAL Rewrite]'),
(2000047, 'Akira', 'AKIRA（アキラ）', 2, 3, '1988-07-16', 8.16, 208.0, 'Japan, 1988. An explosion caused by a young boy with psychic powers tears through the city of Tokyo and ignites the fuse that leads to World War III. In order to prevent any further destruction, he is captured and taken into custody, never to be heard from again. Now, in the year 2019, a restored version of the city known as Neo-Tokyo—an area rife with gang violence and terrorism against the current government—stands in its place. Here, Shoutarou Kaneda leads "the Capsules," a group of misfits known for riding large, custom motorcycles and being in constant conflict with their rivals "the Clowns."

During one of these battles, Shoutarou''s best friend Tetsuo Shima is caught up in an accident with an esper who finds himself in the streets of Tokyo after escaping confinement from a government institution. Through this encounter, Tetsuo begins to develop his own mysterious abilities, as the government seeks to quarantine this latest psychic in a desperate attempt to prevent him from unleashing the destructive power that could once again bring the city to its knees.

[Written by MAL Rewrite]'),
(2046569, 'Jigokuraku', '地獄楽', 2, 3, '2023-04-01', 8.09, 209.0, 'Sentenced to death, ninja Gabimaru the Hollow finds himself apathetic. After leading a blood-soaked life, Gabimaru believes he deserves to die. However, every attempt to execute him inexplicably fails. Finally, Sagiri Yamada Asaemon, a fledgling member of a famed executioner clan, is asked to take Gabimaru''s life; yet Sagiri makes no move to kill him as requested.

Insisting that Gabimaru will not die because of his love for his wife, Sagiri instead offers him the chance to obtain a full pardon for his crimes. If he can travel to the island of Shinsekyo and obtain the Elixir of Life—which supposedly grants immortality—and bring it back for the shogun, then his freedom will be assured.

But of the many who have traveled to Shinsekyo in search of the mythical Elixir, not a single person has returned sound of mind, if at all. Though unaware of the numerous dangers ahead, Gabimaru decides to accept the offer—alongside ten other death row convicts—in hope that he and his wife may finally live in peace.

[Written by MAL Rewrite]'),
(2032995, 'Yuri!!! on Ice', 'ユーリ!!! on ICE', 2, 3, '2016-10-06', 7.9, 210.0, 'Reeling from his crushing defeat at the Grand Prix Finale, Yuuri Katsuki, once Japan''s most promising figure skater, returns to his family home to assess his options for the future. At age 23, Yuuri''s window for success in skating is closing rapidly, and his love of pork cutlets and aptitude for gaining weight are not helping either.

However, Yuuri finds himself in the spotlight when a video of him performing a routine previously executed by five-time world champion, Victor Nikiforov, suddenly goes viral. In fact, Victor himself abruptly appears at Yuuri''s house and offers to be his mentor. As one of his biggest fans, Yuuri eagerly accepts, kicking off his journey to make it back onto the world stage. But the competition is fierce, as the rising star from Russia, Yuri Plisetsky, is relentlessly determined to defeat Yuuri and win back Victor''s tutelage.

[Written by MAL Rewrite]'),
(2032867, 'Bungou Stray Dogs 2nd Season', '文豪ストレイドッグス', 2, 3, '2016-10-06', 8.16, 211.0, 'Despite their differences in position, three men—the youngest senior executive of the Port Mafia, Osamu Dazai; the lowest ranking member, Sakunosuke Oda; and the intelligence agent, Ango Sakaguchi—gather at the Lupin Bar at the end of the day to relax and take delight in the company of friends.

However, one night, Ango disappears. A photograph taken at the bar is all that is left of the three together.

Fast forward to the present, and Dazai is now a member of the Armed Detective Agency. The Guild, an American gifted organization, has entered the fray and is intent on taking the Agency''s work permit. They must now divide their attention between the two groups, the Guild and the Port Mafia, who oppose their very existence.   

[Written by MAL Rewrite]'),
(2033674, 'No Game No Life: Zero', 'ノーゲーム・ノーライフ ゼロ', 2, 3, '2017-07-15', 8.16, 212.0, 'In ancient Disboard, Riku is an angry, young warrior intent on saving humanity from the warring Exceed, the 16 sentient species, fighting to establish the One True God among the Old Deus. In a lawless land, humanity''s lack of magic and weak bodies have made them easy targets for the other Exceed, leaving the humans on the brink of extinction. 

One day, however, hope returns to humanity when Riku finds a powerful female Ex-Machina, whom he names Schwi, in an abandoned elf city. Exiled from her Cluster because of her research into human emotions, Schwi is convinced that humanity has only survived due to the power of these feelings and is determined to understand the human heart. Forming an unlikely partnership in the midst of the overwhelming chaos, Riku and Schwi must now find the answers to their individual shortcomings in each other, and discover for themselves what it truly means to be human as they fight for their lives together against all odds. Each with a powerful new ally in tow, it is now up to them to prevent the extinction of the human race and establish peace throughout Disboard.

[Written by MAL Rewrite]'),
(2038680, 'Fruits Basket 1st Season', 'フルーツバスケット', 2, 3, '2019-04-06', 8.21, 213.0, 'Tooru Honda has always been fascinated by the story of the Chinese zodiac that her beloved mother told her as a child. However, a sudden family tragedy changes her life, and subsequent circumstances leave her all alone. Tooru is now forced to live in a tent, but little does she know that her temporary home resides on the private property of the esteemed Souma family. Stumbling upon their home one day, she encounters Shigure, an older Souma cousin, and Yuki, the "prince" of her school. Tooru explains that she lives nearby, but the Soumas eventually discover her well-kept secret of being homeless when they see her walking back to her tent one night.

Things start to look up for Tooru as they kindly offer to take her in after hearing about her situation. But soon after, she is caught up in a fight between Yuki and his hot-tempered cousin, Kyou. While trying to stop them, she learns that the Souma family has a well-kept secret of their own: whenever they are hugged by a member of the opposite sex, they transform into the animals of the Chinese zodiac.

With this new revelation, Tooru will find that living with the Soumas is an unexpected adventure filled with laughter and romance.

[Written by MAL Rewrite]'),
(2024439, 'Kekkai Sensen', '血界戦線', 2, 3, '2015-04-05', 7.59, 214.0, 'Supersonic monkeys, vampires, talking fishmen, and all sorts of different supernatural monsters living alongside humans—this has been part of daily life in Hellsalem''s Lot, formerly known as New York City, for some time now. When a gateway between Earth and the Beyond opened three years ago, New Yorkers and creatures from the other dimension alike were trapped in an impenetrable bubble and were forced to live together. Libra is a secret organization composed of eccentrics and superhumans, tasked with keeping order in the city and making sure that chaos doesn''t spread to the rest of the world.

Pursuing photography as a hobby, Leonardo Watch is living a normal life with his parents and sister. But when he obtains the "All-seeing Eyes of the Gods" at the expense of his sister''s eyesight, he goes to Hellsalem''s Lot in order to help her by finding answers about the mysterious powers he received. He soon runs into Libra, and when Leo unexpectedly joins their ranks, he gets more than what he bargained for. Kekkai Sensen follows Leo''s misadventures in the strangest place on Earth with his equally strange comrades—as the ordinary boy unwittingly sees his life take a turn for the extraordinary.

[Written by MAL Rewrite]'),
(2025013, 'Akatsuki no Yona', '暁のヨナ', 2, 3, '2014-10-07', 8.04, 215.0, 'The kingdom of Kouka is blessed with a beautiful princess whose childlike innocence charms all who come across her. Named Yona, she has grown up sheltered in the royal palace, shielded from any danger that may befall her. However, all good things must come to an end.

Yona''s perfect world comes crashing down when a heinous act of treason threatens to erase all that she holds dear, including her birthright as the princess of Kouka. Left with no one to trust but her childhood friend and loyal bodyguard Son Hak, she is forced to flee the palace. Faced with the perils of surviving in the wild with a target on her back, Yona realizes that her kingdom is no longer the safe haven it once was.

Free from the shackles of naivety, Yona vows to do everything in her power to become strong enough to crush her enemies. With Hak by her side, she must piece together the remains of an ancient legend that might be the key to reclaiming her kingdom from those who conspired to steal it from her.

[Written by MAL Rewrite]'),
(2016782, 'Kotonoha no Niwa', '言の葉の庭', 2, 3, '2013-05-31', 7.85, 216.0, 'On a rainy morning in Tokyo, Takao Akizuki, an aspiring shoemaker, decides to skip class to sketch designs in a beautiful garden. This is where he meets Yukari Yukino, a beautiful yet mysterious woman, for the very first time. Offering to make her new shoes, Takao continues to meet with Yukari throughout the rainy season, and without even realizing it, the two are able to alleviate the worries hidden in their hearts just by being with each other. However, their personal struggles have not disappeared completely, and as the end of the rainy season approaches, their relationship will be put to the test.

[Written by MAL Rewrite]'),
(2034566, 'Boruto: Naruto Next Generations', 'BORUTO -NARUTO NEXT GENERATIONS-', 2, 3, '2017-04-05', 5.98, 217.0, 'Following the successful end of the Fourth Shinobi World War, Konohagakure has been enjoying a period of peace, prosperity, and extraordinary technological advancement. This is all due to the efforts of the Allied Shinobi Forces and the village''s Seventh Hokage, Naruto Uzumaki. Now resembling a modern metropolis, Konohagakure has changed, particularly the life of a shinobi. Under the watchful eye of Naruto and his old comrades, a new generation of shinobi has stepped up to learn the ways of the ninja.

Boruto Uzumaki is often the center of attention as the son of the Seventh Hokage. Despite having inherited Naruto''s boisterous and stubborn demeanor, Boruto is considered a prodigy and is able to unleash his potential with the help of supportive friends and family. Unfortunately, this has only worsened his arrogance and his desire to surpass Naruto which, along with his father''s busy lifestyle, has strained their relationship. However, a sinister force brewing within the village may threaten Boruto''s carefree life.

New friends and familiar faces join Boruto as a new story begins.

[Written by MAL Rewrite]'),
(2016894, 'Kuroko no Basket 2nd Season', '黒子のバスケ', 2, 3, '2013-10-06', 8.2, 218.0, 'With the Interhigh Championship finally over, Seirin''s basketball team refocuses their efforts, training harder than ever to get the chance to participate in the Winter Cup. Both Tetsuya Kuroko and Taiga Kagami see old friends walk back into their lives, providing a challenge both on and off the court.

As new skills are developed and new alliances created, enemies from various teams—giants of high school basketball such as Yousen, Shuutoku, and Touou—stand in the way of Seirin''s steadfast attempts to get to the top. All of these schools prove to be formidable foes whose abilities progress exponentially, while Kuroko struggles to find a balance between his resolve to play as part of a team and his desire to win. 

With old wounds reopening, new challenges to face on the court, and a new set of foes—the "Uncrowned Kings"—vowing to defeat the new hopefuls, will Seirin ever be able to achieve their dream of beating the Generation of Miracles?

[Written by MAL Rewrite]'),
(2040776, 'Haikyuu!! To the Top Part 2', 'ハイキュー TO THE TOP 第2クール', 2, 3, '2020-10-03', 8.56, 219.0, 'Once called a fallen powerhouse and known as "Flightless Crows," Karasuno High School has finally taken flight at nationals. With a comprehensive performance against Tsubakihara Academy in their first match, the team is now facing its toughest opponent yet: the runners-up of the last Spring Tournament, Inarizaki High School. Furthermore, dealing with the formidable twin Miya brothers only makes things more difficult for Karasuno.

As soon as the match begins, Karasuno is overwhelmed by all the noise and jeers from the supporters of Inarizaki High but rekindles its strength thanks to its own loyal fans. Karasuno also gains some momentum by utilizing an attack centered on Shouyou Hinata, but the eccentric play of Atsumu and Osamu Miya delivers an unexpected blow that leaves their opponent astounded.

Things are bound to get intense as the match progresses between these two teams. Will Karasuno be able to defeat Inarizaki High and overcome the hurdles that threaten its pursuit to the top?

[Written by MAL Rewrite]'),
(2028701, 'Fate/stay night: Unlimited Blade Works 2nd Season', 'Fate/stay night [Unlimited Blade Works] 2nd シーズン', 2, 3, '2015-04-05', 8.32, 220.0, 'In the midst of the Fifth Holy Grail War, Caster sets her plans into motion, beginning with the capture of Shirou''s Servant Saber. With the witch growing ever more powerful, Rin and Archer determine she is a threat that must be dealt with at once. But as the balance of power in the war begins to shift, the Master and Servant find themselves walking separate ways.

Meanwhile, despite losing his Servant and stumbling from injuries, Shirou ignores Rin''s warning to abandon the battle royale, forcing his way into the fight against Caster. Determined to show his resolve in his will to fight, Shirou''s potential to become a protector of the people is put to the test.

Amidst the bloodshed and chaos, the motivations of each Master and Servant are slowly revealed as they sacrifice everything in order to arise as the victor and claim the Holy Grail.

[Written by MAL Rewrite]'),
(2000245, 'Great Teacher Onizuka', 'グレート・ティーチャー・オニヅカ', 2, 3, '1999-06-30', 8.68, 221.0, 'Twenty-two-year-old Eikichi Onizuka—ex-biker gang leader, conqueror of Shonan, and virgin—has a dream: to become the greatest high school teacher in all of Japan. This isn''t because of a passion for teaching, but because he wants a loving teenage wife when he''s old and gray. Still, for a perverted, greedy, and lazy delinquent, there is more to Onizuka than meets the eye. So when he lands a job as the homeroom teacher of the Class 3-4 at the prestigious Holy Forest Academy—despite suplexing the Vice Principal—all of his talents are put to the test, as this class is particularly infamous.

Due to their utter contempt for all teachers, the class'' students use psychological warfare to mentally break any new homeroom teacher they get, forcing them to quit and leave school. However, Onizuka isn''t your average teacher, and he''s ready for any challenge in his way.

Bullying, suicide, and sexual harassment are just a few of the issues his students face daily. By tackling the roots of their problems, Onizuka supports them with his unpredictable and unconventional methods—even if it means jumping off a building to save a suicidal child. Thanks to his eccentric charm and fun-loving nature, Class 3-4 slowly learns just how enjoyable school can be when you''re the pupils of the Great Teacher Onizuka.

[Written by MAL Rewrite]'),
(2040956, 'Enen no Shouboutai: Ni no Shou', '炎炎ノ消防隊 弐ノ章', 2, 3, '2020-07-04', 7.82, 222.0, 'After his confrontation in the Nether with his younger brother Shou, Shinra Kusakabe''s resolve to become a hero that saves lives from the flame terror strengthens. Finding a way to turn the Infernals back into people, unraveling the mystery of the Evangelist and Adolla Burst, and saving his mother and Shou—these are the goals Shinra has in mind. However, he has come to realize that attaining these goals will not be easy, especially with the imminent danger the Evangelist poses.

The Evangelist''s plan is clear: to gather the eight pillars—the individuals who possess Adolla Burst—and sacrifice them to recreate the Great Cataclysm from 250 years ago. Having been revealed by the First Pillar that the birth of a new pillar is approaching, Shinra is determined to protect his fellow pillars from the Evangelist. Thus, the fiery battle between the Special Fire Force and the Evangelist ignites. Together with the Special Fire Force, Shinra''s fight continues as he uncovers the truth about the Great Cataclysm and the nature of Adolla Bursts, as well as the mysteries behind human combustion. 

[Written by MAL Rewrite]'),
(2030694, 'Dragon Ball Super', 'ドラゴンボール超（スーパー）', 2, 3, '2015-07-05', 7.47, 223.0, 'Seven years after the defeat of Majin Buu, Earth is at peace, and its people live free from any dangers lurking in the universe. However, this peace is short-lived; a sleeping threat awakens in the dark reaches of the galaxy: Beerus, the ruthless God of Destruction.

Disturbed by a prophecy that he will be defeated by a "Super Saiyan God," Beerus and his angelic attendant Whis search the universe for this mysterious being. Before long, they reach Earth and encounter Gokuu Son, one of the planet''s mightiest warriors, and his powerful friends.

[Written by MAL Rewrite]'),
(2041487, 'Tensei shitara Slime Datta Ken 2nd Season Part 2', '転生したらスライムだった件', 2, 3, '2021-07-06', 8.29, 224.0, 'The nation of Tempest is in a festive mood after successfully overcoming the surprise attack from the Falmuth Army and the Western Holy Church. Beyond the festivities lies a meeting between Tempest and its allies to decide the future of the Nation of Monsters. The aftermath of the Falmuth invasion, Milim Nava''s suspicious behavior, and the disappearance of Demon Lord Carrion—the problems seem to keep on piling up.

Rimuru Tempest, now awakened as a True Demon Lord, decides to go on the offensive against Clayman. With the fully revived Storm Dragon Veldora, Ultimate Skill Raphael, and other powerful comrades, the ruler of the Tempest is confident in taking down his enemies one by one until he can face the man pulling the strings.

[Written by MAL Rewrite]'),
(2014345, 'Btooom!', 'BTOOOM!', 2, 3, '2012-10-04', 7.26, 225.0, 'Ryouta Sakamoto is unemployed and lives with his mother, his only real achievement being that he is Japan''s top player of the popular online video game Btooom! However, his peaceful life is about to change when he finds himself stranded on an island in the middle of nowhere, with a small green crystal embedded in his left hand and no memory of how he got there. To his shock, someone has decided to recreate the game he is so fond of in real life, with the stakes being life or death.

Armed with a bag full of unique bombs known as "BIM," the players are tasked with killing seven of their fellow participants and taking their green crystals in order to return home. Initially condemning any form of violence, Ryouta is forced to fight when he realizes that many of the other players are not as welcoming as they may seem. Teaming up with Himiko, a fellow Btooom! player, they attempt to get off of the island together, coming closer and closer to the truth behind this contest of death.

[Written by MAL Rewrite]'),
(2000457, 'Mushishi', '蟲師', 2, 3, '2005-10-23', 8.65, 226.0, 'Mushi: the most basic forms of life in the world. They exist without any goals or purposes aside from simply "being." They are beyond the shackles of the words "good" and "evil." Mushi can exist in countless forms and are capable of mimicking things from the natural world such as plants, diseases, and even phenomena like rainbows.

This is, however, just a vague definition of these entities that inhabit the vibrant world of Mushishi, as to even call them a form of life would be an oversimplification. Detailed information on Mushi is scarce because the majority of humans are unaware of their existence.

So what are Mushi and why do they exist? This is the question that a Mushishi, Ginko, ponders constantly. Mushishi are those who research Mushi in hopes of understanding their place in the world''s hierarchy of life.

Ginko chases rumors of occurrences that could be tied to Mushi, all for the sake of finding an answer.

It could, after all, lead to the meaning of life itself.

[Written by MAL Rewrite]'),
(2037105, 'Grand Blue', 'ぐらんぶる', 2, 3, '2018-07-14', 8.45, 227.0, 'Iori Kitahara moves to the coastal town of Izu for his freshman year at its university, taking residence above Grand Blue, his uncle''s scuba diving shop. Iori has high hopes and dreams about having the ideal college experience, but when he enters the shop he is sucked into the alcoholic activities of the carefree members of the Diving Club who frequent the place. Persuaded by upperclassmen Shinji Tokita and Ryuujirou Kotobuki, Iori reluctantly joins their bizarre party. His cousin Chisa Kotegawa later walks in and catches him in the act, earning Iori her utter disdain.

Based on Kenji Inoue and Kimitake Yoshioka''s popular comedy manga, Grand Blue follows Iori''s misadventures with his eccentric new friends as he strives to realize his ideal college dream, while also learning how to scuba dive.

[Written by MAL Rewrite]'),
(2037347, 'Dungeon ni Deai wo Motomeru no wa Machigatteiru Darou ka II', 'ダンジョンに出会いを求めるのは間違っているだろうかII', 2, 3, '2019-07-13', 7.24, 228.0, 'It is business as usual in the massive city of Orario, where legions of adventurers gather to explore the monster-infested "Dungeon." Among them is the easily flustered yet brave Bell Cranel, the sole member of the Hestia Familia. With the help of his demi-human supporter Liliruca Arde and competent blacksmith Welf Crozzo, Bell has earned the title of Little Rookie by becoming Orario''s fastest-growing adventurer thanks to his endeavors within the deeper levels of the Dungeon.

Dungeon ni Deai wo Motomeru no wa Machigatteiru Darou ka II continues Bell''s adventures as he tries to bring glory to his goddess and protect those he cares about. However, various familias and gods across the city begin to take notice of his achievements and attempt to add him to their ranks.

[Written by MAL Rewrite]'),
(2040496, 'Maou Gakuin no Futekigousha: Shijou Saikyou no Maou no Shiso, Tensei shite Shison-tachi no Gakkou e Kayou', '魔王学院の不適合者 ～史上最強の魔王の始祖、転生して子孫たちの学校へ通う～', 2, 3, '2020-07-04', 7.3, 229.0, 'In the distant past, a war between humans and demons brought about widespread chaos and bloodshed. To put an end to this seemingly endless conflict, Demon King Anos Voldigoad willingly sacrificed his life, hoping to be reborn in a peaceful future.

In preparation for their king''s return, the demon race created the Demon King Academy, an elite institution tasked with determining Anos'' identity when he reawakens. He reincarnates two millennia later, but to his surprise, he soon learns that the level of magic in the world has drastically waned during his absence. Moreover, when he enrolls at the academy to reclaim his rightful title, he finds out that demonkind remembers him differently. His personality, his deeds, and even his legacy are all falsified—masked beneath the name of an impostor. This "lack" of common knowledge renders him the academy''s outlier—a misfit never before seen in history.

Despite these drawbacks, Anos remains unfazed. As he sets out to uncover those altering his glorious past, he takes it upon himself to make his descendants recognize that their ruler has finally returned.

[Written by MAL Rewrite]'),
(2025157, 'Trinity Seven', 'トリニティセブン', 2, 3, '2014-10-08', 7.03, 230.0, 'One day, the bright red sun stopped shining, causing the "Breakdown Phenomenon"—the destruction of Arata Kasuga''s town and the disappearance of the people inhabiting it. All, however, is not yet lost; by utilizing the magical grimoire given to him by his childhood friend and cousin Hijiri Kasuga, Arata''s world gets artificially reconstructed.

In order to investigate the phenomenon, Lilith Asami appears before Arata, whose artificial world suddenly disintegrates. He is given two choices: hand over the book, or die. However, Arata chooses the third option—enrolling in the top-secret magic school Royal Biblia Academy, where six other magical users await him. Together with Lilith, these six form the Trinity Seven, the elite of the school who each bolster their own power and skill.

With the ambition to save Hijiri and the help of his newfound friends, Arata stops at nothing to prevent the destruction of his beloved hometown and to bring his best friend back.

[Written by MAL Rewrite]'),
(2000339, 'Serial Experiments Lain', 'シリアルエクスペリメンツレイン', 2, 3, '1998-07-06', 8.1, 231.0, 'Lain Iwakura, an awkward and introverted fourteen-year-old, is one of the many girls from her school to receive a disturbing email from her classmate Chisa Yomoda—the very same Chisa who recently committed suicide. Lain has neither the desire nor the experience to handle even basic technology; yet, when the technophobe opens the email, it leads her straight into the Wired, a virtual world of communication networks similar to what we know as the internet. Lain''s life is turned upside down as she begins to encounter cryptic mysteries one after another. Strange men called the Men in Black begin to appear wherever she goes, asking her questions and somehow knowing more about her than even she herself knows. With the boundaries between reality and cyberspace rapidly blurring, Lain is plunged into more surreal and bizarre events where identity, consciousness, and perception are concepts that take on new meanings.

Written by Chiaki J. Konaka, whose other works include Texhnolyze, Serial Experiments Lain is a psychological avant-garde mystery series that follows Lain as she makes crucial choices that will affect both the real world and the Wired. In closing one world and opening another, only Lain will realize the significance of their presence.

[Written by MAL Rewrite]'),
(2032729, 'Orange', 'orange（オレンジ）', 2, 3, '2016-07-04', 7.63, 232.0, 'Naho Takamiya''s first day of her sophomore year of high school is off to an uneasy start. After waking up late, she receives a strange letter addressed to her. However, the letter is from herself—10 years in the future! At first, Naho is skeptical of the note; yet, after witnessing several events described to take place, she realizes the letter really is from her 26-year-old self.

The note details that Naho''s future life is filled with regrets, and she hopes that her younger self can correct the mistakes that were made in the past. The letter also warns her to keep a close eye on the new transfer student, Kakeru Naruse. Naho must be especially careful in making decisions involving him, as Kakeru is not around in the future. With the letter as her guide, Naho now has the power to protect Kakeru before she comes to regret it once more.

[Written by MAL Rewrite]'),
(2018115, 'Magi: The Kingdom of Magic', 'マギ The kingdom of magic', 2, 3, '2013-10-06', 8.2, 233.0, 'After celebrating their victory against Al-Thamen, Aladdin and his friends depart the land of Sindria. With the end of the battle, however, comes the time for each of them to go their separate ways. Hakuryuu and Kougyoku are ordered to go back to their home country, the Kou Empire. Meanwhile Aladdin announces he needs to head for Magnostadt—a mysterious country ruled by magicians—to investigate the mysterious events occurring in this new kingdom and become more proficient in magic. For their part, encouraged by Aladdin''s words, Alibaba and Morgiana also set off in pursuit of their own goals: training and going to her homeland, respectively.

Magi: The Kingdom of Magic follows these friends as they all go about their separate adventures, each facing their own challenges. However, a new threat begins to rise as a great war looms over the horizon...

[Written by MAL Rewrite]'),
(2000227, 'FLCL', 'フリクリ', 2, 3, '2000-04-26', 8.04, 234.0, 'Naota Nandaba is an ordinary sixth grader living in a city where nothing amazing ever seems to happen. After his brother Tasuku leaves town to play baseball in America, Naota takes it upon himself to look after everything Tasuku left behind—from his top bunk bed to his ex-girlfriend Mamimi Samejima, who hasn''t stopped clinging to Naota since Tasuku left. 

Little does Naota know, however, that his mundane existence is on the verge of being changed forever: enter Haruko Haruhara, a Vespa-riding, bass guitar-wielding, pink-haired psychopath whose first encounter with Naota leaves him with tire tracks on his back and a giant horn on his head. Though all he wants is some peace and quiet, when Haruko takes up residence at his parents'' home, Naota finds himself dragged into the heart of the greatest battle for supremacy that Earth—and quite possibly the entire universe—has ever seen.

[Written by MAL Rewrite]'),
(2049596, 'Blue Lock', 'ブルーロック', 2, 3, '2022-10-09', 8.11, 235.0, 'Yoichi Isagi was mere moments away from scoring a goal that would have sent his high school soccer team to the nationals, but a split-second decision to pass the ball to his teammate cost him that reality. Bitter, confused, and disappointed, Isagi wonders if the outcome would have been different had he not made the pass. When the young striker returns home, an invitation from the Japan Football Union awaits him. Through an arbitrary and biased decision-making process, Isagi is one of three hundred U-18 strikers selected for a controversial project named Blue Lock. 

The project''s ultimate goal is to turn one of the selected players into the star striker for the Japanese national team. To find the best participant, each diamond in the rough must compete against others through a series of solo and team competitions to rise to the top. Putting aside his ethical objections to the project, Isagi feels compelled to fight his way to the top, even if it means ruthlessly crushing the dreams of 299 aspiring young strikers.

[Written by MAL Rewrite]'),
(2011887, 'Kokoro Connect', 'ココロコネクト', 2, 3, '2012-07-08', 7.72, 236.0, 'When five students at Yamaboshi Academy realize that there are no clubs where they fit in, they band together to form the Student Cultural Society, or "StuCS" for short. The club consists of: Taichi Yaegashi, a hardcore wrestling fan; Iori Nagase, an indecisive optimist; Himeko Inaba, a calm computer genius; Yui Kiriyama, a petite karate practitioner; and Yoshifumi Aoki, the class clown.
 
One day, Aoki and Yui experience a strange incident when, without warning, they switch bodies for a short period of time. As this supernatural phenomenon continues to occur randomly amongst the five friends, they begin to realize that it is not just fun and games. Now forced to become closer than ever, they soon discover each other''s hidden secrets and emotional scars, which could end up tearing the StuCS and their friendship apart.

[Written by MAL Rewrite]'),
(2042361, 'Ijiranaide, Nagatoro-san', 'イジらないで、長瀞さん', 2, 3, '2021-04-11', 7.18, 237.0, 'Every day, Naoto Hachiouji is teased relentlessly by Hayase Nagatoro, a first year student he meets one day in the library while working on his manga. After reading his story and seeing his awkward demeanor, she decides from that moment on to toy with him, even calling him "Senpai" in lieu of using his real name.

At first, Nagatoro''s relentless antics are more bothersome than anything and leave him feeling embarrassed, as he is forced to cater to her whims. However, as they spend more time together, a strange sort of friendship develops between them, and Naoto finds that life with Nagatoro can even be fun. But one thing''s for sure: his days will never be dull again.

[Written by MAL Rewrite]'),
(2028907, 'Gate: Jieitai Kanochi nite, Kaku Tatakaeri', 'GATE（ゲート）自衛隊　彼の地にて、斯く戦えり', 2, 3, '2015-07-04', 7.68, 238.0, 'Off-duty Japan Self-Defense Forces (JSDF) officer and otaku Youji Itami is on his way to attend a doujin convention in Ginza, Tokyo when a mysterious portal in the shape of a large gate suddenly appears. From this gate, supernatural creatures and warriors clad in medieval armor emerge, charging through the city, killing and destroying everything in their path. With swift actions, Youji saves as many lives as he can while the rest of the JSDF direct their efforts toward stopping the invasion.

Three months after the attack, Youji has been tasked with leading a special recon team, as part of a JSDF task force, that will be sent to the world beyond the gate—now being referred to as the "Special Region." They must travel into this unknown world in order to learn more about what they are dealing with and attempt to befriend the locals in hopes of creating peaceful ties with the ruling empire. But if they fail, they face the consequence of participating in a devastating war that will engulf both sides of the gate.

[Written by MAL Rewrite]'),
(2038040, 'Kono Subarashii Sekai ni Shukufuku wo! Movie: Kurenai Densetsu', '映画 この素晴らしい世界に祝福を！紅伝説', 2, 3, '2019-08-30', 8.4, 239.0, 'It is not strange that the Demon Lord''s forces fear the Crimson Demons, the clan from which Megumin and Yunyun originate. Even if the Demon Lord''s generals attack their village, the Crimson Demons can just easily brush them off with their supreme mastery of advanced and overpowered magic.

When Yunyun receives a seemingly serious letter regarding a potential disaster coming to her hometown, she immediately informs Kazuma Satou and the rest of his party. After a series of wacky misunderstandings, it turns out to be a mere prank by her fellow demon who wants to be an author. Even so, Megumin becomes worried about her family and sets out toward the Crimson Demons'' village with the gang.

There, Kazuma and the others decide to sightsee the wonders of Megumin''s birthplace. However, they soon come to realize that the nonsense threat they received might have been more than just a joke.

[Written by MAL Rewrite]'),
(2011843, 'Danshi Koukousei no Nichijou', '男子高校生の日常', 2, 3, '2012-01-10', 8.23, 240.0, 'Roaming the halls of the all-boys Sanada North High School are three close comrades: the eccentric ringleader with a hyperactive imagination Hidenori, the passionate Yoshitake, and the rational and prudent Tadakuni. Their lives are filled with giant robots, true love, and intense drama... in their colorful imaginations, at least. In reality, they are just an everyday trio of ordinary guys trying to pass the time, but who said everyday life couldn''t be interesting? Whether it''s an intricate RPG reenactment or an unexpected romantic encounter on the riverbank at sunset, Danshi Koukousei no Nichijou is rife with bizarre yet hilariously relatable situations that are anything but mundane.

[Written by MAL Rewrite]');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2028623, 'Koutetsujou no Kabaneri', '甲鉄城のカバネリ', 2, 3, '2016-04-08', 7.29, 241.0, 'The world is in the midst of the industrial revolution when horrific creatures emerge from a mysterious virus, ripping through the flesh of humans to sate their never-ending appetite. The only way to kill these beings, known as "Kabane," is by destroying their steel-coated hearts. However, if bitten by one of these monsters, the victim is doomed to a fate worse than death, as the fallen rise once more to join the ranks of their fellow undead.

Only the most fortified of civilizations have survived this turmoil, as is the case with the island of Hinomoto, where mankind has created a massive wall to protect themselves from the endless hordes of Kabane. The only way into these giant fortresses is via heavily-armored trains, which are serviced and built by young men such as Ikoma. Having created a deadly weapon that he believes will easily pierce through the hearts of Kabane, Ikoma eagerly awaits the day when he will be able to fight using his new invention. Little does he know, however, that his chance will come much sooner than he expected...

[Written by MAL Rewrite]'),
(2029786, 'Shimoneta to Iu Gainen ga Sonzai Shinai Taikutsu na Sekai', '下ネタという概念が存在しない退屈な世界', 2, 3, '2015-07-04', 7.21, 242.0, 'With the introduction of strict new morality laws, Japan has become a nation cleansed of all that is obscene and impure. By monitoring citizens using special devices worn around their necks, authorities have taken extreme measures to ensure that society remains chaste. 

In this world of sexual suppression, Tanukichi Okuma—son of an infamous terrorist who opposed the chastity laws—has just entered high school, offering his help to the student council in order to get close to president Anna Nishikinomiya, his childhood friend and crush. Little does he know that the vice president Ayame Kajou has a secret identity: Blue Snow, a masked criminal dedicated to spreading lewd material amongst the sheltered public—and Tanukichi has caught the girl''s interest due to his father''s notoriety.

Soon, Tanukichi is dragged into joining her organization called SOX, where he is forced to spread obscene propaganda, helping to launch an assault against the government''s oppressive rule. With their school set as the first point of attack, Tanukichi will have to do the unthinkable when he realizes that their primary target is the person he admires most.

[Written by MAL Rewrite]'),
(2010408, 'Hotarubi no Mori e', '蛍火の杜へ', 2, 3, '2011-09-17', 8.26, 243.0, 'During a summer vacation at her grandfather’s house, six-year-old Hotaru Takegawa gets lost in a forest rumored to be inhabited by spirits. While crying out in desperation, Hotaru is approached by Gin—a mysterious boy wearing a mask—who offers to help her.

Overjoyed at the sight of another person, Hotaru runs to Gin with open arms only to be rudely fended off. However, she quickly learns the grave reason behind his behavior: a dreadful curse has been cast upon Gin. Should he ever be touched by a human being, he will disappear forever.

Though Gin urges her to never return, Hotaru does the exact opposite, and before too long, the two become close friends despite his delicate situation. Nonetheless, as years pass and their mutual feelings grow stronger, Hotaru and Gin start struggling with the boundaries that destiny has set between them.

[Written by MAL Rewrite]'),
(2002966, 'Ookami to Koushinryou', '狼と香辛料', 2, 3, '2008-01-09', 8.21, 244.0, 'Holo is a powerful wolf deity who is revered in the small town of Pasloe for blessing the annual harvest. Yet as years go by and the villagers become more self-sufficient, Holo has been reduced to a mere folktale. When a traveling merchant named Kraft Lawrence stops at the settlement, Holo offers to become his business partner if he takes her to her northern home of Yoitsu. The savvy trader recognizes Holo''s unusual ability to evaluate a person''s character and accepts her proposition. 

Now in the possession of both sharp bargaining skills and a charismatic negotiator, Lawrence inches closer to his goal of opening his own shop. However, as Lawrence travels the countryside with Holo in search of economic opportunities, he begins to realize that his aspirations are slowly morphing into something unexpected.

[Written by MAL Rewrite]'),
(2001195, 'Zero no Tsukaima', 'ゼロの使い魔', 2, 3, '2006-07-03', 7.21, 245.0, 'Louise Françoise Le Blanc de La Vallière is a self-absorbed mage in a world of wands, cloaks, and royalty. Although she studies at Tristain Academy, a prestigious school for magicians, she has a major problem: Louise is unable to cast magic properly, earning her the nickname of "Louise the Zero" from her classmates.

When the first year students are required to perform a summoning ritual, Louise''s summoning results in a catastrophic explosion! Everyone deems this to be yet another failure, but when the smoke clears, a boy named Saito Hiraga appears. Now Louise''s familiar, Saito is treated as a slave, forced to clean her clothes and eat off the ground. But when an unfamiliar brand is found etched on Saito''s hand from the summoning ritual, it is believed to be the mark of a powerful familiar named Gandalfr.

Wild, adventurous, and explosive, Zero no Tsukaima follows Saito as he comes to terms with his new life and as Louise proves that there is more to her than her nickname suggests.

[Written by MAL Rewrite]'),
(2012355, 'Ookami Kodomo no Ame to Yuki', 'おおかみこどもの雨と雪', 2, 3, '2012-07-21', 8.56, 246.0, 'Hana, a hard-working college student, falls in love with a mysterious man who attends one of her classes though he is not an actual student. As it turns out, he is not truly human either. On a full moon night, he transforms, revealing that he is the last werewolf alive. Despite this, Hana''s love remains strong, and the two ultimately decide to start a family.

Hana gives birth to two healthy children—Ame, born during rainfall, and Yuki, born during snowfall—both possessing the ability to turn into wolves, a trait inherited from their father. All too soon, however, the sudden death of her lover devastates Hana''s life, leaving her to raise a peculiar family completely on her own. The stress of raising her wild-natured children in a densely populated city, all while keeping their identity a secret, culminates in a decision to move to the countryside, where she hopes Ame and Yuki can live a life free from the judgments of society. Wolf Children is the heartwarming story about the challenges of being a single mother in an unforgiving modern world.

[Written by MAL Rewrite]'),
(2040356, 'Tate no Yuusha no Nariagari Season 2', '盾の勇者の成り上がり Season2', 2, 3, '2022-04-06', 6.53, 247.0, 'With another Wave happening in a week, Naofumi Iwatani and his party have no time to waste. However, when bat familiars raid Lurolona Village and the Wave countdown comes to a halt, the Four Cardinal Heroes reconvene with the queen, Mirelia Q Melromarc, for a quick briefing. The queen presumes that the odd occurrences are linked to the Spirit Tortoise—a threatening creature that has awakened from its slumber, back to cause havoc once again. A plan to put the Spirit Tortoise to rest is devised—but out of the four men, only the cursed Shield Hero agrees to help.

[Written by MAL Rewrite]'),
(2004654, 'Toaru Majutsu no Index', 'とある魔術の禁書目録', 2, 3, '2008-10-05', 7.34, 248.0, 'Academy City, Japan, is at the forefront of science. Besides being 30 years ahead of the world technologically, more than three-fourths of this peculiar city''s population consists of students developing their psychic abilities as espers in various institutions. Among these students is Touma Kamijou, a high school boy with the lowest psychic rank of zero, but with a mysterious power no scientist can understand: "Imagine Breaker," which allows him to negate other supernatural abilities.
 
This, however, doesn''t affect Kamijou''s life in the least as he plays his role as a regular teenager; that is, until he meets the strange Index Librorum Prohibitorum, a young girl who has memorized the entirety of the forbidden grimoires, and now a dangerous organization is hunting Index down. With several magicians looking to harm the girl, Kamijou will defend his new companion at all costs as he discovers a strange new realm of the supernatural.

[Written by MAL Rewrite]'),
(2048316, 'Kage no Jitsuryokusha ni Naritakute!', '陰の実力者になりたくて！', 2, 3, '2022-10-05', 8.22, 249.0, 'For as long as he can remember, Minoru Kagenou has been fixated on becoming as strong as possible, which has led him to undertake all kinds of rigorous training. This wish, however, does not stem from a desire to be recognized by others; rather, Minoru does everything he can to blend in with the crowd. So, while pretending to be a completely average student during the day, he arms himself with a crowbar and ruthlessly thrashes local biker gangs at night. Yet when Minoru finds himself in a truck accident, his ambitions seemingly come to a sudden end. In his final moments, he laments his powerlessness—no matter how much he trained, there was nothing he could do to overcome his human limitations.

But instead of dying, Minoru reawakens as Cid, the second child of the noble Kagenou family, in another world—one where magic is commonplace. With the power he so desired finally within his grasp, he dons the moniker "Shadow" and establishes Shadow Garden: a group whose sole purpose is to combat the enigmatic Cult of Diablos, an organization born from Cid''s imagination. However, as Shadow Garden grows in both membership and influence, it becomes increasingly apparent that the Cult of Diablos is not as fictional as Cid had intended.

[Written by MAL Rewrite]'),
(2051535, 'Shingeki no Kyojin: The Final Season - Kanketsu-hen', '進撃の巨人 The Final Season完結編', 2, 3, '2023-03-04', 8.86, 250.0, 'In the wake of Eren Yeager''s cataclysmic actions, his friends and former enemies form an alliance against his genocidal rampage. Though once bitter foes, Armin Arlert, Mikasa Ackerman, and the remaining members of the Scout Regiment join forces with Reiner Braun and the survivors of the Marleyan military. Their meager united front sets out on a mission to stop Eren''s wrath and—if possible—save their old comrade in the process.

As Eren pushes forward at any cost, he battles his own internal turmoil. Although he feels immense remorse over his horrific invasion, Eren believes he harbors noble intentions: he believes the path ahead is the only way to save his friends and, to a greater extent, his people.

The opposing battalions spiral toward an inevitable final clash that may claim the lives of millions. Though they face an army of monsters beyond anything they could have previously imagined, Mikasa, Armin, and their allies stand brave in the face of certain doom.

[Written by MAL Rewrite]'),
(2050172, 'Mob Psycho 100 III', 'モブサイコ100 III', 2, 3, '2022-10-06', 8.72, 251.0, 'After foiling a world-threatening plot, Shigeo "Mob" Kageyama returns to tackle the more exhausting aspects of his mundane life—starting with filling out his school''s nerve-racking career form. Meanwhile, he continues to assist his mentor Arataka Reigen and the office''s new recruit, Katsuya Serizawa, in solving paranormal cases of their clients. While continuing his duties, Mob also works on gaining more independence in his esper and human lives, as well as trying to integrate better with the people around him.

However, new supernatural and ordinary challenges test Mob’s emotional stability and force him to confront the realities around him. As he strives to continue forward on the path to maturity, Mob must resolve his emotional crises and reassess the naivety he has held on for so long.

[Written by MAL Rewrite]'),
(2000249, 'InuYasha', '犬夜叉', 2, 3, '2000-10-16', 7.88, 252.0, 'Kagome Higurashi''s 15th birthday takes a sudden turn when she is forcefully pulled by a demon into the old well of her family''s shrine. Brought to the past, when demons were a common sight in feudal Japan, Kagome finds herself persistently hunted by these vile creatures, all yearning for an item she unknowingly carries: the Shikon Jewel, a small sphere holding extraordinary power. 

Amid such a predicament, Kagome encounters a half-demon boy named Inuyasha who mistakes her for Kikyou, a shrine maiden he seems to resent. Because of her resemblance to Kikyou, Inuyasha takes a violent dislike to Kagome. However, after realizing the dire circumstances they are both in, he sets aside his hostility and lends her a hand. 

Unfortunately, during a fight for the Shikon Jewel, the miraculous object ends up shattered into pieces and scattered across the land. Fearing the disastrous consequences of this accident, Kagome and Inuyasha set out on a challenging quest to recover the shards before they fall into the wrong hands.

[Written by MAL Rewrite]'),
(2000934, 'Higurashi no Naku Koro ni', 'ひぐらしのなく頃に', 2, 3, '2006-04-05', 7.87, 253.0, 'Keiichi Maebara has just moved to the quiet little village of Hinamizawa in the summer of 1983, and quickly becomes inseparable friends with schoolmates Rena Ryuuguu, Mion Sonozaki, Satoko Houjou, and Rika Furude. However, darkness lurks underneath the seemingly idyllic life they lead. 

As the village prepares for its annual festival, Keiichi learns about the local legends surrounding it. To his horror, he discovers that there have been several murders and disappearances in the village in the recent years, and that they all seem to be connected to the festival and the village''s patron god, Oyashiro. Keiichi tries to ask his new friends about these incidents, but they are suspiciously silent and refuse to give him the answers he needs. As more and more bizarre events occur, he wonders just what else his friends might be keeping from him, and if he can even trust them at all.

When madness and paranoia begin taking root in Keiichi''s heart, he will stumble straight into the mysteries at work in Higurashi no Naku Koro ni, a story that is told across multiple arcs.

[Written by MAL Rewrite]'),
(2049387, 'Vinland Saga Season 2', 'ヴィンランド・サガ SEASON2', 2, 3, '2023-01-10', 8.82, 254.0, 'After his father''s death and the destruction of his village at the hands of English raiders, Einar wishes for a peaceful life with his family on their newly rebuilt farms. However, fate has other plans: his village is invaded once again. Einar watches helplessly as the marauding Danes burn his lands and slaughter his family. The invaders capture Einar and take him back to Denmark as a slave. 

Einar clings to his mother''s final words to survive. He is purchased by Ketil, a kind slave owner and landlord who promises that Einar can regain his freedom in return for working in the fields. Soon, Einar encounters his new partner in farm cultivation—Thorfinn, a dejected and melancholic slave. As Einar and Thorfinn work together toward their freedom, they are haunted by both sins of the past and the ploys of the present. Yet they carry on, grasping for a glimmer of hope, redemption, and peace in a world that is nothing but unjust and unforgiving.

[Written by MAL Rewrite]'),
(2028927, 'Owari no Seraph: Nagoya Kessen-hen', '終わりのセラフ　名古屋決戦編', 2, 3, '2015-10-10', 7.61, 255.0, 'Yuuichirou Hyakuya is finally reunited with his childhood friend Mikaela Hyakuya, whom he had long presumed to be dead. Upon their reunion, however, he discovers that Mikaela has been turned into a vampire. Determined to help his friend, Yuuichirou vows to get stronger so that he can protect Mikaela as well as the comrades in the Moon Demon Company.
 
Kureto Hiiragi receives information that a large group of vampires will be gathering in Nagoya, preparing for their assault on the Imperial Demon Army''s main forces in Tokyo. Led by Guren Ichinose, Yuuichirou''s team is one of many selected to intercept and eliminate the vampire nobles.
 
With the Nagoya mission quickly approaching, the members of Shinoa squad continue to work towards fully mastering their weapons, while learning how to improve their teamwork. Yuuichirou must gain the power he needs to slay the nobles and save his best friend, before he succumbs to the demon of the Cursed Gear.

[Written by MAL Rewrite]'),
(2028677, 'Yamada-kun to 7-nin no Majo', '山田くんと7人の魔女', 2, 3, '2015-04-12', 7.52, 256.0, 'When Ryuu Yamada entered high school, he wanted to turn over a new leaf and lead a productive school life. That is why he chose to attend Suzaku High School, where no one would know of his violent delinquent reputation. However, much to Ryuu''s dismay, he is soon bored; now a second year, Ryuu has reverted to his old ways—lazy with abysmal grades and always getting into fights.

One day, back from yet another office visit, Ryuu encounters Urara Shiraishi, a beautiful honors student. A misstep causes them both to tumble down the stairs, ending in an accidental kiss! The pair discover they can switch bodies with a kiss: an ability which will prove to be both convenient and troublesome.
 
Learning of their new power, Toranosuke Miyamura, a student council officer and the single member of the Supernatural Studies Club, recruits them for the club. Soon joined by Miyabi Itou, an eccentric interested in all things supernatural, the group unearths the legend of the Seven Witches of Suzaku High, seven female students who have obtained different powers activated by a kiss. The Supernatural Studies Club embarks on its first quest: to find the identities of all the witches.

[Written by MAL Rewrite]'),
(2010719, 'Boku wa Tomodachi ga Sukunai', '僕は友達が少ない', 2, 3, '2011-10-07', 7.13, 257.0, 'When Kodaka Hasegawa finds out that he will be transferring to a new school, he is determined to make a positive impression, and maybe even some friends. However, Kodaka discovers he is out of luck when he immediately gets labeled as a violent delinquent due to his blond hair and intimidating expression. Although a month has passed, Kodaka is still alone thanks to his notorious reputation. However, his life begins to change when he finds fellow loner Yozora Mikazuki talking to her imaginary friend in an empty classroom.

After sharing stories of their lonely high school life, Kodaka and Yozora decide to overcome the difficulties of making friends together by starting the Neighbor''s Club. Created for people who don''t have friends, daily activities involve learning social skills and how to fit in, which will hopefully allow them to make friends. Joined by the eroge-loving Sena Kashiwazaki, and other eccentric outcasts, Kodaka may finally have managed to find people he can call friends, in this club filled with hilarious oddballs.

[Written by MAL Rewrite]'),
(2024703, 'High School DxD BorN', 'ハイスクールD×D BorN', 2, 3, '2015-04-04', 7.41, 258.0, 'The Red Dragon Emperor, Issei Hyoudou, and the Occult Research Club are back in action as summer break comes for the students of Kuoh Academy. After their fight with Issei’s sworn enemy, Vali and the Chaos Brigade, it is clear just how inexperienced Rias Gremory''s team is. As a result, she and Azazel lead the club on an intense training regime in the Underworld to prepare them for the challenges that lie ahead.

While they slowly mature as a team, Issei will once again find himself in intimate situations with the girls of the Occult Research Club. Meanwhile, their adversaries grow stronger and more numerous as they rally their forces. And with the sudden appearance of Loki, the Evil God of Norse Mythology, the stage is set for epic fights and wickedly powerful devils in High School DxD BorN!

[Written by MAL Rewrite]'),
(2039597, 'Sword Art Online: Alicization - War of Underworld', 'ソードアート・オンライン アリシゼーション War of Underworld', 2, 3, '2019-10-13', 7.59, 259.0, 'Despite the defeat of Quinella—the pontifex of the Axiom Church—things have not seemed to calm down yet. Upon contacting the real world, Kazuto "Kirito" Kirigaya finds out that the Ocean Turtle—a mega-float controlled by Rath—was raided. Due to a sudden short-circuit caused by the raiders, Kirito''s fluctlight is damaged, leaving him comatose. Feeling insecure about the people at the Axiom Church, Alice brings the unconscious Kirito back to their hometown—Rulid Village, disregarding her banishment due to an unabsolved crime. Now, Alice is living an ordinary and peaceful life close by the village, wishing for Kirito to wake up.

However, tragedy strikes when Alice notices that the Dark Territory has already started to invade the Human Empire. Reassuming her previous alias, Alice Synthesis Thirty, she promises to defeat the Dark Territory in order to defend the world that Kirito and Eugeo worked so hard to protect.

[Written by MAL Rewrite]'),
(2018507, 'Free!', 'Free!', 2, 3, '2013-07-04', 7.32, 260.0, 'Haruka Nanase has a love for water and a passion for swimming. In elementary school, he competed in and won a relay race with his three friends Rin Matsuoka, Nagisa Hazuki, and Makoto Tachibana. After claiming victory at the tournament, the four friends went their separate ways. Years later, they reunite as high school students; however, Rin couldn''t care less about returning to the way things used to be. Not only does he attend a different school, but the sole thing important to him is proving that he is a better swimmer than Haruka.

After the bitter reunion, Haruka, Nagisa, and Makoto decide to form the Iwatobi High School Swim Club, but they will need a fourth member if they hope to take part in the upcoming tournament. Enter Rei Ryuugazaki, a former member of the track team whom Nagisa recruits. As the time to compete draws near, the four develop a close bond while training intensely to come out on top and settle things between Haruka and Rin once and for all.

[Written by MAL Rewrite]'),
(2037086, 'Kakegurui××', '賭ケグルイ××', 2, 3, '2019-01-09', 7.18, 261.0, 'As Yumeko Jabami''s fame grows and the reputation of the student council dwindles, Kirari Momobami decides to revolutionize the group. To this end, she announces an election for its next president. The rules are simple: each student in the school receives one chip. Whoever has the most chips by the end of thirty days becomes both the new president and the head of the Momobami clan.

Upon receiving news of this development, the Momobami branch families spring into action. Eleven transfer students arrive at Hyakkao Private Academy, each aiming to lead both the school and the Momobami clan. Equipped with unique talents, they will compete to get as many chips as possible—but their chips are not the only things on the line.

[Written by MAL Rewrite]'),
(2041389, 'Tonikaku Kawaii', 'トニカクカワイイ', 2, 3, '2020-10-03', 7.84, 263.0, 'Nasa Yuzaki is determined to leave his name in the history books. Ranking first in the national mock exam and aiming for a distinguished high school, he is certain that he has his whole life mapped out. However, fate is a fickle mistress. On his way home one snowy evening, Nasa''s eyes fall upon a peerless beauty across the street. Bewitched, Nasa tries to approach her—only to get blindsided by an oncoming truck. 

Thankfully, his life is spared due to the girl''s swift action. Bleeding by the side of an ambulance, he watches as the girl walks away under the moonlight—reminiscent of Princess Kaguya leaving for the moon. Refusing to let this chance meeting end, he forces his crippled body to chase after her and asks her out. Surprised by his foolhardiness and pure resolve, the girl accepts his confession under a single condition: they can only be together if he marries her!

[Written by MAL Rewrite]'),
(2054492, 'Kusuriya no Hitorigoto', '薬屋のひとりごと', 2, 3, '2023-10-22', 8.85, 263.0, 'Maomao, an apothecary''s daughter, has been plucked from her peaceful life and sold to the lowest echelons of the imperial court. Now merely a maid, Maomao settles into her new mundane life and hides her extensive knowledge of medicine in order to avoid any unwanted attention.

Not long after Maomao''s arrival, the emperor''s infant children inexplicably begin to experience grave symptoms—almost as if a curse has been cast. The curious Maomao easily solves the mystery and, to remain out of the limelight, attempts to leave an anonymous tip. Unfortunately, the dashing and perceptive eunuch Jinshi sees through it and manages to single her out.

In recognition of her talent, Maomao is promoted to lady-in-waiting for the emperor''s favorite concubine, Gyokuyou. As Maomao continues to remedy the numerous ailments afflicting the imperial court, her pharmaceutical expertise quickly proves indispensable.

[Written by MAL Rewrite]'),
(2002236, 'Toki wo Kakeru Shoujo', '時をかける少女', 2, 3, '2006-07-15', 8.09, 264.0, 'Makoto Konno is in her last year of high school, but is having a hard time deciding what to do with her future. In between enduring the pressure of her teachers and killing time with her best friends, Makoto''s life suddenly changes when she accidentally discovers that she is capable of literally leaping through time.

Toki wo Kakeru Shoujo follows Makoto as she plays around with her newfound power. However, she soon learns the hard way that every choice has a consequence, and time is a lot more complicated than it may seem.

[Written by MAL Rewrite]'),
(2001210, 'NHK ni Youkoso!', 'N・H・Kにようこそ！', 2, 3, '2006-07-10', 8.32, 265.0, 'Twenty-two-year-old college dropout Tatsuhiro Satou has been a hikikomori for almost four years now. In his isolation, he has come to believe in many obscure conspiracy theories, but there is one in particular which he holds unshakable faith in: the theory that the evil conspirator behind his shut-in NEET (Not in Employment, Education or Training) status is the Nihon Hikikomori Kyokai (NHK)—an evil and secret organization dedicated to fostering the spread of hikikomori culture.

NHK ni Youkoso! is a psychological dramedy that follows Tatsuhiro as he strives to escape from the NHK''s wicked machinations and the disease of self-wrought isolation, while struggling to even just leave his apartment and find a job. His unexpected encounter with the mysterious Misaki Nakahara might signal a reversal of fortune for Tatsuhiro, but with this meeting comes the inevitable cost of having to face his greatest fear—society.

[Written by MAL Rewrite]'),
(2000006, 'Trigun', 'トライガン', 2, 3, '1998-04-01', 8.22, 266.0, 'Vash the Stampede is the man with a $$60,000,000,000 bounty on his head. The reason: he''s a merciless villain who lays waste to all those that oppose him and flattens entire cities for fun, garnering him the title "The Humanoid Typhoon." He leaves a trail of death and destruction wherever he goes, and anyone can count themselves dead if they so much as make eye contact—or so the rumors say. In actuality, Vash is a huge softie who claims to have never taken a life and avoids violence at all costs.

With his crazy doughnut obsession and buffoonish attitude in tow, Vash traverses the wasteland of the planet Gunsmoke, all the while followed by two insurance agents, Meryl Stryfe and Milly Thompson, who attempt to minimize his impact on the public. But soon, their misadventures evolve into life-or-death situations as a group of legendary assassins are summoned to bring about suffering to the trio. Vash''s agonizing past will be unraveled and his morality and principles pushed to the breaking point.

[Written by MAL Rewrite]'),
(2043299, 'Wonder Egg Priority', 'ワンダーエッグ・プライオリティ', 2, 3, '2021-01-13', 7.54, 267.0, 'Following the suicide of her best and only friend, Koito Nagase, Ai Ooto is left grappling with her new reality. With nothing left to live for, she follows the instructions of a mysterious entity and gets roped into purchasing an egg, or specifically, a Wonder Egg.

Upon breaking the egg in a world that materializes during her sleep, Ai is tasked with saving people from the adversities that come their way. In doing so, she believes that she has moved one step closer to saving her best friend. With this dangerous yet tempting opportunity in the palms of her hands, Ai enters a place where she must recognize the relationship between other people''s demons and her own.

As past trauma, unforgettable regrets, and innate fears hatch in the bizarre world of Wonder Egg Priority, a young girl discovers the different inner struggles tormenting humankind and rescues them from their worst fears.

[Written by MAL Rewrite]'),
(2024415, 'Kuroko no Basket 3rd Season', '黒子のバスケ', 2, 3, '2015-01-11', 8.29, 268.0, 'Seirin prepares to face major obstacles on their path to winning the Winter Cup, including the teams each possessing a member of the Generation of Miracles. Kuroko goes head-to-head with his old teammates once more as he attempts to show them that individual skill is not the only way to play basketball. His firm belief that his form of basketball, team play, is the right way to play the sport will clash with the talents of a perfect copy and an absolute authority.

While Kuroko tries to prove that his basketball is "right," he and the rest of Seirin High ultimately have one goal: to win the Winter Cup and overcome the strength of the Generation of Miracles, who have long dominated the scene of middle and high school basketball.

[Written by MAL Rewrite]'),
(2032542, 'Sakamoto desu ga?', '坂本ですが？', 2, 3, '2016-04-08', 7.54, 269.0, 'Sophisticated, suave, sublime; all words which describe the exceedingly handsome and patently perfect Sakamoto. Though it is only his first day in high school, his attractiveness, intelligence, and charm already has the girls swooning and the guys fuming with jealousy. No one seems able to derail him, as all attempts at tripping him up are quickly foiled. His sangfroid is indomitable, his wits peerless. Will any of Sakamoto''s classmates, or even teachers, be able to reach his level of excellence? Probably not, but they just might learn a thing or two trying...

[Written by MAL Rewrite]'),
(2037982, 'Domestic na Kanojo', 'ドメスティックな彼女', 2, 3, '2019-01-12', 6.61, 270.0, 'In their teenage years, few things can hurt people more than the heartaches that come with unrequited love. Such is the case for Natsuo Fujii, who has found himself entranced by his school''s ever-cheerful teacher Hina. Deflated by this unreachable desire, Natsuo humors his friends and attends a mixer. There he meets Rui, a girl whose lack of excitement rivals that of himself. After bonding over their mutual awkwardness, Rui takes Natsuo to her house and asks him to have sex with her, hoping that the experience will stop her friends from treating her like a clueless child. With his hopeless feelings towards Hina still on his mind, Natsuo hesitantly agrees.

Equally unfulfilled by their "first times," the two decide to part ways as strangers. However, before he even has a chance to process this experience, Natsuo''s father drops a major bombshell: he is getting remarried, and his new wife Tsukiko Tachibana is coming over now to meet Natsuo. As if that was not enough of a shock, her daughters—and, in turn, Natsuo''s new sisters—are Hina and Rui Tachibana, the woman he''s in love with and the girl with whom he shared his first night. Now, Natsuo must come to terms with the feelings he has for his step-siblings as his eyes open to a darker side of love.

[Written by MAL Rewrite]'),
(2049918, 'Boku no Hero Academia 6th Season', '僕のヒーローアカデミア', 2, 3, '2022-10-01', 8.22, 271.0, 'With Tomura Shigaraki at its helm, the former Liberation Army is now known as the Paranormal Liberation Front. This organized criminal group poses an immense threat to the Hero Association, not only because of its sheer size and strength, but also the overpowering quirks of Jin "Twice" Bubaigawara and Gigantomachia.

As new intel from the covert hero Keigo "Hawks" Takami confirms that Shigaraki is nowhere to be seen, the Hero Association decides to strike the enemy headquarters with a surprise attack using the entirety of its assets—and the UA students find themselves on the battlefield once again. As the fight rages on, the unsuspecting villains must regroup and push back, but the brave heroes are determined to eradicate every last one of them.

[Written by MAL Rewrite]'),
(2033506, 'Ao no Exorcist: Kyoto Fujouou-hen', '青の祓魔師 京都不浄王篇', 2, 3, '2017-01-07', 7.34, 272.0, 'The ExWire of True Cross Academy are beset with shock and fear in the aftermath of discovering that one of their own classmates, Rin Okumura, is the son of Satan. But for the moment, they have more pressing concerns than that of Rin''s parentage: the left eye of the Impure King, a powerful demon, has been stolen from the academy''s Deep Keep. After an attempt is made to steal the right eye in Kyoto as well, Rin and the other ExWires are sent to investigate the mystery behind the Impure King and the ultimate goal of the thief.

While this mission has them cooperating for the time being, Rin has never felt more distant from his fellow exorcists. In his attempt to reconcile with them, he undergoes specialized training to control his dark power. However, when the right eye is stolen not long after their arrival, the unthinkable threat of a traitor amongst them leaves them in need of all the power they can get.

[Written by MAL Rewrite]'),
(2038329, 'Seishun Buta Yarou wa Yumemiru Shoujo no Yume wo Minai', '青春ブタ野郎はゆめみる少女の夢を見ない', 2, 3, '2019-06-15', 8.59, 274.0, 'Six months ago, Sakuta Azusagawa had a chance encounter with a bunny girl in a library. Ever since then, he''s been blissfully happy with his girlfriend: Mai Sakurajima, that same bunny girl. However, the reappearance of his mysterious first crush, the now-adult Shouko Makinohara, adds a new complication to his relationship with Mai. To make matters worse, he then encounters a middle school Shouko in the hospital, suffering from a grave illness. Mysteriously, his old scars begin throbbing whenever he''s near her.

With Shouko''s bizarre situation somehow revolving around him, Sakuta will need to come to terms with his own conflicting feelings, for better or worse. With a girl''s life in his hands, just what can he do?

[Written by MAL Rewrite]'),
(2013125, 'Shinsekai yori', '新世界より', 2, 3, '2012-09-29', 8.24, 272.0, 'In the year 2011, a small percentage of humans began manifesting psychokinetic abilities known as "Cantus." Over a millennium later, in the small town of Kamisu 66, Saki Watanabe is the last of her friends to awaken her powers and join the Sage Academy, a school for psychics like her. Although everyone at the institution has Cantus, they are not all equal; shortly after Saki enrolls, one of her classmates who is regarded as being weaker than the others suddenly disappears.

Walking home one day with her friends—the determined Maria Akizuki, the intelligent Shun Aonuma, the observant Satoru Asahina, and the timid Mamoru Itou—she comes across two unfamiliar creatures known as "Monster Rats." These beings resemble moles and worship those with Cantus as gods. As a result, when Saki uses her abilities to save one from trouble, she is met with exceptional gratitude.

Now unsure about the Monster Rats'' place in society, Saki and her friends find out about another disappearance. As time passes, they slowly look for answers to the mysteries that surround them and begin to realize that this seemingly "perfect" new world masks humanity''s dark past.

[Written by MAL Rewrite]'),
(2000437, 'Perfect Blue', 'パーフェクトブルー', 2, 3, '1998-02-28', 8.56, 274.0, 'J-pop idol group CHAM! has spent the last two years entertaining its fans. Sadly, all good things must come to an end, and CHAM! must see one of its members, Mima Kirigoe, leave the group to pursue her acting career. While Mima''s choice is met with a mixed response, she hopes her fans will continue to support her.

However, Mima''s life begins to change drastically after her departure from the group. Wanting to shed her pop-idol image, she takes on a role in a crime drama series, and her career as an actress gradually becomes more demanding and taxing for both Mima and her manager, Rumi Hidaka. To add to Mima''s growing unease, an obsessed fan who is incapable of accepting that Mima has quit being an innocent idol, begins stalking her; a new anonymous website begins to impersonate her life with intricate detail; and CHAM! also appears to be doing better without her. One by one, each disturbing development drives Mima to become increasingly unhinged and unable to distinguish reality from fantasy.

[Written by MAL Rewrite]'),
(2039547, 'Yahari Ore no Seishun Love Comedy wa Machigatteiru. Kan', 'やはり俺の青春ラブコメはまちがっている。完', 2, 3, '2020-07-10', 8.35, 276.0, 'Resolved to become a more independent person, Yukino Yukinoshita decides to smoothen things out with her parents, and the first step toward achieving that goal is to prove herself.

As graduation draws closer for the third-year students, Iroha Isshiki—the president of the student council—requests a graduation prom in collaboration with the Volunteer Service Club. Yukino accepts this request of her own volition, hoping to use it as a chance to demonstrate her self-reliance, but what lies ahead of her may prove to be a hard hurdle to cross.

Yahari Ore no Seishun Love Comedy wa Machigatteiru. Kan revolves around the graduation prom as emotions are poured into the preparations for the event. At the same time, a chance for the Volunteer Service Club members to better understand each other presents itself. And thus, Hachiman Hikigaya''s hectic and bittersweet high school life begins to draw to a close.

[Written by MAL Rewrite]'),
(2036882, 'Arifureta Shokugyou de Sekai Saikyou', 'ありふれた職業で世界最強', 2, 3, '2019-07-08', 6.72, 277.0, 'The ordinary life of 17-year-old otaku Hajime Nagumo is disrupted when he and his classmates are summoned to a fantasy world and tasked with saving mankind. While his classmates are gifted with impressive abilities useful in combat, Hajime is belittled for only gaining an inferior transmutation skill that lacks any real offensive power. 

During an expedition in the Great Orcus Labyrinth, Hajime is betrayed by one of his classmates, plummeting him to the bottom of an abyss. Though he survives the fall, Hajime is faced with menacing monsters and misfortunes that send him spiraling into a grim nightmare. Desperate to live and return home one day, he resolves to fight for his survival—only to meet an imprisoned vampire he names Yue, who is also seeking to escape the labyrinth. Taking an interest in him, Yue and a few others along the way accompany Hajime on his journey to find a way back home, while steadily transforming from commonplace to the world''s strongest. 

[Written by MAL Rewrite]'),
(2039783, '5-toubun no Hanayome ∬', '五等分の花嫁∬', 2, 3, '2021-01-08', 8.0, 278.0, 'Through their tutor Fuutarou Uesugi''s diligent guidance, the Nakano quintuplets'' academic performance shows signs of improvement, even if their path to graduation is still rocky. However, as they continue to cause various situations that delay any actual tutoring, Fuutarou becomes increasingly involved with their personal lives, further complicating their relationship with each other.

On another note, Fuutarou slowly begins to realize the existence of a possible connection between him and the past he believes to have shared with one of the five girls. With everyone''s feelings beginning to develop and overlap, will they be able to keep their bond strictly to that of a teacher and his students—or will it mature into something else entirely?

[Written by MAL Rewrite]'),
(2036896, 'Boku no Hero Academia the Movie 1: Futari no Hero', '僕のヒーローアカデミア THE MOVIE ～2人の英雄（ヒーロー）～', 2, 3, '2018-08-03', 7.52, 279.0, 'U.A. High School''s students of Class 1-A have made it to summer break. Izuku Midoriya accompanies his mentor All Might to a celebratory superhero festival on I-Island, an isolated patch of land dedicated to researching Quirks and everything else associated with the hero business. Midoriya is granted the opportunity to meet All Might''s friend Dave and Dave''s daughter Melissa, two talented hero equipment engineers. He also encounters his classmates, most of whom have been given the opportunity to spend part of their summer break at the festival.

However, a mysterious squad of villains infiltrates I-Island, and it is up to Midoriya and his friends to confront them, using their developing Quirks to fight off the new enemy and uncover a treacherous plot.

[Written by MAL Rewrite]'),
(2032951, 'Rokudenashi Majutsu Koushi to Akashic Records', 'ロクでなし魔術講師と禁忌教典', 2, 3, '2017-04-04', 7.11, 280.0, 'The Alzano Empire is home to one of the most distinguished magic schools in the world: the Alzano Imperial Magic Academy. Here, ambitious young students undergo training to become competent magicians. Sistine Fibel—a stern noble girl—and her bright-eyed best friend Rumia Tingel attend the Academy, determined to cultivate their magical skills.

However, their world is thrown for a loop when their favorite teacher suddenly retires and the enigmatic Glenn Radars replaces him. His lazy and indifferent attitude toward life and magic quickly puts him at odds with his class. What''s more, nefarious forces hidden within the empire''s walls start to become active, and Sistine, Rumia, and Glenn find themselves caught up in their schemes.

Rokudenashi Majutsu Koushi to Akashic Records follows Sistine, who is captivated by a mysterious floating Sky Castle; Rumia, who is haunted by a troubled past; and Glenn, who may be more than meets the eye. Though completely different on the surface, they are inexplicably bound together by a thread of fate.

[Written by MAL Rewrite]');

INSERT IGNORE INTO content
(content_id, title, original_title, type_id, source_id, release_date, rating, popularity, description)
VALUES
(2031859, 'Hai to Gensou no Grimgar', '灰と幻想のグリムガル', 2, 3, '2016-01-11', 7.66, 281.0, 'Fear, survival, instinct. Thrown into a foreign land with nothing but hazy memories and the knowledge of their name, they can feel only these three emotions resonating deep within their souls. A group of strangers is given no other choice than to accept the only paying job in this game-like world—the role of a soldier in the Reserve Army—and eliminate anything that threatens the peace in their new world, Grimgar.

When all of the stronger candidates join together, those left behind must create a party together to survive: Manato, a charismatic leader and priest; Haruhiro, a nervous thief; Yume, a cheerful hunter; Shihoru, a shy mage; Moguzo, a kind warrior; and Ranta, a rowdy dark knight. Despite its resemblance to one, this is no game—there are no redos or respawns; it is kill or be killed. 

It is now up to this ragtag group of unlikely fighters to survive together in a world where life and death are separated only by a fine line. 

[Written by MAL Rewrite]'),
(2014467, 'K', 'K', 2, 3, '2012-10-05', 7.42, 282.0, '"Kings" are individuals who have been bestowed with incredible supernatural powers and granted the ability to recruit others into their clans. Protecting the lives and honor of their clansmen is an integral part of the Kings'' duties. After a video depicting the heinous murder of a Red Clansman spreads virally, the unassuming student Yashiro Isana is accused of homicide. Now, a manhunt is underway for his head, bringing him into contact with the infamous "Black Dog" Kurou Yatogami—a skilled swordsman and martial artist determined to follow the wishes of his late master, the Seventh King.

Meanwhile, the current Red King, Mikoto Suou, faces his own imminent demise as the search for Yashiro narrows. But during Yashiro''s struggle to prove his innocence, a greater conspiracy is unraveling behind the scenes; clouds begin to appear in his memory, and close friends start to question his very existence. What began as a simple murder is now leading towards a full blown war between Kings with the very fate of the world at stake. 

[Written by MAL Rewrite]'),
(2030307, 'Monster Musume no Iru Nichijou', 'モンスター娘のいる日常', 2, 3, '2015-07-08', 6.92, 283.0, 'With his parents abroad, Kimihito Kurusu lived a quiet, unremarkable life alone until monster girls came crowding in! This alternate reality presents cutting-edge Japan, the first country to promote the integration of non-human species into society. After the incompetence of interspecies exchange coordinator Agent Smith leaves Kimihito as the homestay caretaker of a Lamia named Miia, the newly-minted "Darling" quickly attracts girls of various breeds, resulting in an ever-growing harem flush with eroticism and attraction.

Unfortunately for him and the ladies, sexual interactions between species is forbidden by the Interspecies Exchange Act! The only loophole is through an experimental marriage provision. Kimihito''s life becomes fraught with an abundance of creature-specific caveats and sensitive interspecies law as the passionate, affectionate, and lusty women hound his every move, seeking his romantic and sexual affections. With new species often appearing and events materializing out of thin air, where Kimihito and his harem go is anyone''s guess!

[Written by MAL Rewrite]'),
(2051096, 'Youkoso Jitsuryoku Shijou Shugi no Kyoushitsu e 2nd Season', 'ようこそ実力至上主義の教室へ 2nd Season', 2, 3, '2022-07-04', 8.05, 284.0, 'Life back on the cruise following the Island Special Examination is anything but smooth sailing. Almost immediately after their return, the first-year students of Tokyo Metropolitan Advanced Nurturing High School face yet another special exam, with both class and individual points on the line.

In addition to the complicated ruleset, more issues arise in the form of Kakeru Ryuuen and Kei Karuizawa. Angered by the previous test''s outcome, Ryuuen is dead set on outdoing every class in the new challenge using any means necessary. Meanwhile, Karuizawa, a crucial pillar of Class D, is close to crumbling under the pressure of her past.

The stage is now set for Kiyotaka Ayanokouji to once again—using the full extent of his planning, foresight, and ruthless manipulation—steer Class D to victory as dangerously close enemy forces try to bring it down.

[Written by MAL Rewrite]'),
(2031798, 'Kiznaiver', 'キズナイーバー', 2, 3, '2016-04-09', 7.37, 285.0, 'Katsuhira Agata is a quiet and reserved teenage boy whose sense of pain has all but vanished. His friend, Chidori Takashiro, can only faintly remember the days before Katsuhira had undergone this profound change. Now, his muffled and complacent demeanor make Katsuhira a constant target for bullies, who exploit him for egregious sums of money. But their fists only just manage to make him blink, as even emotions are far from his grasp.

However, one day Katsuhira, Chidori, and four other teenagers are abducted and forced to join the Kizuna System as official "Kiznaivers." Those taking part are connected through pain: if one member is injured, the others will feel an equal amount of agony. These individuals must become the lab rats and scapegoats of an incomplete system designed with world peace in mind. With their fates literally intertwined, the Kiznaivers must expose their true selves to each other, or risk failing much more than just the Kizuna System.

[Written by MAL Rewrite]'),
(2018671, 'Chuunibyou demo Koi ga Shitai! Ren', '中二病でも恋がしたい！戀', 2, 3, '2014-01-09', 7.55, 286.0, 'The awkward lovebirds, Yuuta Togashi and Rikka Takanashi are now living together as they enter a new school year, but their adorable relationship remains stagnant. Yuuta struggles to adapt to having a chuuni girlfriend while the gang—Sanae Dekomori, Shinka Nibutani and Kumin Tsuyuri—are still keeping up with their quirks despite having advanced a grade. Making matters worse, another chuuni girl from Yuuta''s middle school, Satone Shichimiya, appears...

With the various events revolving around Yuuta, will he be able to develop his relationship with Rikka?

[Written by MAL Rewrite]'),
(2037210, 'Isekai Maou to Shoukan Shoujo no Dorei Majutsu', '異世界魔王と召喚少女の奴隷魔術', 2, 3, '2018-07-05', 6.81, 287.0, 'When it comes to the fantasy MMORPG Cross Reverie, none can match the power of the Demon King Diablo. Possessing the game''s rarest artifacts and an unrivaled player level, he overpowers all foolish enough to confront him. But despite his fearsome reputation, Diablo''s true identity is Takuma Sakamoto, a shut-in gamer devoid of any social skills. Defeating hopeless challengers day by day, Takuma cares about nothing else but his virtual life—that is, until a summoning spell suddenly transports him to another world where he has Diablo''s appearance! 

In this new world resembling his favorite game, Takuma is greeted by the two girls who summoned him: Rem Galeu, a petite Pantherian adventurer, and Shera L. Greenwood, a busty Elf summoner. They perform an Enslavement Ritual in an attempt to subjugate him, but the spell backfires and causes them to become his slaves instead. With the situation now becoming more awkward than ever, Takuma decides to accompany the girls in finding a way to unbind their contract while learning to adapt to his new existence as the menacing Demon King.

[Written by MAL Rewrite]'),
(2039701, 'Nanatsu no Taizai: Kamigami no Gekirin', '七つの大罪 神々の逆鱗', 2, 3, '2019-10-09', 6.47, 288.0, 'After saving the Kingdom of Liones from the 10 Commandments, Meliodas and the Seven Deadly Sins are enjoying their time off. However, things aren''t as peaceful as they seem, as the Sins are put through various trials to become strong enough to defeat the 10 Commandments and to overcome their past trauma.

With help from past figures, the Sins are tasked with defeating the 10 Commandments and putting an end to their evil plans that began ten thousand years ago. The Sins begin to uncover the truth about each other, as well as those who stood before them. With this knowledge in hand, the battle against the 10 Commandments has only just begun.

Nanatsu no Taizai: Kamigami no Gekirin continues to follow the Seven Deadly Sins and those that they meet on their journey. Through their adventures, they realize that their actions have had greater consequences on the present than they could have ever expected.

[Written by MAL Rewrite]'),
(2052211, 'Mashle', 'マッシュル-MASHLE-', 2, 3, '2023-04-08', 7.61, 289.0, 'In this magical world, one is easily identified as having magical abilities by a distinctive mark on their face. Those unable to practice magic are swiftly exterminated to maintain the magical integrity of society. However, deep within a forest lies an anomaly in Mash Burnedead, who can be found pumping iron with one arm and lifting a cream puff with the other. This aloof boy with superhuman strength—but no magical abilities—leads a quiet life with his father, far removed from society.

Mash''s peace is soon disturbed when the authorities discover his lack of magical powers. They issue him an ultimatum: compete to become a Divine Visionary, which would force everyone to accept him, or be persecuted forever. To protect his family, he enrolls in the prestigious Easton Magic Academy, which only the most elite and gifted students are allowed to attend. Now, Mash must overcome his shortcomings as a magic-less being and surpass the other students—relying solely on his muscles.

[Written by MAL Rewrite]'),
(2032998, '91 Days', '91Days', 2, 3, '2016-07-09', 7.83, 290.0, 'As a child living in the town of Lawless, Angelo Lagusa has witnessed a tragedy: his parents and younger brother have been mercilessly slaughtered by the Vanetti mafia family. Losing everything he holds dear, he leaves both his name and hometown behind, adopting the new identity of Avilio Bruno.

Seven years later, Avilio finally has his chance for revenge when he receives a mysterious letter prompting him to return to Lawless. Obliging, he soon encounters the Vanetti don''s son, Nero, and seeks to befriend him using the skills he has quietly honed for years.

Set during the Prohibition era, 91 Days tells the story of Avilio''s dark, bloodstained path to vengeance, as he slowly ends each of the men involved in the killing of his family.

[Written by MAL Rewrite]'),
(2047917, 'Bocchi the Rock!', 'ぼっち・ざ・ろっく！', 2, 3, '2022-10-09', 8.73, 291.0, 'Yearning to make friends and perform live with a band, lonely and socially anxious Hitori "Bocchi" Gotou devotes her time to playing the guitar. On a fateful day, Bocchi meets the outgoing drummer Nijika Ijichi, who invites her to join Kessoku Band when their guitarist, Ikuyo Kita, flees before their first show. Soon after, Bocchi meets her final bandmate—the cool bassist Ryou Yamada. 

Although their first performance together is subpar, the girls feel empowered by their shared love for music, and they are soon rejoined by Kita. Finding happiness in performing, Bocchi and her bandmates put their hearts into improving as musicians while making the most of their fleeting high school days.

[Written by MAL Rewrite]'),
(2000270, 'Hellsing', 'Hellsing [ヘルシング]', 2, 3, '2001-10-11', 7.5, 292.0, 'Hellsing, an organization specializing in dealing with supernatural threats, is called in to eliminate a vampire that is turning the villagers of Cheddar into ghouls. To put an end to this, the leader of the organization, Sir Integra Fairbrook Wingates Hellsing, dispatches her most formidable asset: a powerful vampire known as Alucard.

Armed with only a single handgun, Alucard wreaks havoc on the monsters plaguing Cheddar. However, a young police officer, Seras Victoria, gets caught up in the chaos and becomes mortally wounded as a result. Taking pity on the girl, Alucard gives her a choice: die as a human or live on as a vampire. Seras accepts his offer and begins a new life as a member of Hellsing.

Though it was her decision, Seras struggles with the fact that she is no longer human. Nevertheless, she must embrace being a creature of the night soon if she wants to survive on the front lines in the fight between humans and the supernatural.

[Written by MAL Rewrite]'),
(2034902, 'Tsurezure Children', '徒然チルドレン', 2, 3, '2017-07-04', 7.53, 293.0, 'Young love—it takes many unique and fascinating forms that flourish as children begin to mature into adults. From being unable to confess to not knowing what real love actually feels like, various obstacles can arise when learning about romantic attraction for the first time. But underneath all that, young love is something truly beautiful to behold, leading to brand new experiences for those young and in love.

Tsurezure Children depicts various scenarios of young love coming to fruition, along with the struggles and joys that it entails.

[Written by MAL Rewrite]'),
(2000877, 'Nana', 'NANA [ナナ]', 2, 3, '2006-04-05', 8.58, 294.0, 'Departing from their respective hometowns, two young women with identical names are brought together in their pursuit of new beginnings. With their hearts set on going to Tokyo, Nana Komatsu dreams about blissful love, while Nana Osaki aims for a successful music career.

The former has a cheerful and friendly nature, but her naivety has steered her romantic life astray until she meets her dependable boyfriend—Shouji Endo. Without letting herself be dismayed by Shouji''s decision to study in Tokyo, Nana works hard to earn enough money and follow him there. Meanwhile, her namesake is a solitary punk vocalist whose impassioned romance with her band''s bassist, Ren Honjou, comes to a sudden end. Though heartbroken, Nana bravely looks forward and travels to the capital with the ambition of becoming a recognized artist.

Shortly after they arrive in Tokyo, the girls cross paths again due to an unexpected coincidence that ultimately leads them to live under the same roof. As they grow closer, the two strive to support one another amid their struggles to forge a future for themselves.

[Written by MAL Rewrite]'),
(2031765, 'Sword Art Online Movie: Ordinal Scale', '劇場版 ソードアート・オンライン -オーディナル・スケール-', 2, 3, '2017-02-18', 7.56, 295.0, 'In 2026, four years after the infamous Sword Art Online incident, a revolutionary new form of technology has emerged: the Augma, a device that utilizes an Augmented Reality system. Unlike the Virtual Reality of the NerveGear and the Amusphere, it is perfectly safe and allows players to use it while they are conscious, creating an instant hit on the market. The most popular application for the Augma is the game Ordinal Scale, which immerses players in a fantasy role-playing game with player rankings and rewards.

Following the new craze, Kirito''s friends dive into the game, and despite his reservations about the system, Kirito eventually joins them. While at first it appears to be just fun and games, they soon find out that the game is not all that it seems...

[Written by MAL Rewrite]'),
(2058567, 'Ore dake Level Up na Ken Season 2: Arise from the Shadow', '俺だけレベルアップな件 Season 2 -Arise from the Shadow-', 2, 3, '2025-01-05', 8.54, 296.0, 'Sung Jin-Woo, dubbed the weakest hunter of all mankind, grows stronger by the day with the supernatural powers he has gained. However, keeping his skills hidden becomes more difficult as dungeon-related incidents pile up around him.

When Jin-Woo and a few other low-ranked hunters are the only survivors of a dungeon that turns out to be a bigger challenge than initially expected, he draws attention once again, and hunter guilds take an increased interest in him. Meanwhile, a strange hunter who has been lost for ten years returns with a dire warning about an upcoming catastrophic event. As the calamity looms closer, Jin-Woo must continue leveling up to make sure nothing stops him from reaching his ultimate goal—saving the life of his mother.

[Written by MAL Rewrite]'),
(2055701, 'Kimetsu no Yaiba: Hashira Geiko-hen', '鬼滅の刃 柱稽古編', 2, 3, '2024-05-12', 8.02, 298.0, 'After a series of mighty clashes with Upper Rank Demons, the Ubuyashiki clan prepares for one last battle with the hellish forces of Muzan Kibutsuji. In order to finally defeat the Demon leader once and for all, the clan devises a training camp for the Demon Slayer Corps, one led by the remaining Hashira—the most elite warriors in the organization. Each Hashira forms a specialized exercise that will hone both their own abilities and the skills of the ordinary soldiers.

Tanjirou Kamado, a boy at the heart of the brewing conflict, recovers from wounds received in a recent fight. While his half-Demon sister Nezuko is studied by researchers like Shinobu Kochou, Tanjirou embarks to train with the Hashira, seeking mastery in each of their assigned areas of expertise to be best prepared for the coming war—skills vital to Tanjirou, as he has vowed to be the very warrior who will eliminate Muzan for good.

[Written by MAL Rewrite]'),
(2050346, 'Yofukashi no Uta', 'よふかしのうた', 2, 3, '2022-07-08', 7.95, 297.0, 'Kou Yamori is an average middle school student who struggles with grasping the complex concept of love. Because he sees little sense in surrendering to the norm, he soon stops going to school. Plagued with insomnia due to his idleness, Kou begins roaming the lonesome streets at night.

One night, Kou encounters a bizarre girl named Nazuna Nanakusa who believes that people stay awake during the night because they are dissatisfied with how they spent their day and cannot rest until they release their inhibitions. Nazuna offers to help Kou with his sleep issues and invites him over to her place, where she convinces him to share a futon with her. Feeling uncomfortable, Kou only pretends to doze off—which is when Nazuna suddenly bites his neck, revealing herself to be a vampire!

While Kou thinks the bite will turn him into a vampire, the specifics of transforming are not that simple. In order to change, he must be bitten by someone he truly loves. Ready to let go of his dreary mortal life, Kou decides on a new goal: he will fall in love with Nazuna and become a vampire himself.

[Written by MAL Rewrite]'),
(2011597, 'Nisemonogatari', '偽物語', 2, 3, '2012-01-08', 8.12, 299.0, 'Koyomi Araragi has recently survived a vampire attack and met several girls plagued by supernatural entities. On top of all this, he wakes up one morning to find himself kidnapped and tied up by his girlfriend Hitagi Senjougahara. Araragi''s sister Karen has run afoul of Deishuu Kaiki, a swindler who once conned Senjougahara''s family. As a result, Senjougahara has imprisoned Araragi to keep him safe from the devious Kaiki. But when Araragi receives a frantic message from Karen, he sets out to rescue her.

Along with Karen''s troubles, Tsukihi, Araragi''s other sister, faces issues of her own. And when two mysterious women step into their lives, not even Araragi can anticipate their true goals, nor the catastrophic truths about his family soon to be revealed.

[Written by MAL Rewrite]'),
(2036949, 'Shokugeki no Souma: San no Sara - Tootsuki Ressha-hen', '食戟のソーマ 餐ノ皿 遠月列車篇', 2, 3, '2018-04-09', 7.93, 300.0, 'A dark age of cooking befalls Tootsuki Culinary Academy. With the Elite Ten''s devastating coup d''état, Azami Nakiri is now the director of the prestigious school. Students must now conform to Azami''s ideology of "true gourmet food" and are forbidden to express creativity, or else face expulsion.

However, Souma Yukihira and the members of the Polar Star Dormitory refuse to accept these changes. Aided by other rebellious first-years, including the tenth seat, Erina Nakiri, Souma and his allies band together to fight off supporters of Azami''s regime. But corrupt instructors and the menacing Central organization stand in their way, and so they must work together, harder than ever before, to survive every underhanded plot designed to banish them from the school.

[Written by MAL Rewrite]');

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2016498, 28, 1.0),
(2016498, 11, 1.0),
(2016498, 2, 1.0),
(2016498, 21, 1.0),
(2016498, 22, 1.0),
(2016498, 13, 1.0),
(2016498, 16, 1.0),
(2001535, 18, 1.0),
(2001535, 21, 1.0),
(2005114, 28, 1.0),
(2005114, 10, 1.0),
(2005114, 2, 1.0),
(2005114, 18, 1.0),
(2005114, 13, 1.0),
(2030276, 28, 1.0),
(2030276, 8, 1.0),
(2038000, 28, 1.0),
(2038000, 11, 1.0),
(2038000, 18, 1.0),
(2038000, 24, 1.0),
(2031964, 28, 1.0),
(2031964, 11, 1.0),
(2011757, 28, 1.0),
(2011757, 10, 1.0),
(2011757, 18, 1.0),
(2011757, 9, 1.0),
(2011061, 28, 1.0),
(2011061, 10, 1.0),
(2011061, 18, 1.0),
(2000020, 28, 1.0),
(2000020, 10, 1.0),
(2000020, 18, 1.0),
(2022319, 28, 1.0),
(2022319, 18, 1.0),
(2022319, 22, 1.0),
(2022319, 21, 1.0),
(2040748, 28, 1.0),
(2040748, 11, 1.0),
(2040748, 18, 1.0),
(2032281, 11, 1.0),
(2032281, 2, 1.0),
(2025777, 28, 1.0),
(2025777, 2, 1.0),
(2025777, 21, 1.0),
(2025777, 22, 1.0),
(2025777, 13, 1.0),
(2025777, 16, 1.0),
(2009253, 2, 1.0),
(2009253, 20, 1.0),
(2009253, 21, 1.0),
(2001735, 28, 1.0),
(2001735, 10, 1.0),
(2001735, 18, 1.0),
(2033486, 28, 1.0),
(2033486, 11, 1.0),
(2000021, 28, 1.0),
(2000021, 10, 1.0),
(2000021, 18, 1.0),
(2035760, 28, 1.0),
(2035760, 2, 1.0),
(2035760, 21, 1.0),
(2035760, 22, 1.0),
(2035760, 13, 1.0),
(2035760, 16, 1.0),
(2028851, 11, 1.0),
(2028851, 2, 1.0),
(2038524, 28, 1.0),
(2038524, 2, 1.0),
(2038524, 21, 1.0),
(2038524, 22, 1.0),
(2038524, 13, 1.0),
(2038524, 16, 1.0),
(2019815, 8, 1.0),
(2019815, 18, 1.0),
(2019815, 27, 1.0),
(2001575, 11, 1.0),
(2001575, 2, 1.0),
(2001575, 20, 1.0),
(2001575, 13, 1.0),
(2031240, 2, 1.0),
(2031240, 18, 1.0),
(2031240, 21, 1.0),
(2023273, 2, 1.0),
(2023273, 9, 1.0),
(2023273, 11, 1.0),
(2036456, 28, 1.0),
(2036456, 11, 1.0),
(2004224, 2, 1.0),
(2004224, 9, 1.0),
(2004224, 11, 1.0),
(2032182, 28, 1.0),
(2032182, 8, 1.0),
(2032182, 18, 1.0),
(2020507, 28, 1.0),
(2020507, 18, 1.0),
(2031043, 21, 1.0),
(2040028, 28, 1.0),
(2040028, 2, 1.0),
(2040028, 21, 1.0),
(2040028, 22, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2040028, 13, 1.0),
(2040028, 16, 1.0),
(2022199, 28, 1.0),
(2022199, 18, 1.0),
(2022199, 22, 1.0),
(2024833, 28, 1.0),
(2024833, 8, 1.0),
(2024833, 11, 1.0),
(2023755, 28, 1.0),
(2023755, 10, 1.0),
(2023755, 18, 1.0),
(2000269, 28, 1.0),
(2000269, 10, 1.0),
(2000269, 18, 1.0),
(2006547, 2, 1.0),
(2006547, 18, 1.0),
(2006547, 11, 1.0),
(2020583, 30, 1.0),
(2020583, 11, 1.0),
(2020583, 14, 1.0),
(2037779, 21, 1.0),
(2037779, 16, 1.0),
(2030831, 10, 1.0),
(2030831, 8, 1.0),
(2030831, 18, 1.0),
(2010620, 28, 1.0),
(2010620, 18, 1.0),
(2010620, 21, 1.0),
(2010620, 22, 1.0),
(2010620, 16, 1.0),
(2021881, 28, 1.0),
(2021881, 10, 1.0),
(2021881, 18, 1.0),
(2021881, 9, 1.0),
(2000001, 28, 1.0),
(2000001, 11, 1.0),
(2000001, 20, 1.0),
(2009919, 28, 1.0),
(2009919, 18, 1.0),
(2009919, 11, 1.0),
(2022535, 28, 1.0),
(2022535, 22, 1.0),
(2022535, 20, 1.0),
(2022535, 21, 1.0),
(2000030, 17, 1.0),
(2000030, 11, 1.0),
(2000030, 2, 1.0),
(2000030, 20, 1.0),
(2000030, 21, 1.0),
(2000199, 10, 1.0),
(2000199, 11, 1.0),
(2000199, 18, 1.0),
(2033352, 2, 1.0),
(2044511, 28, 1.0),
(2044511, 18, 1.0),
(2044511, 22, 1.0),
(2037450, 2, 1.0),
(2037450, 9, 1.0),
(2037450, 18, 1.0),
(2037450, 11, 1.0),
(2038691, 10, 1.0),
(2038691, 8, 1.0),
(2002904, 11, 1.0),
(2002904, 2, 1.0),
(2002904, 20, 1.0),
(2002904, 13, 1.0),
(2037999, 8, 1.0),
(2037999, 9, 1.0),
(2037999, 11, 1.0),
(2028223, 2, 1.0),
(2028223, 18, 1.0),
(2028223, 21, 1.0),
(2038408, 28, 1.0),
(2038408, 11, 1.0),
(2034572, 28, 1.0),
(2034572, 18, 1.0),
(2027899, 28, 1.0),
(2027899, 18, 1.0),
(2027899, 22, 1.0),
(2027899, 21, 1.0),
(2050265, 28, 1.0),
(2050265, 11, 1.0),
(2050265, 8, 1.0),
(2034134, 28, 1.0),
(2034134, 8, 1.0),
(2014719, 28, 1.0),
(2014719, 10, 1.0),
(2014719, 18, 1.0),
(2014719, 24, 1.0),
(2018679, 28, 1.0),
(2018679, 8, 1.0),
(2018679, 18, 1.0),
(2018679, 11, 1.0),
(2006702, 28, 1.0),
(2006702, 10, 1.0),
(2006702, 18, 1.0),
(2037521, 28, 1.0),
(2037521, 10, 1.0),
(2037521, 2, 1.0),
(2037521, 22, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2037521, 24, 1.0),
(2035849, 2, 1.0),
(2035849, 9, 1.0),
(2035849, 20, 1.0),
(2011111, 22, 1.0),
(2011111, 21, 1.0),
(2011111, 11, 1.0),
(2040456, 28, 1.0),
(2040456, 18, 1.0),
(2040456, 24, 1.0),
(2003588, 28, 1.0),
(2003588, 8, 1.0),
(2003588, 18, 1.0),
(2003588, 11, 1.0),
(2002001, 10, 1.0),
(2002001, 11, 1.0),
(2002001, 20, 1.0),
(2035790, 28, 1.0),
(2035790, 10, 1.0),
(2035790, 2, 1.0),
(2035790, 18, 1.0),
(2028999, 2, 1.0),
(2028999, 11, 1.0),
(2029803, 28, 1.0),
(2029803, 10, 1.0),
(2029803, 18, 1.0),
(2013601, 28, 1.0),
(2013601, 21, 1.0),
(2013601, 20, 1.0),
(2028171, 11, 1.0),
(2047778, 28, 1.0),
(2047778, 18, 1.0),
(2047778, 24, 1.0),
(2037510, 28, 1.0),
(2037510, 8, 1.0),
(2037510, 18, 1.0),
(2009989, 2, 1.0),
(2009989, 18, 1.0),
(2015809, 8, 1.0),
(2015809, 18, 1.0),
(2032937, 10, 1.0),
(2032937, 8, 1.0),
(2032937, 18, 1.0),
(2028121, 28, 1.0),
(2028121, 10, 1.0),
(2028121, 18, 1.0),
(2037430, 28, 1.0),
(2037430, 8, 1.0),
(2037430, 18, 1.0),
(2042897, 9, 1.0),
(2042897, 11, 1.0),
(2034933, 2, 1.0),
(2034933, 21, 1.0),
(2034933, 11, 1.0),
(2034933, 27, 1.0),
(2000226, 28, 1.0),
(2000226, 2, 1.0),
(2000226, 22, 1.0),
(2000226, 9, 1.0),
(2000226, 21, 1.0),
(2008074, 28, 1.0),
(2008074, 22, 1.0),
(2008074, 21, 1.0),
(2008074, 16, 1.0),
(2010087, 28, 1.0),
(2010087, 18, 1.0),
(2039535, 10, 1.0),
(2039535, 2, 1.0),
(2039535, 18, 1.0),
(2030654, 28, 1.0),
(2030654, 8, 1.0),
(2030654, 11, 1.0),
(2014813, 8, 1.0),
(2014813, 9, 1.0),
(2014813, 11, 1.0),
(2028891, 30, 1.0),
(2028891, 11, 1.0),
(2028891, 14, 1.0),
(2048583, 28, 1.0),
(2048583, 2, 1.0),
(2048583, 21, 1.0),
(2048583, 22, 1.0),
(2048583, 13, 1.0),
(2048583, 16, 1.0),
(2000121, 28, 1.0),
(2000121, 10, 1.0),
(2000121, 11, 1.0),
(2000121, 2, 1.0),
(2000121, 18, 1.0),
(2000121, 13, 1.0),
(2030503, 28, 1.0),
(2030503, 18, 1.0),
(2031478, 28, 1.0),
(2031478, 21, 1.0),
(2034599, 10, 1.0),
(2034599, 2, 1.0),
(2034599, 18, 1.0),
(2034599, 21, 1.0),
(2034599, 20, 1.0),
(2034599, 22, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2038671, 28, 1.0),
(2038671, 18, 1.0),
(2038671, 20, 1.0),
(2011617, 28, 1.0),
(2011617, 8, 1.0),
(2011617, 9, 1.0),
(2011617, 18, 1.0),
(2011617, 11, 1.0),
(2002167, 2, 1.0),
(2002167, 9, 1.0),
(2002167, 11, 1.0),
(2040591, 8, 1.0),
(2040591, 9, 1.0),
(2040591, 11, 1.0),
(2006746, 28, 1.0),
(2006746, 21, 1.0),
(2006746, 18, 1.0),
(2005081, 21, 1.0),
(2005081, 9, 1.0),
(2005081, 18, 1.0),
(2000431, 10, 1.0),
(2000431, 11, 1.0),
(2000431, 2, 1.0),
(2000431, 18, 1.0),
(2000431, 9, 1.0),
(2012189, 21, 1.0),
(2012189, 1, 1.0),
(2012189, 11, 1.0),
(2035507, 2, 1.0),
(2035507, 21, 1.0),
(2035507, 11, 1.0),
(2014741, 8, 1.0),
(2014741, 9, 1.0),
(2014741, 11, 1.0),
(2026243, 28, 1.0),
(2026243, 2, 1.0),
(2026243, 18, 1.0),
(2026243, 13, 1.0),
(2052991, 10, 1.0),
(2052991, 11, 1.0),
(2052991, 2, 1.0),
(2052991, 18, 1.0),
(2009756, 11, 1.0),
(2009756, 2, 1.0),
(2009756, 21, 1.0),
(2042249, 28, 1.0),
(2042249, 2, 1.0),
(2051009, 28, 1.0),
(2051009, 18, 1.0),
(2051009, 22, 1.0),
(2051009, 11, 1.0),
(2000164, 28, 1.0),
(2000164, 10, 1.0),
(2000164, 11, 1.0),
(2000164, 18, 1.0),
(2037520, 28, 1.0),
(2037520, 10, 1.0),
(2037520, 18, 1.0),
(2037520, 24, 1.0),
(2020899, 28, 1.0),
(2020899, 10, 1.0),
(2041587, 28, 1.0),
(2041587, 11, 1.0),
(2000205, 28, 1.0),
(2000205, 10, 1.0),
(2000205, 8, 1.0),
(2000205, 24, 1.0),
(2007054, 8, 1.0),
(2007054, 9, 1.0),
(2007054, 11, 1.0),
(2033206, 1, 1.0),
(2033206, 18, 1.0),
(2000019, 2, 1.0),
(2000019, 21, 1.0),
(2032935, 30, 1.0),
(2032935, 11, 1.0),
(2032935, 14, 1.0),
(2000813, 28, 1.0),
(2000813, 10, 1.0),
(2000813, 8, 1.0),
(2000813, 18, 1.0),
(2048736, 9, 1.0),
(2048736, 11, 1.0),
(2013759, 2, 1.0),
(2013759, 9, 1.0),
(2013759, 11, 1.0),
(2006880, 28, 1.0),
(2006880, 20, 1.0),
(2006880, 18, 1.0),
(2006880, 21, 1.0),
(2006880, 22, 1.0),
(2006880, 16, 1.0),
(2011771, 30, 1.0),
(2011771, 11, 1.0),
(2011771, 14, 1.0),
(2036511, 28, 1.0),
(2036511, 18, 1.0),
(2036511, 22, 1.0),
(2036511, 21, 1.0),
(2004181, 2, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2004181, 9, 1.0),
(2039587, 2, 1.0),
(2039587, 18, 1.0),
(2039587, 21, 1.0),
(2023283, 21, 1.0),
(2010793, 2, 1.0),
(2010793, 20, 1.0),
(2035120, 28, 1.0),
(2035120, 17, 1.0),
(2035120, 22, 1.0),
(2035120, 18, 1.0),
(2004898, 28, 1.0),
(2004898, 21, 1.0),
(2004898, 18, 1.0),
(2004898, 24, 1.0),
(2031933, 28, 1.0),
(2031933, 10, 1.0),
(2048561, 28, 1.0),
(2048561, 18, 1.0),
(2048561, 11, 1.0),
(2033255, 8, 1.0),
(2033255, 11, 1.0),
(2026055, 28, 1.0),
(2026055, 10, 1.0),
(2018897, 8, 1.0),
(2018897, 9, 1.0),
(2018897, 11, 1.0),
(2018153, 28, 1.0),
(2018153, 18, 1.0),
(2018153, 11, 1.0),
(2037349, 28, 1.0),
(2037349, 10, 1.0),
(2037349, 18, 1.0),
(2037349, 22, 1.0),
(2000853, 8, 1.0),
(2000853, 9, 1.0),
(2000853, 11, 1.0),
(2034577, 28, 1.0),
(2034577, 10, 1.0),
(2034577, 18, 1.0),
(2032282, 11, 1.0),
(2040852, 10, 1.0),
(2040852, 8, 1.0),
(2011741, 28, 1.0),
(2011741, 18, 1.0),
(2017265, 28, 1.0),
(2017265, 10, 1.0),
(2017265, 18, 1.0),
(2022297, 28, 1.0),
(2022297, 18, 1.0),
(2037991, 28, 1.0),
(2037991, 10, 1.0),
(2014227, 8, 1.0),
(2014227, 9, 1.0),
(2014227, 11, 1.0),
(2000523, 10, 1.0),
(2000523, 11, 1.0),
(2000523, 18, 1.0),
(2023847, 8, 1.0),
(2023847, 9, 1.0),
(2023847, 11, 1.0),
(2000918, 28, 1.0),
(2000918, 8, 1.0),
(2000918, 20, 1.0),
(2000918, 24, 1.0),
(2020785, 28, 1.0),
(2020785, 18, 1.0),
(2020785, 9, 1.0),
(2020785, 20, 1.0),
(2020785, 11, 1.0),
(2036474, 28, 1.0),
(2036474, 10, 1.0),
(2036474, 18, 1.0),
(2030015, 2, 1.0),
(2030015, 9, 1.0),
(2030015, 11, 1.0),
(2000223, 28, 1.0),
(2000223, 10, 1.0),
(2000223, 8, 1.0),
(2000223, 18, 1.0),
(2052299, 28, 1.0),
(2052299, 10, 1.0),
(2052299, 18, 1.0),
(2017895, 2, 1.0),
(2017895, 9, 1.0),
(2050602, 28, 1.0),
(2050602, 8, 1.0),
(2035073, 28, 1.0),
(2035073, 10, 1.0),
(2035073, 18, 1.0),
(2038826, 11, 1.0),
(2038826, 2, 1.0),
(2038826, 9, 1.0),
(2038826, 18, 1.0),
(2005680, 8, 1.0),
(2005680, 11, 1.0),
(2014513, 28, 1.0),
(2014513, 10, 1.0),
(2014513, 18, 1.0),
(2045576, 10, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2045576, 2, 1.0),
(2045576, 18, 1.0),
(2036098, 2, 1.0),
(2036098, 9, 1.0),
(2036098, 11, 1.0),
(2015583, 28, 1.0),
(2015583, 18, 1.0),
(2015583, 9, 1.0),
(2015583, 20, 1.0),
(2015583, 11, 1.0),
(2051019, 28, 1.0),
(2051019, 18, 1.0),
(2051019, 24, 1.0),
(2039551, 28, 1.0),
(2039551, 8, 1.0),
(2039551, 18, 1.0),
(2043608, 8, 1.0),
(2043608, 9, 1.0),
(2043608, 11, 1.0),
(2000889, 28, 1.0),
(2035968, 8, 1.0),
(2035968, 9, 1.0),
(2030240, 8, 1.0),
(2030240, 11, 1.0),
(2040839, 8, 1.0),
(2040839, 9, 1.0),
(2022043, 28, 1.0),
(2022043, 10, 1.0),
(2022043, 18, 1.0),
(2006045, 2, 1.0),
(2006045, 9, 1.0),
(2006045, 11, 1.0),
(2042203, 2, 1.0),
(2042203, 18, 1.0),
(2042203, 21, 1.0),
(2038101, 8, 1.0),
(2038101, 9, 1.0),
(2038101, 11, 1.0),
(2040221, 28, 1.0),
(2040221, 10, 1.0),
(2040221, 2, 1.0),
(2040221, 18, 1.0),
(2040221, 21, 1.0),
(2042310, 28, 1.0),
(2042310, 20, 1.0),
(2042310, 22, 1.0),
(2038883, 30, 1.0),
(2038883, 11, 1.0),
(2038883, 14, 1.0),
(2052034, 11, 1.0),
(2052034, 2, 1.0),
(2032615, 28, 1.0),
(2032615, 18, 1.0),
(2032615, 13, 1.0),
(2000032, 17, 1.0),
(2000032, 2, 1.0),
(2000032, 20, 1.0),
(2000032, 21, 1.0),
(2035788, 11, 1.0),
(2030296, 28, 1.0),
(2030296, 18, 1.0),
(2030296, 9, 1.0),
(2030296, 11, 1.0),
(2027775, 2, 1.0),
(2027775, 9, 1.0),
(2027775, 20, 1.0),
(2000777, 28, 1.0),
(2000777, 22, 1.0),
(2000777, 18, 1.0),
(2000777, 13, 1.0),
(2035062, 2, 1.0),
(2035062, 18, 1.0),
(2035062, 9, 1.0),
(2001689, 2, 1.0),
(2001689, 9, 1.0),
(2021995, 9, 1.0),
(2021995, 11, 1.0),
(2048926, 8, 1.0),
(2048926, 11, 1.0),
(2037675, 28, 1.0),
(2037675, 10, 1.0),
(2037675, 18, 1.0),
(2016592, 22, 1.0),
(2016592, 21, 1.0),
(2016592, 11, 1.0),
(2016592, 16, 1.0),
(2002025, 28, 1.0),
(2002025, 21, 1.0),
(2000356, 28, 1.0),
(2000356, 18, 1.0),
(2000356, 9, 1.0),
(2041353, 28, 1.0),
(2041353, 18, 1.0),
(2039617, 21, 1.0),
(2039617, 16, 1.0),
(2041025, 10, 1.0),
(2041025, 2, 1.0),
(2041025, 18, 1.0),
(2023289, 8, 1.0),
(2023289, 9, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2023289, 11, 1.0),
(2037799, 28, 1.0),
(2037799, 18, 1.0),
(2037799, 22, 1.0),
(2037799, 21, 1.0),
(2010165, 8, 1.0),
(2010165, 11, 1.0),
(2000849, 11, 1.0),
(2000849, 8, 1.0),
(2000849, 21, 1.0),
(2000849, 20, 1.0),
(2049926, 28, 1.0),
(2049926, 18, 1.0),
(2049926, 24, 1.0),
(2033487, 8, 1.0),
(2033487, 9, 1.0),
(2033487, 11, 1.0),
(2041457, 2, 1.0),
(2041457, 20, 1.0),
(2041457, 13, 1.0),
(2057334, 28, 1.0),
(2057334, 8, 1.0),
(2057334, 18, 1.0),
(2015451, 28, 1.0),
(2015451, 8, 1.0),
(2015451, 9, 1.0),
(2015451, 18, 1.0),
(2015451, 11, 1.0),
(2020787, 28, 1.0),
(2020787, 21, 1.0),
(2020787, 20, 1.0),
(2036649, 28, 1.0),
(2036649, 10, 1.0),
(2036649, 2, 1.0),
(2036649, 21, 1.0),
(2039195, 2, 1.0),
(2039195, 21, 1.0),
(2039195, 11, 1.0),
(2002251, 28, 1.0),
(2002251, 21, 1.0),
(2002251, 18, 1.0),
(2002251, 24, 1.0),
(2030484, 2, 1.0),
(2030484, 20, 1.0),
(2030484, 21, 1.0),
(2000047, 28, 1.0),
(2000047, 22, 1.0),
(2000047, 20, 1.0),
(2000047, 13, 1.0),
(2046569, 28, 1.0),
(2046569, 10, 1.0),
(2046569, 18, 1.0),
(2046569, 22, 1.0),
(2046569, 24, 1.0),
(2032995, 11, 1.0),
(2032995, 30, 1.0),
(2032867, 28, 1.0),
(2032867, 21, 1.0),
(2033674, 2, 1.0),
(2033674, 18, 1.0),
(2033674, 9, 1.0),
(2038680, 2, 1.0),
(2038680, 9, 1.0),
(2038680, 18, 1.0),
(2038680, 11, 1.0),
(2024439, 28, 1.0),
(2024439, 18, 1.0),
(2025013, 10, 1.0),
(2025013, 18, 1.0),
(2025013, 9, 1.0),
(2016782, 11, 1.0),
(2016782, 2, 1.0),
(2016782, 9, 1.0),
(2034566, 28, 1.0),
(2034566, 10, 1.0),
(2034566, 18, 1.0),
(2016894, 30, 1.0),
(2016894, 11, 1.0),
(2016894, 14, 1.0),
(2040776, 30, 1.0),
(2040776, 11, 1.0),
(2040776, 14, 1.0),
(2028701, 28, 1.0),
(2028701, 18, 1.0),
(2000245, 8, 1.0),
(2000245, 11, 1.0),
(2040956, 28, 1.0),
(2040956, 18, 1.0),
(2040956, 20, 1.0),
(2030694, 28, 1.0),
(2030694, 10, 1.0),
(2030694, 8, 1.0),
(2030694, 18, 1.0),
(2041487, 28, 1.0),
(2041487, 8, 1.0),
(2041487, 18, 1.0),
(2014345, 28, 1.0),
(2014345, 21, 1.0),
(2014345, 22, 1.0),
(2014345, 16, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000457, 10, 1.0),
(2000457, 21, 1.0),
(2000457, 1, 1.0),
(2000457, 18, 1.0),
(2000457, 24, 1.0),
(2037105, 8, 1.0),
(2037347, 28, 1.0),
(2037347, 10, 1.0),
(2037347, 18, 1.0),
(2040496, 28, 1.0),
(2040496, 18, 1.0),
(2040496, 11, 1.0),
(2025157, 28, 1.0),
(2025157, 8, 1.0),
(2025157, 18, 1.0),
(2025157, 9, 1.0),
(2025157, 11, 1.0),
(2000339, 17, 1.0),
(2000339, 11, 1.0),
(2000339, 2, 1.0),
(2000339, 21, 1.0),
(2000339, 20, 1.0),
(2000339, 18, 1.0),
(2032729, 2, 1.0),
(2032729, 9, 1.0),
(2032729, 20, 1.0),
(2032729, 11, 1.0),
(2018115, 28, 1.0),
(2018115, 10, 1.0),
(2018115, 18, 1.0),
(2000227, 17, 1.0),
(2000227, 8, 1.0),
(2000227, 20, 1.0),
(2000227, 21, 1.0),
(2049596, 30, 1.0),
(2049596, 14, 1.0),
(2011887, 2, 1.0),
(2011887, 9, 1.0),
(2011887, 18, 1.0),
(2011887, 11, 1.0),
(2042361, 8, 1.0),
(2042361, 9, 1.0),
(2042361, 11, 1.0),
(2028907, 28, 1.0),
(2028907, 10, 1.0),
(2028907, 18, 1.0),
(2028907, 13, 1.0),
(2038040, 10, 1.0),
(2038040, 8, 1.0),
(2038040, 18, 1.0),
(2011843, 8, 1.0),
(2011843, 11, 1.0),
(2028623, 28, 1.0),
(2028623, 18, 1.0),
(2028623, 22, 1.0),
(2028623, 21, 1.0),
(2028623, 24, 1.0),
(2028623, 16, 1.0),
(2029786, 8, 1.0),
(2029786, 11, 1.0),
(2010408, 11, 1.0),
(2010408, 2, 1.0),
(2010408, 9, 1.0),
(2010408, 18, 1.0),
(2002966, 10, 1.0),
(2002966, 2, 1.0),
(2002966, 9, 1.0),
(2002966, 18, 1.0),
(2001195, 28, 1.0),
(2001195, 10, 1.0),
(2001195, 8, 1.0),
(2001195, 18, 1.0),
(2001195, 9, 1.0),
(2001195, 11, 1.0),
(2012355, 11, 1.0),
(2012355, 1, 1.0),
(2012355, 18, 1.0),
(2040356, 28, 1.0),
(2040356, 10, 1.0),
(2040356, 2, 1.0),
(2040356, 18, 1.0),
(2004654, 28, 1.0),
(2004654, 18, 1.0),
(2004654, 20, 1.0),
(2048316, 28, 1.0),
(2048316, 8, 1.0),
(2048316, 18, 1.0),
(2051535, 28, 1.0),
(2051535, 2, 1.0),
(2051535, 21, 1.0),
(2051535, 22, 1.0),
(2051535, 13, 1.0),
(2051535, 16, 1.0),
(2050172, 28, 1.0),
(2050172, 8, 1.0),
(2050172, 18, 1.0),
(2000249, 28, 1.0),
(2000249, 10, 1.0),
(2000249, 18, 1.0),
(2000249, 9, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2000249, 24, 1.0),
(2000934, 22, 1.0),
(2000934, 21, 1.0),
(2049387, 28, 1.0),
(2049387, 10, 1.0),
(2049387, 2, 1.0),
(2049387, 22, 1.0),
(2049387, 24, 1.0),
(2028927, 28, 1.0),
(2028927, 2, 1.0),
(2028927, 18, 1.0),
(2028927, 13, 1.0),
(2028677, 8, 1.0),
(2028677, 21, 1.0),
(2028677, 9, 1.0),
(2028677, 18, 1.0),
(2028677, 11, 1.0),
(2010719, 8, 1.0),
(2010719, 9, 1.0),
(2010719, 11, 1.0),
(2024703, 28, 1.0),
(2024703, 8, 1.0),
(2024703, 9, 1.0),
(2024703, 18, 1.0),
(2024703, 11, 1.0),
(2039597, 28, 1.0),
(2039597, 10, 1.0),
(2039597, 18, 1.0),
(2018507, 30, 1.0),
(2018507, 11, 1.0),
(2037086, 2, 1.0),
(2037086, 21, 1.0),
(2037086, 11, 1.0),
(2037086, 27, 1.0),
(2041389, 8, 1.0),
(2041389, 9, 1.0),
(2054492, 2, 1.0),
(2054492, 21, 1.0),
(2054492, 24, 1.0),
(2002236, 11, 1.0),
(2002236, 2, 1.0),
(2002236, 9, 1.0),
(2002236, 20, 1.0),
(2001210, 8, 1.0),
(2001210, 2, 1.0),
(2001210, 9, 1.0),
(2001210, 21, 1.0),
(2000006, 28, 1.0),
(2000006, 10, 1.0),
(2000006, 20, 1.0),
(2043299, 2, 1.0),
(2043299, 18, 1.0),
(2043299, 21, 1.0),
(2024415, 30, 1.0),
(2024415, 11, 1.0),
(2024415, 14, 1.0),
(2032542, 8, 1.0),
(2032542, 11, 1.0),
(2037982, 2, 1.0),
(2037982, 9, 1.0),
(2037982, 11, 1.0),
(2049918, 28, 1.0),
(2049918, 11, 1.0),
(2033506, 28, 1.0),
(2033506, 18, 1.0),
(2033506, 11, 1.0),
(2038329, 2, 1.0),
(2038329, 9, 1.0),
(2038329, 18, 1.0),
(2038329, 11, 1.0),
(2013125, 2, 1.0),
(2013125, 18, 1.0),
(2013125, 22, 1.0),
(2013125, 21, 1.0),
(2013125, 20, 1.0),
(2000437, 17, 1.0),
(2000437, 11, 1.0),
(2000437, 2, 1.0),
(2000437, 22, 1.0),
(2000437, 21, 1.0),
(2039547, 8, 1.0),
(2039547, 9, 1.0),
(2039547, 11, 1.0),
(2036882, 28, 1.0),
(2036882, 10, 1.0),
(2036882, 18, 1.0),
(2039783, 8, 1.0),
(2039783, 9, 1.0),
(2039783, 11, 1.0),
(2036896, 28, 1.0),
(2032951, 28, 1.0),
(2032951, 18, 1.0),
(2032951, 11, 1.0),
(2031859, 28, 1.0),
(2031859, 10, 1.0),
(2031859, 2, 1.0),
(2031859, 18, 1.0),
(2014467, 28, 1.0),
(2014467, 21, 1.0),
(2030307, 8, 1.0);

INSERT IGNORE INTO content_tag
(content_id, tag_id, tag_weight)
VALUES
(2030307, 18, 1.0),
(2030307, 9, 1.0),
(2051096, 2, 1.0),
(2051096, 21, 1.0),
(2051096, 11, 1.0),
(2031798, 2, 1.0),
(2031798, 9, 1.0),
(2031798, 20, 1.0),
(2018671, 8, 1.0),
(2018671, 9, 1.0),
(2018671, 11, 1.0),
(2037210, 28, 1.0),
(2037210, 8, 1.0),
(2037210, 18, 1.0),
(2037210, 9, 1.0),
(2039701, 28, 1.0),
(2039701, 10, 1.0),
(2039701, 18, 1.0),
(2052211, 28, 1.0),
(2052211, 8, 1.0),
(2052211, 18, 1.0),
(2052211, 11, 1.0),
(2032998, 28, 1.0),
(2032998, 2, 1.0),
(2032998, 21, 1.0),
(2032998, 24, 1.0),
(2047917, 8, 1.0),
(2000270, 28, 1.0),
(2000270, 22, 1.0),
(2000270, 18, 1.0),
(2034902, 8, 1.0),
(2034902, 9, 1.0),
(2034902, 11, 1.0),
(2000877, 2, 1.0),
(2000877, 9, 1.0),
(2031765, 28, 1.0),
(2031765, 10, 1.0),
(2031765, 20, 1.0),
(2058567, 28, 1.0),
(2058567, 10, 1.0),
(2058567, 18, 1.0),
(2055701, 28, 1.0),
(2055701, 18, 1.0),
(2055701, 24, 1.0),
(2050346, 9, 1.0),
(2050346, 18, 1.0),
(2011597, 8, 1.0),
(2011597, 21, 1.0),
(2011597, 18, 1.0),
(2036949, 11, 1.0);

-- ============================================================
-- 12. Backend recommendation algorithm layer
-- ============================================================

CREATE VIEW v_behavior_scored AS
SELECT
    b.behavior_id,
    b.user_id,
    b.content_id,
    b.behavior_type,
    b.duration,
    b.created_at,
    (
        CASE b.behavior_type
            WHEN 'view' THEN 1.00
            WHEN 'like' THEN 2.00
            WHEN 'favorite' THEN 3.00
            ELSE 0.50
        END
        +
        CASE
            WHEN COALESCE(b.duration, 0) >= 600 THEN 1.00
            WHEN COALESCE(b.duration, 0) >= 300 THEN 0.50
            ELSE 0.00
        END
    ) AS behavior_score
FROM user_behavior b;

CREATE VIEW v_user_base_tag_preference AS
SELECT
    pref.user_id,
    pref.tag_id,
    ROUND(SUM(pref.weight), 4) AS base_weight
FROM (
    SELECT u.user_id, mt.tag_id, mt.weight
    FROM users u
    JOIN mbti_tag mt ON u.mbti_id = mt.mbti_id
    UNION ALL
    SELECT u.user_id, zt.tag_id, zt.weight
    FROM users u
    JOIN zodiac_tag zt ON u.zodiac_id = zt.zodiac_id
) pref
GROUP BY pref.user_id, pref.tag_id;

CREATE VIEW v_user_personal_tag_preference AS
WITH personal_raw AS (
    SELECT
        b.user_id,
        ct.tag_id,
        SUM(b.behavior_score * ct.tag_weight) AS raw_score
    FROM v_behavior_scored b
    JOIN content_tag ct ON b.content_id = ct.content_id
    GROUP BY b.user_id, ct.tag_id
)
SELECT
    user_id,
    tag_id,
    ROUND(raw_score, 4) AS raw_score,
    ROUND(raw_score / NULLIF(MAX(raw_score) OVER (PARTITION BY user_id), 0) * 10, 4) AS personal_tag_score
FROM personal_raw;

CREATE VIEW v_group_content_behavior_score AS
WITH group_raw AS (
    SELECT
        u.mbti_id,
        u.zodiac_id,
        b.content_id,
        SUM(b.behavior_score) AS raw_score
    FROM v_behavior_scored b
    JOIN users u ON b.user_id = u.user_id
    GROUP BY u.mbti_id, u.zodiac_id, b.content_id
)
SELECT
    mbti_id,
    zodiac_id,
    content_id,
    ROUND(raw_score, 4) AS raw_score,
    ROUND(raw_score / NULLIF(MAX(raw_score) OVER (PARTITION BY mbti_id, zodiac_id), 0) * 10, 4) AS group_behavior_score
FROM group_raw;

CREATE VIEW v_recommendation_candidate_scores AS
WITH tag_scores AS (
    SELECT
        up.user_id,
        ct.content_id,
        ROUND(LEAST(SUM(up.base_weight * ct.tag_weight) * 2, 10), 4) AS tag_match_score
    FROM v_user_base_tag_preference up
    JOIN content_tag ct ON up.tag_id = ct.tag_id
    GROUP BY up.user_id, ct.content_id
),
personal_content_scores AS (
    SELECT
        pp.user_id,
        ct.content_id,
        ROUND(LEAST(SUM(pp.personal_tag_score * ct.tag_weight) / NULLIF(COUNT(*), 0), 10), 4) AS user_behavior_score
    FROM v_user_personal_tag_preference pp
    JOIN content_tag ct ON pp.tag_id = ct.tag_id
    GROUP BY pp.user_id, ct.content_id
),
candidate_base AS (
    SELECT
        u.user_id,
        c.content_id,
        ROUND(COALESCE(ts.tag_match_score, 0), 4) AS tag_match_score,
        ROUND(COALESCE(gb.group_behavior_score, 0), 4) AS group_behavior_score,
        ROUND(COALESCE(pc.user_behavior_score, 0), 4) AS user_behavior_score,
        ROUND(COALESCE(c.rating, 0), 4) AS quality_score,
        ROUND(RAND() * (SELECT config_value FROM recommendation_algorithm_config WHERE config_key = 'random_factor_max'), 4) AS random_factor
    FROM users u
    CROSS JOIN content c
    LEFT JOIN tag_scores ts ON u.user_id = ts.user_id AND c.content_id = ts.content_id
    LEFT JOIN v_group_content_behavior_score gb ON u.mbti_id = gb.mbti_id
        AND u.zodiac_id = gb.zodiac_id
        AND c.content_id = gb.content_id
    LEFT JOIN personal_content_scores pc ON u.user_id = pc.user_id AND c.content_id = pc.content_id
    WHERE ts.content_id IS NOT NULL
       OR gb.content_id IS NOT NULL
       OR pc.content_id IS NOT NULL
)
SELECT
    user_id,
    content_id,
    tag_match_score,
    group_behavior_score,
    user_behavior_score,
    quality_score,
    random_factor,
    ROUND(
        tag_match_score * (SELECT config_value FROM recommendation_algorithm_config WHERE config_key = 'tag_match_weight')
        + group_behavior_score * (SELECT config_value FROM recommendation_algorithm_config WHERE config_key = 'group_behavior_weight')
        + user_behavior_score * (SELECT config_value FROM recommendation_algorithm_config WHERE config_key = 'user_behavior_weight')
        + quality_score * (SELECT config_value FROM recommendation_algorithm_config WHERE config_key = 'quality_weight')
        + random_factor,
        4
    ) AS final_score
FROM candidate_base;

DELIMITER $$

CREATE PROCEDURE sp_log_user_behavior (
    IN p_user_id INT,
    IN p_content_id INT,
    IN p_behavior_type VARCHAR(30),
    IN p_duration INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_user_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown user_id';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM content WHERE content_id = p_content_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown content_id';
    END IF;

    IF p_behavior_type NOT IN ('view', 'like', 'favorite') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'behavior_type must be view, like, or favorite';
    END IF;

    INSERT INTO user_behavior (user_id, content_id, behavior_type, duration)
    VALUES (p_user_id, p_content_id, p_behavior_type, p_duration);
END$$

CREATE PROCEDURE sp_generate_recommendations (
    IN p_user_id INT,
    IN p_type_id INT,
    IN p_page_size INT,
    IN p_refresh BOOLEAN
)
BEGIN
    DECLARE v_session_id INT DEFAULT NULL;
    DECLARE v_type_id INT DEFAULT NULL;
    DECLARE v_page_size INT DEFAULT 5;
    DECLARE v_refresh_no INT DEFAULT 0;
    DECLARE v_candidate_pool_size INT DEFAULT 0;

    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_user_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown user_id';
    END IF;

    IF p_type_id IS NOT NULL AND p_type_id > 0 THEN
        IF NOT EXISTS (SELECT 1 FROM content_types WHERE type_id = p_type_id) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown type_id';
        END IF;
        SET v_type_id = p_type_id;
    END IF;

    IF p_page_size IS NOT NULL AND p_page_size > 0 THEN
        SET v_page_size = LEAST(p_page_size, 50);
    END IF;

    IF p_refresh THEN
        SELECT MAX(session_id)
        INTO v_session_id
        FROM recommendation_session
        WHERE user_id = p_user_id
          AND requested_type_id <=> v_type_id;
    END IF;

    IF v_session_id IS NULL THEN
        SELECT COUNT(*)
        INTO v_candidate_pool_size
        FROM v_recommendation_candidate_scores s
        JOIN content c ON s.content_id = c.content_id
        WHERE s.user_id = p_user_id
          AND (v_type_id IS NULL OR c.type_id = v_type_id);

        INSERT INTO recommendation_session (user_id, requested_type_id, refresh_no, candidate_pool_size)
        VALUES (p_user_id, v_type_id, 0, v_candidate_pool_size);
        SET v_session_id = LAST_INSERT_ID();
        SET v_refresh_no = 0;

        INSERT INTO recommendation_session_candidate (session_id, content_id, initial_score)
        SELECT
            v_session_id,
            s.content_id,
            s.final_score
        FROM v_recommendation_candidate_scores s
        JOIN content c ON s.content_id = c.content_id
        WHERE s.user_id = p_user_id
          AND (v_type_id IS NULL OR c.type_id = v_type_id);
    ELSE
        SELECT COUNT(*)
        INTO v_candidate_pool_size
        FROM recommendation_session_candidate
        WHERE session_id = v_session_id;

        UPDATE recommendation_session
        SET refresh_no = refresh_no + 1,
            candidate_pool_size = v_candidate_pool_size
        WHERE session_id = v_session_id;

        SELECT refresh_no
        INTO v_refresh_no
        FROM recommendation_session
        WHERE session_id = v_session_id;
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_recommendation_pick;

    CREATE TEMPORARY TABLE tmp_recommendation_pick AS
    SELECT *
    FROM (
        SELECT
            ROW_NUMBER() OVER (ORDER BY picked.final_score DESC, picked.content_id) AS rank_no,
            picked.user_id,
            picked.content_id,
            picked.final_score,
            picked.tag_match_score,
            picked.group_behavior_score,
            picked.user_behavior_score,
            picked.quality_score,
            picked.random_factor,
            picked.reason
        FROM (
            SELECT
                s.user_id,
                s.content_id,
                s.final_score,
                s.tag_match_score,
                s.group_behavior_score,
                s.user_behavior_score,
                s.quality_score,
                s.random_factor,
                CONCAT(
                    '匹配标签: ',
                    COALESCE((
                        SELECT GROUP_CONCAT(
                            CONCAT(t.tag_name, '/', COALESCE(t.chinese_name, ''))
                            ORDER BY up2.base_weight * ct2.tag_weight DESC
                            SEPARATOR ', '
                        )
                        FROM content_tag ct2
                        JOIN v_user_base_tag_preference up2
                            ON ct2.tag_id = up2.tag_id
                           AND up2.user_id = p_user_id
                        JOIN tags t ON ct2.tag_id = t.tag_id
                        WHERE ct2.content_id = s.content_id
                    ), '暂无强匹配标签'),
                    '; 标签匹配=', ROUND(s.tag_match_score, 2),
                    ', 同组行为=', ROUND(s.group_behavior_score, 2),
                    ', 个人行为=', ROUND(s.user_behavior_score, 2),
                    ', 质量=', ROUND(s.quality_score, 2)
                ) AS reason
            FROM v_recommendation_candidate_scores s
            JOIN recommendation_session_candidate sc
                ON sc.session_id = v_session_id
               AND sc.content_id = s.content_id
            JOIN content c ON s.content_id = c.content_id
            WHERE s.user_id = p_user_id
              AND (v_type_id IS NULL OR c.type_id = v_type_id)
              AND NOT EXISTS (
                  SELECT 1
                  FROM recommendation r
                  WHERE r.session_id = v_session_id
                    AND r.content_id = s.content_id
              )
        ) picked
    ) ranked
    WHERE ranked.rank_no <= v_page_size;

    INSERT INTO recommendation (
        session_id,
        user_id,
        content_id,
        refresh_no,
        rank_no,
        final_score,
        tag_match_score,
        group_behavior_score,
        user_behavior_score,
        quality_score,
        random_factor,
        reason
    )
    SELECT
        v_session_id,
        user_id,
        content_id,
        v_refresh_no,
        rank_no,
        final_score,
        tag_match_score,
        group_behavior_score,
        user_behavior_score,
        quality_score,
        random_factor,
        reason
    FROM tmp_recommendation_pick;

    INSERT INTO recommendation_detail (recommendation_id, tag_id, matched_weight, tag_match_contribution)
    SELECT
        r.recommendation_id,
        ct.tag_id,
        ROUND(up.base_weight, 2) AS matched_weight,
        ROUND(up.base_weight * ct.tag_weight, 4) AS tag_match_contribution
    FROM recommendation r
    JOIN content_tag ct ON r.content_id = ct.content_id
    JOIN v_user_base_tag_preference up
        ON up.user_id = r.user_id
       AND up.tag_id = ct.tag_id
    LEFT JOIN recommendation_detail rd
        ON rd.recommendation_id = r.recommendation_id
       AND rd.tag_id = ct.tag_id
    WHERE r.session_id = v_session_id
      AND r.refresh_no = v_refresh_no
      AND rd.detail_id IS NULL;

    SELECT
        rs.session_id,
        rs.refresh_no,
        r.rank_no,
        r.content_id,
        c.title,
        ct.type_name,
        c.rating,
        r.final_score,
        r.tag_match_score,
        r.group_behavior_score,
        r.user_behavior_score,
        r.quality_score,
        r.reason
    FROM recommendation r
    JOIN recommendation_session rs ON r.session_id = rs.session_id
    JOIN content c ON r.content_id = c.content_id
    JOIN content_types ct ON c.type_id = ct.type_id
    WHERE r.session_id = v_session_id
      AND r.refresh_no = v_refresh_no
    ORDER BY r.rank_no;

    DROP TEMPORARY TABLE IF EXISTS tmp_recommendation_pick;
END$$

DELIMITER ;

-- ============================================================
-- 13. Final check queries
-- ============================================================
SELECT COUNT(*) AS total_content_count FROM content;
SELECT COUNT(*) AS total_content_tag_count FROM content_tag;

SELECT COUNT(*) AS tmdb_movie_count FROM content WHERE type_id = 1 AND source_id = 1;
SELECT COUNT(*) AS anime_count FROM content WHERE type_id = 2 AND source_id = 3;
SELECT COUNT(*) AS steam_game_count FROM content WHERE type_id = 3 AND source_id = 2;
SELECT COUNT(*) AS manual_demo_count FROM content WHERE source_id = 4;

-- Backend procedure test: first page and refreshed page for demo user INFP + Pisces
CALL sp_generate_recommendations(1, NULL, 5, FALSE);
CALL sp_generate_recommendations(1, NULL, 5, TRUE);

-- Recommendation test query: demo user INFP + Pisces, all content types
SELECT 
    c.content_id,
    c.title,
    ct.type_name,
    c.rating,
    ROUND(SUM(pref.weight * ctag.tag_weight), 2) AS tag_score,
    ROUND(SUM(pref.weight * ctag.tag_weight) * 0.7 + c.rating * 0.3, 2) AS final_score
FROM content c
JOIN content_types ct ON c.type_id = ct.type_id
JOIN content_tag ctag ON c.content_id = ctag.content_id
JOIN (
    SELECT mt.tag_id, mt.weight
    FROM users u
    JOIN mbti_tag mt ON u.mbti_id = mt.mbti_id
    WHERE u.user_id = 1
    UNION ALL
    SELECT zt.tag_id, zt.weight
    FROM users u
    JOIN zodiac_tag zt ON u.zodiac_id = zt.zodiac_id
    WHERE u.user_id = 1
) pref ON ctag.tag_id = pref.tag_id
GROUP BY c.content_id, c.title, ct.type_name, c.rating
ORDER BY final_score DESC
LIMIT 20;

-- Recommendation test query: Anime only
SELECT 
    c.content_id,
    c.title,
    ct.type_name,
    c.rating,
    ROUND(SUM(pref.weight * ctag.tag_weight), 2) AS tag_score,
    ROUND(SUM(pref.weight * ctag.tag_weight) * 0.7 + c.rating * 0.3, 2) AS final_score
FROM content c
JOIN content_types ct ON c.type_id = ct.type_id
JOIN content_tag ctag ON c.content_id = ctag.content_id
JOIN (
    SELECT mt.tag_id, mt.weight
    FROM users u
    JOIN mbti_tag mt ON u.mbti_id = mt.mbti_id
    WHERE u.user_id = 1
    UNION ALL
    SELECT zt.tag_id, zt.weight
    FROM users u
    JOIN zodiac_tag zt ON u.zodiac_id = zt.zodiac_id
    WHERE u.user_id = 1
) pref ON ctag.tag_id = pref.tag_id
WHERE c.type_id = 2
GROUP BY c.content_id, c.title, ct.type_name, c.rating
ORDER BY final_score DESC
LIMIT 20;

SET SQL_SAFE_UPDATES = 1;
SET FOREIGN_KEY_CHECKS = 1;
