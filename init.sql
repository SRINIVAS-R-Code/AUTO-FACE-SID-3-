-- PostgreSQL initialization script for Face Recognition System
-- This file runs automatically when the PostgreSQL container starts

-- Create additional database if needed
-- CREATE DATABASE IF NOT EXISTS face_recognition_db;

-- Set default privileges for the face_user
-- GRANT ALL PRIVILEGES ON DATABASE face_recognition_db TO face_user;

-- Create extensions if needed
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
-- CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";

-- Log initialization
DO $$
BEGIN
    RAISE NOTICE 'Face Recognition Database initialized successfully';
END
$$;