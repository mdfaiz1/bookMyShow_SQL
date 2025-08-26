-- =========================================
-- BookMyShow Ticketing DB Schema
-- =========================================

-- 1) City
CREATE TABLE City (
  city_id     INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  state       VARCHAR(100) NOT NULL,
  country     VARCHAR(100) NOT NULL,
  CONSTRAINT uq_city UNIQUE (name, state, country)
) ENGINE=InnoDB;

-- 2) Theatre
CREATE TABLE Theatre (
  theatre_id   INT AUTO_INCREMENT PRIMARY KEY,
  city_id      INT NOT NULL,
  name         VARCHAR(150) NOT NULL,
  address_line VARCHAR(255) NOT NULL,
  pincode      VARCHAR(12) NOT NULL,
  operator_name VARCHAR(150) NULL,
  CONSTRAINT fk_theatre_city FOREIGN KEY (city_id)
    REFERENCES City(city_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT uq_theatre_city_name UNIQUE (city_id, name)
) ENGINE=InnoDB;

-- 3) Screen
CREATE TABLE Screen (
  screen_id   INT AUTO_INCREMENT PRIMARY KEY,
  theatre_id  INT NOT NULL,
  name        VARCHAR(100) NOT NULL,
  capacity    INT NOT NULL CHECK (capacity > 0),
  CONSTRAINT fk_screen_theatre FOREIGN KEY (theatre_id)
    REFERENCES Theatre(theatre_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT uq_screen_name_per_theatre UNIQUE (theatre_id, name)
) ENGINE=InnoDB;

-- 4) Movie
CREATE TABLE Movie (
  movie_id      INT AUTO_INCREMENT PRIMARY KEY,
  title         VARCHAR(200) NOT NULL,
  duration_min  INT NOT NULL CHECK (duration_min > 0),
  language      VARCHAR(50) NOT NULL,
  format        VARCHAR(20) NOT NULL,  -- e.g., '2D','3D','IMAX'
  certificate   VARCHAR(10) NOT NULL,  -- e.g., 'U','UA','A'
  release_date  DATE NOT NULL,
  CONSTRAINT uq_movie_title_lang_format_release UNIQUE (title, language, format, release_date)
) ENGINE=InnoDB;

-- 5) Showtime
CREATE TABLE Showtime (
  show_id    INT AUTO_INCREMENT PRIMARY KEY,
  screen_id  INT NOT NULL,
  movie_id   INT NOT NULL,
  start_at   DATETIME NOT NULL,
  base_price DECIMAL(8,2) NULL CHECK (base_price >= 0),
  CONSTRAINT fk_showtime_screen FOREIGN KEY (screen_id)
    REFERENCES Screen(screen_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_showtime_movie FOREIGN KEY (movie_id)
    REFERENCES Movie(movie_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT uq_showtime_unique_per_screen_start UNIQUE (screen_id, start_at)
) ENGINE=InnoDB;

-- =========================================
-- Sample Data
-- =========================================

-- Cities
INSERT INTO City (name, state, country) VALUES
  ('Mumbai', 'Maharashtra', 'India'),
  ('Bengaluru', 'Karnataka', 'India');

-- Theatres
INSERT INTO Theatre (city_id, name, address_line, pincode, operator_name) VALUES
  (1, 'PVR Phoenix Mall', 'Phoenix Palladium, Lower Parel', '400013', 'PVR Cinemas'),
  (1, 'INOX R-City', 'R City Mall, Ghatkopar', '400086', 'INOX'),
  (2, 'Cinepolis Orion', 'Orion Mall, Rajajinagar', '560055', 'Cinepolis');

-- Screens
INSERT INTO Screen (theatre_id, name, capacity) VALUES
  (1, 'Audi 1', 220),
  (1, 'Audi 2', 180),
  (2, 'Screen 1', 200),
  (3, 'MAX 1', 250);

-- Movies
INSERT INTO Movie (title, duration_min, language, format, certificate, release_date) VALUES
  ('Stellar Odyssey', 150, 'English', 'IMAX', 'UA', '2025-08-01'),
  ('Desi Heist',      130, 'Hindi',  '2D',   'UA', '2025-07-18'),
  ('Laugh Riot',      120, 'Hindi',  '2D',   'U',  '2025-08-15');

-- Showtimes
INSERT INTO Showtime (screen_id, movie_id, start_at, base_price) VALUES
  (1, 1, '2025-08-26 10:00:00', 450.00),
  (1, 2, '2025-08-26 13:45:00', 350.00),
  (1, 3, '2025-08-26 17:00:00', 300.00),
  (2, 2, '2025-08-26 11:15:00', 320.00),
  (2, 3, '2025-08-26 15:00:00', 280.00),
  (3, 1, '2025-08-26 09:30:00', 400.00),
  (4, 1, '2025-08-26 19:00:00', 500.00),
  (1, 1, '2025-08-27 10:00:00', 450.00);

-- =========================================
-- P2 Query: Shows for a given theatre and date
-- =========================================
-- Example: Theatre = 1, Date = 2025-08-26
SELECT
  m.title            AS movie_title,
  sc.name            AS screen_name,
  TIME(sh.start_at)  AS show_time,
  m.language,
  m.format,
  sh.base_price
FROM Showtime sh
JOIN Screen  sc ON sc.screen_id = sh.screen_id
JOIN Theatre th ON th.theatre_id = sc.theatre_id
JOIN Movie   m  ON m.movie_id = sh.movie_id
WHERE th.theatre_id = 1
  AND DATE(sh.start_at) = '2025-08-26'
ORDER BY show_time, screen_name, movie_title;
