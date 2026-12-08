SELECT TOP 5 *
FROM dbo.gold_yelp_zillow_combined;

SELECT COUNT(*) AS total_records
FROM dbo.gold_yelp_zillow_combined;

SELECT
    match_status,
    COUNT(*) AS total_records
FROM dbo.gold_yelp_zillow_combined
GROUP BY match_status
ORDER BY total_records DESC;

SELECT TOP 5 *
FROM dbo.gold_yelp_zillow_combined;