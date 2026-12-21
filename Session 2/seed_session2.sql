DROP TABLE IF EXISTS sightings, bounties, hunters, planets;

CREATE TABLE planets (
    name TEXT,
    population INT,
    coordinates TEXT
);

CREATE TABLE hunters (
    name TEXT,
    money INT,
    planet TEXT
);

CREATE TABLE bounties (
    name TEXT,
    reward INT,
    claimed BOOL,
    claimed_by TEXT
);

-- SERIAL PRIMARY KEY lets PostgreSQL auto-increment id on INSERT (needed for Session 4 POST /sightings)
CREATE TABLE sightings (
    id SERIAL PRIMARY KEY,
    planet TEXT,
    target TEXT,
    date TEXT
);

INSERT INTO planets (name, population, coordinates) VALUES
    ('Terminus', 151901, '141.31, 79.02'),
    ('Bulwark',  89101,  '201.9, 91.03'),
    ('Tranitor', 703861, '-411.39, 318.05'),
    ('Aeternia', 705391, '831.77, -121.9');

INSERT INTO hunters (name, money, planet) VALUES
    ('Django',    5000, 'Terminus'),
    ('Karllllll',  300, 'Terminus'),
    ('Odoacer',   2000, 'Bulwark'),
    ('Atilla',     800, 'Aeternia');

INSERT INTO bounties (name, reward, claimed, claimed_by) VALUES
    ('Ricimir',    1000, FALSE, NULL),
    ('Basillicus',  500, FALSE, NULL),
    ('Augustulus',  200, TRUE,  'Odoacer'),
    ('Aetius',      300, FALSE, NULL);

-- id is omitted because SERIAL PRIMARY KEY assigns 1..15 automatically
INSERT INTO sightings (planet, target, date) VALUES
    ('Terminus', 'Augustulus', '12/18/2026'),
    ('Bulwark',  'Ricimir',    '12/01/2026'),
    ('Tranitor', 'Basillicus', '12/03/2026'),
    ('Aeternia', 'Aetius',     '12/05/2026'),
    ('Terminus', 'Ricimir',    '12/07/2026'),
    ('Bulwark',  'Augustulus', '12/09/2026'),
    ('Tranitor', 'Ricimir',    '12/10/2026'),
    ('Aeternia', 'Basillicus', '12/12/2026'),
    ('Terminus', 'Basillicus', '12/13/2026'),
    ('Bulwark',  'Aetius',     '12/14/2026'),
    ('Terminus', 'Ricimir',    '12/15/2026'),
    ('Tranitor', 'Aetius',     '12/16/2026'),
    ('Aeternia', 'Ricimir',    '12/17/2026'),
    ('Bulwark',  'Basillicus', '12/19/2026'),
    ('Terminus', 'Aetius',     '12/20/2026');
