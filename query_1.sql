-- Monthly revenue by category with ranking

SELECT 
    product_category_name,
    YEAR(order_date) AS year,
    MONTH(order_date) AS month,
    SUM(total_value) AS monthly_revenue,

    RANK() OVER (
        PARTITION BY YEAR(order_date), MONTH(order_date)
        ORDER BY SUM(total_value) DESC
    ) AS monthly_rank

FROM fact_order_items
GROUP BY 
    product_category_name,
    YEAR(order_date),
    MONTH(order_date);
