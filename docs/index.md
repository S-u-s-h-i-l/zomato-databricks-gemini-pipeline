# Zomato AI Data Engineering Pipeline — Step-by-Step Guide

Build an end-to-end **Data Engineering & AI** pipeline for **\$0** using:

- **Databricks Free Edition** (Unity Catalog, Serverless SQL Warehouse, Delta Lake)
- **`dbt-databricks`** (Medallion Architecture: Silver & Gold layers, tests, docs, lineage)
- **Apache Airflow / Databricks Workflows** (orchestration)
- **Google Gemini API** (`google-genai` SDK: Review Enrichment, RAG Chatbot, Text-to-SQL)

> Re-architected from Darshil Parmar's *Zomato AI Data Analytics* project (originally Snowflake + OpenAI).

---

## Guide Contents

1. [Architecture & Tech Stack Mapping](architecture.md)
2. [Day 1 — Setup, Unity Catalog & Raw Data Upload](day-01-setup.md) ✅
3. [Day 2 — Loading Bronze Delta Tables](day-02-bronze-ingestion.md) ✅
4. [Day 3 — `dbt-databricks` & Silver Staging](day-03-dbt-silver.md) ✅
5. [Day 4 — Gold Layer Marts, Tests & Lineage](day-04-dbt-gold.md) ✅
6. [Day 5 — Pipeline Orchestration](day-05-orchestration.md) ✅
7. Day 6 — Gemini Review Enrichment & RAG Chatbot *(next up)* ⏳
8. Day 7 — Gemini Text-to-SQL & Final Demo *(coming soon)*
