# UK SME Onboarding & KYB Redesign (ECCTA)

This is a Business Analysis case study looking at how a mid tier UK business bank can fix slow SME account opening without weakening anti money laundering (AML) controls.

I modeled the operational numbers around a fictional UK bank (**Meridian Business Bank**, handling ~2,000 SME applications a month), anchored in real UK market and regulatory data from late 2025 and 2026.

---

## 1. Why this problem matters right now

Opening a UK business account is still painfully slow at most banks outside the digital challengers. Three things made this worse heading into late 2026:

* **The November 2026 ECCTA deadline:** Companies House closed its 12 month identity verification window for existing directors and Persons with Significant Control (PSCs) in November 2026. By mid November, **11.4%** of UK companies had still ended up on a compliance or enforcement pathway.
* **Heavy document friction:** A September 2026 Kyckr survey of 403 UK business decision makers found **91%** were asked for extra documents after applying, and **28%** of complex businesses said gathering shareholder and beneficial owner (UBO) details caused their biggest delay.
* **Regulatory and commercial pressure:** A January 2026 Kyckr review of UK FCA AML fines from 2020 to 2025 showed **68%** involved poor customer or company data. On the commercial side, Fenergo's 2025 industry survey found **70%** of financial institutions lost clients directly because of slow onboarding.

---

## 2. What is broken at Meridian Business Bank

Meridian already runs a basic Companies House and sanctions API check when an SME applies. The problem is what happens next.

The bank uses a rigid **Pass or Refer** setup. If an application comes back with a missing ECCTA director verification, a UBO mismatch, or a routine screening false positive, the system dumps the whole case into one manual compliance queue. Even completely clean applications still wait for a manual analyst spot check and senior sign off because the bank has no Straight Through Processing (STP).

On a baseline of **2,000 monthly applications**, this creates three concrete issues:
1. Blended onboarding time sits at **9 business days** (2 to 4 days for clean cases, and 10 to 15+ days for flagged ones).
2. **22%** of applicants drop off mid process, usually while stuck in back and forth email chases for documents.
3. Compliance analysts spend **over 60%** of their time sorting out routine, low risk data gaps instead of investigating actual financial crime risks.

---

## 3. Stakeholders & competing priorities

| Stakeholder | What they want | What they are worried about |
| :--- | :--- | :--- |
| **Head of SME Growth** | Approve clean SMEs in under 24 hours to grow deposits. | Losing applicants to Starling, Tide, or Barclays during long document chases. |
| **MLRO (Money Laundering Reporting Officer)** | Full compliance with UK Money Laundering Regulations (MLR 2017) and ECCTA. | Auto approving a shell company, missing a 25%+ UBO, or facing an FCA fine for weak controls. |
| **KYB / Compliance Ops** | Clear the backlog and stop sending repetitive chase emails. | False positive alerts and minor ECCTA gaps clogging their daily queue. |
| **Engineering & Data Leads** | Clear rules for connecting Companies House, biometric ID, and sanctions APIs. | Vague risk scoring logic and last minute scope changes from Compliance. |
| **SME Applicant** | Open an account quickly without uploading the same ID twice. | Confusing jargon ("PSC", "UBO") and going days with no status update. |

---

## 4. Target outcomes (Phase 1)

Rather than guessing targets, each goal is benchmarked against what UK competitors and industry averages already achieve:

| Metric | Current Baseline | Phase 1 Target | Why this target is realistic |
| :--- | :--- | :--- | :--- |
| **Low-risk onboarding time** | 2-4+ days (9 days blended avg) | **Under 24 hours (STP)** | UK leaders like Starling, Barclays, and HSBC already open straightforward UK Ltd accounts within a day. |
| **Application drop off** | 22% | **Under 12%** (~200 saved accounts/mo) | Global onboarding abandonment averages ~10% (Fenergo 2025). Cutting email chases brings Meridian back near the market norm. |
| **Manual analyst effort** | 60%+ time on routine gaps | **~40% fewer manual hours** | Shifting fixable ECCTA and ID gaps to self serve frees analysts to focus purely on complex Enhanced Due Diligence (EDD). |
| **Audit readiness** | Scattered email threads | **100% logged API & override trail** | Every automated score, document upload, and human sign off is timestamped for FCA inspection. |

