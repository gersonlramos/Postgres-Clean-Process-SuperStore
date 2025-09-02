-- Top 5 produtos por categoria (por vendas)
-- Fonte: notebook.ipynb (consulta "top_five_products_each_category")

WITH product_totals AS (
    SELECT
        p.category,
        p.product_name,
        SUM(o.sales)  AS product_total_sales_raw,
        SUM(o.profit) AS product_total_profit_raw
    FROM public.orders o
    JOIN public.products p
        ON o.product_id = p.product_id
    GROUP BY p.category, p.product_name
), ranked AS (
    SELECT
        category,
        product_name,
        ROUND(CAST(product_total_sales_raw  AS NUMERIC), 2) AS product_total_sales,
        ROUND(CAST(product_total_profit_raw AS NUMERIC), 2) AS product_total_profit,
        RANK() OVER (
            PARTITION BY category
            ORDER BY product_total_sales_raw DESC
        ) AS product_rank
    FROM product_totals
)
SELECT
    category,
    product_name,
    product_total_sales,
    product_total_profit,
    product_rank
FROM ranked
WHERE product_rank <= 5
ORDER BY category ASC, product_total_sales DESC, product_name ASC;

