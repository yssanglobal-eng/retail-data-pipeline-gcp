-- ============================================================================
-- Etapa 2: MODELADO DIMENSIONAL Y VISTAS ANALÍTICAS (BIGQUERY)
-- Proyecto: retail-data-pipeline-gcp | Dataset: retail_dw
-- ============================================================================

-- 1. Vista Maestra del Esquema Estrella (Consolidación de tablas nativas + Google Sheets federado)
CREATE OR REPLACE VIEW `retail-data-pipeline-gcp.retail_dw.vw_retail_star_model` AS
SELECT
  oi.order_id,
  o.user_id,
  o.order_number,
  o.order_dow,
  CASE o.order_dow
    WHEN 0 THEN 'Domingo'
    WHEN 1 THEN 'Lunes'
    WHEN 2 THEN 'Martes'
    WHEN 3 THEN 'Miércoles'
    WHEN 4 THEN 'Jueves'
    WHEN 5 THEN 'Viernes'
    WHEN 6 THEN 'Sábado'
  END AS dia_semana,
  o.order_hour_of_day,
  o.days_since_prior_order,
  oi.product_id,
  p.product_name,
  oi.add_to_cart_order,
  oi.reordered,
  a.aisle_id,
  a.aisle,
  d.department_id,
  d.department,
  d.responsable_categoria,
  d.meta_mensual_mxn
FROM `retail-data-pipeline-gcp.retail_dw.fact_order_items` oi
INNER JOIN `retail-data-pipeline-gcp.retail_dw.fact_orders` o
  ON oi.order_id = o.order_id
INNER JOIN `retail-data-pipeline-gcp.retail_dw.dim_products` p
  ON oi.product_id = p.product_id
INNER JOIN `retail-data-pipeline-gcp.retail_dw.dim_aisles` a
  ON p.aisle_id = a.aisle_id
INNER JOIN `retail-data-pipeline-gcp.retail_dw.dim_departments` d
  ON p.department_id = d.department_id;

-- 2. KPIs de Desempeño y Recompra por Departamento y Responsable Comercial
CREATE OR REPLACE VIEW `retail-data-pipeline-gcp.retail_dw.vw_kpi_departamentos` AS
SELECT
  department_id,
  department,
  responsable_categoria,
  meta_mensual_mxn,
  COUNT(DISTINCT order_id) AS total_ordenes,
  COUNT(product_id) AS total_unidades_vendidas,
  COUNT(DISTINCT product_id) AS skus_activos,
  ROUND(AVG(reordered) * 100, 2) AS tasa_recompra_pct
FROM `retail-data-pipeline-gcp.retail_dw.vw_retail_star_model`
GROUP BY 1, 2, 3, 4;

-- 3. Top 3 Productos Estrella por Departamento (Window Functions)
CREATE OR REPLACE VIEW `retail-data-pipeline-gcp.retail_dw.vw_top_productos_departamento` AS
WITH ventas_producto AS (
  SELECT
    department,
    responsable_categoria,
    aisle,
    product_id,
    product_name,
    COUNT(*) AS unidades_vendidas,
    ROUND(AVG(reordered) * 100, 2) AS tasa_recompra_pct,
    ROUND(AVG(add_to_cart_order), 1) AS posicion_promedio_carrito
  FROM `retail-data-pipeline-gcp.retail_dw.vw_retail_star_model`
  GROUP BY 1, 2, 3, 4, 5
),
ranking AS (
  SELECT
    *,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY unidades_vendidas DESC) AS ranking_departamento
  FROM ventas_producto
)
SELECT *
FROM ranking
WHERE ranking_departamento <= 3;

-- 4. Demanda Operativa por Día y Hora + Tamaño Promedio de Carrito (Basket Size)
CREATE OR REPLACE VIEW `retail-data-pipeline-gcp.retail_dw.vw_demanda_horaria` AS
WITH ordenes_detalle AS (
  SELECT
    order_dow,
    dia_semana,
    order_hour_of_day,
    order_id,
    COUNT(product_id) AS items_en_carrito,
    SUM(reordered) AS items_reordenados
  FROM `retail-data-pipeline-gcp.retail_dw.vw_retail_star_model`
  GROUP BY 1, 2, 3, 4
)
SELECT
  order_dow,
  dia_semana,
  order_hour_of_day,
  COUNT(order_id) AS total_pedidos,
  SUM(items_en_carrito) AS total_unidades,
  ROUND(AVG(items_en_carrito), 2) AS basket_size_promedio,
  ROUND(SAFE_DIVIDE(SUM(items_reordenados), SUM(items_en_carrito)) * 100, 2) AS pct_unidades_recurrentes
FROM ordenes_detalle
GROUP BY 1, 2, 3;

-- 5  . Creación de Tablas Materializadas para Consultas Analíticas
CREATE OR REPLACE TABLE `retail-data-pipeline-gcp.retail_dw.mart_kpi_departamentos` AS
SELECT * FROM `retail-data-pipeline-gcp.retail_dw.vw_kpi_departamentos`;

CREATE OR REPLACE TABLE `retail-data-pipeline-gcp.retail_dw.mart_top_productos_departamento` AS
SELECT * FROM `retail-data-pipeline-gcp.retail_dw.vw_top_productos_departamento`;

CREATE OR REPLACE TABLE `retail-data-pipeline-gcp.retail_dw.mart_demanda_horaria` AS
SELECT * FROM `retail-data-pipeline-gcp.retail_dw.vw_demanda_horaria`;