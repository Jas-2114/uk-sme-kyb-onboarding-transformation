# Dataset Overview

This folder holds the frozen 3-month SME onboarding dataset (September–November 2026) used as the single source of truth across both the MySQL funnel analysis (`sql-analysis/`) and the Power BI dashboard.

## Data Provenance & Transparency
* **Real UK reference classifications:** `sic_risk_reference.csv` uses official UK Companies House 5-digit SIC 2007 codes paired with standard banking AML risk bands (`Low`, `Medium`, `High`).
* **Modeled operational logs:** Because UK banks do not publish internal onboarding timestamps, drop-off stages, or analyst handle times, `applications.csv`, `kyb_checks.csv`, and `analyst_events.csv` are synthetic datasets calibrated to Meridian Business Bank's baseline (9-day blended onboarding average, ~21–22% abandonment) and late-2026 UK industry benchmarks (Companies House ECCTA verification rates, Kyckr, and Fenergo).

## Files in This Folder

| File | Rows | Description |
| :--- | :--- | :--- |
| `sic_risk_reference.csv` | 15 | Compliance-managed lookup table mapping UK 5-digit SIC 2007 codes to risk bands. |
| `applications.csv` | 6,000 | Core SME applications (1 row per business), including entity type, outcomes, drop-off stage, and onboarding days. |
| `kyb_checks.csv` | 6,000 | Automated screening scorecard (1-to-1 with applications): Companies House status, ECCTA flag, UBO structure, sanctions/PEP, and biometric ID. |
| `analyst_events.csv` | 16,924 | Manual compliance case logs (1-to-many with applications) capturing analyst touchpoints and minutes spent. |
