-- Staging Tables
CREATE TABLE stg_subscriber_events (
    subscriber_id VARCHAR(15),
    customer_id INT,
    event_date DATE,
    event_type VARCHAR(3),
    customer_type VARCHAR(3),
    oracle_product_code INT,
    contract_end_date DATE,
    dealer_id VARCHAR(10),
    sales_channel VARCHAR(10),
    rr_price DECIMAL(18,4),
    equipment_actual_charge DECIMAL(18,4),
    bto_selling_price DECIMAL(18,4)
)

CREATE TABLE stg_device_prices (
    device_oracle_code INT,
    device_name VARCHAR(50),
    device_average_price DECIMAL(18,4),
    reporting_period VARCHAR(10)
)

CREATE TABLE stg_vat_rates (
    vat_code INT,
    vat_rate DECIMAL(5,4),
    effective_date DATE,
    expiration_date DATE
)

CREATE TABLE stg_contract_terms (
    subscriber_id VARCHAR(15),
    customer_id INT,
    contract_term INT
)

-- Output Table
CREATE TABLE cac_master (
    subscriber_id VARCHAR(15),
    customer_id INT,
    event_date DATE,
    event_type VARCHAR(3),
    sales_channel VARCHAR(10),
    oracle_product_code INT,
    device_average_price DECIMAL(18,4),
    upfront_payment DECIMAL(18,4),
    contract_term INT,
    contract_end_date DATE,
    init_debt_value DECIMAL(18,4),
    monthly_cac DECIMAL(18,4),
    hrs_exception VARCHAR(50),
    sch_status VARCHAR(10),
    loaded_date DATE
)