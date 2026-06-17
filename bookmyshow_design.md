# BookMyShow Database Design and Normalization

This document details the database schema design for a movie ticketing platform like BookMyShow, focusing on the scenario depicted in the screenshot:
- Selecting a theater (e.g. "PVR: Nexus")
- Selecting one of the next 7 dates
- Viewing a list of running movies with their certification, languages, formats, and showtimes (along with sound and projection tech like "4K Dolby 7.1", "ATMOS").

---

## 1. Entities & Attributes

Based on the requirements and visual information from the screenshot, the following entities and their attributes are identified:

1. **City**: Represents the geographical location where theaters exist.
   - `city_id` (Primary Key): Unique identifier for a city.
   - `name`: Name of the city (e.g., Bengaluru).
   - `state`: Name of the state (e.g., Karnataka).

2. **Theater**: Represents a physical cinema facility.
   - `theater_id` (Primary Key): Unique identifier for a theater.
   - `name`: Name of the theater (e.g., "PVR: Nexus (Forum, Koramangala)").
   - `address`: Detailed address of the theater.
   - `city_id` (Foreign Key): City where the theater is located.

3. **Screen**: Represents an individual auditorium/hall inside a theater.
   - `screen_id` (Primary Key): Unique identifier for a screen.
   - `theater_id` (Foreign Key): Theater to which the screen belongs.
   - `screen_name`: Name/number of the screen (e.g., "Screen 1", "Playhouse").

4. **Movie**: Represents a film available for scheduling.
   - `movie_id` (Primary Key): Unique identifier for a movie.
   - `title`: Title of the movie (e.g., "Dasara", "Avatar: The Way of Water").
   - `certification`: Censorship/content rating (e.g., "UA", "A", "U").

5. **Language**: Represents the audio track option for a show.
   - `language_id` (Primary Key): Unique identifier for a language.
   - `language_name`: Name of the language (e.g., "Telugu", "Hindi", "English").

6. **Format**: Represents the visual projection format.
   - `format_id` (Primary Key): Unique identifier for a format.
   - `format_name`: Format description (e.g., "2D", "3D").

7. **Show**: Represents a scheduled movie screening event.
   - `show_id` (Primary Key): Unique identifier for a show.
   - `screen_id` (Foreign Key): Screen hosting the show.
   - `movie_id` (Foreign Key): Movie being screened.
   - `language_id` (Foreign Key): Language of the screening.
   - `format_id` (Foreign Key): Format of the screening.
   - `show_date`: Date of the screening.
   - `show_time`: Start time of the screening.
   - `sound_system`: Sound tech used (e.g., "Dolby 7.1", "ATMOS").
   - `projection_system`: Projection tech used (e.g., "2D", "4K", "Playhouse 4K").

---

## 2. Table Structures & Schema

Here is the relational schema definition.

```mermaid
erDiagram
    CITIES ||--o{ THEATERS : hosts
    THEATERS ||--o{ SCREENS : contains
    SCREENS ||--o{ SHOWS : schedules
    MOVIES ||--o{ SHOWS : has
    LANGUAGES ||--o{ SHOWS : spoken-in
    FORMATS ||--o{ SHOWS : projected-in

    CITIES {
        int city_id PK
        varchar name
        varchar state
    }
    THEATERS {
        int theater_id PK
        varchar name
        varchar address
        int city_id FK
    }
    SCREENS {
        int screen_id PK
        int theater_id FK
        varchar screen_name
    }
    MOVIES {
        int movie_id PK
        varchar title
        varchar certification
    }
    LANGUAGES {
        int language_id PK
        varchar language_name
    }
    FORMATS {
        int format_id PK
        varchar format_name
    }
    SHOWS {
        int show_id PK
        int screen_id FK
        int movie_id FK
        int language_id FK
        int format_id FK
        date show_date
        time show_time
        varchar sound_system
        varchar projection_system
    }
```

---

## 3. Normalization Analysis (1NF, 2NF, 3NF, BCNF)

To ensure high performance and prevent data anomalies (insertion, update, deletion), the schema has been normalized up to **BCNF**.

### First Normal Form (1NF)
*Rule: Attributes must contain only atomic values (no repeating groups or multi-valued attributes), and each table must have a primary key.*
- **Verification**: 
  - Every column holds atomic data. E.g., languages ('Telugu', 'Hindi') and formats ('2D', '3D') are split into distinct rows and distinct tables rather than storing comma-separated values in `movies`.
  - All tables have a unique Primary Key defined.
  - *Outcome*: **1NF is satisfied.**

