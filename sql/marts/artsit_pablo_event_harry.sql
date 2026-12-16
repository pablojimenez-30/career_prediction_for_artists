-- Author: Pablo Jiménez Molina
-- Joins each cleaned artist with the events they played and their role in each one.-----
-- The event views (_harri) were built by a teammate, Harrison.-----

WITH artist_events AS(
SELECT
a.artist_id
,a.artist_name
,a.artist_type
,a.artist_country
,a.ended
,a.main_genre
,a.begin_year
,a.end_year
,e.event_id
,e.artist_event_type
FROM `music-project-516309.intermediate.view_cleaned_artist_pablo` AS a
LEFT JOIN `music-project-516309.intermediate.view_event_artist_harri` AS e
USING (artist_id)
WHERE (e.artist_event_type IN ('main performer', 'support act', 'supporting DJ', 'guest performer', 'participant', 'orchestra', 'VJ')
       OR e.artist_event_type IS NULL)
)

SELECT
  ae.*
  ,ev.event_name
  ,ev.event_type
  ,ev.event_begin_date
FROM artist_events AS ae
LEFT JOIN `music-project-516309.intermediate.view_event_filtered_harri` AS ev
  USING (event_id)
