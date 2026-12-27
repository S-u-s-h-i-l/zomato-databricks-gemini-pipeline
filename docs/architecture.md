# Architecture & Tech Stack Mapping

## Pipeline Flow

![Zomato AI Data Engineering Pipeline Architecture (Databricks + dbt + Gemini)](images/architecture-diagram.jpg)

```mermaid
flowchart LR
    A["Raw CSV Files (~2.3 GB)"] --> B["Unity Catalog Volume<br/>zomato.bronze.raw_data"]
    B --> C["Bronze Delta Tables<br/>(read_files + metadata)"]
    C --> D["Silver Staging<br/>(dbt-databricks)"]
    D --> E["Gold Marts & Facts/Dims<br/>(dbt-databricks + Tests)"]
    E --> F["Gemini Layer 1:<br/>Review Enrichment"]
    E --> G["Gemini Layer 2:<br/>RAG Chatbot"]
    E --> H["Gemini Layer 3:<br/>Text-to-SQL"]
```

## Snowflake + OpenAI → Databricks + Gemini

| Layer | Reference Video (Snowflake + OpenAI) | This Project (Databricks + Gemini) |
| :--- | :--- | :--- |
| **Raw File Storage** | Amazon S3 bucket | Unity Catalog Volume (`zomato.bronze.raw_data`) |
| **Ingestion** | `COPY INTO` from S3 Stage | Databricks SQL `read_files()` into Delta tables |
| **Compute** | Snowflake Virtual Warehouse | Databricks Serverless Starter SQL Warehouse |
| **Table Format** | Snowflake managed tables | Delta Lake tables (`bronze`, `silver`, `gold`) |
| **Transformation** | `dbt-snowflake` | `dbt-databricks` |
| **Orchestration** | Apache Airflow + Docker | Airflow (Docker) or Databricks Workflows |
| **LLM / AI SDK** | `openai` | `google-genai` (Google AI Studio free tier) |
| **Python Connector** | `snowflake-connector-python` | `databricks-sql-connector` |

## Why This Design?

- **Zero cloud billing risk:** No AWS S3 credit card or paid OpenAI balance required to learn and reproduce.
- **Cross-platform mastery:** Translating a Snowflake design to Databricks Delta Lake builds real architectural fluency.
- **Production-style metadata:** Bronze tables retain `_source_file`, `_ingested_at`, and permissive parsing for traceability.
