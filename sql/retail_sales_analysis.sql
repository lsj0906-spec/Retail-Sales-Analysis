-- ============================================
-- Retail Sales Analysis
-- Database: retail_analysis
-- Table: retail_sales_analysis
-- ============================================
CREATE DATABASE retail_analysis;

USE retail_analysis;

CREATE TABLE superstore (
    `Row ID` INT,
    `Order ID` VARCHAR(30),
    `Order Date` DATE,
    `Ship Date` DATE,
    `Ship Mode` VARCHAR(30),
    `Customer ID` VARCHAR(30),
    `Customer Name` VARCHAR(100),
    `Segment` VARCHAR(30),
    `Country` VARCHAR(50),
    `City` VARCHAR(100),
    `State` VARCHAR(100),
    `Postal Code` INT,
    `Region` VARCHAR(30),
    `Product ID` VARCHAR(50),
    `Category` VARCHAR(50),
    `Sub-Category` VARCHAR(50),
    `Product Name` VARCHAR(255),
    `Sales` DECIMAL(12,2),
    `Quantity` INT,
    `Discount` DECIMAL(5,2),
    `Profit` DECIMAL(12,2),
    `Year` INT,
    `Month` INT,
    `Year-Month` VARCHAR(7)
);
SELECT COUNT(*)
FROM superstore;
USE retail_analysis;
SHOW TABLES;

-- 1. Data Quality Analysis
WITH digits AS (
    SELECT 0 AS n UNION ALL
    SELECT 1 UNION ALL
    SELECT 2 UNION ALL
    SELECT 3 UNION ALL
    SELECT 4 UNION ALL
    SELECT 5 UNION ALL
    SELECT 6 UNION ALL
    SELECT 7 UNION ALL
    SELECT 8 UNION ALL
    SELECT 9
),

numbers AS (
    SELECT
        1 + a.n + b.n * 10 + c.n * 100 + d.n * 1000 AS id
    FROM digits a
    CROSS JOIN digits b
    CROSS JOIN digits c
    CROSS JOIN digits d
)

SELECT
    numbers.id AS Missing_Row_ID
FROM numbers
LEFT JOIN retail_analysis.retail_sales_analysis AS s
    ON numbers.id = s.`Row ID`
WHERE numbers.id <= 9994
  AND s.`Row ID` IS NULL
ORDER BY numbers.id;

WITH digits AS (
    SELECT 0 AS n UNION ALL
    SELECT 1 UNION ALL
    SELECT 2 UNION ALL
    SELECT 3 UNION ALL
    SELECT 4 UNION ALL
    SELECT 5 UNION ALL
    SELECT 6 UNION ALL
    SELECT 7 UNION ALL
    SELECT 8 UNION ALL
    SELECT 9
),

numbers AS (
    SELECT
        1 + a.n + b.n * 10 + c.n * 100 + d.n * 1000 AS id
    FROM digits a
    CROSS JOIN digits b
    CROSS JOIN digits c
    CROSS JOIN digits d
)

SELECT
    COUNT(*) AS Missing_Records
FROM numbers
LEFT JOIN retail_analysis.retail_sales_analysis AS s
    ON numbers.id = s.`Row ID`
WHERE numbers.id <= 9994
  AND s.`Row ID` IS NULL;

WITH digits AS (
    SELECT 0 AS n UNION ALL
    SELECT 1 UNION ALL
    SELECT 2 UNION ALL
    SELECT 3 UNION ALL
    SELECT 4 UNION ALL
    SELECT 5 UNION ALL
    SELECT 6 UNION ALL
    SELECT 7 UNION ALL
    SELECT 8 UNION ALL
    SELECT 9
),

numbers AS (
    SELECT
        1 + a.n + b.n * 10 + c.n * 100 + d.n * 1000 AS id
    FROM digits a
    CROSS JOIN digits b
    CROSS JOIN digits c
    CROSS JOIN digits d
)

SELECT
    FLOOR(numbers.id / 1000) * 1000 AS ID_Range,
    COUNT(*) AS Missing_Count
FROM numbers
LEFT JOIN retail_analysis.retail_sales_analysis AS s
    ON numbers.id = s.`Row ID`
WHERE numbers.id <= 9994
  AND s.`Row ID` IS NULL
