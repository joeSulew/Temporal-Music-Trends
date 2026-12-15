CREATE SCHEMA IF NOT EXISTS analytics;
 
CREATE SCHEMA IF NOT EXISTS music;
 
-- One row per Billboard Hot 100 entry from kaggle
CREATE TABLE IF NOT EXISTS music.tracks (
    track_id          INT PRIMARY KEY,
    chart_year        INT  NOT NULL,
    chart_rank        INT,
    track_name        TEXT NOT NULL,
    artist            TEXT NOT NULL,
    lyrics            TEXT,
    main_genres       TEXT, -- This is pulled from spotify and gave me like random things
    main_genre_clean  TEXT  -- (done in python) This is just scores number of related geners and categorises in 1 or 2 genres
);
 
-- audio features from spotify and anna's achrive
CREATE TABLE IF NOT EXISTS music.audio_features (
    track_id          INT PRIMARY KEY REFERENCES music.tracks(track_id) ON DELETE CASCADE,
    danceability      NUMERIC,
    energy            NUMERIC,
    loudness          NUMERIC,
    speechiness       NUMERIC,
    acousticness      NUMERIC,
    instrumentalness  NUMERIC,
    liveness          NUMERIC,
    valence           NUMERIC
);
 
-- main_genre_clean holds up to 2 genres "hip hop, r&b" this splits them
CREATE TABLE IF NOT EXISTS music.track_genres (
    track_id  INT  REFERENCES music.tracks(track_id) ON DELETE CASCADE,
    genre     TEXT NOT NULL,
    weight    NUMERIC NOT NULL,
    PRIMARY KEY (track_id, genre)
);
 
CREATE INDEX IF NOT EXISTS idx_tracks_year  ON music.tracks(chart_year);
CREATE INDEX IF NOT EXISTS idx_genres_genre ON music.track_genres(genre);
 
-- SQL version of pivot_perc which is pretty much genre share of the chart per year
CREATE OR REPLACE VIEW music.genre_share_by_year AS
SELECT chart_year,
       main_genre_clean AS genre,
       COUNT(*) AS n_tracks,
       COUNT(*)::NUMERIC / SUM(COUNT(*)) OVER (PARTITION BY chart_year) AS share
FROM music.tracks
WHERE main_genre_clean IS NOT NULL
GROUP BY chart_year, main_genre_clean;
 
-- SQL version of pivot_df_audio which is pretty much yearly mean of each audio feature
CREATE OR REPLACE VIEW music.audio_means_by_year AS
SELECT t.chart_year,
       AVG(a.danceability)     AS danceability,
       AVG(a.energy)           AS energy,
       AVG(a.loudness)         AS loudness,
       AVG(a.speechiness)      AS speechiness,
       AVG(a.acousticness)     AS acousticness,
       AVG(a.instrumentalness) AS instrumentalness,
       AVG(a.liveness)         AS liveness,
       AVG(a.valence)          AS valence
FROM music.tracks t
JOIN music.audio_features a USING (track_id)
GROUP BY t.chart_year
ORDER BY t.chart_year;