---

## 5. Process analysis (As-Is vs. To-Be)

### Current workflow (As-Is)

Basic API checks run at intake, but there is no way to separate a routine missing ID from a complex offshore ownership structure. Once an applicant replies to an analyst's email, the file drops right back into the same manual queue.

```mermaid
flowchart TD
    A([SME Submits Application]) --> B[Basic Companies House & Sanctions API Check]
    B --> C{100% Clean Match & ECCTA Verified?}
    C -->|Yes - Clean Case| I[Manual Spot Check: 2 to 4 Days]
    C -->|No - ECCTA Flag, UBO Mismatch, or Alert| D[Single Manual Compliance Queue]
    D --> E[Analyst Reconciles Docs, UBOs & Alerts]
    E --> F{Missing Docs or Unverified ID?}
    F -->|Yes| G[Analyst Sends Manual Email Request]
    G --> H{"Reply Within 7 Days (RFI Window)?"}
    H -->|No| X([Applicant Drops Off - 22% Abandonment])
    H -->|Yes| D
    F -->|No - Cleared| J[Mandatory Senior Sign Off]
    I --> J
    J --> K([Account Opened - 9 Days Blended Avg])

    style D fill:#ffe6e6,stroke:#cc0000
    style G fill:#ffe6e6,stroke:#cc0000
    style X fill:#ffcccc,stroke:#990000
```

Where this breaks down:
* **No risk triage:** A single director UK business with one unverified ECCTA flag sits in the same queue as a high risk offshore structure.
* **Manual email chases:** Analysts spend most of their week chasing routine documents instead of reviewing actual risk.
* **Queue re-entry penalty:** Replying to an email does not resume the case; it sends the applicant back into the backlog.

---

### Proposed workflow (To-Be: 3 Lane Triage)

Instead of "Pass or Refer", the bank introduces a risk scoring engine that runs Companies House, ECCTA, biometric ID, and sanctions checks in parallel, then splits traffic into three lanes: **Green (STP)**, **Amber (Self Serve)**, and **Red (Human EDD)**.

```mermaid
flowchart TD
    A([SME Submits Application]) --> B[API Checks: Companies House, ECCTA, Biometric ID & Sanctions]
    B --> C{KYB Risk Scoring Engine}

    C -->|Green: Low Risk & ECCTA Verified| G1[Automated CDD & Full Audit Log]
    G1 --> G2([Account Opened via STP - Under 24 Hours])
    G2 -.-> G3[Post Approval 5% Compliance QA Check]

    C -->|Amber: Fixable ECCTA or Doc Gap| M1[Self Serve Portal Link & Automated Reminders]
    M1 --> M2{"Fixed Within 14 Days (RFI Window)?"}
    M2 -->|No| M3([Auto Expired - Zero Analyst Effort])
    M2 -->|Yes - Webhook Resumes Case| M4{Re-Check Clean?}
    M4 -->|Yes| G1
    M4 -->|No - Tampered Doc or New Alert| R1

    C -->|Red: Complex UBO, High Risk SIC, or PEP/Sanctions Hit| R1[Specialist EDD Queue with Pre Built API Dossier]
    R1 --> R2[Enhanced Due Diligence & Four Eyes Review]
    R2 --> R3{Within Risk Appetite?}
    R3 -->|Yes| R4([Approved with Ongoing Monitoring - 3 to 5 Days])
    R3 -->|No| R5([Declined & Logged for FCA Audit])

    style G1 fill:#e6f4ea,stroke:#137333
    style G2 fill:#ceead6,stroke:#137333
    style M1 fill:#fef7e0,stroke:#f9ab00
    style R1 fill:#fce8e6,stroke:#c5221f
    style R5 fill:#f8d7da,stroke:#842029
```

