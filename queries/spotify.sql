------------------------------------------------------------
-- Spotify Analysis (2000–2022)
------------------------------------------------------------
-- This project analyzes Spotify song features to help in identifying trends and find your favourite tracks.


-- Use the Spotify database to avoid using Spotify.dbo.SpotifyData
USE Spotify;    
GO


------------------------------------------------------------
-- Common Table Expression (CTE) to alias dataset as SD
------------------------------------------------------------
WITH SD AS (
    SELECT *
    FROM SpotifyData
)


------------------------------------------------------------
-- Queries Start
------------------------------------------------------------


------------------------------------------------------------
-- Basic Databaseviews
------------------------------------------------------------


-- 1. View entire dataset
SELECT * FROM SD;



-- 2. Number of songs per artist
SELECT artist_name, COUNT(*) AS Number_of_Songs
FROM SD
GROUP BY artist_name
ORDER BY Number_of_Songs DESC;



-- 3. Top 10 songs by popularity
SELECT DISTINCT TOP 10 track_name, album, artist_name, year, track_popularity AS popularity
FROM SD
ORDER BY popularity DESC;



-- 4. Number of songs per year
SELECT year, COUNT(track_name) AS Number_of_Songs
FROM SD
GROUP BY year
ORDER BY year DESC;



-- 5. Top song for each year
SELECT year, track_name, album, artist_name, track_popularity AS popularity
FROM (
    SELECT year, track_name, album, artist_name, track_popularity,
           ROW_NUMBER() OVER (PARTITION BY year ORDER BY track_popularity DESC) AS rn
    FROM SD
) ranked_songs
WHERE rn = 1;





------------------------------------------------------------
-- Tempo Analysis
------------------------------------------------------------

-- 1. Average tempo
SELECT AVG(tempo) AS Avg_tempo FROM SD;



-- 2. Classification based on dynamic average tempo
SELECT track_name, tempo,
       CASE 
            WHEN tempo > AVG(tempo) THEN 'Above Average Tempo'
            WHEN tempo = AVG(tempo) THEN 'Average Tempo'
            ELSE 'Below Average Tempo'
       END AS TempoAverage
FROM SD;



-- 3. Top 10 highest tempo songs
SELECT TOP 10 track_name, tempo
FROM SD
ORDER BY tempo DESC;



-- 4. Tempo range counts 
SELECT
    SUM(CASE WHEN tempo BETWEEN 60.00 AND 100.00 THEN 1 ELSE 0 END) AS Classical_Music,
    SUM(CASE WHEN tempo > 100.00 AND tempo <= 120.00 THEN 1 ELSE 0 END) AS Modern_Music,
    SUM(CASE WHEN tempo > 120.00 AND tempo <= 150.00 THEN 1 ELSE 0 END) AS Dance_Music,
    SUM(CASE WHEN tempo > 150.00 THEN 1 ELSE 0 END) AS HighTempo_Music
FROM SD;





------------------------------------------------------------
-- Energy Analysis
------------------------------------------------------------

-- 1. Average energy
SELECT AVG(energy) AS Average_Energy FROM SD;



-- 2. Classification based on energy
SELECT track_name, energy,
       CASE
            WHEN energy >= 0.1 AND energy < 0.3 THEN 'Calm Music'
            WHEN energy >= 0.3 AND energy < 0.6 THEN 'Moderate Music'
            ELSE 'Energetic Music'
       END AS EnergyCategory
FROM SD;



-- 3. Energy range counts
SELECT
    SUM(CASE WHEN energy >= 0.0 AND energy < 0.3 THEN 1 ELSE 0 END) AS Calm_Music,
    SUM(CASE WHEN energy >= 0.3 AND energy < 0.6 THEN 1 ELSE 0 END) AS Moderate_Music,
    SUM(CASE WHEN energy >= 0.6 THEN 1 ELSE 0 END) AS Energetic_Music
FROM SD;





------------------------------------------------------------
-- Danceability Analysis
------------------------------------------------------------

-- 1. Average danceability
SELECT AVG(danceability) AS Avg_danceability FROM SD;



-- 2. Top 20 tracks based on danceability classification
SELECT TOP 20 track_name, danceability,
       CASE
            WHEN danceability >= 0.69 AND danceability < 0.79 THEN 'Low Danceability'
            WHEN (danceability >= 0.49 AND danceability < 0.69) OR (danceability >= 0.79 AND danceability < 0.89) THEN 'Moderate Danceability'
            WHEN (danceability >= 0.39 AND danceability < 0.49) OR (danceability >= 0.89 AND danceability <= 0.99) THEN 'High Danceability'
            ELSE 'Cannot Dance on this One'
       END AS DanceabilityCategory
FROM SD
ORDER BY track_popularity DESC;



