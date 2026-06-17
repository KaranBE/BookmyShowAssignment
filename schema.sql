-- BookMyShow Database Schema and Queries
-- Database Compatibility: MySQL 5.7+ / 8.0+

CREATE DATABASE IF NOT EXISTS bookmyshow;
USE bookmyshow;

-- =========================================================================
-- P1: TABLE CREATIONS (DDL)
-- =========================================================================

-- 1. Cities Table
-- Normalization: 1NF, 2NF, 3NF, BCNF (LHS of all FDs are candidate keys)
CREATE TABLE IF NOT EXISTS cities (
    city_id INT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    PRIMARY KEY (city_id),
    UNIQUE KEY uq_city_state (name, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Theaters Table
-- Normalization: 1NF, 2NF, 3NF, BCNF (theater_id is the primary key and sole determinant)
CREATE TABLE IF NOT EXISTS theaters (
    theater_id INT AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city_id INT NOT NULL,
    PRIMARY KEY (theater_id),
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Screens Table
-- Normalization: 1NF, 2NF, 3NF, BCNF (screen_id and (theater_id, screen_name) are candidate keys)
CREATE TABLE IF NOT EXISTS screens (
    screen_id INT AUTO_INCREMENT,
    theater_id INT NOT NULL,
    screen_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (screen_id),
    UNIQUE KEY uq_theater_screen (theater_id, screen_name),
    FOREIGN KEY (theater_id) REFERENCES theaters(theater_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Movies Table
-- Normalization: 1NF, 2NF, 3NF, BCNF (movie_id is primary key and sole determinant)
CREATE TABLE IF NOT EXISTS movies (
    movie_id INT AUTO_INCREMENT,
    title VARCHAR(150) NOT NULL,
    certification VARCHAR(10) NOT NULL, -- E.g., 'U', 'UA', 'A'
    PRIMARY KEY (movie_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Languages Table
-- Normalization: 1NF, 2NF, 3NF, BCNF (language_id and language_name are unique keys)
CREATE TABLE IF NOT EXISTS languages (
    language_id INT AUTO_INCREMENT,
    language_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (language_id),
    UNIQUE KEY uq_language_name (language_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Formats Table
-- Normalization: 1NF, 2NF, 3NF, BCNF (format_id and format_name are unique keys)
CREATE TABLE IF NOT EXISTS formats (
    format_id INT AUTO_INCREMENT,
    format_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (format_id),
    UNIQUE KEY uq_format_name (format_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. Shows Table
-- Normalization: 1NF, 2NF, 3NF, BCNF
-- Candidate keys: show_id, (screen_id, show_date, show_time)
CREATE TABLE IF NOT EXISTS shows (
    show_id INT AUTO_INCREMENT,
    screen_id INT NOT NULL,
    movie_id INT NOT NULL,
    language_id INT NOT NULL,
    format_id INT NOT NULL,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    sound_system VARCHAR(50) NOT NULL,      -- E.g., 'Dolby 7.1', 'ATMOS'
    projection_system VARCHAR(50) NOT NULL, -- E.g., '2D', '4K', 'Playhouse 4K'
    PRIMARY KEY (show_id),
    UNIQUE KEY uq_screen_datetime (screen_id, show_date, show_time),
    FOREIGN KEY (screen_id) REFERENCES screens(screen_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (language_id) REFERENCES languages(language_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (format_id) REFERENCES formats(format_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================================================
-- P1: SAMPLE DATA ENTRIES (DML)
-- =========================================================================

-- Insert City
INSERT INTO cities (name, state) VALUES 
('Bengaluru', 'Karnataka');

-- Insert Theater (PVR: Nexus (Forum, Koramangala) in Bengaluru)
INSERT INTO theaters (name, address, city_id) VALUES 
('PVR: Nexus (Forum, Koramangala)', 'Hosur Rd, Koramangala, Bengaluru', 1);

-- Insert Screens for the Theater
INSERT INTO screens (theater_id, screen_name) VALUES 
(1, 'Screen 1'),
(1, 'Screen 2'),
(1, 'Screen 3'),
(1, 'Playhouse');

-- Insert Movies
INSERT INTO movies (title, certification) VALUES 
('Dasara', 'UA'),
('Kisi Ka Bhai Kisi Ki Jaan', 'UA'),
('Tu Jhoothi Main Makkaar', 'UA'),
('Avatar: The Way of Water', 'UA');

-- Insert Languages
INSERT INTO languages (language_name) VALUES 
('Telugu'),
('Hindi'),
('English');

-- Insert Formats
INSERT INTO formats (format_name) VALUES 
('2D'),
('3D');

-- Insert Shows for Date: 2026-04-25 (Tue, 25 Apr)
-- Data matches the screen metadata and showtimes from the screenshot
INSERT INTO shows (screen_id, movie_id, language_id, format_id, show_date, show_time, sound_system, projection_system) VALUES 
-- 1. Dasara (UA) - Telugu, 2D - 12:15 PM | 4K Dolby 7.1
(1, 1, 1, 1, '2026-04-25', '12:15:00', 'Dolby 7.1', '4K'),

-- 2. Kisi Ka Bhai Kisi Ki Jaan (UA) - Hindi, 2D - multiple shows
-- 01:00 PM | 4K ATMOS
(2, 2, 2, 1, '2026-04-25', '13:00:00', 'ATMOS', '4K'),
-- 04:10 PM | 4K ATMOS
(2, 2, 2, 1, '2026-04-25', '16:10:00', 'ATMOS', '4K'),
-- 06:20 PM | 4K Dolby 7.1
(2, 2, 2, 1, '2026-04-25', '18:20:00', 'Dolby 7.1', '4K'),
-- 07:20 PM | 4K ATMOS
(2, 2, 2, 1, '2026-04-25', '19:20:00', 'ATMOS', '4K'),
-- 10:30 PM | 4K ATMOS
(2, 2, 2, 1, '2026-04-25', '22:30:00', 'ATMOS', '4K'),

-- 3. Tu Jhoothi Main Makkaar (UA) - Hindi, 2D - 01:15 PM | Dolby 7.1
(3, 3, 2, 1, '2026-04-25', '13:15:00', 'Dolby 7.1', '2D'),

-- 4. Avatar: The Way of Water (UA) - English, 3D - 01:20 PM | Playhouse 4K
(4, 4, 3, 2, '2026-04-25', '13:20:00', 'Dolby 7.1', 'Playhouse 4K');


-- =========================================================================
-- P2: QUERY FOR SHOWS AND TIMINGS
-- =========================================================================

-- List all shows on a given date ('2026-04-25') at a given theater ('PVR: Nexus (Forum, Koramangala)')
-- returns: Movie Title, Certification, Language, Format, Show Time, Sound system, Projection system, Screen
SELECT 
    m.title AS movie_title,
    m.certification,
    l.language_name AS language,
    f.format_name AS format,
    TIME_FORMAT(s.show_time, '%h:%i %p') AS show_time,
    s.sound_system,
    s.projection_system,
    scr.screen_name
FROM 
    shows s
JOIN 
    movies m ON s.movie_id = m.movie_id
JOIN 
    languages l ON s.language_id = l.language_id
JOIN 
    formats f ON s.format_id = f.format_id
JOIN 
    screens scr ON s.screen_id = scr.screen_id
JOIN 
    theaters t ON scr.theater_id = t.theater_id
WHERE 
    t.name = 'PVR: Nexus (Forum, Koramangala)' 
    AND s.show_date = '2026-04-25'
ORDER BY 
    movie_title, 
    s.show_time;
