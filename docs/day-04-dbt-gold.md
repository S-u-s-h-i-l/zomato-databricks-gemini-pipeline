# Day 4 — Gold Layer (Facts, Dimensions & Marts) + Tests & Lineage Docs

**Goal:** Build physical **Delta Lake tables in `zomato.gold`** using a clean star schema, validate data quality with `dbt test`, and generate an interactive **dbt lineage graph**.

---

## Key Concepts: `source()` vs `ref()`

- **`{{ source('bronze', 'orders') }}`** → used in **Silver (`staging/`)** to point to raw tables that existed *before* dbt.
- **`{{ ref('stg_orders') }}`** → used in **Gold (`marts/`)** to reference another dbt model. This is how dbt automatically figures out build order and draws the lineage graph (`Bronze → Silver → Gold`).

## Dimension vs Fact vs Mart

- **Dimension (`dim_*`) — The "Who / What / Where":** Descriptive lookup tables (smaller, change rarely), e.g., `dim_users`, `dim_restaurants`, `dim_food`.
- **Fact (`fct_*`) — The "Events & Numbers":** Large logs of transactions/events containing foreign keys + measurable metrics, e.g., `fct_orders` (10M rows), `fct_order_items` (~23M rows).
- **Mart (`mart_*`) — The "Ready-Made Answer":** Pre-joined, pre-aggregated KPI summaries built for fast dashboards and AI queries, e.g., `mart_restaurant_performance`.

## Star Schema Built in `zomato.gold`

| Model | Type | Purpose |
| :--- | :--- | :--- |
| `dim_users` | Dimension | Clean user profiles (no `password` column) |
| `dim_restaurants` | Dimension | Restaurant master with numeric `rating` and `cost_for_two` |
| `dim_food` | Dimension | Food item catalog (`food_id`, `food_item`, `veg_or_non_veg`) |
| `dim_menu` | Dimension | Restaurant-to-food menu mapping with parsed numeric prices (~1.18M rows) |
| `fct_orders` | Fact | 10M order-level transactions |
| `fct_order_items` | Fact | ~23M granular line-item sales |
| `mart_restaurant_performance` | Mart | Pre-aggregated restaurant KPIs (orders, revenue, AOV, delivery time, avg rating) |

All models under `models/marts/` materialize as **Delta tables** inside `zomato.gold` (configured in `dbt_project.yml`).

---

## Commands to Run (inside `dbt_zomato/` with `(.venv)` active)

### 1. Build all Gold tables (plus refresh Silver views)
```bash
dbt run --select marts
```

### 2. Run automated data quality tests
```bash
dbt test
```
*(Checks `unique` and `not_null` constraints defined in `models/marts/_marts.yml`. Note: if any test fails on real raw data—for example duplicate IDs in `dim_restaurants` or `dim_food`—that's a **real data quality discovery** worth fixing in Silver!)*

### 3. Generate & view the interactive lineage graph
```bash
dbt docs generate
dbt docs serve
```
Open the local link printed in your terminal, click the **lineage graph icon** (bottom-right), and save a screenshot to `docs/images/day-04-dbt-lineage.png`!

---

## Real Data Quality Catch: Shifted CSV Rows in `dim_food`

When running `dbt test` for the first time, **16 of 17 tests passed**, and 1 failed:

```text
[ERROR]: in test unique_dim_food_food_id
Got 2 results, configured to fail if != 0
```

Inspecting the duplicates in `zomato.silver.stg_food` revealed **71 malformed/shifted raw CSV rows** where `'Veg'` (39 rows) and `'Non-veg'` (32 rows) landed inside `food_id` while `food_item` and `veg_or_non_veg` were completely `NULL`:

| `food_id` | `cnt` | `items` | `veg_flags` |
| :--- | ---: | :--- | :--- |
| `Veg` | 39 | `[]` | `[]` |
| `Non-veg` | 32 | `[]` | `[]` |

**Fix:** Added `AND item IS NOT NULL` in `models/staging/stg_food.sql` to filter out the 71 corrupted rows cleanly in Silver before rebuilding `dim_food`.

After running `dbt run --select stg_food dim_food` and `dbt test --select dim_food`:

```text
1 of 2 PASS not_null_dim_food_food_id .......................................... [PASS in 2.64s]
2 of 2 PASS unique_dim_food_food_id ............................................ [PASS in 3.04s]
Done. PASS=2 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=2
```

All **17/17** initial Gold layer tests passed!

---

## Real Data Quality Catch #2: Composite Grain in `dim_menu`

After adding `dim_menu`, `unique_dim_menu_menu_id` failed with **131,361 duplicate `menu_id`s** (~11% of the 1.18M rows).

Instead of blindly deduplicating with `ROW_NUMBER()`, inspecting the duplicates revealed that each `menu_id` mapped to **1 restaurant**, **2 different `food_id`s**, and **1 price** (for example `mn0`, `mn328`, `mn449` each had `distinct_foods = 2`).

**Fix:** Preserved all **1,179,936 valid rows** and created a deterministic surrogate key at the true `(menu_id, restaurant_id, food_id)` grain inside `dim_menu.sql`:

```sql
MD5(CONCAT_WS('|', menu_id, CAST(restaurant_id AS STRING), food_id)) AS menu_entry_key
```

Re-running `dbt test --select dim_menu` passed all **5/5 tests** (`PASS=5 WARN=0 ERROR=0`), bringing the Gold layer total to **22/22 tests passing**!

---

## Lineage Graph (`Bronze → Silver → Gold`)

![Interactive dbt lineage graph showing Bronze sources, Silver staging views, and Gold Delta tables](images/day-04-dbt-lineage.png)

*(Notice `stg_reviews` ends at Silver for now — on Day 6, Google Gemini enriches it straight into `zomato.gold.reviews_enriched`!)*

---

## Day 4 Checklist

- [x] Gold star-schema models (`dim_*`, `fct_*`, `mart_restaurant_performance`) and `_marts.yml` tests created
- [x] `dbt run --select marts` succeeded in `zomato.gold` (`PASS=6` + `dim_menu` = 7 Gold Delta tables)
- [x] `dbt test` caught 71 shifted CSV rows in `food.csv` AND 131,361 non-unique `menu_id`s in `menu.csv` → fixed properly → **22/22 tests PASS**
- [x] `dbt docs generate && dbt docs serve` lineage screenshot saved
- [ ] Committed & pushed to GitHub
