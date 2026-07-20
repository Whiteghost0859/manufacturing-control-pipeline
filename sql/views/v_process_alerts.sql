CREATE OR REPLACE VIEW v_process_alerts AS
WITH staged_moving_metrics AS (
    -- Calculate historical moving average and moving standard deviation
    SELECT
        operator,
        item_no,
        height,
        ROW_NUMBER() OVER (
            PARTITION BY operator 
            ORDER BY item_no
        ) AS row_number,
        AVG(height) OVER (
            PARTITION BY operator 
            ORDER BY item_no 
            ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
        ) AS avg_height,
        STDDEV(height) OVER (
            PARTITION BY operator 
            ORDER BY item_no 
            ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
        ) AS stddev_height
    FROM manufacturing_parts
),

calculated_control_limits AS (
    -- Compute statistical upper and lower control limits (SPC)
    SELECT
        operator,
        item_no,
        row_number,
        height,
        avg_height,
        stddev_height,
        (avg_height + 3 * (stddev_height / SQRT(5))) AS ucl,
        (avg_height - 3 * (stddev_height / SQRT(5))) AS lcl
    FROM staged_moving_metrics
    WHERE row_number >= 5 -- Exclude rows without sufficient historical window data
)

-- Output metrics and flag operational range anomalies
SELECT
    operator,
    row_number,
    height,
    avg_height,
    stddev_height,
    ucl,
    lcl,
    CASE 
        WHEN height > ucl OR height < lcl THEN TRUE 
        ELSE FALSE 
    END AS alert
FROM calculated_control_limits
ORDER BY operator, item_no;