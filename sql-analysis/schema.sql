-- ============================================================================
-- Meridian Business Bank: UK SME KYB Onboarding Schema (MySQL 8.0 / 8.4 LTS)
-- Purpose: Relational model supporting As-Is funnel diagnostics and To-Be
--          3-lane (Green STP / Amber Self-Serve / Red EDD) sizing.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS meridian_kyb;
USE meridian_kyb;

-- 1. Compliance-managed lookup table using official UK Companies House 5-digit SIC 2007 codes
CREATE TABLE sic_risk_reference (
    sic_code        CHAR(5) PRIMARY KEY,
    sic_description VARCHAR(150) NOT NULL,
    risk_band       ENUM('Low', 'Medium', 'High') NOT NULL
);

-- 2. Core SME application table (1 row = 1 business account application)
CREATE TABLE applications (
    application_id            VARCHAR(20) PRIMARY KEY,
    company_number            CHAR(8) NOT NULL,
    entity_type               ENUM('UK Ltd', 'LLP', 'Charity', 'Trust') NOT NULL,
    sic_code                  CHAR(5) NOT NULL,
    submitted_at              DATETIME NOT NULL,
    completed_at              DATETIME NULL,
    final_status              ENUM('Approved', 'Dropped Off', 'Declined') NOT NULL,
    drop_off_stage            ENUM('Online Form', 'Initial API Check', 'Manual RFI Chase', 'EDD Review') NULL,
    business_days_to_complete DECIMAL(5,1) NULL,
    CONSTRAINT fk_app_sic
        FOREIGN KEY (sic_code) REFERENCES sic_risk_reference(sic_code)
);

-- 3. Automated intake checks (strict 1-to-1 with applications)
CREATE TABLE kyb_checks (
    check_id               VARCHAR(20) PRIMARY KEY,
    application_id         VARCHAR(20) NOT NULL UNIQUE,
    companies_house_status ENUM('Active', 'Dormant', 'Dissolved') NOT NULL,
    eccta_verified         TINYINT(1) NOT NULL COMMENT '1 = all directors & PSCs ECCTA verified, 0 = unverified flag',
    ubo_structure          ENUM('Simple', 'Complex Layered', 'Offshore') NOT NULL,
    ubo_mismatch_flag      TINYINT(1) NOT NULL COMMENT '1 = declared owners mismatch Companies House PSCs',
    sanctions_pep_result   ENUM('Clean', 'False Positive', 'True Hit') NOT NULL,
    biometric_id_status    ENUM('Passed', 'Pending', 'Failed') NOT NULL,
    checked_at             DATETIME NOT NULL,
    CONSTRAINT fk_check_app
        FOREIGN KEY (application_id) REFERENCES applications(application_id)
);

-- 4. Manual analyst activity log (1-to-many with applications)
CREATE TABLE analyst_events (
    event_id        BIGINT AUTO_INCREMENT PRIMARY KEY,
    application_id  VARCHAR(20) NOT NULL,
    event_type      ENUM('Spot-Check', 'Doc Reconciliation', 'RFI Email Chase', 'EDD Review', 'Senior Sign-Off') NOT NULL,
    minutes_spent   INT NOT NULL,
    event_timestamp DATETIME NOT NULL,
    CONSTRAINT fk_event_app
        FOREIGN KEY (application_id) REFERENCES applications(application_id)
);

-- Indexes to keep funnel, time-series, and analyst capacity queries fast
CREATE INDEX idx_app_submitted_status ON applications (submitted_at, final_status);
CREATE INDEX idx_app_entity_type      ON applications (entity_type);
CREATE INDEX idx_events_app_type      ON analyst_events (application_id, event_type);