GROUP BY ID_Range
ORDER BY ID_Range;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT `Row ID`) AS Unique_Row_IDs,
    COUNT(*) - COUNT(DISTINCT `Row ID`) AS Duplicate_Row_IDs
FROM retail_analysis.retail_sales_analysis;

SELECT
    SUM(CASE WHEN `Row ID` IS NULL THEN 1 ELSE 0 END) AS Missing_Row_ID,
    SUM(CASE WHEN `Order ID` IS NULL THEN 1 ELSE 0 END) AS Missing_Order_ID,
    SUM(CASE WHEN `Order Date` IS NULL THEN 1 ELSE 0 END) AS Missing_Order_Date,
    SUM(CASE WHEN `Customer ID` IS NULL THEN 1 ELSE 0 END) AS Missing_Customer_ID,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS Missing_Sales,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS Missing_Profit
FROM retail_analysis.retail_sales_analysis;

SELECT
    `Order ID`,
    `Product ID`,
    COUNT(*) AS Duplicate_Count
FROM retail_analysis.retail_sales_analysis
GROUP BY
    `Order ID`,
    `Product ID`
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

SELECT *
FROM retail_analysis.retail_sales_analysis
WHERE (`Order ID`, `Product ID`) IN (
    ('CA-2016-129714', 'OFF-PA-10001970'),
    ('US-2016-123750', 'TEC-AC-10004659'),
    ('CA-2016-137043', 'FUR-FU-10003664'),
    ('CA-2017-152912', 'OFF-ST-10003208'),
    ('US-2014-150119', 'FUR-CH-10002965'),
    ('CA-2015-103135', 'OFF-BI-10000069'),
    ('CA-2017-118017', 'TEC-AC-10002006'),
    ('CA-2016-140571', 'OFF-PA-10001954')
)
ORDER BY `Order ID`, `Product ID`, `Row ID`;

SELECT
    `Order ID`,
    `Order Date`,
    `Ship Date`,
    `Ship Mode`,
    `Customer ID`,
    `Product ID`,
    Sales,
    Quantity,
    Discount,
    Profit,
    COUNT(*) AS Duplicate_Count
FROM retail_analysis.retail_sales_analysis
GROUP BY
    `Order ID`,
    `Order Date`,
    `Ship Date`,
    `Ship Mode`,
    `Customer ID`,
    `Product ID`,
    Sales,
    Quantity,
    Discount,
    Profit
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

SELECT
    SUM(CASE WHEN Sales < 0 THEN 1 ELSE 0 END)
        AS Negative_Sales,

    SUM(CASE WHEN Quantity <= 0 THEN 1 ELSE 0 END)
        AS Invalid_Quantity,

    SUM(CASE WHEN Discount < 0 OR Discount > 1 THEN 1 ELSE 0 END)
        AS Invalid_Discount,

    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END)
        AS Missing_Profit

FROM retail_analysis.retail_sales_analysis;

SELECT
    MIN(`Order Date`) AS First_Order_Date,
    MAX(`Order Date`) AS Last_Order_Date,
    MIN(`Ship Date`) AS First_Ship_Date,
    MAX(`Ship Date`) AS Last_Ship_Date,

    SUM(
        CASE
            WHEN `Ship Date` < `Order Date`
            THEN 1 ELSE 0
        END
    ) AS Invalid_Date_Records

FROM retail_analysis.retail_sales_analysis;
/*
Data Quality Analysis - Business Insights:

1. The dataset contains 9,994 records,
   with no missing or duplicate Row IDs.

2. No NULL values were found in the
   key fields checked, including Order ID,
   Order Date, Customer ID, Sales, and Profit.

3. No invalid shipping dates were identified.
   All Ship Dates are on or after Order Dates.

4. No invalid numeric values were found.
   Sales values are non-negative, quantities
   are positive, and discounts range from
   0% to 100%.

5. One exact duplicate transaction group
   was identified, involving two records
   in the original dataset. The records
   were retained pending data cleaning decisions.

6. The dataset covers orders from
   January 3, 2014 to December 30, 2017.

Business Recommendations:

- Maintain data validation procedures
  to ensure data accuracy and consistency.
- Monitor duplicate transactions during
  future data imports.
- Preserve original records and document
  data quality issues before making changes.
- Perform regular checks on missing values,
  numeric fields, and date consistency.
*/
-- 2. Overall Business Performance
USE retail_analysis;

