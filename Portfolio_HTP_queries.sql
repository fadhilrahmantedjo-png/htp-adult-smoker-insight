-- =====================================================================
-- Heated Tobacco Category - Adult Smoker Insight (portfolio case, Fadhil Rahman)
-- Synthetic survey of 1,500 adult smokers aged 21+ in 6 Indonesian cities.
-- Competing HTP brands are anonymised (Brand A/B/C). Dialect: SQLite.
-- =====================================================================

-- @@ S0 | Segment assignment (view used by the other queries)
-- Question: Which attitude-based segment does each respondent belong to? Rules are applied in order.
DROP VIEW IF EXISTS seg;
CREATE VIEW seg AS
SELECT r.*,
       CASE
         WHEN tech_openness >= 4 AND income IN ('A', 'B')              THEN '1 Tech-curious upgraders'
         WHEN smell_social_concern >= 4 AND price_sensitivity <= 3     THEN '2 Social-conscious switch seekers'
         WHEN taste_importance >= 4 AND main_product LIKE '%kretek%'   THEN '3 Kretek taste loyalists'
         WHEN price_sensitivity >= 4                                   THEN '4 Value-driven smokers'
         ELSE '5 Habitual mainstream'
       END AS segment
FROM respondents r;

-- @@ S1 | Segment profile
-- Question: How big is each segment and what does it look like?
SELECT segment,
       COUNT(*)                                                         AS respondents,
       ROUND(1.0 * COUNT(*) / (SELECT COUNT(*) FROM seg), 3)            AS share,
       ROUND(AVG(age), 1)                                               AS avg_age,
       ROUND(1.0 * SUM(income IN ('A', 'B')) / COUNT(*), 3)             AS share_income_ab,
       ROUND(1.0 * SUM(main_product LIKE '%kretek%') / COUNT(*), 3)     AS share_kretek,
       ROUND(1.0 * SUM(main_product LIKE 'Dual%') / COUNT(*), 3)        AS share_dual_users,
       ROUND(AVG(monthly_spend_idr), 0)                                 AS avg_monthly_spend_idr
FROM seg GROUP BY segment ORDER BY segment;

-- @@ S2 | Category funnel by segment
-- Question: Where do adult smokers drop off between awareness, trial and regular HTP use?
WITH f AS (
    SELECT segment, COUNT(*) AS base, SUM(htp_aware) AS aware, SUM(htp_tried) AS tried, SUM(htp_regular) AS regular,
           SUM(switch_intent >= 4) AS intend_to_switch
    FROM seg GROUP BY segment
    UNION ALL
    SELECT 'All adult smokers', COUNT(*), SUM(htp_aware), SUM(htp_tried), SUM(htp_regular), SUM(switch_intent >= 4) FROM seg
)
SELECT segment, base, aware, tried, regular,
       ROUND(1.0 * aware / base, 3)                    AS aware_rate,
       ROUND(1.0 * tried / NULLIF(aware, 0), 3)        AS trial_given_aware,
       ROUND(1.0 * regular / NULLIF(tried, 0), 3)      AS regular_given_trial,
       ROUND(1.0 * intend_to_switch / base, 3)         AS switch_intent_t2b
FROM f
ORDER BY CASE WHEN segment = 'All adult smokers' THEN 1 ELSE 0 END, segment;

