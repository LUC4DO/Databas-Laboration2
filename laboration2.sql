-- Laboration 2 - Företagets personalregister

-- 1. Databas och användare (körs som root)
CREATE DATABASE IF NOT EXISTS database1;

CREATE USER IF NOT EXISTS 'lucas2'@'localhost' IDENTIFIED BY '<LÖSENORD>';

-- Användaren får bara hantera data i databas1.
GRANT ALL PRIVILEGES ON database1.* TO 'lucas2'@'localhost';

FLUSH PRIVILEGES;

-- 2. Resten körs som lucas2, ansluten till databasen database1
USE database1;

-- Kontrollera vilken användare anslutningen använder
SELECT CURRENT_USER(), DATABASE();

-- Ta bort tabellerna i omvänd beroendeordning så att skriptet kan köras om
DROP TABLE IF EXISTS anstalld_kompetens;
DROP TABLE IF EXISTS kompetens;
DROP TABLE IF EXISTS passerkort;
DROP TABLE IF EXISTS anstalld;
DROP TABLE IF EXISTS avdelning;

-- 3. Tabeller (G)
-- En avdelning kan ha noll, en eller flera anställda.
CREATE TABLE avdelning
(
    avdelning_id INT          NOT NULL AUTO_INCREMENT,
    namn         VARCHAR(100) NOT NULL,
    kontorsort   VARCHAR(100) NOT NULL,
    CONSTRAINT pk_avdelning PRIMARY KEY (avdelning_id)
);

