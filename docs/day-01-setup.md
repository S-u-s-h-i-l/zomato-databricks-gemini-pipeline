# Day 1 — Local Setup, Unity Catalog & Raw Data Upload

**Goal:** Set up VS Code, connect Databricks Free Edition and Gemini API securely, create the Medallion catalog structure, and stage the raw Zomato CSV files.

---

## 1. Local Environment Setup (VS Code + Git Bash)

Create your virtual environment, install dependencies, and copy the environment template:

```bash
python -m venv .venv
source .venv/Scripts/activate
pip install -r requirements.txt
cp .env.example .env
```

> **Tip (VS Code on Windows):** If you see a popup saying `Error refreshing packages (Source: Python Environments)`, verify packages manually with `python -m pip list`. If all packages appear, you can safely dismiss it or run `Ctrl+Shift+P` → **Developer: Reload Window**.

---

## 2. Get Your Free Credentials

### Databricks Free Edition
1. **Server Hostname (`DATABRICKS_SERVER_HOSTNAME`):** Domain only from your workspace URL (no `https://`), e.g. `dbc-xxxx.cloud.databricks.com`.
2. **SQL Warehouse HTTP Path (`DATABRICKS_HTTP_PATH`):** Go to **SQL Warehouses → Serverless Starter Warehouse → Connection details → HTTP path**.
3. **Personal Access Token (`DATABRICKS_TOKEN`):** Go to **Profile icon → Settings → Developer → Access tokens → Manage → Generate new token**. Leave **auto scoping ON** if enabled and copy the `dapi...` token immediately.
4. **Catalog (`DATABRICKS_CATALOG`):** Set to `zomato` (or `workspace` if `CREATE CATALOG` is restricted in your workspace).

### Google AI Studio (Gemini API)
1. Open [Google AI Studio](https://aistudio.google.com/) and sign in.
2. Click **Get API key → Create API key**.
3. Paste the key into `GEMINI_API_KEY` inside `.env`.

> **Security check:** Never commit `.env` or `profiles.yml`. Confirm `.env` is ignored before pushing:
> ```bash
> git ls-files
> ```

---

## 3. Create Unity Catalog Objects

Run [`databricks/01_unity_catalog_setup.sql`](../databricks/01_unity_catalog_setup.sql) in Databricks **SQL Editor**. This creates:

- Catalog: `zomato`
- Schemas: `bronze`, `silver`, `gold`
- Volume: `zomato.bronze.raw_data` (replaces Amazon S3 staging)

Verify with:

```sql
SHOW SCHEMAS IN zomato;
SHOW VOLUMES IN zomato.bronze;
```

---

## 4. Upload Raw Dataset to Unity Catalog Volume

In Databricks:

1. Navigate to **Catalog → `zomato` → `bronze` → Volumes → `raw_data`**.
2. Click **Upload to this volume** and upload all 7 CSV files (~2.3 GB total):
   - `food.csv` (16.41 MB)
   - `menu.csv` (62.78 MB)
   - `order_items.csv` (910.87 MB)
   - `orders.csv` (1.24 GB)
   - `restaurant.csv` (44.57 MB)
   - `reviews.csv` (24.23 MB)
   - `users.csv` (10.72 MB)

![Databricks Unity Catalog Volume with all 7 uploaded Zomato CSV files](images/day-01-databricks-volume.jpg)

---

## 5. Commit & Verify GitHub Repo

```bash
git status
git add .
git commit -m "feat: add project scaffold and Unity Catalog setup SQL"
git push
```

Double-check `.env.example` **is** tracked (with placeholders only) and `.env` / `.venv/` are **not** tracked.
