USE `pizzeria_don_piccolo`;

-- 1. Clientes con pedidos entre dos fechas (BETWEEN)
SELECT DISTINCT 
    per.nombre, 
    per.email, 
    p.fecha_hora, 
    p.total
FROM pedidos p
JOIN clientes c ON p.id_cliente = c.id
JOIN persona per ON c.id = per.id
WHERE p.fecha_hora BETWEEN '2026-08-01 00:00:00' AND '2026-08-15 23:59:59'
ORDER BY p.fecha_hora ASC;

-- 2. Pizzas más vendidas (GROUP BY y COUNT)
SELECT 
    p.nombre AS pizza,
    COUNT(dp.id) AS veces_pedida,
    SUM(dp.cantidad) AS total_unidades_vendidas
FROM detalles_pedido dp
JOIN pizzas p ON dp.id_pizza = p.id
GROUP BY p.id, p.nombre
ORDER BY total_unidades_vendidas DESC;

-- 3. Pedidos por repartidor (JOIN)
SELECT 
    p_rep.nombre AS repartidor,
    r.zona_asignada,
    ped.id AS id_pedido,
    p_cli.nombre AS cliente,
    d.hora_salida,
    d.hora_entrega
FROM domicilios d
JOIN repartidores r ON d.id_repartidor = r.id_repartidor
JOIN persona p_rep ON r.id_repartidor = p_rep.id
JOIN pedidos ped ON d.id_pedido = ped.id
JOIN persona p_cli ON ped.id_cliente = p_cli.id;

-- 4. Promedio de tiempo de entrega por zona (AVG y JOIN)
SELECT 
    r.zona_asignada,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, d.hora_salida, d.hora_entrega)), 2) AS tiempo_promedio_minutos
FROM domicilios d
JOIN repartidores r ON d.id_repartidor = r.id_repartidor
WHERE d.hora_entrega IS NOT NULL
GROUP BY r.zona_asignada;

-- 5. Clientes que gastaron más de un monto específico (HAVING)
SELECT 
    per.nombre,
    SUM(p.total) AS total_gastado
FROM pedidos p
JOIN persona per ON p.id_cliente = per.id
WHERE p.id_estado <> 4
GROUP BY per.id, per.nombre
HAVING total_gastado > 100000.00
ORDER BY total_gastado DESC;

-- 6. Búsqueda por coincidencia parcial de nombre de pizza (LIKE)
SELECT 
    p.id, 
    p.nombre, 
    c.nombre AS categoria, 
    p.precio_base
FROM pizzas p
JOIN categorias_pizza c ON p.id_categoria = c.id
WHERE p.nombre LIKE '%Gourmet%';

-- 7. Subconsulta para obtener los clientes frecuentes (más de 5 pedidos mensuales)
SELECT 
    per.id, 
    per.nombre, 
    per.telefono, 
    sub.total_pedidos_mes
FROM persona per
JOIN (
    SELECT 
        id_cliente, 
        COUNT(id) AS total_pedidos_mes
    FROM pedidos
    WHERE MONTH(fecha_hora) = 8 AND YEAR(fecha_hora) = 2026 AND id_estado <> 4
    GROUP BY id_cliente
    HAVING COUNT(id) > 5
) sub ON per.id = sub.id_cliente;