-- @@ S3 | Barriers among non-users
-- Question: What stops adult smokers who are not regular HTP users, and does it differ by segment?
WITH b AS (
    SELECT segment, main_barrier, COUNT(*) AS n FROM seg WHERE htp_regular = 0 GROUP BY segment, main_barrier
)
SELECT main_barrier,
       SUM(n)                                                                         AS non_users,
       ROUND(1.0 * SUM(n) / (SELECT COUNT(*) FROM seg WHERE htp_regular = 0), 3)      AS share_all,
       ROUND(1.0 * SUM(CASE WHEN segment LIKE '1%' THEN n END) / (SELECT COUNT(*) FROM seg WHERE htp_regular = 0 AND segment LIKE '1%'), 3) AS share_tech_curious,
       ROUND(1.0 * SUM(CASE WHEN segment LIKE '3%' THEN n END) / (SELECT COUNT(*) FROM seg WHERE htp_regular = 0 AND segment LIKE '3%'), 3) AS share_kretek_loyal,
       ROUND(1.0 * SUM(CASE WHEN segment LIKE '4%' THEN n END) / (SELECT COUNT(*) FROM seg WHERE htp_regular = 0 AND segment LIKE '4%'), 3) AS share_value_driven
FROM b GROUP BY main_barrier ORDER BY non_users DESC;

-- @@ S4 | Propensity scorecard: who is most likely to switch?
-- Question: Does a simple points-based score separate adult smokers by their likelihood to switch?
-- Points: tech openness 4-5 (+3), smell/social concern 4-5 (+2), dual e-cig user (+3), income A/B (+2),
--         metro city (+1), price sensitivity 4-5 (-2), brand loyalty 4-5 (-2).
WITH scored AS (
    SELECT resp_id, htp_regular, switch_intent,
           3 * (tech_openness >= 4) + 2 * (smell_social_concern >= 4) + 3 * (main_product LIKE 'Dual%')
         + 2 * (income IN ('A', 'B')) + 1 * (city IN ('Jakarta', 'Surabaya', 'Denpasar'))
         - 2 * (price_sensitivity >= 4) - 2 * (brand_loyalty >= 4) AS score
    FROM respondents
),
banded AS (
    SELECT *, CASE WHEN score >= 6 THEN 'High (6+)' WHEN score >= 3 THEN 'Medium (3-5)' ELSE 'Low (<3)' END AS band FROM scored
)
SELECT band, COUNT(*) AS respondents,
       ROUND(1.0 * COUNT(*) / (SELECT COUNT(*) FROM banded), 3)  AS share,
       ROUND(AVG(htp_regular), 3)                                AS regular_use_rate,
       ROUND(AVG(switch_intent >= 4), 3)                         AS switch_intent_t2b,
       ROUND(AVG(htp_regular) / (SELECT AVG(htp_regular) FROM banded), 2) AS lift_vs_average
FROM banded GROUP BY band
ORDER BY CASE band WHEN 'High (6+)' THEN 1 WHEN 'Medium (3-5)' THEN 2 ELSE 3 END;

-- @@ S5 | Product concept test (purchase intent, top-2-box)
-- Question: Which product proposition appeals most to each segment?
SELECT segment, COUNT(*) AS respondents,
       ROUND(AVG(pi_value_device >= 4), 3)  AS t2b_value_device,
       ROUND(AVG(pi_premium_tech >= 4), 3)  AS t2b_premium_tech,
       ROUND(AVG(pi_kretek_taste >= 4), 3)  AS t2b_kretek_taste_sticks
FROM seg GROUP BY segment
UNION ALL
SELECT 'All adult smokers', COUNT(*), ROUND(AVG(pi_value_device >= 4), 3), ROUND(AVG(pi_premium_tech >= 4), 3), ROUND(AVG(pi_kretek_taste >= 4), 3) FROM seg;

-- @@ S6 | Brand health among regular HTP users (anonymised brands)
-- Question: How is share of regular users split across current HTP brands, by city type?
SELECT current_htp_brand,
       COUNT(*) AS regular_users,
       ROUND(1.0 * COUNT(*) / (SELECT COUNT(*) FROM respondents WHERE htp_regular = 1), 3) AS share_of_users,
       ROUND(1.0 * SUM(city IN ('Jakarta', 'Surabaya', 'Denpasar')) / COUNT(*), 3)          AS share_in_metro
FROM respondents WHERE htp_regular = 1
GROUP BY current_htp_brand ORDER BY regular_users DESC;
