# Customer 360 Analytics Mart

This dbt project transforms raw Snowflake data into a production-grade Customer 360 model (`dim_customer_360`), orchestrated via Apache Airflow.

## Project Structure
- `models/staging/`: Cleans, deduplicates, and standardizes raw inputs (`stg_customers`, `stg_orders`, `stg_support_tickets`).
- `models/marts/`: Business logic layer containing the `dim_customer_360` view.
- `tests/`: Singular SQL tests to catch edge cases (negative revenue, illogical dates, etc.).

## Setup Requirements
1. **dbt-snowflake**: Ensure the adapter is installed (`pip install dbt-snowflake`).
2. **profiles.yml**: Configure your Snowflake credentials. Target schema should map to your dev/prod analytics database.
3. **Apache Airflow**: Needs access to the dbt executable and project repository.

## Execution Guide

### Local Development
To run this project locally, execute the following from the dbt project root:

1. Build the models:
   ```bash
   dbt run --select +dim_customer_360