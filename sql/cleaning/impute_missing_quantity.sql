-- Imputação de quantity nula a partir de preço unitário observado
-- Fonte: notebook.ipynb (célula "impute_missing_values")

WITH
-- 1) Linhas onde quantity está ausente
missing AS (
  SELECT
    o.product_id,
    o.discount,
    o.market,
    o.region,
    o.sales,
    o.quantity
  FROM public.orders o
  WHERE o.quantity IS NULL
),

-- 2) Preço unitário por product_id + discount, usando dados válidos
unit_prices AS (
  SELECT
    o.product_id,
    o.discount,
    CAST(SUM(o.sales) / NULLIF(SUM(o.quantity), 0) AS NUMERIC) AS unit_price
  FROM public.orders o
  WHERE o.quantity IS NOT NULL AND o.quantity > 0
  GROUP BY o.product_id, o.discount
)

-- Final: calcular calculated_quantity para as linhas faltantes
SELECT DISTINCT
  m.product_id,
  m.discount,
  m.market,
  m.region,
  m.sales,
  m.quantity,
  ROUND(CAST(m.sales AS NUMERIC) / up.unit_price, 0) AS calculated_quantity
FROM missing m
INNER JOIN unit_prices up
  ON up.product_id = m.product_id
 AND up.discount  IS NOT DISTINCT FROM m.discount;

