CREATE DATABASE fuzzy;
GO

USE fuzzY;
GO


-- Create fact_refund table
CREATE TABLE fact_refund (
    order_item_refund_id INT,
    refund_date DATE,
    order_item_id INT,
    order_id INT,
    refund_amount_usd DECIMAL(10,2)
);

-- Create fact_order table
CREATE TABLE fact_order (
    order_id INT,
    order_date DATE,
    website_session_id INT,
    user_id INT,
    primary_product_id INT,
    quantity INT,
    price_usd DECIMAL(10,2),
    cogs_usd DECIMAL(10,2)
);

-- Create fact_order_item table
CREATE TABLE fact_order_item (
    order_item_id INT,
    order_date DATE,
    order_id INT,
    product_id INT,
    is_primary_item INT,
    price_usd DECIMAL(10,2),
    cogs_usd DECIMAL(10,2)
);

-- Create dim_product table
CREATE TABLE dim_product (
    product_id INT,
    created_at DATETIME,
    product_name VARCHAR(255)
);

-- Create fact_pageview table
CREATE TABLE fact_pageview (
    website_pageview_id INT,
    pageview_date DATE,
    website_session_id INT,
    pageview_url VARCHAR(500)
);

-- Create fact_session table
CREATE TABLE fact_session (
    website_session_id INT,
    session_date DATE,
    user_id INT,
    is_repeat_session INT,
    utm_source VARCHAR(100),
    utm_campaign VARCHAR(100),
    utm_content VARCHAR(100),
    device_type VARCHAR(50),
    http_referer VARCHAR(500)
); 