SELECT
    COUNT(*) AS Total_Records,

    COUNT(DISTINCT `Order ID`) AS Total_Orders,

    SUM(Sales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    SUM(Quantity) AS Total_Quantity,

    ROUND(
        SUM(Sales) / COUNT(DISTINCT `Order ID`),
        2
    ) AS Average_Order_Value,

    ROUND(
        SUM(Profit) / SUM(Sales) * 100,
        2
    ) AS Profit_Margin

FROM retail_sales_analysis;
/*
Overall Business Performance - Business Insights:

1. The dataset contains 9,994 records
   and 5,009 unique orders, providing
   a comprehensive overview of business
   performance from 2014 to 2017.

2. Total sales reached $2,297,200.86,
   demonstrating substantial revenue
   over the four-year period.

3. Total profit reached $286,397.02,
   with an overall profit margin
   of 12.47%, indicating positive
   business profitability.

4. The business sold 37,873 units
   across all product categories.

5. The average order value was $458.61,
   indicating the average sales revenue
   generated per order.

6. Although the business maintains
   positive overall profitability,
   opportunities remain to improve
   profit margins through better
   pricing and cost management.

Business Recommendations:

- Maintain sustainable revenue growth
  while protecting overall profitability.
- Review discount strategies to reduce
  unnecessary profit erosion.
- Identify opportunities to increase
  average order value through
  cross-selling and product bundling.
- Strengthen cost control and pricing
  strategies to improve profit margins.
- Monitor key performance indicators
  regularly to support data-driven
  business decisions.
*/

-- 3. Regional Sales Analysis

SELECT
    Region,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin,
    ROUND(AVG(Discount) * 100, 2) AS Average_Discount
FROM retail_analysis.retail_sales_analysis
GROUP BY Region
ORDER BY Total_Sales DESC;

   /*
Regional Business Insights:

1. West is the strongest-performing region, generating
   $725,457.82 in sales and $108,418.45 in profit.
   It also has the highest profit margin at 14.94%.

2. East ranks second in both sales and profit,
   with $678,781.24 in sales and a 13.48% profit margin.

3. Central has the weakest profitability.
   Despite generating $501,239.89 in sales,
   its profit margin is only 7.92%.

4. Central also has the highest average discount
   at 24.04%, suggesting that discount management
   deserves further investigation.

5. South generates the lowest sales volume,
   but its profit margin of 11.93% is higher than Central's.

Business Recommendations:

- Maintain the strong sales and profitability
  performance in the West.
- Investigate Central's discounting practices
  and product-level profitability.
- Explore opportunities to improve sales in the South
  while maintaining reasonable profit margins.
*/

-- 4. Category Performance Analysis

SELECT
    Category,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY Category
ORDER BY Total_Sales DESC;

/*
Category Business Insights:

1. Technology generates the highest sales
   at $836,154.03 and the highest profit
   at $145,454.95.

2. Office Supplies has the highest order count
   with 3,742 orders and maintains a strong
   profit margin of 17.04%.

3. Furniture generates $741,999.80 in sales,
   but its profit is only $18,451.27.
   Its profit margin of 2.49% is significantly
   lower than the other two categories.

4. Furniture is a major area for profitability
   improvement despite its substantial sales volume.

Business Recommendations:

- Maintain the strong profitability of Technology.
- Explore opportunities to grow Office Supplies sales.
- Investigate Furniture pricing, discounting,
  and product-level costs to improve margins.
*/

-- 5. Sub-Category Profitability Analysis

SELECT
    `Sub-Category`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY `Sub-Category`
ORDER BY Total_Profit DESC;

/*
Sub-Category Business Insights:

1. Copiers generated the highest total profit
   of $55,617.82, with a profit margin of 37.20%.

2. Labels achieved the highest profit margin
   at 44.42%, followed by Paper at 43.39%.

3. Tables recorded the largest total loss
   of $17,725.48, with a negative profit margin
   of 8.56%.

4. Bookcases and Supplies also generated
   negative profits of $3,472.56 and $1,189.10,
   respectively.

5. Machines generated $189,238.63 in sales
   but only $3,384.76 in profit,
   resulting in a low margin of 1.79%.

Business Recommendations:

- Investigate pricing and discount strategies
  for Tables and Bookcases.
- Review the cost structure and pricing
  of Machines.
- Explore growth opportunities in high-margin
  categories such as Copiers, Paper, and Labels.
- Maintain profitability in Phones and Accessories.
*/

-- 6. Discount Impact Analysis
SELECT
    ROUND(Discount * 100, 2) AS Discount_Percentage,
    COUNT(*) AS Total_Records,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY Discount
ORDER BY Discount;
/*
Discount Impact Analysis - Business Insights:

1. Orders without discounts generate
   the highest total profit of $320,987.60,
   with a profit margin of 29.51%.

2. Profitability declines as discount levels
   increase. The profit margin decreases
   from 29.51% at 0% discount to 16.61%
   at 10% and 11.82% at 20%.

3. All discount levels from 30% to 80%
   record negative profits, indicating
   significant profitability challenges
   at higher discount levels.

4. The 80% discount level has the worst
   profitability, generating a loss
   of $30,539.04 with a negative
   profit margin of 180.03%.

5. The 20% discount level generates
   substantial sales of $764,594.37
   and profit of $90,337.31.
   It represents an important discount tier
   for the business.

6. The 70% discount level generates
   $40,620.28 in sales but records
   a loss of $40,075.36.

Business Recommendations:

- Strengthen discount controls,
  particularly for discount levels
  of 30% or higher.
- Evaluate the profitability of
  promotional campaigns before
  implementing large discounts.
- Review product costs, pricing,
  and customer purchasing patterns
  to understand high-discount losses.
- Monitor the 20% discount tier carefully
  because of its substantial sales volume.
- Prioritize profitable revenue growth
  rather than sales volume alone.
*/
-- 7. Category-Level Discount Analysis
SELECT
    Category,
    ROUND(Discount * 100, 2) AS Discount_Percentage,
    COUNT(*) AS Total_Records,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY
    Category,
    Discount
ORDER BY
    Category,
    Discount;
/*
Category-Level Discount Analysis - Business Insights:

1. Furniture achieves a profit margin of 22.71%
   without discounts. However, its profitability
   declines significantly as discounts increase.
   At a 30% discount, its margin becomes negative
   at -10.75%.

2. Office Supplies generates a strong
   profit margin of 29.52% without discounts.
   However, discounts of 70% and 80%
   result in negative margins of -73.59%
   and -180.03%, respectively.

3. Technology maintains a profit margin
   of 33.96% without discounts and 14.62%
   at a 20% discount.
   However, it becomes unprofitable
   at discount levels of 40% or higher.

4. High discount levels are associated
   with negative profitability across
   all three product categories.

5. Furniture shows particularly strong
   sensitivity to discounting.
   Its profit margin declines from 22.71%
   with no discount to -10.75%
   at a 30% discount.

Business Recommendations:

- Review discount policies across all
  three product categories.
- Set stricter discount controls for
  Furniture products, especially at
  discount levels of 30% or higher.
- Reevaluate high-discount promotions
  for Office Supplies and Technology.
- Use product-level profitability analysis
  before approving large discounts.
- Focus on maintaining sales growth
  while protecting profit margins.
*/
-- 8. Customer Segmentation Analysis
SELECT
    Segment,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    COUNT(*) AS Total_Records,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin,
    ROUND(AVG(Discount) * 100, 2) AS Average_Discount,
    ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2) AS Average_Order_Value
