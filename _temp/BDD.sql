CREATE DATABASE IF NOT EXISTS tasty_crousty_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE tasty_crousty_db;

-- 1. Utilisateurs
CREATE TABLE users (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    username VARCHAR(60) NOT NULL,
    email VARCHAR(190) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_username (username),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

-- 2. Restaurants Tasty Crousty
CREATE TABLE restaurants (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    address VARCHAR(255) NOT NULL,
    postal_code VARCHAR(20) NULL,
    city VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'France',
    latitude DECIMAL(9, 6) NOT NULL,
    longitude DECIMAL(9, 6) NOT NULL,
    google_place_id VARCHAR(128) NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_restaurants_place_id (google_place_id),
    KEY idx_restaurants_city (city),
    KEY idx_restaurants_coords (latitude, longitude)
) ENGINE=InnoDB;

-- 3. Visites et notes des utilisateurs
CREATE TABLE user_visits (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    restaurant_id BIGINT UNSIGNED NOT NULL,
    visited_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    rating TINYINT UNSIGNED NULL, -- Note de 1 à 5 (NULL si visite cochée sans note)
    comment TEXT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY idx_visits_user (user_id),
    KEY idx_visits_restaurant (restaurant_id),
    KEY idx_visits_user_restaurant (user_id, restaurant_id),
    CONSTRAINT chk_visits_rating CHECK (rating IS NULL OR rating BETWEEN 1 AND 5),
    CONSTRAINT fk_visits_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_visits_restaurant FOREIGN KEY (restaurant_id)
        REFERENCES restaurants (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 4. Vue pour la carte : restaurants actifs + moyenne globale des notes
CREATE OR REPLACE VIEW v_restaurants_map AS
SELECT 
    r.id,
    r.name,
    r.address,
    r.postal_code,
    r.city,
    r.country,
    r.latitude,
    r.longitude,
    ROUND(AVG(uv.rating), 1) AS average_rating,
    COUNT(uv.rating) AS ratings_count,
    COUNT(uv.id) AS total_visits_count
FROM restaurants r
LEFT JOIN user_visits uv ON uv.restaurant_id = r.id
WHERE r.is_active = 1
GROUP BY 
    r.id,
    r.name,
    r.address,
    r.postal_code,
    r.city,
    r.country,
    r.latitude,
    r.longitude;
