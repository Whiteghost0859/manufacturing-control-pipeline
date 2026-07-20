-- Create the base manufacturing table
CREATE TABLE IF NOT EXISTS manufacturing_parts (
    item_no INT,
    length NUMERIC(5, 2),
    width NUMERIC(5, 2),
    height NUMERIC(5, 2),
    operator VARCHAR(50),
    PRIMARY KEY (operator, item_no)
);

-- Optimize for Statistical Process Control (SPC) Window Functions
-- This composite index perfectly satisfies the PARTITION BY operator ORDER BY item_no clause,
-- preventing the database engine from having to perform an expensive on-disk sort operation.
CREATE INDEX IF NOT EXISTS idx_parts_operator_item 
ON manufacturing_parts (operator, item_no);

-- Seed the table with a few initial rows for local testing
INSERT INTO manufacturing_parts (item_no, length, width, height, operator)
VALUES 
    (1, 20.11, 15.22, 19.46, 'Op-1'),
    (2, 20.15, 15.20, 20.36, 'Op-1'),
    (3, 20.09, 15.25, 20.22, 'Op-1'),
    (4, 20.12, 15.21, 21.03, 'Op-1'),
    (5, 20.10, 15.23, 19.78, 'Op-1')
ON CONFLICT DO NOTHING;