### Second Normal Form (2NF)
*Rule: Must be in 1NF, and all non-prime attributes must be fully functionally dependent on the entire candidate key (no partial dependencies).*
- **Verification**:
  - For tables with single-attribute primary keys (`cities`, `theaters`, `movies`, `languages`, `formats`), partial dependency is mathematically impossible since no subset of a single-attribute key exists.
  - For **`screens`**, the composite candidate key is `(theater_id, screen_name)`. The non-prime attributes are none (if only ID is left), or if we look at `screen_id` as the key, there are no attributes depending on only part of any composite key.
  - For **`shows`**, the candidate keys are `show_id` (single attribute) and `(screen_id, show_date, show_time)` (composite key). 
    - The non-prime attributes are `movie_id`, `language_id`, `format_id`, `sound_system`, and `projection_system`.
    - None of these non-prime attributes are determined by `screen_id` alone, `show_date` alone, or `show_time` alone. For example, knowing a screen doesn't tell us what movie is playing without the date and time.
  - *Outcome*: **2NF is satisfied.**

### Third Normal Form (3NF)
*Rule: Must be in 2NF, and there must be no transitive dependencies of non-prime attributes on candidate keys (i.e., no non-key attribute determines another non-key attribute).*
- **Verification**:
  - In **`shows`**, `show_id` determines `screen_id` which determines `theater_id`. However, to prevent a transitive dependency (`show_id` $\rightarrow$ `screen_id` $\rightarrow$ `theater_id`), **`theater_id` is excluded** from the `shows` table. It must be queried via a join on `screens`.
  - A screen might support Atmos, but a specific show might only run with Dolby 7.1 depending on the movie soundtrack. Thus, there is no FD `screen_id` $\rightarrow$ `sound_system`, eliminating transitive dependency `show_id` $\rightarrow$ `screen_id` $\rightarrow$ `sound_system`.
  - There are no dependencies between `movie_id`, `language_id`, or `format_id`.
  - In **`theaters`**, `theater_id` $\rightarrow$ `city_id`. Since `city_id` is a key in the `cities` table, and `cities` attributes are stored in the `cities` table, there are no transitive dependencies in `theaters`.
  - *Outcome*: **3NF is satisfied.**

### Boyce-Codd Normal Form (BCNF)
*Rule: A table is in BCNF if and only if for every non-trivial functional dependency $X \rightarrow Y$, $X$ is a superkey.*
- **Verification**:
  - **`cities`**: FDs are `city_id` $\rightarrow$ `name, state` and `(name, state)` $\rightarrow$ `city_id`. Both LHS are candidate keys.
  - **`theaters`**: FD is `theater_id` $\rightarrow$ `name, address, city_id`. LHS is the primary key (superkey).
  - **`screens`**: FDs are `screen_id` $\rightarrow$ `theater_id, screen_name` and `(theater_id, screen_name)` $\rightarrow$ `screen_id`. Both LHS are superkeys.
  - **`movies`**: FD is `movie_id` $\rightarrow$ `title, certification`. LHS is a superkey.
  - **`languages`**: FD is `language_id` $\rightarrow$ `language_name` and `language_name` $\rightarrow$ `language_id`. Both LHS are superkeys.
  - **`formats`**: FD is `format_id` $\rightarrow$ `format_name` and `format_name` $\rightarrow$ `format_id`. Both LHS are superkeys.
  - **`shows`**: FDs are:
    1. `show_id` $\rightarrow$ `screen_id, movie_id, language_id, format_id, show_date, show_time, sound_system, projection_system`
    2. `(screen_id, show_date, show_time)` $\rightarrow$ `show_id, movie_id, language_id, format_id, sound_system, projection_system`
    - Both determinants are superkeys.
  - *Outcome*: **BCNF is satisfied.**

---

## 4. Sample Rows

### `cities`
| city_id | name      | state     |
|---------|-----------|-----------|
| 1       | Bengaluru | Karnataka |

### `theaters`
| theater_id | name                            | address                          | city_id |
|------------|---------------------------------|----------------------------------|---------|
| 1          | PVR: Nexus (Forum, Koramangala) | Hosur Rd, Koramangala, Bengaluru | 1       |

### `screens`
| screen_id | theater_id | screen_name |
|-----------|------------|-------------|
| 1         | 1          | Screen 1    |
| 2         | 1          | Screen 2    |
| 3         | 1          | Screen 3    |
| 4         | 1          | Playhouse   |

### `movies`
| movie_id | title                     | certification |
|----------|---------------------------|---------------|
| 1        | Dasara                    | UA            |
| 2        | Kisi Ka Bhai Kisi Ki Jaan | UA            |
| 3        | Tu Jhoothi Main Makkaar   | UA            |
| 4        | Avatar: The Way of Water  | UA            |

### `languages`
| language_id | language_name |
|-------------|---------------|
| 1           | Telugu        |
| 2           | Hindi         |
| 3           | English       |

