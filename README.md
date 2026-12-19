# Heated Tobacco Category – Adult Smoker Insight (Indonesia)

Portfolio case by **Fadhil Rahman**: how a strategic business insight role would size the heated tobacco (HTP) opportunity in Indonesia, find the adult smokers most likely to switch, and decide what to test before scaling.

> **Data note.** Market, regulation and competition figures are **real public data**, with sources listed in the workbook (`Market Data (public)` tab). The consumer survey is **synthetic** (1,500 adult smokers aged 21+, 6 cities) and HTP brands are **anonymised** (Brand A/B/C). The analysis covers adult smokers only and makes no health claims.

📄 **Read the deck:** [Portfolio_HTP_Adult_Smoker_Insight_Deck.pdf](Portfolio_HTP_Adult_Smoker_Insight_Deck.pdf)

## Key findings

| # | Finding | Evidence |
|---|---|---|
| 1 | A small category in a big market: about 70 million smokers, no excise increase 2025–2027, but no social media advertising allowed | Public data (SKI 2023, excise policy, PP 28/2024) |
| 2 | **Tech-curious upgraders** are the near-term prospect: 24% of adult smokers, 61% intend to switch, 57% of triers become regular users | SQL S1, S2 |
| 3 | **Kretek taste loyalists** are the biggest prize (31%) but taste locks them out: only 6% of triers stay | SQL S2, S3 |
| 4 | A simple SQL scorecard finds an 18% high-propensity group that uses HTP at **3.9x** the average rate | SQL S4 |
| 5 | The winning proposition differs by segment: premium tech device 54%, kretek-taste sticks 42%, value device 26% (top-2-box intent) | SQL S5 |
| 6 | Broad retail activation returns –23% at 12-month retention and breaks even after ~15.5 months, so target by propensity | ROI Test Plan |

## The deck

![Slide 1 – Executive summary](htp_slide-1.png)
![Slide 2 – Market, regulation and competition](htp_slide-2.png)
![Slide 3 – Segments and funnel](htp_slide-3.png)
![Slide 4 – Barriers, propensity and concept test](htp_slide-4.png)
![Slide 5 – Recommendations and ROI measurement](htp_slide-5.png)

## Files

| File | What it is |
|---|---|
| `Portfolio_HTP_Adult_Smoker_Insight_Deck.pdf` / `.pptx` | 5-slide insight deck for senior leaders |
| `Portfolio_HTP_Adult_Smoker_Insight.xlsx` | Dashboard, sourced market data, SQL results (S1–S6) with queries, ROI test plan with formulas, survey data (download to use) |
| `Portfolio_HTP_queries.sql` | Segmentation, funnel, barriers, propensity scorecard, concept test, brand health |
| `Portfolio_HTP_survey_data.db` | SQLite database with the synthetic survey |

## Methods

- **Desk research:** market size, excise, regulation and competitive moves from public sources
- **Segmentation:** rule-based attitudinal segments (tech openness, smell/social concern, taste, price sensitivity)
- **Category funnel:** awareness → trial → regular use, plus switch intent (top-2-box)
- **Propensity scorecard:** transparent points model in SQL, validated by lift in regular use across score bands
- **Concept test:** top-2-box purchase intent for three product propositions by segment
- **Marketing ROI:** test-vs-control city design with difference-in-differences, cost per incremental regular user and break-even retention

## Run the SQL

Open `Portfolio_HTP_survey_data.db` in [DB Browser for SQLite](https://sqlitebrowser.org/), go to **Execute SQL**, and run the queries from `Portfolio_HTP_queries.sql` (run the `S0` view first).
