# Dockerfile for PostgreSQL
FROM postgres:14

ENV POSTGRES_USER=bmi_user
ENV POSTGRES_PASSWORD=bmi_password
ENV POSTGRES_DB=bmidb

# Copy init SQL scripts (they run in alphabetical order)
COPY ./docker/01_create_schema.sql /docker-entrypoint-initdb.d/
COPY ./docker/02_seed_data.sql /docker-entrypoint-initdb.d/

EXPOSE 5432
