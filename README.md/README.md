# ⚡ EV Charging Demand & Energy Consumption Analysis

An end-to-end data analytics and business intelligence project analyzing **72,856 electric vehicle charging transactions** across multiple venue categories, charger speed tiers, and user segments. This pipeline transforms raw session logs into an analytical **MySQL Star Schema** and an interactive **3-page Power BI Dashboard** to uncover peak grid load windows, station utilization bottlenecks, and user charging behavior.

---

## 🏗️ Project Architecture

```text
Raw Dataset (EV_Charging_Transactions.xls - 72,856 rows)
        │
        ▼
[1. Python (Pandas / NumPy / SQLAlchemy)]
  • Deduplication & removal of zero/negative duration anomalies (72,108 clean records)
  • Feature engineering: Avg_Power_kW, Charger_Speed_Tier, User_Category, Start_Hour, Day_Name, Is_Weekend
        │
        ▼
[2. MySQL Database (ev_charging_db - Star Schema)]
  • Fact Table: fact_charging_sessions (72,108 rows)
  • Dimension Tables: dim_chargers (2,119 stations), dim_users (2,337 users)
  • Primary/Foreign Key constraints, performance indexes & analytical window queries
        │
        ▼
[3. Power BI Desktop Dashboard]
  • Custom DAX Measures (Energy, Sessions, Dwell Time, Guest Share, Charger Hogging)
  • 3 Interactive Pages: Executive Overview | Peak Grid Load | Infrastructure & User Behavior
```

---

## 📁 Repository Structure

```text
ev-charging-demand-analysis/
├── data/
│   ├── raw/
│   │   └── EV_Charging_Transactions.xls
│   └── processed/
│       └── cleaned_ev_charging.csv
├── notebooks/
│   └── 01_eda_and_cleaning.ipynb
├── sql/
│   └── 02_analytical_queries.sql
├── powerbi/
│   └── EV_Charging_Demand_Dashboard.pbix
├── outputs/
│   ├── page1_executive_overview.png
│   ├── page2_grid_load_analysis.png
│   └── page3_infrastructure_behavior.png
└── README.md
```

---

## 🗄️ Data Modeling (MySQL Star Schema)

The relational database `ev_charging_db` is structured into a Star Schema to optimize analytical queries and Power BI relationships:

| Table Name | Type | Key Columns | Description |
| :--- | :--- | :--- | :--- |
| **`fact_charging_sessions`** | Fact | `SessionID` (PK), `ChargerID` (FK), `UserID` (FK) | Stores session metrics (`Demand`, `Duration`, `Avg_Power_kW`) and temporal attributes (`Start_Hour`, `Day_Name`, `Month`, `Is_Weekend`). |
| **`dim_chargers`** | Dimension | `ChargerID` (PK) | Metadata for 2,119 charging stations (`Location`, `ChargerCompany`, `ChargerType`, `Charger_Speed_Tier`). |
| **`dim_users`** | Dimension | `UserID` (PK) | User segmentation distinguishing `Registered` account holders from walk-in `Guest` sessions (`UserID = 0`). |

---

## 📊 Power BI Dashboard Overview

### 1. Executive Demand & Consumption Overview
* **KPI Cards:** Total Energy Delivered (`kWh`), Total Charging Sessions, Average Energy per Session (`kWh`), Average Session Duration (`Hrs`), and Active Chargers.
* **Visuals:** Monthly energy consumption trend, cumulative kWh demand ranked across 14 venue categories, and energy share split by charger speed tier (`Standard AC` vs. `Fast DC`).
* ![Executive Overview](outputs/page1_executive_overview.png)

### 2. Peak Demand & Grid Load Analysis
* **Matrix Heatmap:** `Day_Name` × `Start_Hour` grid highlighting high-stress charging windows across weekdays and weekends.
* **Visuals:** 24-hour stacked load profile by charger type and a location archetype scatter plot comparing average dwell time (`Hrs`) against average energy draw (`kWh`).
* ![Grid Load Analysis](outputs/page2_grid_load_analysis.png)

### 3. Infrastructure Utilization & User Behavior
* **Operational KPIs:** Guest Session Share (`%`) and Charger Hogging Sessions (plugged in `> 4 hours` with `< 5 kWh` drawn).
* **Visuals:** 100% stacked bar chart comparing `Registered` vs. `Guest` adoption by location and a ranked table of the **Top 15 Highest-Consuming Charging Stations**.
* ![Infrastructure & User Behavior](outputs/page3_infrastructure_behavior.png)

---

## 🔍 Key Analytical Highlights

* **Data Hygiene & Anomaly Filtering:** Cleaned 72,856 raw records down to **72,108 valid charging sessions** by removing duplicate entries and invalid zero-duration/zero-energy plug-in events.
* **Temporal Grid Stress:** Identified distinct peak load windows across weekday commuter hours versus weekend leisure charging patterns using SQL window functions and Power BI conditional heatmaps.
* **Charger Hogging Detection:** Isolated low-efficiency sessions where vehicles remained connected for over 4 hours while drawing less than 5 kWh, pinpointing venues that benefit from idle-fee policies.
* **User Segmentation:** Separated anonymous walk-in sessions (`UserID = 0`) from registered drivers to measure station loyalty across venue types.

---

## 🛠️ Tech Stack

* **Data Cleaning & Feature Engineering:** Python (`pandas`, `numpy`, `sqlalchemy`, `pymysql`)
* **Database & SQL Analytics:** MySQL (`ev_charging_db`, CTEs, `DENSE_RANK()`, `LAG()`, Views)
* **Business Intelligence & Visualization:** Microsoft Power BI Desktop (Star Schema Modeling, DAX)
* **Development Environment:** Visual Studio Code & MySQL Workbench

---

## 🚀 How to Reproduce

1. **Clone the Repository:**
   ```bash
   git clone [https://github.com/](https://github.com/)<your-username>/ev-charging-demand-analysis.git
   cd ev-charging-demand-analysis
   ```
2. **Run Python Cleaning & ETL Pipeline:**
   * Open `notebooks/01_eda_and_cleaning.ipynb` in VS Code.
   * Configure your local MySQL credentials (`MYSQL_USER`, `MYSQL_PASSWORD`, `MYSQL_DB = "ev_charging_db"`) and run all cells to generate `data/processed/cleaned_ev_charging.csv` and populate MySQL.
3. **Execute SQL Validation & Business Queries:**
   * Open `sql/02_analytical_queries.sql` in MySQL Workbench to apply foreign key constraints, run KPI/ranking queries, and create the `vw_location_summary` view.
4. **Explore the Power BI Dashboard:**
   * Open `powerbi/EV_Charging_Demand_Dashboard.pbix` in Power BI Desktop and refresh the data source connection to `ev_charging_db` (or point to `data/processed/cleaned_ev_charging.csv`).