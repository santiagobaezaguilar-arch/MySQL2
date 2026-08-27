USE `pizzeria_don_piccolo`;

-- ============================================================
-- 1. CONSULTAS DE DATOS DE LA PIZZERÍA
-- ============================================================

-- Ver el stock de ingredientes y saber cuáles necesitan reabastecerse
SELECT 
    id,
    nombre AS ingrediente,
    stock_actual,
    stock_minimo,
    unidad_medida,
    IF(stock_actual <= stock_minimo, 'Reabastecer', 'Suficiente') AS estado_stock
FROM ingredientes
ORDER BY stock_actual ASC;

-- Ver el directorio de personas y su rol (Cliente o Repartidor)
SELECT 
    p.id,
    p.nombre,
    p.telefono,
    p.email,
    p.direccion,
    IF(r.id_repartidor IS NOT NULL, 'Repartidor', 'Cliente') AS rol,
    r.zona_asignada
FROM persona p
LEFT JOIN repartidores r ON p.id = r.id_repartidor;

-- Ver el menú de pizzas con su categoría e ingredientes
SELECT 
    p.id,
    p.nombre AS pizza,
    c.nombre AS categoria,
    p.precio_base,
    GROUP_CONCAT(i.nombre SEPARATOR ', ') AS ingredientes
FROM pizzas p
JOIN categorias_pizza c ON p.id_categoria = c.id
JOIN receta_pizza rp ON p.id = rp.id_pizza
JOIN ingredientes i ON rp.id_ingrediente = i.id
GROUP BY p.id, p.nombre, c.nombre, p.precio_base;



-- ============================================================
-- 2. CONSULTAS PARA VER OBJETOS DEL SISTEMA
-- ============================================================

-- Ver todas las vistas creadas en la base de datos
SELECT 
    TABLE_NAME AS nombre_vista
FROM INFORMATION_SCHEMA.VIEWS
WHERE TABLE_SCHEMA = 'pizzeria_don_piccolo';

-- Ver todas las funciones y procedimientos almacenados
SELECT 
    ROUTINE_NAME AS nombre,
    ROUTINE_TYPE AS tipo
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = 'pizzeria_don_piccolo';

-- Ver todos los triggers configurados
SELECT 
    TRIGGER_NAME AS trigger_nombre,
    EVENT_MANIPULATION AS evento,
    EVENT_OBJECT_TABLE AS tabla
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = 'pizzeria_don_piccolo';

-- Ver la cantidad de registros por tabla
SELECT 
    TABLE_NAME AS tabla,
    TABLE_ROWS AS total_registros
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'pizzeria_don_piccolo'
  AND TABLE_TYPE = 'BASE TABLE';


-- ============================================================
-- 3. PRUEBAS DE VISTAS, FUNCIONES Y PROCEDIMIENTOS
-- ============================================================

-- Consultar las vistas creadas
SELECT * FROM vw_resumen_pedidos_cliente;
SELECT * FROM vw_desempeno_repartidores;
SELECT * FROM vw_stock_ingredientes_critico;

-- Probar la función que calcula el total de un pedido
SELECT fn_calcular_total_pedido(1) AS total_pedido_1;

-- Probar la función de ganancia neta de un día
SELECT fn_ganancia_neta_diaria('2026-08-01') AS ganancia_neta_dia;

-- Probar el procedimiento para entregar un pedido
CALL sp_marcar_pedido_entregado(1, NOW());