FROM retail_analysis.retail_sales_analysis
GROUP BY Segment
ORDER BY Total_Sales DESC;
/*
Customer Segment Overview - Business Insights:

1. Consumer is the largest customer segment,
   generating $1,161,401.34 in sales
   and $134,119.21 in profit.

2. Home Office achieves the highest
   profit margin at 14.03%,
   outperforming Corporate and Consumer.

3. Home Office also has the highest
   average order value at $472.67,
   followed by Corporate at $466.41
   and Consumer at $449.11.

4. Corporate demonstrates balanced performance,
   generating $706,146.37 in sales
   with a profit margin of 13.03%.

5. Consumer has the highest order volume
   with 2,586 orders, but its profit margin
   is the lowest at 11.55%.

Business Recommendations:

- Maintain strong customer relationships
  with the Consumer segment to protect
  its substantial revenue contribution.
- Explore opportunities to attract more
  Home Office customers due to their
  higher average order value and profitability.
- Develop targeted marketing strategies
  for Corporate customers.
- Review pricing, discounting, and product mix
  in the Consumer segment to improve margins.
*/
-- 9. Shipping Mode Analysis
SELECT
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin,
    ROUND(AVG(DATEDIFF(`Ship Date`, `Order Date`)), 2)
        AS Average_Shipping_Days
