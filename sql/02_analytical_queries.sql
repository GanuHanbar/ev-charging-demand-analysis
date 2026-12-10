use ev_charging_db;

-- Step 1: Verify Data Integrity & Foreign Keys

-- 1. Check row counts across all 3 tables
SELECT 'dim_chargers' AS table_name, COUNT(*) AS row_count FROM dim_chargers
UNION ALL
SELECT 'dim_users', COUNT(*) FROM dim_users
UNION ALL
SELECT 'fact_charging_sessions', COUNT(*) FROM fact_charging_sessions;

-- 2. Add Foreign Keys to enforce Star Schema integrity
ALTER TABLE fact_charging_sessions
    ADD CONSTRAINT fk_charger FOREIGN KEY (ChargerID) REFERENCES dim_chargers(ChargerID),
    ADD CONSTRAINT fk_user FOREIGN KEY (UserID) REFERENCES dim_users(UserID);
    
-- Step 2: Run Analytical Business Queries

-- Query 1: Overall Network KPIs
SELECT
    COUNT(SessionID) AS total_sessions,
    COUNT(DISTINCT ChargerID) AS active_chargers,
    ROUND(SUM(Demand), 2) AS total_energy_kwh,
    ROUND(AVG(Demand), 2) AS avg_kwh_per_session,
    ROUND(AVG(Duration), 1) AS avg_duration_mins,
    ROUND(AVG(Avg_Power_kW), 2) AS avg_power_kw
FROM fact_charging_sessions;

-- Query 2: Demand & Dwell Time by Location Type
SELECT
    c.Location,
    COUNT(f.SessionID) AS sessions,
    ROUND(SUM(f.Demand), 2) AS total_kwh,
    ROUND(SUM(f.Demand) * 100.0 / SUM(SUM(f.Demand)) OVER(), 2) AS energy_share_pct,
    ROUND(AVG(f.Duration), 1) AS avg_dwell_mins,
    ROUND(AVG(f.Avg_Power_kW), 2) AS avg_power_kw
FROM fact_charging_sessions f
JOIN dim_chargers c 
ON f.ChargerID = c.ChargerID
GROUP BY c.Location
ORDER BY total_kwh DESC;

-- Query 3: Peak Grid Load Hours (Weekday vs. Weekend)
SELECT
    CASE WHEN Is_Weekend = 1 THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    Start_Hour,
    COUNT(SessionID) AS session_count,
    ROUND(SUM(Demand), 2) AS total_kwh
FROM fact_charging_sessions
GROUP BY day_type, Start_Hour
ORDER BY day_type, total_kwh DESC;

-- Query 4: Top 3 Highest-Consuming Chargers per Location
WITH ranked_chargers AS (
    SELECT
        c.Location,
        f.ChargerID,
        c.Charger_Speed_Tier,
        COUNT(f.SessionID) AS sessions,
        ROUND(SUM(f.Demand), 2) AS total_kwh,
        DENSE_RANK() OVER (PARTITION BY c.Location ORDER BY SUM(f.Demand) DESC) AS rnk
    FROM fact_charging_sessions f
    JOIN dim_chargers c ON f.ChargerID = c.ChargerID
    GROUP BY c.Location, f.ChargerID, c.Charger_Speed_Tier
)
SELECT * FROM ranked_chargers WHERE rnk <= 3;

-- Query 5: Month-over-Month (MoM) Energy Growth
WITH monthly_stats AS (
    SELECT
        Month,
        COUNT(SessionID) AS sessions,
        ROUND(SUM(Demand), 2) AS total_kwh
    FROM fact_charging_sessions
    GROUP BY Month
)
SELECT
    Month,
    sessions,
    total_kwh,
    LAG(total_kwh) OVER (ORDER BY Month) AS prev_month_kwh,
    ROUND((total_kwh - LAG(total_kwh) OVER (ORDER BY Month)) * 100.0 /
          NULLIF(LAG(total_kwh) OVER (ORDER BY Month), 0), 2) AS mom_growth_pct
FROM monthly_stats
ORDER BY Month;

-- Query 6: Charger Hogging (Plugged in > 4 Hours with < 5 kWh Drawn)
SELECT
    c.Location,
    COUNT(f.SessionID) AS hogging_sessions,
    ROUND(AVG(f.Duration), 1) AS avg_duration_mins,
    ROUND(AVG(f.Demand), 2) AS avg_kwh
FROM fact_charging_sessions f
JOIN dim_chargers c ON f.ChargerID = c.ChargerID
WHERE f.Duration > 240 AND f.Demand < 5.0
GROUP BY c.Location
ORDER BY hogging_sessions DESC;

-- Step 3: Create Summary Views for Power BI (Optional)
CREATE OR REPLACE VIEW vw_location_summary AS
SELECT
    c.Location,
    c.Charger_Speed_Tier,
    u.User_Category,
    f.Month,
    f.Day_Name,
    f.Start_Hour,
    COUNT(f.SessionID) AS total_sessions,
    SUM(f.Duration) AS total_duration_mins,
    ROUND(SUM(f.Demand), 2) AS total_energy_kwh
FROM fact_charging_sessions f
JOIN dim_chargers c ON f.ChargerID = c.ChargerID
JOIN dim_users u ON f.UserID = u.UserID
GROUP BY c.Location, c.Charger_Speed_Tier, u.User_Category, f.Month, f.Day_Name, f.Start_Hour;