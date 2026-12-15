# Temporal-Music-Trends
Temporal Trends in Popular Music
## About

The question of what primarily drives change in the music industry and the general mechanisms of its market is one that has been highly debated over time. This application aims to identify general patterns in market and industry reactions to major shifts and use that information to inform the future of the music industry. Knowing the current phase of the music industry, or the general factors driving it past the major cultural factors that primarily drive change, gives artists and labels a framework for anticipating where consolidation will occur, and how that consolidation is expected to change the way that song content interacts with the market in each new cycle. One important caveat is that this application aims only to observe the industry’s response to cultural emergence, not the emergence itself. 

## Requirements

- **Python & Jupyter:** Python 3.12+ and Jupyter Notebook / JupyterLab (`ipykernel`)
- **Database:** PostgreSQL 15+ running locally with an empty `music_trends` database created
- **Core Data & Modeling Libraries:**
  - `numpy`, `pandas`, `scipy`, `scikit-learn`, `statsmodels`
  - `pyarrow` (for predicate-filtered Parquet loading)
  - `matplotlib`, `seaborn`
- **Database & Environment Utilities:**
  - `sqlalchemy`, `psycopg2-binary`, `python-dotenv`
- **API & Fuzzy-Matching Packages (Pipeline):**
  - `spotipy`, `lrclibapi`, `lyricsgenius`, `musicbrainzngs`, `rapidfuzz`, `tqdm`
- **Credentials (`.env` in project root):**
  - `PG_URL` (e.g., `postgresql+psycopg2://postgres:<password>@localhost:5432/music_trends`)
  - `SPOTIPY_CLIENT_ID`, `SPOTIPY_CLIENT_SECRET`, `GENIUS_ACCESS_TOKEN`, `MUSICBRAINZ_CONTACT`

## Execute

1. **Place input data in `data/raw/` (or `data/`):**
   - Required: `1960-2025_track_list.csv`, `billboard-lyrics-spotify.csv`, `track_audio_features.parquet`, `top-10k-spotify-songs-2025-07-detailed.csv`
2. **Configure environment variables:**
   - Create a `.env` file in the project root with your PostgreSQL connection string (`PG_URL` / `DATABASE_URL`) and API keys.
3. **Run the ETL & Enrichment Pipeline (`music_trends_pipeline_2-v2.ipynb`):**
   - Run cells top-to-bottom (use `LIMIT = 20` for a quick smoke test, or `LIMIT = None` for all ~6,600 tracks across 1960–2025).
   - Populates `music.tracks`, `music.audio_features`, and `music.track_genres` along with summary SQL views (`coverage_by_year`, `genre_share_by_year`, `audio_means_by_year`) in PostgreSQL while caching API responses in `data/cache/*.jsonl`.
   - Running the full dataset (LIMIT = None) can take a considerable amount of time depending on how many tracks already exist in local reference files or .jsonl caches, as API lookups (especially MusicBrainz rate limiting and lyrics fallbacks) run sequentially. Test first with LIMIT = 20 or set OFFLINE = True to run using local datasets only.
4. **Run the Statistical & Regime Analysis (`project_analysis_cleaned-v3.ipynb`):**
   - Run cells top-to-bottom to query aggregated annual shares and audio features from PostgreSQL, evaluate K-Means clustering, estimate Markov transition matrices, fit the Bayesian Dynamic Linear Model (Kalman Filter / FFBS), and run ADF/KPSS stationarity tests.

## Findings

- **Non-Stationary Genre Evolution & Era Shifts:** ADF and KPSS diagnostics across 1960–2025 show that major Billboard Hot 100 genre shares (`pop`, `rock`, `hip hop`, `country`) are non-stationary rather than fluctuating around a fixed mean. Breaking the timeline into historical eras highlights how chart leadership shifts across decades.

  <img width="2169" height="1075" alt="image" src="https://github.com/user-attachments/assets/39f4f782-f9a6-4bc7-b514-c94606833fb7" />

- **Unsupervised Clustering & Markov Baseline Limits:** Evaluating K-Means across cluster counts shows how inertia and silhouette scores behave across regimes, while high-dimensional genre combinations tend to collapse most years into a single dominant cluster. Likewise, a standalone first-order Markov chain trained on 1960–2010 over-predicts `pop` out-of-sample (2011–2025) because `pop` acts as a dominant absorbing state.

  <img width="2180" height="877" alt="image" src="https://github.com/user-attachments/assets/7f3bf240-b447-4d83-a82f-addf9f21409d" />

- **Audio-Conditioned Kalman Filter (FFBS) Dynamics:** Fitting a Bayesian Dynamic Linear Model (Kalman filter / FFBS) with continuous Spotify audio features (`danceability`, `energy`, `speechiness`, `acousticness`, `valence`) across core genres captures gradual sonic shifts and tracks latent genre trajectories over time—including an early upward movement for `country` ahead of its post-2023 surge.

  <img width="2207" height="1525" alt="image" src="https://github.com/user-attachments/assets/3753919d-35e1-4730-858d-867c35798b04" />

## High-Level Overview

The following is a high-level overview of the architecture of the application

<img width="1895" height="920" alt="image" src="https://github.com/user-attachments/assets/537c23f0-4c53-48c7-925b-ad435eb315b7" />

The following is an Entity Relationship Diagram of the database schema
<img width="1998" height="1570" alt="image" src="https://github.com/user-attachments/assets/feda41ea-93d0-460f-bc01-9fe2c390d867" />