FROM retail_analysis.retail_sales_analysis
GROUP BY `Ship Mode`
ORDER BY Total_Sales DESC;
/*
Shipping Mode Analysis - Business Insights:

1. Standard Class dominates sales volume,
   generating $1,358,215.74 in sales
   and $164,088.79 in profit.

2. First Class achieves the highest
   profit margin at 13.93%,
   outperforming the other shipping modes.

3. Same Day provides the fastest shipping,
   with an average shipping time of 0.04 days,
   compared with 5.01 days for Standard Class.

4. First Class offers a balance between
   shipping speed and profitability,
   with an average shipping time of 2.18 days
   and a profit margin of 13.93%.

5. Second Class achieves a profit margin
   of 12.51%, slightly higher than
   Standard Class at 12.08%.

Business Recommendations:

- Maintain Standard Class as a major
  shipping option due to its substantial
  sales and profit contribution.
- Evaluate opportunities to promote
  First Class as a profitable shipping option.
- Review the costs and operational efficiency
  of Same Day shipping.
- Monitor shipping costs and profit margins
  across different shipping modes.
*/
-- 10. Annual Sales Trend
SELECT
    YEAR(`Order Date`) AS Order_Year,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY YEAR(`Order Date`)
ORDER BY Order_Year;
/*
Annual Sales Trend - Business Insights:

1. Annual sales increased substantially
   from $484,247.50 in 2014 to
   $733,215.26 in 2017, demonstrating
   strong long-term business growth.

2. In 2015, sales decreased by 2.83%.
   However, profit increased by 24.37%,
   indicating improved profitability
   despite lower sales.

3. In 2016, sales increased to
   $609,205.60, while profit reached
   $81,795.17.

4. In 2017, the business achieved
   its highest annual sales of
   $733,215.26 and highest profit
   of $93,439.27.

5. Profit margin peaked in 2016
   at 13.43%. Although sales and profit
   continued growing in 2017, the margin
   declined to 12.74%.

6. Total orders increased consistently
   from 969 in 2014 to 1,687 in 2017,
   indicating expanding business demand.

Business Recommendations:

- Maintain the long-term sales growth trend.
- Investigate the factors behind the
  profitability improvement in 2015 and 2016.
- Strengthen cost control and pricing strategies
  to prevent further margin decline.
- Monitor order growth and profitability
  together to support sustainable expansion.
*/
-- 11. Monthly Sales Trend
SELECT
    YEAR(`Order Date`) AS Order_Year,
    MONTH(`Order Date`) AS Order_Month,
    DATE_FORMAT(`Order Date`, '%Y-%m') AS `Year_Month`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY
    YEAR(`Order Date`),
    MONTH(`Order Date`),
    DATE_FORMAT(`Order Date`, '%Y-%m')
ORDER BY
    Order_Year,
    Order_Month;
 /*
Monthly Sales Trend - Business Insights:

1. November 2017 recorded the highest monthly
   sales of $118,447.83 across the four-year
   period, with 261 orders.

2. September consistently shows strong
   sales performance. In September 2017,
   sales reached $87,866.65.

3. December sales fluctuate across years.
   December 2016 generated $96,999.04
   in sales, while December 2017 decreased
   to $83,829.32.

4. March 2017 achieved strong profitability,
   generating $14,751.89 in profit
   with a profit margin of 25.06%.

5. Some months experienced negative
   or weak profitability. January 2015
   recorded a negative margin of 18.05%,
   while July 2014 recorded -2.48%.

6. October 2016 achieved the highest
   monthly profit margin of 27.21%,
   generating $16,243.14 in profit.

Business Recommendations:

- Prepare inventory and marketing campaigns
  for strong sales months such as September
  and November.
- Investigate the causes of negative
  profitability in January 2015 and July 2014.
- Analyze the pricing, discounting,
  and product mix behind the strong
  profitability in October 2016 and March 2017.
- Monitor monthly sales and profit margins
  together to support sustainable growth.
*/   

