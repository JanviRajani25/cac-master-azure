-- Procedure 1: Truncate staging tables before each run
CREATE PROCEDURE sp_truncate_staging
AS
BEGIN
    TRUNCATE TABLE stg_subscriber_events;
    TRUNCATE TABLE stg_device_prices;
    TRUNCATE TABLE stg_vat_rates;
    TRUNCATE TABLE stg_contract_terms;
END

-- Procedure 2: CAC Master transformation
CREATE PROCEDURE sp_cac_master
AS
BEGIN

TRUNCATE TABLE cac_master;

INSERT INTO cac_master
SELECT
    s.subscriber_id,
    s.customer_id,
    s.event_date,
    s.event_type,
    s.sales_channel,
    s.oracle_product_code,
    d.device_average_price,
    CASE
        WHEN s.sales_channel = 'CON' AND s.equipment_actual_charge IS NOT NULL
            THEN s.equipment_actual_charge
        WHEN s.sales_channel IN ('MS', 'SFDC') AND s.bto_selling_price IS NOT NULL
            THEN s.bto_selling_price
        ELSE s.rr_price / (1 + v.vat_rate)
    END AS upfront_payment,
    c.contract_term,
    s.contract_end_date,
    CASE
        WHEN d.device_average_price IS NULL THEN 0
        WHEN (CASE
                WHEN s.sales_channel = 'CON' AND s.equipment_actual_charge IS NOT NULL
                    THEN s.equipment_actual_charge
                WHEN s.sales_channel IN ('MS', 'SFDC') AND s.bto_selling_price IS NOT NULL
                    THEN s.bto_selling_price
                ELSE s.rr_price / (1 + v.vat_rate)
              END) < 0 THEN 0
        ELSE d.device_average_price - (CASE
                WHEN s.sales_channel = 'CON' AND s.equipment_actual_charge IS NOT NULL
                    THEN s.equipment_actual_charge
                WHEN s.sales_channel IN ('MS', 'SFDC') AND s.bto_selling_price IS NOT NULL
                    THEN s.bto_selling_price
                ELSE s.rr_price / (1 + v.vat_rate)
              END)
    END AS init_debt_value,
    CASE
        WHEN c.contract_term IS NULL OR c.contract_term = 0 THEN NULL
        WHEN d.device_average_price IS NULL THEN NULL
        ELSE (d.device_average_price - (CASE
                WHEN s.sales_channel ='CON' AND s.equipment_actual_charge IS NOT NULL
                    THEN s.equipment_actual_charge
                WHEN s.sales_channel IN ('MS', 'SFDC') AND s.bto_selling_price IS NOT NULL
                    THEN s.bto_selling_price
                ELSE s.rr_price / (1 + v.vat_rate)
              END)) / c.contract_term
    END AS monthly_cac,
    CASE
        WHEN s.oracle_product_code IS NULL THEN 'Invalid Handset'
        WHEN d.device_average_price IS NULL THEN 'Device Cost'
        WHEN (CASE
                WHEN s.sales_channel = 'CON' AND s.equipment_actual_charge IS NOT NULL
                    THEN s.equipment_actual_charge
                WHEN s.sales_channel IN ('MS', 'SFDC') AND s.bto_selling_price IS NOT NULL
                    THEN s.bto_selling_price
                ELSE s.rr_price / (1 + v.vat_rate)
              END) IS NULL OR
             (CASE
                WHEN s.sales_channel = 'CON' AND s.equipment_actual_charge IS NOT NULL
                    THEN s.equipment_actual_charge
                WHEN s.sales_channel IN ('MS', 'SFDC') AND s.bto_selling_price IS NOT NULL
                    THEN s.bto_selling_price
                ELSE s.rr_price / (1 + v.vat_rate)
              END) < 0 THEN 'Upfront Payment'
        WHEN c.contract_term NOT IN (12, 18, 24) THEN 'Contract Term'
        ELSE NULL
    END AS hrs_exception,
    CASE
        WHEN s.oracle_product_code IS NULL THEN 'Closed'
        WHEN d.device_average_price IS NULL THEN 'Closed'
        WHEN c.contract_term NOT IN (12, 18, 24) THEN 'Closed'
        ELSE 'Open'
    END AS sch_status,
    CAST(GETDATE() AS DATE) AS loaded_date

FROM stg_subscriber_events s
LEFT JOIN stg_device_prices d ON s.oracle_product_code = d.device_oracle_code
LEFT JOIN stg_vat_rates v ON v.vat_code = 1
LEFT JOIN stg_contract_terms c 
    ON RIGHT(s.subscriber_id, 9) = RIGHT(c.subscriber_id, 9)
    AND s.customer_id = c.customer_id
WHERE s.event_type IN ('FTC', 'UPG')
AND s.customer_type != 'PPD'

END