### `formats`
| format_id | format_name |
|-----------|-------------|
| 1         | 2D          |
| 2         | 3D          |

### `shows`
| show_id | screen_id | movie_id | language_id | format_id | show_date  | show_time | sound_system | projection_system |
|---------|-----------|----------|-------------|-----------|------------|-----------|--------------|-------------------|
| 1       | 1         | 1        | 1           | 1         | 2026-04-25 | 12:15:00  | Dolby 7.1    | 4K                |
| 2       | 2         | 2        | 2           | 1         | 2026-04-25 | 13:00:00  | ATMOS        | 4K                |
| 3       | 2         | 2        | 2           | 1         | 2026-04-25 | 16:10:00  | ATMOS        | 4K                |
| 4       | 2         | 2        | 2           | 1         | 2026-04-25 | 18:20:00  | Dolby 7.1    | 4K                |
| 5       | 2         | 2        | 2           | 1         | 2026-04-25 | 19:20:00  | ATMOS        | 4K                |
| 6       | 2         | 2        | 2           | 1         | 2026-04-25 | 22:30:00  | ATMOS        | 4K                |
| 7       | 3         | 3        | 2           | 1         | 2026-04-25 | 13:15:00  | Dolby 7.1    | 2D                |
| 8       | 4         | 4        | 3           | 2         | 2026-04-25 | 13:20:00  | Dolby 7.1    | Playhouse 4K      |

---

## 5. SQL Implementation (MySQL)

All tables, keys, and test data are available in [schema.sql](file:///c:/Users/karan/Downloads/Bookmyshow/schema.sql).

### P1: Create Table Queries
```sql
CREATE TABLE cities (
    city_id INT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    PRIMARY KEY (city_id),
    UNIQUE KEY uq_city_state (name, state)
);

CREATE TABLE theaters (
    theater_id INT AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city_id INT NOT NULL,
    PRIMARY KEY (theater_id),
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE screens (
    screen_id INT AUTO_INCREMENT,
    theater_id INT NOT NULL,
    screen_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (screen_id),
    UNIQUE KEY uq_theater_screen (theater_id, screen_name),
    FOREIGN KEY (theater_id) REFERENCES theaters(theater_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE movies (
    movie_id INT AUTO_INCREMENT,
    title VARCHAR(150) NOT NULL,
    certification VARCHAR(10) NOT NULL,
    PRIMARY KEY (movie_id)
);

CREATE TABLE languages (
    language_id INT AUTO_INCREMENT,
    language_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (language_id),
    UNIQUE KEY uq_language_name (language_name)
);

CREATE TABLE formats (
    format_id INT AUTO_INCREMENT,
    format_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (format_id),
    UNIQUE KEY uq_format_name (format_name)
);

CREATE TABLE shows (
    show_id INT AUTO_INCREMENT,
    screen_id INT NOT NULL,
    movie_id INT NOT NULL,
    language_id INT NOT NULL,
    format_id INT NOT NULL,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    sound_system VARCHAR(50) NOT NULL,
    projection_system VARCHAR(50) NOT NULL,
    PRIMARY KEY (show_id),
    UNIQUE KEY uq_screen_datetime (screen_id, show_date, show_time),
    FOREIGN KEY (screen_id) REFERENCES screens(screen_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (language_id) REFERENCES languages(language_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (format_id) REFERENCES formats(format_id) ON DELETE RESTRICT ON UPDATE CASCADE
);
```

### P2: Shows and Timings Selection Query
```sql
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
```

---

## 6. How to Submit as a PR on GitHub

Follow these steps to submit this assignment as a PR on GitHub:

1. **Initialize Git & Commit Files**:
   Open a terminal in the project directory (`Bookmyshow`) and run:
   ```bash
   git init
   git add bookmyshow_design.md schema.sql
   git commit -m "feat: Add normalized database design and queries for BookMyShow assignment"
   ```

2. **Create a GitHub Repository**:
   - Go to [GitHub](https://github.com/) and create a new repository (e.g., `Bookmyshow-Assignment`).
   - Leave it empty (do not initialize with a README).

3. **Link Local Repository to GitHub**:
   Run the following commands in your terminal (replace `<username>` with your GitHub username):
   ```bash
   git remote add origin https://github.com/<username>/Bookmyshow-Assignment.git
   git branch -M main
   git push -u origin main
   ```

4. **Create a Feature Branch**:
   To raise a Pull Request, you must push changes from a different branch:
   ```bash
   git checkout -b feature/database-design
   # (Optional) Make any small modification or edit
   git push -u origin feature/database-design
   ```

5. **Open a Pull Request**:
   - Navigate to your repository page on GitHub.
   - You will see a banner saying "feature/database-design had recent pushes less than a minute ago". Click **Compare & pull request**.
   - Fill in the title and description, then click **Create pull request**.
