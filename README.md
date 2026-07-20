# Automated Manufacturing Quality Control & Statistical Process Control (SPC) Pipeline

This project demonstrates a production-ready workflow for detecting manufacturing process drift and preventing defective parts from escaping the assembly line.

## The Business Problem

Modern manufacturing operations must monitor precision part dimensions continuously. This repository shows how to convert raw part measurements into an alerting pipeline that identifies when an operator's part height drifts outside statistically derived control limits.

## Data Pipeline Architecture

1. `sql/migrations/init_schema.sql` creates the raw `manufacturing_parts` table and seeds a small example dataset for local validation.
2. The migration also defines a composite database index, `idx_parts_operator_item`, on `(operator, item_no)` to accelerate sequential window processing.
3. `sql/views/v_process_alerts.sql` implements the production-grade SPC view: it computes moving averages and sample standard deviations over the last five items for each operator, then calculates upper and lower control limits and flags any outliers as alerts.

## Key Technical Highlights

- Window functions are intentionally used instead of `GROUP BY` because SPC requires row-level historical context. `GROUP BY` would aggregate across records and lose the ability to compare each new part against its immediate past.
- The view uses `PARTITION BY operator ORDER BY item_no` so each operator's measurements are processed independently and in their natural production order.
- A composite index, `idx_parts_operator_item`, supports `PARTITION BY operator ORDER BY item_no` by keeping the data physically ordered for the query planner, reducing expensive sort operations and ensuring the database can efficiently evaluate rolling windows.
- The notebook `notebooks/high_impact_visualization.ipynb` reproduces the SQL view logic in pandas and generates a business-facing control chart image.

## Visual Insights

The exported chart shows one operator's part height measurements over time, with control boundaries and alert breaches highlighted.

![Process control chart](process_control_chart.png)

## Reproducible Environment

Dependencies are pinned for consistency:

- `pandas==3.0.3`
- `matplotlib==3.11.0`
- `seaborn==0.13.2`
- `numpy==2.5.1`

Install them with:

```bash
python -m pip install -r requirements.txt
```

Then open `notebooks/high_impact_visualization.ipynb` to regenerate the control chart and review the SPC workflow.