Key design decisions and guardrails:
* **Green Lane (STP):** Simple UK Ltd companies with verified directors, low risk SIC codes, and clean screening open in under 24 hours. To keep the MLRO comfortable with zero pre approval human review, every check is logged and Compliance runs a **5% post approval QA sample**.
* **Amber Lane (Self Serve):** Routine gaps (like a co-director who missed the ECCTA deadline) trigger an automated portal link and scheduled nudges. Once uploaded, a webhook re-checks the case and moves it forward immediately instead of pushing it to the back of a queue.
* **Built-in edge cases:** If an Amber upload fails biometrics or looks tampered with, it escalates straight to Red EDD. If an applicant stops responding for 14 days, the case auto expires without an analyst ever touching it.
* **Red Lane (Human EDD):** Specialists get a pre built API dossier so they spend time investigating source of funds and layered ownership, not copying registry data. Approval or rejection requires Four Eyes sign off (Senior Analyst or MLRO).

---

## 6. Phase 1 scope & key trade offs

Trying to automate every UK business type in a single release usually stalls banking projects before launch. Phase 1 deliberately targets the high volume core so the bank gets measurable speed and drop off gains early.

**In scope (Phase 1)**
* **Entity type:** UK Private Limited Companies (Ltd) with UK resident directors and direct individual shareholders.
* **Checks automated:** Companies House status, SIC code, ECCTA director/PSC verification flags, biometric ID, and PEP/sanctions screening.
* **Output:** Automated routing into Green (STP), Amber (Self Serve), or Red (EDD) queues.

**Out of scope (deferred to Phase 2)**
* **Complex legal structures:** LLPs, charities, trusts, clubs, and entities with layered corporate or overseas parent companies. Trusts and charities do not sit cleanly on the standard Companies House API, so they stay on the manual track in Phase 1.
* **Sole traders:** Handled under personal KYC rather than corporate KYB.
* **Core banking rebuild:** The underlying legacy account creation engine stays untouched. The new KYB engine simply passes an "Approved" trigger to it once checks clear.

**Key stakeholder trade offs agreed**

| Decision | Competing priorities | Agreed compromise |
| :--- | :--- | :--- |
| **Zero human review on Green STP** | Growth pushed for under 24 hour approvals; the MLRO refused to remove human checks after recent FCA onboarding fines. | Restrict STP strictly to clean, low risk UK Ltds, store every raw API response for audit, and run a **5% post approval QA sample** by Compliance. |
| **14th day Amber auto expiry** | Growth wanted to chase silent applicants indefinitely to save conversions; Ops did not want stale cases clogging reporting. | Trigger automated portal nudges on Days 2, 6, and 11, then auto expire on Day 14 with zero analyst effort. Applicants can resume later if needed. |
| **UK Ltds only for launch** | Commercial leads wanted all SMEs automated on day one; Engineering flagged heavy custom build work for non-Ltd registries. | Launch Phase 1 for UK Ltd companies first (the majority of SME volume) and tackle LLPs, charities, and complex structures in Phase 2. |

---

## 7. Sources & project scope

* **Companies House (18 Nov 2026):** [Identity verification is making the UK's company register more trustworthy](https://www.gov.uk/government/news/identity-verification-is-making-the-uks-company-register-more-trustworthy) (11.4% compliance/enforcement pathway figure)
* **Kyckr (Sep 2026):** [The State of Business Banking Onboarding in 2026](https://kyckr.com/guides-and-reports/business-banking-onboarding-2026) (91% extra documents, 28% UBO delay)
* **Kyckr (Jan 2026):** [The Data Blind Spot: Why UK Banks Get Fined by the FCA](https://kyckr.com/guides-and-reports/kyckr-report-uk-aml-fines) (68% of 2020-2025 FCA AML fines linked to poor data)
* **Fenergo (Oct 2025):** [Financial Crime Industry Trends 2025](https://www.fenergo.com/newsroom/global-financial-institutions-struggle-with-rising-client-losses-and-compliance-costs-as-ai-adoption-increases-fenergo) (70% client loss and ~10% average abandonment benchmark)

*Note: Meridian Business Bank and its internal baseline figures (2,000 monthly applications, 9 days average, 22% drop off) are modeled for this case study.*
