CREATE OR REPLACE STORAGE INTEGRATION s3_to_snow_int
TYPE = EXTERNAL_STAGE
ENABLED = TRUE 
STORAGE_PROVIDER = S3
STORAGE_ALLOWED_LOCATIONS = ('s3://s3tosnowflakewh/csv/')
STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::649076434261:role/S3TOSNOWINTEGRATION'

DESC STORAGE INTEGRATION s3_to_snow_int;

CREATE STAGE s3_to_snow_stg
URL = 's3://s3tosnowflakewh/csv/'
STORAGE_INTEGRATION = s3_to_snow_int

list @s3_to_snow_stg

SELECT $1,$2 FROM @s3_to_snow_stg LIMIT 3;

CREATE OR REPLACE TABLE LOAN_CSV (
loan_id            STRING,
customer_id        NUMBER,
bank_name          STRING,
loan_type          STRING,
loan_amount        NUMBER(18,2),
interest_rate      NUMBER(5,2),
tenure_months      NUMBER,
loan_status        STRING,
city               STRING,
disbursement_date  DATE,
created_at         TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FILE FORMAT S3_SNOW_LOAN_CSV
TYPE = CSV
FIELD_DELIMITER = ','
RECORD_DELIMITER = '\n'
FIELD_OPTIONALLY_ENCLOSED_BY = '"'
SKIP_HEADER = 1
EMPTY_FIELD_AS_NULL = TRUE
NULL_IF = ('NULL', 'Null', 'null','');


COPY INTO ECOMMERCE_DB.PUBLIC.LOAN_CSV
FROM (
  SELECT
    $1,  -- loan_id
    $2,  -- customer_id
    $3,  -- bank_name
    $4,  -- loan_type
    $5,  -- loan_amount
    $6,  -- interest_rate
    $7,  -- tenure_months
    $8,  -- loan_status
    $9,  -- city
    $10, -- disbursement_date
    CURRENT_TIMESTAMP  -- created_at
  FROM @s3_to_snow_stg
)
FILE_FORMAT = S3_SNOW_LOAN_CSV;


select * FROM ECOMMERCE_DB.PUBLIC.LOAN_CSV;
