-- Database-per-Service initialization for Agri Traceability (8 isolated DBs & principals)

CREATE USER farm_user WITH PASSWORD 'farm_dev';
CREATE DATABASE farm_db OWNER farm_user;

CREATE USER lot_user WITH PASSWORD 'lot_dev';
CREATE DATABASE lot_db OWNER lot_user;

CREATE USER logistics_user WITH PASSWORD 'logistics_dev';
CREATE DATABASE logistics_db OWNER logistics_user;

CREATE USER quality_user WITH PASSWORD 'quality_dev';
CREATE DATABASE quality_db OWNER quality_user;

CREATE USER trace_user WITH PASSWORD 'trace_dev';
CREATE DATABASE trace_db OWNER trace_user;

CREATE USER recall_user WITH PASSWORD 'recall_dev';
CREATE DATABASE recall_db OWNER recall_user;

CREATE USER audit_user WITH PASSWORD 'audit_dev';
CREATE DATABASE audit_db OWNER audit_user;

CREATE USER ai_user WITH PASSWORD 'ai_dev';
CREATE DATABASE ai_db OWNER ai_user;

-- Dedicated DB for Keycloak identity provider
CREATE USER keycloak_user WITH PASSWORD 'keycloak_dev';
CREATE DATABASE keycloak_db OWNER keycloak_user;