-- 12. Quarterly Sales Analysis
SELECT
    YEAR(`Order Date`) AS Order_Year,
    QUARTER(`Order Date`) AS Order_Quarter,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY
    YEAR(`Order Date`),
    QUARTER(`Order Date`)
ORDER BY
    Order_Year,
    Order_Quarter;
/*
Quarterly Sales Analysis - Business Insights:

1. Q4 consistently generates the highest sales
   across the four-year period.
   In 2017, Q4 sales reached $280,054.07,
   the highest quarterly sales in the dataset.

2. Sales volume increased significantly over time.
   The number of orders in 2017 Q4 reached 632,
   compared with 370 orders in 2014 Q4.

3. 2017 Q1 achieved the highest profit margin
   at 19.09%, generating $23,506.20 in profit.

4. 2017 Q4 recorded the highest sales
   of $280,054.07, but its profit margin
   was only 9.80%.
   This indicates that high sales do not
   necessarily translate into high profitability.

5. 2014 Q1 had the lowest profit margin
   at 5.12%, indicating relatively weak
   profitability during that quarter.

6. 2016 Q4 generated the highest quarterly
   profit of $38,139.86, with sales of
   $236,098.75 and a profit margin of 16.15%.

Business Recommendations:

- Prepare inventory and staffing for
  the consistently strong Q4 sales season.
- Investigate the factors behind the
  high profitability in 2016 Q4 and 2017 Q1.
- Review pricing, discounting, and costs
  during high-sales periods such as 2017 Q4.
- Monitor quarterly profit margins
  alongside sales growth.
*/
-- 13. Year-over-Year Growth
WITH Yearly_Sales AS (
    SELECT
        YEAR(`Order Date`) AS Order_Year,
        ROUND(SUM(Sales), 2) AS Total_Sales,
        ROUND(SUM(Profit), 2) AS Total_Profit
    FROM retail_analysis.retail_sales_analysis
    GROUP BY YEAR(`Order Date`)
),
Growth_Analysis AS (
    SELECT
        Order_Year,
        Total_Sales,
        Total_Profit,
        LAG(Total_Sales) OVER (
            ORDER BY Order_Year
        ) AS Previous_Year_Sales,
        LAG(Total_Profit) OVER (
            ORDER BY Order_Year
        ) AS Previous_Year_Profit
    FROM Yearly_Sales
)
SELECT
    Order_Year,
    Total_Sales,
    Total_Profit,
    ROUND(
        (Total_Sales - Previous_Year_Sales)
        / Previous_Year_Sales * 100, 2
    ) AS Sales_YoY_Growth_Percent,
    ROUND(
        (Total_Profit - Previous_Year_Profit)
        / NULLIF(ABS(Previous_Year_Profit), 0) * 100, 2
    ) AS Profit_YoY_Growth_Percent
FROM Growth_Analysis
ORDER BY Order_Year;

/*
Year-over-Year Growth - Business Insights:

1. In 2015, sales decreased by 2.83%,
   from $484,247.50 to $470,532.51.
   However, profit increased by 24.37%,
   indicating improved profitability
   despite lower sales.

2. In 2016, sales increased significantly
   by 29.47%, while profit grew by 32.74%.
   This was the strongest year for growth
   in both sales and profit.

3. In 2017, sales continued to grow by 20.36%,
   reaching $733,215.26.
   However, profit growth slowed to 14.24%.

4. Overall, sales increased from
   $484,247.50 in 2014 to $733,215.26
   in 2017, demonstrating substantial
   business growth.

5. Profit growth slowed in 2017 compared
   with 2016, suggesting potential pressure
   on profitability during business expansion.

Business Recommendations:

- Investigate the factors behind the
  sales decline and profit improvement in 2015.
- Maintain the successful growth strategies
  observed in 2016.
- Strengthen cost control and pricing strategies
  to improve profit growth in 2017.
- Monitor sales growth and profit growth
  together to ensure sustainable performance.
*/
-- 14. Top 20 Customers by Sales
SELECT
    `Customer ID`,
    `Customer Name`,
    Segment,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY
    `Customer ID`,
    `Customer Name`,
    Segment
