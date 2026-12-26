# Zomato AI Data Engineering Pipeline (Databricks + dbt + Gemini)

An end-to-end **Data Engineering & AI** project re-architecting the Zomato analytics pipeline on **Databricks Free Edition**, **Delta Lake**, **Unity Catalog**, **`dbt-databricks`**, and the **Google Gemini API** — built completely on free tiers.

> Inspired by Darshil Parmar's _Zomato AI Data Analytics_ reference architecture (originally Snowflake + OpenAI), re-engineered from scratch on Databricks + Gemini.
>
> 📖 **Step-by-step guide:** See [`docs/index.md`](docs/index.md) (structured for GitHub Pages!).

---

## Architecture

```text
Raw Dataset (CSV/JSON)
        │
        ▼
Unity Catalog Volume (zomato.bronze.raw_data)
        │
        ▼
Bronze Layer (Delta Lake Raw Tables)
        │
        ▼
dbt-databricks (Silver Staging → Gold Facts, Dimensions & Marts + Tests & Lineage)
        │
        ├──► AI Layer 1: Gemini LLM Review Enrichment (sentiment, tags, summaries → Delta)
        ├──► AI Layer 2: Gemini RAG Chatbot (chat with customer reviews)
        └──► AI Layer 3: Gemini Text-to-SQL (natural language → Databricks SQL on Gold marts)
```

---

## Tech Stack

- **Lakehouse Platform:** Databricks Free Edition (Serverless SQL Warehouse, Unity Catalog, Delta Lake)
- **Transformations & Data Quality:** `dbt-databricks` (Medallion Architecture, tests, docs, lineage)
- **Orchestration:** Apache Airflow (Docker) or Databricks Workflows
- **AI / LLM Layer:** Google Gemini API (`google-genai` SDK)
- **Language & Tooling:** Python 3.10+, SQL, VS Code, Git & GitHub

---

## Local Setup (VS Code)

1. **Clone this repository** and open it in VS Code.
2. **Create and activate a virtual environment:**
   ```bash
   python -m venv .venv
   .venv\Scripts\activate
   ```
3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
4. **Configure environment variables:**
   - Copy `.env.example` to `.env`
   - Fill in your Databricks Free Edition Hostname, SQL Warehouse HTTP Path, PAT, and Google AI Studio `GEMINI_API_KEY`.
   - Never commit `.env` or `profiles.yml`.

---

## Project Structure

```text
zomato-databricks-gemini-pipeline/
├── data/                   # Local raw dataset files (gitignored)
├── databricks/             # Unity Catalog & Bronze ingestion SQL/notebooks
├── ingestion/              # Python/PySpark ingestion scripts
├── dbt_zomato/             # dbt-databricks project (staging, gold marts, tests)
├── orchestration/          # Airflow DAGs or Databricks Workflow configs
├── ai_layer/
│   ├── enrichment/         # AI Layer 1: Gemini structured review enrichment
│   ├── rag_chatbot/        # AI Layer 2: RAG chatbot over reviews
│   └── text_to_sql/        # AI Layer 3: Text-to-SQL against Databricks Gold layer
├── docs/                   # Architecture diagrams & screenshots
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

---

## Dataset

All 7 raw CSV files (~2.3 GB total) are staged inside the Unity Catalog Volume `/Volumes/zomato/bronze/raw_data`:

| File              | Size      | Bronze Delta Table          |
| :---------------- | :-------- | :-------------------------- |
| `food.csv`        | 16.41 MB  | `zomato.bronze.food`        |
| `menu.csv`        | 62.78 MB  | `zomato.bronze.menu`        |
| `order_items.csv` | 910.87 MB | `zomato.bronze.order_items` |
| `orders.csv`      | 1.24 GB   | `zomato.bronze.orders`      |
| `restaurant.csv`  | 44.57 MB  | `zomato.bronze.restaurant`  |
| `reviews.csv`     | 24.23 MB  | `zomato.bronze.reviews`     |
| `users.csv`       | 10.72 MB  | `zomato.bronze.users`       |

---

## Build Progress (7-Day Plan)

- [x] Day 1: Project scaffold & Unity Catalog setup SQL
- [x] Day 1: Upload raw dataset to Unity Catalog Volume + Day 1 commit
- [ ] Day 2: Load raw files into Bronze Delta tables
- [ ] Day 3: Initialize `dbt-databricks` & build Silver staging models
- [ ] Day 4: Build Gold marts, add `dbt` tests & lineage docs
- [ ] Day 5: Pipeline orchestration
- [ ] Day 6: Gemini Review Enrichment & RAG Chatbot
- [ ] Day 7: Gemini Text-to-SQL, README polish & demo

---

## Challenges & Lessons Learned
