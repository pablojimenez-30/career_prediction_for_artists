---- Author: Pablo Jiménez Molina ----
---- Years each artist took to reach their first main performer slot at a festival. ----
---- Artists begin_year is the birth year. -----

WITH first_dates AS (
  SELECT
    artist_id,
    ANY_VALUE(artist_name)    AS artist_name,
    ANY_VALUE(main_genre)     AS main_genre,
    ANY_VALUE(artist_country) AS artist_country,  
    ANY_VALUE(begin_year)     AS begin_year,
    MIN(IF(artist_event_type = 'main performer' AND event_type = 'Festival',
           event_begin_date, NULL)) AS first_main_performer_date,
    MIN(IF(artist_event_type IN ('support act', 'supporting DJ') AND event_type = 'Festival',
           event_begin_date, NULL)) AS first_support_date
  FROM `music-project-516309.marts.view_dim_artist_pablo_event_harry`
  WHERE event_id IS NOT NULL
  GROUP BY artist_id
),

years AS (
  SELECT
    *,
    EXTRACT(YEAR FROM first_main_performer_date) - begin_year AS years_to_main_performer,
    ROUND(DATE_DIFF(first_main_performer_date, first_support_date, MONTH) / 12, 1) AS years_support_to_main_performer
  FROM first_dates
  WHERE first_main_performer_date IS NOT NULL
    AND begin_year IS NOT NULL
    AND main_genre IS NOT NULL
    AND begin_year >= 2000
)

SELECT
  artist_id,
  artist_name,
  main_genre,
  artist_country,                            
  begin_year,
  first_support_date,
  first_main_performer_date,
  years_to_main_performer,
  first_support_date < first_main_performer_date AS was_support_first,
  IF(first_support_date < first_main_performer_date,
     years_support_to_main_performer, NULL)      AS years_support_to_main_performer
FROM years
WHERE years_to_main_performer BETWEEN 0 AND 30
ORDER BY main_genre, years_to_main_performer
