CREATE TABLE shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT,
    customer_id BIGINT,
    shipping_mode VARCHAR(50),
    delivery_status VARCHAR(50),
    late_delivery_risk TINYINT,
    actual_shipping_days INT,
    scheduled_shipping_days INT,
    order_date DATETIME,
    shipping_date DATETIME,
    order_region VARCHAR(100),
    order_country VARCHAR(100),
    order_city VARCHAR(150),
    sales DECIMAL(12,2),
    order_quantity INT,
    product_name VARCHAR(255)
);

USE delivery_logistics_analyzer;

SHOW TABLES;

SELECT COUNT(*) AS total_records
FROM cleaned_supply_chain;



DESCRIBE cleaned_supply_chain;

SELECT *
FROM cleaned_supply_chain
LIMIT 5;

DROP TABLE cleaned_supply_chain;

USE delivery_logistics_analyzer;

SELECT COUNT(*) AS total_records
FROM supply_chain_raw;

DESCRIBE supply_chain_raw;

-- Let's calculate how many shipments were delivered late, on time, or in advance.
SELECT
    delivery_status,
    COUNT(*) AS total_shipments
FROM supply_chain_raw
GROUP BY delivery_status
ORDER BY total_shipments DESC;


-- Next SQL analysis: Late delivery percentage
SELECT
    COUNT(*) AS total_shipments,
    SUM(CASE
        WHEN delivery_status = 'Late delivery'
        THEN 1 ELSE 0
    END) AS late_shipments,
    ROUND(
        SUM(CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw;

-- Next step: Analyse delivery delays by shipping mode
-- Let's identify which shipping mode has the highest number of late deliveries.

SELECT
    shipping_mode,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY shipping_mode
ORDER BY late_delivery_percentage DESC;
/* Business insights
- First Class: Highest late-delivery rate at 95.32%.
- Second Class: Also has a high late-delivery rate at 76.63%.
- Same Day: 45.74% of shipments were marked late.
- Standard Class: Lowest late-delivery rate at 38.07%.
*/

SELECT
    shipping_mode,
    ROUND(AVG(days_for_shipping_real), 2)
        AS avg_actual_days,
    ROUND(AVG(days_for_shipment_scheduled), 2)
        AS avg_scheduled_days,
    ROUND(
        AVG(days_for_shipping_real - days_for_shipment_scheduled),
        2
    ) AS average_delay_days
FROM supply_chain_raw
WHERE delivery_status != 'Shipping canceled'
GROUP BY shipping_mode
ORDER BY average_delay_days DESC;

/* - Second Class: Average shipping duration exceeded the schedule by almost 2 days.
- First Class: Took 1 day longer than scheduled.
- Same Day: Average duration was 0.48 days.
- Standard Class: Almost matched its scheduled duration.
The most notable finding is that Second Class has the largest average delay.
*/


-- Let's identify which regions have the highest late-delivery rates.

SELECT
    order_region,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY order_region
ORDER BY late_delivery_percentage DESC;

/*
Key findings:
- Highest late-delivery rate: Central Africa — 57.96%.
- South Asia follows at 56.27%.
- Western Europe records 55.85%.
- Lowest rate: Canada — 48.80%, but it has only 959 shipments.
*/

-- Next step: Monthly delivery trend
-- Now let's investigate whether late deliveries change over time.
SELECT
    YEAR(order_date_dateorders) AS order_year,
    MONTH(order_date_dateorders) AS order_month,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY
    YEAR(order_date_dateorders),
    MONTH(order_date_dateorders)
ORDER BY order_year, order_month;

-- Next step: Yearly delivery performance
-- Let's compare the overall delivery performance year by year.
SELECT
    YEAR(order_date_dateorders) AS order_year,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY YEAR(order_date_dateorders)
ORDER BY order_year;

/*
2015 and 2016 had almost identical late-delivery rates.
2017 showed a slight improvement to 54.45%.
2018 recorded the highest rate at 56.29%, but has only 2,123 shipments.
Overall, delivery performance remained relatively stable, with no major improvement.
*/

-- Next step: Identify the most delayed product categories
-- Let's investigate whether particular product categories experience more late deliveries.

SELECT
    category_name,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY category_name
ORDER BY late_delivery_percentage DESC
LIMIT 10;

/*
Golf Bags & Carts: Highest late-delivery rate at 68.85%, but only 61 shipments.
Lacrosse: 60.06% late-delivery rate across 343 shipments.
Pet Supplies: 58.94% late-delivery rate across 492 shipments.
Accessories: 1,014 late shipments out of 1,780.
*/

-- Next step: Customer segment analysis
-- Let's understand whether delivery performance differs between customer segments.

SELECT
    customer_segment,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY customer_segment
ORDER BY late_delivery_percentage DESC;

/* 
- Home Office has the highest late-delivery rate at 55.07%.
- Consumer has the highest shipment volume and the highest number of late shipments.
- Corporate has the lowest late-delivery rate at 54.72%.
Important observation: The differences are very small. Delivery delays appear to affect all three customer segments similarly.
*/

-- Next step: Analyse order status
-- Let's understand how order status relates to delivery performance.
SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY order_status
ORDER BY late_delivery_percentage DESC;

/*
PENDING has the highest late-delivery rate at 57.90%.
PENDING_PAYMENT follows at 57.55%.
COMPLETE has the highest number of late shipments: 34,199.
CANCELED and SUSPECTED_FRAUD have zero late shipments in this dataset.
*/


-- Next step: Analyse shipping delays by market
-- Let's identify which markets have the highest late-delivery rates.

SELECT
    market,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY market
ORDER BY late_delivery_percentage DESC;
/*
- Europe has the highest late-delivery rate at 55.21%.
- Pacific Asia follows closely at 55.05%.
- LATAM has the lowest rate at 54.36%.
- The difference between the highest and lowest markets is only 0.85 percentage points.
Our finding: Delivery delays are relatively consistent across all five markets. This suggests a widespread operational challenge rather than a problem isolated to one market.
*/
-- Next step: Analyse delivery performance by department
-- Let's identify which departments have the highest late-delivery rates.
SELECT
    department_name,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY department_name
ORDER BY late_delivery_percentage DESC;


-- Next step: Analyse shipping performance by product quantity
-- Let's investigate whether the quantity of products in an order is associated with late deliveries.

SELECT
    order_item_quantity,
    COUNT(*) AS total_shipments,
    SUM(
        CASE
            WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0
        END
    ) AS late_shipments,
    ROUND(
        SUM(
            CASE
                WHEN delivery_status = 'Late delivery'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY order_item_quantity
ORDER BY order_item_quantity;

/* 
Quantity 3 has the highest late-delivery rate at 55.12%.
Quantity 2 has the lowest rate at 54.34%.
Quantity 1 accounts for the highest shipment volume.
The differences are very small, so order quantity does not show a strong relationship with late-delivery status in this analysis.
*/

-- Analyse average shipping days by delivery status
-- Let's compare how long shipments take depending on their delivery status.
SELECT
    delivery_status,
    COUNT(*) AS total_shipments,
    ROUND(AVG(days_for_shipping_real), 2)
        AS avg_actual_shipping_days,
    ROUND(AVG(days_for_shipment_scheduled), 2)
        AS avg_scheduled_shipping_days
FROM supply_chain_raw
GROUP BY delivery_status
ORDER BY avg_actual_shipping_days DESC;

/*
Key findings:
1. Late deliveries took an average of 1.62 days longer than scheduled.
2. On-time shipments matched their scheduled delivery duration.
3. Advance shipments arrived 1.5 days earlier than scheduled.
4. Canceled shipments also show an average shipping duration, so we should interpret that category carefully.
This is a useful finding for our project: delivery delays are reflected in the gap between actual and scheduled shipping days.
*/
-- Next step — SQL analysis
-- Let's check whether late delivery rates differ by customer country.
SELECT
    customer_country,
    COUNT(*) AS total_shipments,
    SUM(CASE
        WHEN delivery_status = 'Late delivery' THEN 1
        ELSE 0
    END) AS late_shipments,
    ROUND(
        SUM(CASE
            WHEN delivery_status = 'Late delivery' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY customer_country
HAVING COUNT(*) >= 100
ORDER BY late_delivery_percentage DESC;

/* Key findings:
1. USA has the highest late-delivery percentage at 54.87%.
2. Puerto Rico is very close at 54.76%.
3. The difference is only 0.11 percentage points, so delivery performance is almost identical across these two countries.
4. USA accounts for a larger shipment volume.
Next step — Analyze shipping mode and order region together
Let's identify whether certain shipping modes perform differently across regions.
*/
SELECT
    order_region,
    shipping_mode,
    COUNT(*) AS total_shipments,
    SUM(CASE
        WHEN delivery_status = 'Late delivery' THEN 1
        ELSE 0
    END) AS late_shipments,
    ROUND(
        SUM(CASE
            WHEN delivery_status = 'Late delivery' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY order_region, shipping_mode
HAVING COUNT(*) >= 100
ORDER BY late_delivery_percentage DESC;

/* This is one of the most valuable findings in our SQL analysis because it reveals how delivery performance varies when we combine shipping mode and order region.
Analysis: Shipping mode vs. order region
Key findings:
1. First Class has consistently high late-delivery rates.
   - East Africa: 98.93%
   - Southern Africa: 98.48%
   - West Africa: 97.84%
   - Southern Europe: 97.21%
2. Second Class also shows high delay rates.
   - Central Asia: 86.32%
   - South of USA: 81.18%
   - Central Africa: 81.14%
3. Standard Class performs comparatively better.
   - Canada: 28.82%
   - North Africa: 36.11%
   - Southern Europe: 36.59%
4. Same Day delivery varies across regions, with North Africa showing 55.96% and West Africa 35.43%.
Important observation: These are historical associations, not proof that shipping mode causes delays. Also, some region-mode combinations have relatively small shipment counts, so we should be cautious when comparing percentages.
*/
-- Next step — Identify the highest-volume delivery regions
-- Let's find which regions handle the most shipments. This will help us distinguish high delay percentages from regions that affect a large number of customers.

SELECT
    order_region,
    COUNT(*) AS total_shipments,
    SUM(CASE
        WHEN delivery_status = 'Late delivery' THEN 1
        ELSE 0
    END) AS late_shipments,
    ROUND(
        SUM(CASE
            WHEN delivery_status = 'Late delivery' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY order_region
ORDER BY total_shipments DESC
LIMIT 10;

/* Key findings:
1. Central America has the highest shipment volume, with 28,341 shipments and 15,518 late deliveries.
2. Western Europe comes second, with 27,109 shipments and the highest late-delivery percentage among these top 10 regions (55.85%).
3. South Asia has a 56.27% late-delivery rate, the highest among these 10 regions, despite having a lower shipment volume.
4. Southeast Asia also has a relatively high late-delivery rate of 55.53%.
Project insight: Central America and Western Europe deserve attention because of their high shipment volumes. South Asia and Southeast Asia are also worth monitoring because of their higher late-delivery percentages.
Next step — Analyze profitability by delivery status
Let's investigate whether late deliveries are associated with lower order profitability.
*/
SELECT
    delivery_status,
    COUNT(*) AS total_shipments,
    ROUND(AVG(sales), 2) AS avg_sales,
    ROUND(AVG(benefit_per_order), 2) AS avg_benefit_per_order,
    ROUND(AVG(order_profit_per_order), 2) AS avg_order_profit
FROM supply_chain_raw
GROUP BY delivery_status
ORDER BY avg_order_profit DESC;
/* Key findings:
1. On-time shipments have the highest average benefit per order (22.71).
2. Late deliveries have a lower average benefit (21.62).
3. Canceled shipments have the lowest average benefit (20.70).
4. Average sales are relatively similar across all four delivery statuses.
Project insight: Late deliveries are associated with approximately 4.8% lower average benefit per order compared with on-time shipments.

This is an association, not proof that delays directly cause lower profits.

Next step — Analyze monthly sales and profit trends
Now let's understand how business performance changes over time.
*/
SELECT
    YEAR(order_date_dateorders) AS order_year,
    MONTH(order_date_dateorders) AS order_month,
    COUNT(*) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(benefit_per_order), 2) AS total_benefit
FROM supply_chain_raw
GROUP BY
    YEAR(order_date_dateorders),
    MONTH(order_date_dateorders)
ORDER BY
    order_year,
    order_month;
    /* Analysis: Monthly sales and profitability trends
Key findings:
1. Highest monthly sales: September 2017, approximately 1,143,775.
2. Highest monthly benefit: August 2017, approximately 131,501.
3. Highest shipment volume: December 2015, with 5,371 records.
4. Lower activity toward the end of 2017: Shipment counts dropped considerably from October 2017.
5. January 2018 is a partial final period: It contains only 2,123 records, so we shouldn't compare it directly with full months from earlier years.
Project insight: Sales and shipment volume do not always move together. For example, October 2017 has relatively high sales despite having fewer shipment records. This is worth investigating further.
*/


-- Next step — Compare yearly business performance
-- Let's summarize the monthly data into yearly figures.
SELECT
    YEAR(order_date_dateorders) AS order_year,
    COUNT(*) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(benefit_per_order), 2) AS total_benefit,
    ROUND(AVG(benefit_per_order), 2) AS avg_benefit_per_order
FROM supply_chain_raw
GROUP BY YEAR(order_date_dateorders)
ORDER BY order_year;

/*Key findings:
1. 2015 recorded the highest total sales, approximately 12.34 million.
2. Sales remained relatively stable between 2015 and 2016.
3. 2017 had fewer records and lower total sales, but its average benefit per order increased to 24.51.
4. 2018 should not be compared directly because it covers only one month.
Project insight: 2017 achieved a higher average benefit per record despite lower total sales. This suggests improved average order profitability, although it does not establish the reason.
*/

-- Next step — Find the most profitable product categories
SELECT
    category_name,
    COUNT(*) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(benefit_per_order), 2) AS total_benefit,
    ROUND(AVG(benefit_per_order), 2) AS avg_benefit
FROM supply_chain_raw
GROUP BY category_name
ORDER BY total_benefit DESC
LIMIT 10;

/* Key findings:
1. Fishing is the leading category, with approximately 756,221 in total benefit and 6.93 million in sales.
2. Cleats ranks second, generating approximately 494,637 in total benefit.
3. Camping & Hiking ranks third, with approximately 427,456 in total benefit.
4. Computers has the highest average benefit per record (157.59), but only 442 records. Its high average should be interpreted carefully because its volume is much smaller.
5. Fishing combines high sales volume with the highest total benefit, making it particularly important to the business.
Project insight: Total benefit and average benefit tell different stories. Fishing leads in total contribution, while Computers leads in average benefit per record.
*/

-- Identify the categories with the highest late-delivery rates
-- We already analyzed the top categories by profitability. Now let's compare their delivery performance.
SELECT
    category_name,
    COUNT(*) AS total_shipments,
    SUM(CASE
        WHEN delivery_status = 'Late delivery' THEN 1
        ELSE 0
    END) AS late_shipments,
    ROUND(
        SUM(CASE
            WHEN delivery_status = 'Late delivery' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY category_name
HAVING COUNT(*) >= 100
ORDER BY late_delivery_percentage DESC
LIMIT 10;
/* Key findings:
1. Lacrosse has the highest late-delivery rate at 60.06%.
2. Pet Supplies follows at 58.94%.
3. Cameras records a 58.11% late-delivery rate.
4. Accessories has 1,780 shipments, with 1,014 late deliveries. This makes it especially worth investigating because its shipment volume is higher than most categories in this list.
5. Strength Training has a 57.66% rate, but only 111 shipments, so its percentage should be interpreted cautiously.
Project insight: Lacrosse and Pet Supplies have the highest delay percentages, while Accessories has a larger shipment volume. We should consider both delay rate and shipment count when prioritizing categories.
*/
/*
Analyze late deliveries by order month
We have already studied monthly shipment volume and delivery trends. Now let's identify whether particular months consistently experience higher late-delivery rates.
*/
SELECT
    MONTH(order_date_dateorders) AS order_month,
    COUNT(*) AS total_shipments,
    SUM(CASE
        WHEN delivery_status = 'Late delivery' THEN 1
        ELSE 0
    END) AS late_shipments,
    ROUND(
        SUM(CASE
            WHEN delivery_status = 'Late delivery' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY MONTH(order_date_dateorders)
ORDER BY late_delivery_percentage DESC;
/* 1. August has the highest late-delivery rate at 55.79%.
2. July has the lowest rate at 54.06%.
3. December and September also show relatively higher late-delivery rates.
4. The difference between the highest and lowest months is only 1.73 percentage points.
Project insight: Late-delivery rates are relatively stable throughout the year. August may deserve additional monitoring, but the difference is not large enough to establish a strong seasonal pattern.

Next step — Analyze late deliveries by day of the week
Let's see whether the day an order is placed has any relationship with delivery delays.
*/
SELECT
    DAYNAME(order_date_dateorders) AS order_day,
    COUNT(*) AS total_shipments,
    SUM(CASE
        WHEN delivery_status = 'Late delivery' THEN 1
        ELSE 0
    END) AS late_shipments,
    ROUND(
        SUM(CASE
            WHEN delivery_status = 'Late delivery' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM supply_chain_raw
GROUP BY DAYOFWEEK(order_date_dateorders), DAYNAME(order_date_dateorders)
ORDER BY DAYOFWEEK(order_date_dateorders);

/* 1. Friday has the highest late-delivery rate at 55.17%.
2. Tuesday has the lowest rate at 54.30%.
3. Sunday, Monday and Thursday also have rates around 55%.
4. The difference between Friday and Tuesday is only 0.87 percentage points.
Project insight: The day an order is placed has only a small association with late-delivery rates in this dataset. We shouldn't treat weekdays as a strong delay indicator without further testing.

Next step — Check data quality before machine learning
Before building our prediction model, we need to inspect whether the dataset contains duplicate order-item records or unusual values.
*/
SELECT
    COUNT(*) AS total_records,
    SUM(CASE
        WHEN days_for_shipping_real < 0 THEN 1
        ELSE 0
    END) AS negative_actual_days,
    SUM(CASE
        WHEN days_for_shipment_scheduled < 0 THEN 1
        ELSE 0
    END) AS negative_scheduled_days,
    SUM(CASE
        WHEN days_for_shipping_real IS NULL THEN 1
        ELSE 0
    END) AS missing_actual_days,
    SUM(CASE
        WHEN days_for_shipment_scheduled IS NULL THEN 1
        ELSE 0
    END) AS missing_scheduled_days
FROM supply_chain_raw;

/*
Next step — Check duplicate order-item records
Since our dataset contains shipment line items, let's check whether order_item_id has duplicate values.
*/
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_item_id) AS unique_order_items,
    COUNT(*) - COUNT(DISTINCT order_item_id) AS duplicate_order_items
FROM supply_chain_raw;

SELECT
    late_delivery_risk,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM supply_chain_raw), 2
    ) AS percentage
FROM supply_chain_raw
GROUP BY late_delivery_risk
ORDER BY late_delivery_risk;

SELECT
    delivery_status,
    late_delivery_risk,
    COUNT(*) AS total_records
FROM supply_chain_raw
GROUP BY
    delivery_status,
    late_delivery_risk
ORDER BY
    delivery_status,
    late_delivery_risk;
    SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN shipping_mode IS NULL OR TRIM(shipping_mode) = '' THEN 1 ELSE 0 END) AS missing_shipping_mode,
    SUM(CASE WHEN days_for_shipment_scheduled IS NULL THEN 1 ELSE 0 END) AS missing_scheduled_days,
    SUM(CASE WHEN category_name IS NULL OR TRIM(category_name) = '' THEN 1 ELSE 0 END) AS missing_category,
    SUM(CASE WHEN customer_segment IS NULL OR TRIM(customer_segment) = '' THEN 1 ELSE 0 END) AS missing_customer_segment,
    SUM(CASE WHEN order_region IS NULL OR TRIM(order_region) = '' THEN 1 ELSE 0 END) AS missing_order_region,
    SUM(CASE WHEN order_date_dateorders IS NULL THEN 1 ELSE 0 END) AS missing_order_date
FROM supply_chain_raw;


SELECT
    days_for_shipment_scheduled,
    late_delivery_risk,
    COUNT(*) AS total_records
FROM supply_chain_raw
GROUP BY
    days_for_shipment_scheduled,
    late_delivery_risk
ORDER BY
    days_for_shipment_scheduled,
    late_delivery_risk;
    
    /* Key findings:
1. Scheduled delivery of 1 day has a particularly high late-risk rate: approximately 95.32%.
2. Scheduled delivery of 2 days has a 76.63% late-risk rate.
3. Scheduled delivery of 4 days has a lower late-risk rate of approximately 38.07%.
4. Scheduled delivery of 0 days has a 45.74% late-risk rate.
*/
SELECT
    shipping_mode,
    days_for_shipment_scheduled,
    COUNT(*) AS total_shipments
FROM supply_chain_raw
GROUP BY
    shipping_mode,
    days_for_shipment_scheduled
ORDER BY
    shipping_mode,
    days_for_shipment_scheduled;
    
    /* Key finding: Each shipping mode has exactly one corresponding scheduled shipping duration.

This means:
- First Class always has 1 scheduled day.
- Same Day always has 0 scheduled days.
- Second Class always has 2 scheduled days.
- Standard Class always has 4 scheduled days.
Therefore, shipping_mode and days_for_shipment_scheduled contain essentially the same information. Including both in our model is unnecessary.

For our first model, we'll keep shipping_mode and exclude days_for_shipment_scheduled.
Next step — Check whether order dates contain unusual values
*/
SELECT
    MIN(order_date_dateorders) AS first_order_date,
    MAX(order_date_dateorders) AS last_order_date,
    COUNT(DISTINCT DATE(order_date_dateorders)) AS unique_order_dates
FROM supply_chain_raw;

SELECT
    YEAR(order_date_dateorders) AS order_year,
    COUNT(*) AS total_records,
    MIN(order_date_dateorders) AS first_order,
    MAX(order_date_dateorders) AS last_order
FROM supply_chain_raw
GROUP BY YEAR(order_date_dateorders)
ORDER BY order_year;

SELECT
    delivery_status,
    COUNT(*) AS total_records
FROM supply_chain_raw
GROUP BY delivery_status
ORDER BY total_records DESC;
SELECT
    late_delivery_risk,
    COUNT(*) AS total_shipments,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM supply_chain_raw
WHERE delivery_status != 'Shipping canceled'
GROUP BY late_delivery_risk
ORDER BY late_delivery_risk;

Use delivery_logistics_analyzer;
CREATE TABLE shipments_modeling AS
SELECT *
FROM supply_chain_raw
WHERE delivery_status != 'Shipping canceled';


SELECT COUNT(*) AS total_shipments
FROM shipments_modeling;

DESCRIBE shipments_modeling;


CREATE TABLE ml_features AS
SELECT
    shipping_mode,
    category_name,
    department_name,
    customer_segment,
    order_region,
    market,
    order_item_quantity,
    order_item_product_price,
    order_item_discount_rate,

    YEAR(order_date_dateorders) AS order_year,
    MONTH(order_date_dateorders) AS order_month,
    DAYOFWEEK(order_date_dateorders) AS order_day_of_week,

    late_delivery_risk AS target

FROM shipments_modeling;