-- ============================================================================
-- PROJECT:     Healthcare datawarehouse 
-- SCRIPT:      01_init_data_layers.sql
-- PURPOSE:     Defines the multi-layered Medallion-style architecture schemas.
-- DATABASE:    PostgreSQL 9.3+
-- AUTHOR:      Utkarsh Singh

--
-- ARCHITECTURE LAYERS:
--   1. raw            - Landed source data (immutable, append-only).
--   2. staging        - Cleaned, typed, and deduplicated data.
--   3. analytics      - Curated, business-conformed dimensions and facts.
--   4. reporting_mart - Highly denormalized, optimized views/tables for BI.
--
-- NOTES:       Idempotent execution using IF NOT EXISTS.
-- =======================================================================


create schema if not exists raw_data;

create schema if not exists staging;

create schema if not exists analytics;

create schema if not exists reporting_mart;


