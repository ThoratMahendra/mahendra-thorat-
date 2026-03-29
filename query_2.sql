-- Seller Performance Scorecard

WITH seller_metrics AS (
    SELECT 
        seller_id,
        seller_state,
        COUNT(*) AS total_orders,
        SUM(total_value) AS total_revenue,
        AVG(CASE WHEN is_late_delivery = true THEN 1 ELSE 0 END) AS late_delivery_rate,
        AVG(days_delivery_vs_estimate) AS avg_days_vs_estimate
    FROM fact_order_items
    GROUP BY seller_id, seller_state
),

filtered AS (
    SELECT *
    FROM seller_metrics
    WHERE total_orders >= 20
),

ranked AS (
    SELECT *,
        PERCENT_RANK() OVER (ORDER BY late_delivery_rate ASC) AS on_time_pctl,
        PERCENT_RANK() OVER (ORDER BY avg_days_vs_estimate ASC) AS speed_pctl,
        PERCENT_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_pctl
    FROM filtered
)

SELECT *,
    (on_time_pctl * 0.4 + speed_pctl * 0.3 + revenue_pctl * 0.3) AS composite_score,
    RANK() OVER (ORDER BY (on_time_pctl * 0.4 + speed_pctl * 0.3 + revenue_pctl * 0.3) DESC) AS overall_rank
FROM ranked;
