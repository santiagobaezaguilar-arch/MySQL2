USE `pizzeria_don_piccolo`;

-- 1. Vista de resumen de pedidos por cliente
CREATE OR REPLACE VIEW vw_resumen_pedidos_cliente AS
SELECT 
    p.nombre AS nombre_cliente,
    p.telefono,
    COUNT(ped.id) AS cantidad_pedidos,
    COALESCE(SUM(ped.total), 0.00) AS total_gastado
FROM persona p
JOIN clientes c ON p.id = c.id
LEFT JOIN pedidos ped ON c.id = ped.id_cliente AND ped.id_estado <> 4
GROUP BY p.id, p.nombre, p.telefono;

-- 2. Vista de desempeño de repartidores
CREATE OR REPLACE VIEW vw_desempeno_repartidores AS
SELECT 
    p.nombre AS repartidor,
    r.zona_asignada,
    COUNT(d.id) AS numero_entregas,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, d.hora_salida, d.hora_entrega)), 1) AS tiempo_promedio_min
FROM repartidores r
JOIN persona p ON r.id_repartidor = p.id
LEFT JOIN domicilios d ON r.id_repartidor = d.id_repartidor AND d.hora_entrega IS NOT NULL
GROUP BY r.id_repartidor, p.nombre, r.zona_asignada;

-- 3. Vista de stock de ingredientes por debajo del mínimo permitido
CREATE OR REPLACE VIEW vw_stock_ingredientes_critico AS
SELECT 
    id,
    nombre,
    stock_actual,
    stock_minimo,
    unidad_medida,
    (stock_minimo - stock_actual) AS faltante
FROM ingredientes
WHERE stock_actual < stock_minimo;