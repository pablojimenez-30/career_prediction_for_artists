---- Author: Pablo Jiménez Molina ------

-- Artist cleaned: flattens the JSON columns of raw_data.artist (step 1)
-- remove columns / filters rows 


WITH artist_flattened AS (
  SELECT
    a.* EXCEPT (area, begin_area, end_area, life_span, rating, ipis, isnis, genres, tags, aliases, relations),

    -- area: main area of the artist (usually the country)
    JSON_VALUE(a.area, '$.id')   AS area_id,
    JSON_VALUE(a.area, '$.name') AS area_name,
    JSON_VALUE(a.area, '$."iso-3166-1-codes"[0]') AS area_country_code,

    -- begin_area: where the artist was born / the band was formed (usually a city)
    JSON_VALUE(a.begin_area, '$.id')   AS begin_area_id,
    JSON_VALUE(a.begin_area, '$.name') AS begin_area_name,

    -- end_area: where the artist died / the band split up
    JSON_VALUE(a.end_area, '$.id')   AS end_area_id,
    JSON_VALUE(a.end_area, '$.name') AS end_area_name,

    -- life_span: birth/formation and death/dissolution dates
    JSON_VALUE(a.life_span, '$.begin') AS begin_date,
    JSON_VALUE(a.life_span, '$.end')   AS end_date,
    SAFE_CAST(LEFT(JSON_VALUE(a.life_span, '$.begin'), 4) AS INT64) AS begin_year,
    SAFE_CAST(LEFT(JSON_VALUE(a.life_span, '$.end'), 4) AS INT64)   AS end_year,
    SAFE_CAST(JSON_VALUE(a.life_span, '$.ended') AS BOOL) AS ended,

    -- rating: average user rating (0-5) and number of votes
    SAFE_CAST(JSON_VALUE(a.rating, '$.value') AS FLOAT64)       AS rating_value,
    SAFE_CAST(JSON_VALUE(a.rating, '$."votes-count"') AS INT64) AS rating_votes,

    -- ipis / isnis: industry identifiers (arrays of strings)
    ARRAY_TO_STRING(JSON_VALUE_ARRAY(a.ipis), ', ')  AS ipis_list,
    ARRAY_TO_STRING(JSON_VALUE_ARRAY(a.isnis), ', ') AS isnis_list,

    -- genres: official MusicBrainz genres, most voted first
    (SELECT JSON_VALUE(g, '$.name')
       FROM UNNEST(JSON_QUERY_ARRAY(a.genres)) AS g
       ORDER BY SAFE_CAST(JSON_VALUE(g, '$.count') AS INT64) DESC
       LIMIT 1) AS main_genre,
    (SELECT STRING_AGG(JSON_VALUE(g, '$.name'), ', ' ORDER BY SAFE_CAST(JSON_VALUE(g, '$.count') AS INT64) DESC)
       FROM UNNEST(JSON_QUERY_ARRAY(a.genres)) AS g) AS genres_list,

    -- tags: free user tags, most voted first
    (SELECT STRING_AGG(JSON_VALUE(t, '$.name'), ', ' ORDER BY SAFE_CAST(JSON_VALUE(t, '$.count') AS INT64) DESC)
       FROM UNNEST(JSON_QUERY_ARRAY(a.tags)) AS t) AS tags_list,

    -- aliases: legal name + all alternative names
    (SELECT JSON_VALUE(al, '$.name')
       FROM UNNEST(JSON_QUERY_ARRAY(a.aliases)) AS al
       WHERE JSON_VALUE(al, '$.type') = 'Legal name'
       LIMIT 1) AS legal_name,
    (SELECT STRING_AGG(DISTINCT JSON_VALUE(al, '$.name'), ', ')
       FROM UNNEST(JSON_QUERY_ARRAY(a.aliases)) AS al) AS aliases_list,

    -- relations: summary counts + useful external links
    ARRAY_LENGTH(JSON_QUERY_ARRAY(a.relations)) AS n_relations,
    (SELECT COUNT(*) FROM UNNEST(JSON_QUERY_ARRAY(a.relations)) AS r
       WHERE JSON_VALUE(r, '$.type') = 'member of band'
         AND JSON_VALUE(r, '$.direction') = 'backward') AS n_band_members,
    (SELECT COUNT(*) FROM UNNEST(JSON_QUERY_ARRAY(a.relations)) AS r
       WHERE JSON_VALUE(r, '$."target-type"') = 'event') AS n_event_relations,
    (SELECT JSON_VALUE(r, '$.url.resource') FROM UNNEST(JSON_QUERY_ARRAY(a.relations)) AS r
       WHERE JSON_VALUE(r, '$.type') = 'official homepage' LIMIT 1) AS official_website,
    (SELECT JSON_VALUE(r, '$.url.resource') FROM UNNEST(JSON_QUERY_ARRAY(a.relations)) AS r
       WHERE JSON_VALUE(r, '$.url.resource') LIKE '%open.spotify.com%' LIMIT 1) AS spotify_url,
    (SELECT JSON_VALUE(r, '$.url.resource') FROM UNNEST(JSON_QUERY_ARRAY(a.relations)) AS r
       WHERE JSON_VALUE(r, '$.type') = 'wikidata' LIMIT 1) AS wikidata_url,
    (SELECT JSON_VALUE(r, '$.url.resource') FROM UNNEST(JSON_QUERY_ARRAY(a.relations)) AS r
       WHERE JSON_VALUE(r, '$.type') = 'discogs' LIMIT 1) AS discogs_url

  FROM `music-project-516309.raw_data.artist` AS a
)

#removing columns and filtering rows
SELECT
  id AS artist_id,
  --added prefix
  name as artist_name,
  type as artist_type,
  country as artist_country,
  * EXCEPT (country, name, type,_line, _fivetran_synced, annotation, gender_id, disambiguation, sort_name,
            discogs_url, wikidata_url, spotify_url, official_website, legal_name,
            area_id, area_name, area_country_code, begin_area_id, end_area_id, end_area_name,
            ipis_list, isnis_list, tags_list, aliases_list, n_relations, n_event_relations,
            begin_area_name, type_id, rating_value, rating_votes, begin_date, end_date,
            begin_year, end_year, id)
  ,CASE
    WHEN begin_year >= 2027 THEN NULL
    ELSE begin_year
  END AS begin_year
  ,CASE
    WHEN end_year >= 2027 THEN NULL
    ELSE end_year
  END AS end_year
FROM artist_flattened
WHERE (end_year IS NULL OR end_year > 2010)