-- Varje anställd tillhör exakt en avdelning (avdelning_id NOT NULL + FK).
CREATE TABLE anstalld
(
    anstalld_id       INT          NOT NULL AUTO_INCREMENT,
    fornamn           VARCHAR(50)  NOT NULL,
    efternamn         VARCHAR(50)  NOT NULL,
    epost             VARCHAR(255) NOT NULL,
    anstallningsdatum DATE         NOT NULL,
    avdelning_id      INT          NOT NULL,
    CONSTRAINT pk_anstalld PRIMARY KEY (anstalld_id),
    CONSTRAINT uq_anstalld_epost UNIQUE (epost),
    CONSTRAINT fk_anstalld_avdelning FOREIGN KEY (avdelning_id)
        REFERENCES avdelning (avdelning_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- Ett passerkort tillhör exakt en anställd (anstalld_id NOT NULL + FK)
-- och en anställd kan ha högst ett kort (UNIQUE på anstalld_id).
CREATE TABLE passerkort
(
    passerkort_id       INT         NOT NULL AUTO_INCREMENT,
    kortnummer          VARCHAR(20) NOT NULL,
    utfardandedatum     DATE        NOT NULL,
    sista_giltighetsdag DATE        NOT NULL,
    anstalld_id         INT         NOT NULL,
    CONSTRAINT pk_passerkort PRIMARY KEY (passerkort_id),
    CONSTRAINT uq_passerkort_kortnummer UNIQUE (kortnummer),
    CONSTRAINT uq_passerkort_anstalld UNIQUE (anstalld_id),
    CONSTRAINT ck_passerkort_datum CHECK (sista_giltighetsdag >= utfardandedatum),
    CONSTRAINT fk_passerkort_anstalld FOREIGN KEY (anstalld_id)
        REFERENCES anstalld (anstalld_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 4. Tabeller (VG) - kompetenser, många-till-många via kopplingstabell
-- En kompetens kan finnas utan att någon anställd har den.
CREATE TABLE kompetens
(
    kompetens_id INT          NOT NULL AUTO_INCREMENT,
    namn         VARCHAR(100) NOT NULL,
    beskrivning  VARCHAR(500) NOT NULL,
    CONSTRAINT pk_kompetens PRIMARY KEY (kompetens_id),
    CONSTRAINT uq_kompetens_namn UNIQUE (namn)
);

-- Kopplingstabell. Den sammansatta primärnyckeln gör att samma kompetens
-- inte kan kopplas till samma anställd flera gånger.
CREATE TABLE anstalld_kompetens
(
    anstalld_id  INT NOT NULL,
    kompetens_id INT NOT NULL,
    CONSTRAINT pk_anstalld_kompetens PRIMARY KEY (anstalld_id, kompetens_id),
    CONSTRAINT fk_ak_anstalld FOREIGN KEY (anstalld_id)
        REFERENCES anstalld (anstalld_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ak_kompetens FOREIGN KEY (kompetens_id)
        REFERENCES kompetens (kompetens_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- 5. Testdata
-- Marknad (4) har inga anställda.
INSERT INTO avdelning (avdelning_id, namn, kontorsort)
VALUES (1, 'IT', 'Stockholm'),
       (2, 'Ekonomi', 'Göteborg'),
       (3, 'HR', 'Malmö'),
       (4, 'Marknad', 'Uppsala');

-- IT har tre anställda, Ekonomi två och HR en.
INSERT INTO anstalld (anstalld_id, fornamn, efternamn, epost, anstallningsdatum, avdelning_id)
VALUES (1, 'Anna', 'Svensson', 'anna.svensson@foretaget.se', '2019-03-01', 1),
       (2, 'Erik', 'Johansson', 'erik.johansson@foretaget.se', '2020-08-15', 1),
       (3, 'Sara', 'Lindqvist', 'sara.lindqvist@foretaget.se', '2023-01-10', 1),
       (4, 'Johan', 'Berg', 'johan.berg@foretaget.se', '2018-05-20', 2),
       (5, 'Maria', 'Nilsson', 'maria.nilsson@foretaget.se', '2024-09-02', 2),
       (6, 'Karin', 'Holm', 'karin.holm@foretaget.se', '2021-11-01', 3);

-- Sara (3) och Maria (5) saknar passerkort.
INSERT INTO passerkort (passerkort_id, kortnummer, utfardandedatum, sista_giltighetsdag, anstalld_id)
VALUES (1, 'PK-1001', '2025-01-15', '2027-01-14', 1),
       (2, 'PK-1002', '2025-02-01', '2027-01-31', 2),
       (3, 'PK-1003', '2024-06-10', '2026-06-09', 4),
       (4, 'PK-1004', '2025-03-20', '2027-03-19', 6);

-- Kubernetes (5) hör ännu inte till någon anställd.
INSERT INTO kompetens (kompetens_id, namn, beskrivning)
VALUES (1, 'Java', 'Objektorienterad programmering i Java'),
       (2, 'SQL', 'Databasdesign och frågor i SQL'),
       (3, 'Projektledning', 'Planering och ledning av projekt'),
       (4, 'Redovisning', 'Bokföring och bokslut'),
       (5, 'Kubernetes', 'Drift av containerbaserade system');

-- Anna (1) har flera kompetenser, SQL finns hos flera anställda
-- och Maria (5) saknar registrerade kompetenser.
INSERT INTO anstalld_kompetens (anstalld_id, kompetens_id)
VALUES (1, 1),
       (1, 2),
       (1, 3),
       (2, 1),
       (2, 2),
       (3, 2),
       (4, 2),
       (4, 4),
       (6, 3);

-- 6. Kontroll av reglerna (ska ge fel)

-- Avdelning som inte finns -> fel på fk_anstalld_avdelning
-- INSERT INTO anstalld (fornamn, efternamn, epost, anstallningsdatum, avdelning_id)
-- VALUES ('Test', 'Testsson', 'test@foretaget.se', '2025-01-01', 99);

-- Anna har redan ett kort -> fel på uq_passerkort_anstalld
-- INSERT INTO passerkort (kortnummer, utfardandedatum, sista_giltighetsdag, anstalld_id)
-- VALUES ('PK-9999', '2025-01-01', '2026-01-01', 1);

-- Samma e-post två gånger -> fel på uq_anstalld_epost
-- INSERT INTO anstalld (fornamn, efternamn, epost, anstallningsdatum, avdelning_id)
-- VALUES ('Anna', 'Kopia', 'anna.svensson@foretaget.se', '2025-01-01', 1);

-- Samma kompetens två gånger på samma anställd -> fel på pk_anstalld_kompetens
-- INSERT INTO anstalld_kompetens (anstalld_id, kompetens_id)
-- VALUES (1, 1);

-- 7. Sökfrågor - G
-- G1. Anställda med avdelning (INNER JOIN)
SELECT a.fornamn, a.efternamn, av.namn AS avdelning
FROM anstalld a
         INNER JOIN avdelning av ON av.avdelning_id = a.avdelning_id
ORDER BY av.namn, a.efternamn;

-- G2. Avdelningar med anställda, även avdelningar utan anställda (LEFT JOIN)
SELECT av.namn AS avdelning, a.fornamn, a.efternamn
FROM avdelning av
         LEFT JOIN anstalld a ON a.avdelning_id = av.avdelning_id
ORDER BY av.namn, a.efternamn;

-- 8. Sökfrågor - VG
-- VG1. Alla anställda med avdelning och eventuellt kortnummer
SELECT a.fornamn, a.efternamn, av.namn AS avdelning, p.kortnummer
FROM anstalld a
         INNER JOIN avdelning av ON av.avdelning_id = a.avdelning_id
         LEFT JOIN passerkort p ON p.anstalld_id = a.anstalld_id
ORDER BY a.efternamn;

-- VG2. Alla avdelningar, deras anställda och eventuella kortnummer
SELECT av.namn AS avdelning, a.fornamn, a.efternamn, p.kortnummer
FROM avdelning av
         LEFT JOIN anstalld a ON a.avdelning_id = av.avdelning_id
         LEFT JOIN passerkort p ON p.anstalld_id = a.anstalld_id
ORDER BY av.namn, a.efternamn;

-- VG3. En anställds samlade uppgifter - Anna Svensson (id 1, flera kompetenser)
SELECT a.anstalld_id,
       a.fornamn,
       a.efternamn,
       a.epost,
       a.anstallningsdatum,
       av.avdelning_id,
       av.namn       AS avdelning,
       av.kontorsort,
       p.passerkort_id,
       p.kortnummer,
       p.utfardandedatum,
       p.sista_giltighetsdag,
       k.namn        AS kompetens,
       k.beskrivning AS kompetensbeskrivning
FROM anstalld a
         LEFT JOIN avdelning av ON av.avdelning_id = a.avdelning_id
         LEFT JOIN passerkort p ON p.anstalld_id = a.anstalld_id
         LEFT JOIN anstalld_kompetens ak ON ak.anstalld_id = a.anstalld_id
         LEFT JOIN kompetens k ON k.kompetens_id = ak.kompetens_id
WHERE a.anstalld_id = 1
ORDER BY k.namn;

-- VG3b. Anställd utan passerkort - Sara Lindqvist (id 3)
SELECT a.anstalld_id,
       a.fornamn,
       a.efternamn,
       a.epost,
       a.anstallningsdatum,
       av.avdelning_id,
       av.namn       AS avdelning,
       av.kontorsort,
       p.passerkort_id,
       p.kortnummer,
       p.utfardandedatum,
       p.sista_giltighetsdag,
       k.namn        AS kompetens,
       k.beskrivning AS kompetensbeskrivning
FROM anstalld a
         LEFT JOIN avdelning av ON av.avdelning_id = a.avdelning_id
         LEFT JOIN passerkort p ON p.anstalld_id = a.anstalld_id
         LEFT JOIN anstalld_kompetens ak ON ak.anstalld_id = a.anstalld_id
         LEFT JOIN kompetens k ON k.kompetens_id = ak.kompetens_id
WHERE a.anstalld_id = 3
ORDER BY k.namn;

-- VG3c. Anställd utan kompetenser (och utan kort) - Maria Nilsson (id 5)
SELECT a.anstalld_id,
       a.fornamn,
       a.efternamn,
       a.epost,
       a.anstallningsdatum,
       av.avdelning_id,
       av.namn       AS avdelning,
       av.kontorsort,
       p.passerkort_id,
       p.kortnummer,
       p.utfardandedatum,
       p.sista_giltighetsdag,
       k.namn        AS kompetens,
       k.beskrivning AS kompetensbeskrivning
FROM anstalld a
         LEFT JOIN avdelning av ON av.avdelning_id = a.avdelning_id
         LEFT JOIN passerkort p ON p.anstalld_id = a.anstalld_id
         LEFT JOIN anstalld_kompetens ak ON ak.anstalld_id = a.anstalld_id
         LEFT JOIN kompetens k ON k.kompetens_id = ak.kompetens_id
WHERE a.anstalld_id = 5
ORDER BY k.namn;

-- VG4a. Avdelningar och anställda med INNER JOIN
SELECT av.namn AS avdelning, a.fornamn, a.efternamn
FROM avdelning av
         INNER JOIN anstalld a ON a.avdelning_id = av.avdelning_id
ORDER BY av.namn, a.efternamn;

-- VG4b. Samma fråga med LEFT JOIN
SELECT av.namn AS avdelning, a.fornamn, a.efternamn
FROM avdelning av
         LEFT JOIN anstalld a ON a.avdelning_id = av.avdelning_id
ORDER BY av.namn, a.efternamn;
