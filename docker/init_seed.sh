#!/bin/bash
set -e

# This script runs automatically after PostgreSQL initialization
# It creates the "measurements" table with proper schema and seeds sample data

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'EOSQL'

-- 1. Create table with full schema
CREATE TABLE IF NOT EXISTS measurements (
    id SERIAL PRIMARY KEY,
    weight_kg NUMERIC(5,2) NOT NULL CHECK (weight_kg > 0 AND weight_kg < 1000),
    height_cm NUMERIC(5,2) NOT NULL CHECK (height_cm > 0 AND height_cm < 300),
    age INTEGER NOT NULL CHECK (age > 0 AND age < 150),
    sex VARCHAR(10) NOT NULL CHECK (sex IN ('male', 'female')),
    activity_level VARCHAR(30) CHECK (activity_level IN ('sedentary', 'light', 'moderate', 'active', 'very_active')),
    bmi NUMERIC(4,1) NOT NULL,
    bmi_category VARCHAR(30),
    bmr INTEGER,
    daily_calories INTEGER,
    measurement_date DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- 2. Create indexes
CREATE INDEX IF NOT EXISTS idx_measurements_measurement_date ON measurements(measurement_date DESC);
CREATE INDEX IF NOT EXISTS idx_measurements_created_at ON measurements(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_measurements_bmi ON measurements(bmi);

-- 3. Insert sample data only if table is empty
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM measurements) THEN
        INSERT INTO measurements (weight_kg, height_cm, age, sex, activity_level, bmi, bmi_category, bmr, daily_calories, measurement_date, created_at) VALUES
        (70.5, 175, 25, 'male', 'moderate', 23.0, 'Normal', 1724, 2672, CURRENT_DATE - INTERVAL '10 days', NOW() - INTERVAL '10 days'),
        (65.2, 162, 30, 'female', 'light', 24.8, 'Normal', 1412, 1941, CURRENT_DATE - INTERVAL '9 days', NOW() - INTERVAL '9 days'),
        (85.0, 180, 35, 'male', 'sedentary', 26.2, 'Overweight', 1851, 2222, CURRENT_DATE - INTERVAL '8 days', NOW() - INTERVAL '8 days'),
        (58.5, 155, 22, 'female', 'active', 24.4, 'Normal', 1370, 2329, CURRENT_DATE - INTERVAL '7 days', NOW() - INTERVAL '7 days'),
        (92.3, 185, 40, 'male', 'moderate', 27.0, 'Overweight', 1922, 2979, CURRENT_DATE - INTERVAL '6 days', NOW() - INTERVAL '6 days'),
        (72.0, 168, 28, 'female', 'light', 25.5, 'Overweight', 1498, 2060, CURRENT_DATE - INTERVAL '5 days', NOW() - INTERVAL '5 days'),
        (68.5, 172, 26, 'male', 'very_active', 23.2, 'Normal', 1710, 2950, CURRENT_DATE - INTERVAL '4 days', NOW() - INTERVAL '4 days'),
        (61.0, 160, 24, 'female', 'moderate', 23.8, 'Normal', 1398, 2167, CURRENT_DATE - INTERVAL '3 days', NOW() - INTERVAL '3 days'),
        (78.5, 178, 32, 'male', 'active', 24.8, 'Normal', 1790, 3044, CURRENT_DATE - INTERVAL '2 days', NOW() - INTERVAL '2 days'),
        (55.0, 158, 21, 'female', 'sedentary', 22.0, 'Normal', 1336, 1603, CURRENT_DATE - INTERVAL '1 day', NOW() - INTERVAL '1 day');
    END IF;
END
$$;

EOSQL
