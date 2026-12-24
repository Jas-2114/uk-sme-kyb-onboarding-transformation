# uk-sme-kyb-onboarding-transformation
End-to-end Business Analysis case study: Redesigning UK SME banking onboarding &amp; ECCTA ready KYB using real Companies House data, As-Is/To-Be process maps, SQL/Power BI funnel analytics, and Agile PRDs.
# UK SME Banking Onboarding & ECCTA-Ready KYB Transformation

## 1. Executive Summary & Problem Statement

### Market Context (Late-2026 UK Reality)
* **ECCTA Enforcement Wave:** The 12-month transition window for existing UK company directors and Persons with Significant Control (PSCs) to verify their identity with Companies House closed in November 2026, leaving **11.4% of UK companies** on a compliance or enforcement pathway.
* **Onboarding Friction:** A September 2026 survey of 403 UK business decision-makers found that **91%** of business banking applicants were asked for additional documents after submitting their application, and **28%** of complex businesses cited gathering shareholder/beneficial-owner (UBO) details as their single biggest delay.
* **Regulatory & Commercial Risk:** Analysis of UK FCA AML enforcement actions (2020–2025) shows **68%** involved poor-quality customer or company data, while a 2025 global industry survey by Fenergo found **70%** of financial institutions lost clients due to inefficient onboarding.

### Problem Statement (Meridian Business Bank — Modeled Scenario)
Meridian Business Bank's SME onboarding workflow treats all business applications through a largely manual, linear Know Your Business (KYB) review. Following the November 2026 ECCTA identity verification deadline, an increase in Companies House verification flags and layered beneficial-ownership structures has created a severe bottleneck.

* **Impact:** Average SME onboarding time has stretched to **9 business days**, **22% of legitimate applicants abandon** mid-application due to repeated document requests, and Compliance Analysts spend **over 60% of their time** manually chasing routine, low-risk verification gaps instead of investigating genuine financial crime risks.

---

## 2. Stakeholder Map

| Stakeholder | Primary Goal | Core Fear / Constraint |
| :--- | :--- | :--- |
| **Head of SME Growth** | Convert SME applications in under 24 hours to grow deposits. | High drop-off rates from clunky document chases. |
| **MLRO (Money Laundering Reporting Officer)** | 100% audit-ready compliance with UK Money Laundering Regulations & ECCTA. | Auto-approving a shell company or missing a 25%+ beneficial owner. |
| **KYB / Compliance Operations** | Reduce manual review backlog and repetitive email back-and-forth. | False-positive alerts flooding their daily queue. |
| **Engineering & Data Leads** | Clean, reliable integration with Companies House & third-party KYB APIs. | Ambiguous risk-scoring rules and uncontrolled scope creep. |
| **SME Applicant (End User)** | Open a business account quickly without resending the same ID twice. | Confusing jargon ("PSC", "UBO") and radio silence after applying. |

---

## 3. Executive Business Case (Target Outcomes)
*(Modeled against an illustrative baseline of 2,000 monthly SME applications)*

* **Speed:** Cut straight-through processing (STP) time for low-risk UK Ltd companies from **9 days to under 24 hours**.
* **Conversion:** Reduce onboarding abandonment from **22% to under 12%**, recovering an estimated **~200 SME accounts per month**.
* **Efficiency:** Automate routine ECCTA/director-verification nudges to cut manual analyst review hours by **~40%**, freeing capacity for Enhanced Due Diligence (EDD) on high-risk entities.
* **Compliance:** Maintain a **100% immutable audit trail** of every API check, risk score, and human override for FCA inspection.


---

## 4. Process Transformation (As-Is vs. To-Be)

### As-Is Process: Legacy API Lookup + Manual Exception Bottleneck (9-Day Average)
While Meridian Business Bank runs an automated Companies House lookup at intake, its rigid "Pass or Refer" workflow lacks dynamic risk triage and self-serve remediation. Any post-Nov 2026 ECCTA verification gap, UBO mismatch, or screening false positive dumps the entire case into a single manual compliance queue—triggering email loops and a 22% drop-off rate.

```mermaid
flowchart TD
    A([SME Submits Online Application]) --> B[Basic Companies House & Sanctions API Check]
    B --> C{100% Clean Match & All ECCTA Verified?}
    C -->|Yes - Clean Case| I[Manual Analyst Spot-Check - 2 to 4 Days]
    C -->|No - ECCTA Flag, UBO Mismatch, or Alert| D[Dumped Into Single Manual Compliance Queue]
    D --> E[Analyst Manually Reconciles Docs, UBOs & Alerts]
    E --> F{Missing Docs or Unverified ID?}
    F -->|Yes| G[Analyst Sends Manual Email Request]
    G --> H{Applicant Replies Within 7 Days?}
    H -->|No| X([Applicant Abandons - 22% Drop-Off])
    H -->|Yes| D
    F -->|No - All Cleared| J[Mandatory Senior Sign-Off]
    I --> J
    J --> K([Account Opened - Blended Avg 9 Business Days])

    style D fill:#ffe6e6,stroke:#cc0000
    style G fill:#ffe6e6,stroke:#cc0000
    style X fill:#ffcccc,stroke:#990000
```
**Key As-Is Pain Points Identified:**
* **Rigid "Pass or Refer" Triage:** Routine, fixable issues (like one unverified ECCTA director) land in the exact same manual queue as high-risk offshore structures.
* **Manual Exception Handling & "Email Tennis":** Analysts spend 60%+ of their time manually reconciling routine data mismatches and chasing documents via email.
* **Re-Entry Delay:** When an applicant finally emails a document back, their case drops to the back of the manual queue instead of resuming automatically.

---


### Sources & Assumptions
* *Market and regulatory statistics are sourced from Companies House Official Press Release (18 November 2026) and Kyckr (2026 UK Business Banking Onboarding & FCA AML reports).*
* *Meridian Business Bank and its internal operational baseline metrics are modeled for this self-initiated Business Analysis portfolio case study.*
