# Career Prediction for Artists

An analysis of the music industry using data from MusicBrainz, a collaborative music database. It is useful not only for business professionals such as managers, labels and booking agencies, but also for artists. Our goal is to help them make better decisions and understand how the music industry works today.

##  Key Business questions

1. What are the most popular genres, and how are artists growing?
2. What trajectory do musicians follow to become the next star, and how long does it take?
3. Which emerging artists have not signed to a record label yet?
4. Which venues are the best fit for each musician?

## How we built it

We loaded the MusicBrainz datasets into BigQuery with Fivetran, then cleaned, filtered and joined the data with SQL, using Python for part of the analysis. Finally, we created our KPIs and built an interactive dashboard in Looker Studio.

## Dashboards


[View the interactive dashboard](https://datastudio.google.com/reporting/dd515e71-73e4-4b90-97bc-d5cef99f4897)

I built the Artist Trajectory page and [your second page].

## Team

Pablo, Cristiano, Daniel and Harrison. The `sql` folder contains the queries I (Pablo) wrote.