ORDER BY Total_Sales DESC
LIMIT 20;
/*
Top 20 Customers by Sales - Business Insights:

1. Sean Miller ranks first in sales, generating
   $25,043.05 across 5 orders. However, he records
   a loss of $1,980.74, with a negative margin of 7.91%.

2. Tamara Chand ranks second in sales, generating
   $19,052.22 in sales and $8,981.32 in profit.
   Her profit margin is 47.14%.

3. Raymond Buch ranks third in sales,
   with $15,117.34 in sales and a strong
   profit margin of 46.15%.

4. Becky Martin generates $11,789.63 in sales
   but records a loss of $1,659.96,
   resulting in a negative margin of 14.08%.

5. Most customers in this list belong to the
   Consumer segment.

Business Recommendations:

- Investigate the reasons behind losses from
  high-sales customers such as Sean Miller.
- Review pricing, discounting, and product costs
  for customers with negative profit margins.
- Maintain strong customer relationships with
  highly profitable customers such as Tamara Chand
  and Raymond Buch.
*/
-- 15. Top 20 Customers by Profit
SELECT
    `Customer ID`,
    `Customer Name`,
    Segment,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY
    `Customer ID`,
    `Customer Name`,
    Segment
ORDER BY Total_Profit DESC
LIMIT 20;
/*
Top 20 Customers by Profit - Business Insights:

1. Tamara Chand ranks first in total profit,
   generating $8,981.32 from 5 orders,
   with a profit margin of 47.14%.

2. Raymond Buch ranks second,
   contributing $6,976.10 in profit
   with a margin of 46.15%.

3. Sanjit Chand ranks third,
   generating $5,757.41 in profit
   from 9 orders.

4. Hunter Lopez and Adrian Barton
   also make strong contributions,
   generating $5,622.43 and $5,444.81
   in profit, respectively.

5. All 20 customers in this ranking
   generate positive profits.
   Their profit margins range from
   17.95% to 47.14%.

6. Several customers appear in both
   the Top 20 by Sales and Top 20 by Profit
   rankings, indicating strong sales
   and profitability contributions.

Business Recommendations:

- Maintain relationships with highly profitable
  customers such as Tamara Chand and Raymond Buch.
- Identify purchasing patterns among high-profit
  customers to support customer retention.
- Explore opportunities to increase orders
  from customers with consistently strong
  profit margins.
*/
-- 16. High-Sales but Low-Profit Customers
SELECT
    `Customer ID`,
    `Customer Name`,
    Segment,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM retail_analysis.retail_sales_analysis
GROUP BY
    `Customer ID`,
    `Customer Name`,
    Segment
HAVING
    SUM(Sales) >= 5000
    AND SUM(Profit) <= 0
ORDER BY Total_Sales DESC;
  /*
High-Sales but Low-Profit Customers - Business Insights:

1. Sean Miller has the highest sales among
   these customers, generating $25,043.05,
   but records a loss of $1,980.74,
   with a negative profit margin of 7.91%.

2. Cindy Stewart has the most severe
   profitability problem. Despite generating
   $5,690.06 in sales, she records a loss
   of $6,626.39, resulting in a negative
   profit margin of 116.46%.

3. Grant Thornton generates $9,351.21
   in sales but incurs a loss of $4,108.66,
   with a negative margin of 43.94%.

4. Becky Martin and Natalie Fritzler
   also show substantial losses of
   $1,659.96 and $1,695.97, respectively.

5. These 17 customers belong to all three
   segments: Consumer, Corporate, and
   Home Office. This suggests that
   profitability issues are not limited
   to one customer segment.

Business Recommendations:

- Investigate unusually large losses,
  especially for Cindy Stewart and
  Grant Thornton.
- Review product costs, discounts,
  pricing, and order-level profitability
  for loss-making customers.
- Develop customer-specific pricing
  and discount strategies.
- Monitor high-sales customers regularly
  to ensure that revenue growth translates
  into positive profits.
*/  
 