-- 3. Danceability range counts
SELECT
    SUM(CASE WHEN danceability >= 0.59 AND danceability < 0.79 THEN 1 ELSE 0 END) AS LowDanceability,
    SUM(CASE WHEN (danceability >= 0.49 AND danceability < 0.59) OR (danceability >= 0.79 AND danceability < 0.89) THEN 1 ELSE 0 END) AS ModerateDanceability,
    SUM(CASE WHEN (danceability >= 0.39 AND danceability < 0.49) OR (danceability >= 0.89 AND danceability <= 1.00) THEN 1 ELSE 0 END) AS HighDanceability,
    SUM(CASE WHEN danceability < 0.39 OR danceability > 0.99 THEN 1 ELSE 0 END) AS CantDanceOnThisOne
FROM SD;





------------------------------------------------------------
-- Loudness Analysis
------------------------------------------------------------

-- 1. Minimum loudness value
SELECT MIN(loudness) AS Min_Loudness FROM SD;



-- 2. Loudness classification based on average loudness
DECLARE @avgLoudness FLOAT;
SELECT @avgLoudness = AVG(loudness) FROM SD;

SELECT track_name, loudness,
       CASE
            WHEN loudness > @avgLoudness THEN 'Above Average'
            WHEN loudness = @avgLoudness THEN 'Average'
            ELSE 'Below Average'
       END AS LoudnessCategory
FROM SD;



-- 3. Loudness range classification
SELECT track_name, loudness,
       CASE
            WHEN loudness BETWEEN -23.00 AND -15.00 THEN 'Low Loudness'
            WHEN loudness > -15.00 AND loudness <= -6.00 THEN 'Below Average Loudness'
            WHEN loudness > -6.00 AND loudness <= -2.90 THEN 'Above Average Loudness'
            ELSE 'Peak Loudness'
       END AS LoudnessRange
FROM SD;



-- 4. Loudness range counts
SELECT
    SUM(CASE WHEN loudness BETWEEN -23.00 AND -15.00 THEN 1 ELSE 0 END) AS Low_Loudness,
    SUM(CASE WHEN loudness > -15.00 AND loudness <= -6.00 THEN 1 ELSE 0 END) AS Below_Avg_Loudness,
    SUM(CASE WHEN loudness > -6.00 AND loudness <= -2.90 THEN 1 ELSE 0 END) AS Above_Avg_Loudness,
    SUM(CASE WHEN loudness > -2.90 AND loudness <= -1.00 THEN 1 ELSE 0 END) AS High_Loudness
FROM SD;





------------------------------------------------------------
-- Valence Analysis
------------------------------------------------------------

-- 1. Valence classification based on average valence
DECLARE @avgValence FLOAT;
SELECT @avgValence = AVG(valence) FROM SD;

SELECT track_name, valence,
       CASE
            WHEN valence > @avgValence THEN 'Above Average'
            WHEN valence = @avgValence THEN 'Average'
            ELSE 'Below Average'
       END AS ValenceCategory
FROM SD;



-- 2. Valence range counts
SELECT
    SUM(CASE WHEN valence >= 0.000 AND valence < 0.250 THEN 1 ELSE 0 END) AS Low_Valence,
    SUM(CASE WHEN valence >= 0.250 AND valence < 0.500 THEN 1 ELSE 0 END) AS Below_Avg_Valence,
    SUM(CASE WHEN valence >= 0.500 AND valence < 0.750 THEN 1 ELSE 0 END) AS Above_Avg_Valence,
    SUM(CASE WHEN valence >= 0.750 THEN 1 ELSE 0 END) AS High_Valence
FROM SD;





------------------------------------------------------------
-- Speechiness Analysis
------------------------------------------------------------


-- 1. Speechiness classification based on average speechiness
DECLARE @avgSpeechiness FLOAT;
SELECT @avgSpeechiness = AVG(speechiness) FROM SD;

SELECT track_name, speechiness,
       CASE
            WHEN speechiness > @avgSpeechiness THEN 'Above Average'
            WHEN speechiness = @avgSpeechiness THEN 'Average'
            ELSE 'Below Average'
       END AS SpeechinessCategory
FROM SD
ORDER BY tempo DESC;





------------------------------------------------------------
-- Acousticness Analysis
------------------------------------------------------------

-- 1. Top 25 songs with highest acousticness
SELECT DISTINCT TOP 25 track_name, album, artist_name, acousticness
FROM SD
ORDER BY acousticness DESC;



-- 2. Acousticness classification
SELECT track_name, acousticness,
       CASE
            WHEN acousticness >= 0 AND acousticness <= 0.40000 THEN 'Not Acoustic'
            WHEN acousticness > 0.40000 AND acousticness <= 0.80000 THEN 'Acoustic'
            WHEN acousticness > 0.80000 THEN 'Highly Acoustic'
       END AS AcousticCategory
FROM SD;
