USE `pizzeria_don_piccolo`;

DELIMITER //

-- 1. Función para calcular el total de un pedido (Pizzas + Envío + 8% Impoconsumo/IVA)
DROP FUNCTION IF EXISTS fn_calcular_total_pedido //
CREATE FUNCTION fn_calcular_total_pedido(p_id_pedido INT) 
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_subtotal_pizzas DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_costo_envio DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;
    
    -- Subtotal de las pizzas solicitadas
    SELECT COALESCE(SUM(subtotal), 0.00) INTO v_subtotal_pizzas
    FROM detalles_pedido
    WHERE id_pedido = p_id_pedido;
    
    -- Costo de envío si existe domicilio registrado
    SELECT COALESCE(costo_envio, 0.00) INTO v_costo_envio
    FROM domicilios
    WHERE id_pedido = p_id_pedido;
    
    -- Cálculo con un IVA/Impoconsumo del 8%
    SET v_total = (v_subtotal_pizzas + v_costo_envio) * 1.08;
    
    RETURN v_total;
END //

-- 2. Función para calcular la ganancia neta diaria (Ventas totales - Costo de ingredientes)
DROP FUNCTION IF EXISTS fn_ganancia_neta_diaria //
CREATE FUNCTION fn_ganancia_neta_diaria(p_fecha DATE) 
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_ventas_totales DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_costo_ingredientes DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_ganancia_neta DECIMAL(10,2) DEFAULT 0.00;
    
    -- Total vendido en el día (excluyendo pedidos cancelados)
    SELECT COALESCE(SUM(total), 0.00) INTO v_ventas_totales
    FROM pedidos
    WHERE DATE(fecha_hora) = p_fecha AND id_estado <> 4;
    
    -- Costo total acumulado de los ingredientes consumidos en las pizzas vendidas
    SELECT COALESCE(SUM(rp.cantidad_requerida * dp.cantidad * i.costo_unitario), 0.00) 
    INTO v_costo_ingredientes
    FROM detalles_pedido dp
    JOIN pedidos p ON dp.id_pedido = p.id
    JOIN receta_pizza rp ON dp.id_pizza = rp.id_pizza
    JOIN ingredientes i ON rp.id_ingrediente = i.id
    WHERE DATE(p.fecha_hora) = p_fecha AND p.id_estado <> 4;
    
    SET v_ganancia_neta = v_ventas_totales - v_costo_ingredientes;
    
    RETURN v_ganancia_neta;
END //

-- 3. Procedimiento para cambiar automáticamente el estado a "Entregado" al registrar hora de entrega
DROP PROCEDURE IF EXISTS sp_marcar_pedido_entregado //
CREATE PROCEDURE sp_marcar_pedido_entregado(
    IN p_id_domicilio INT,
    IN p_hora_entrega DATETIME
)
BEGIN
    DECLARE v_id_pedido INT;
    
    -- Obtener el ID del pedido asociado
    SELECT id_pedido INTO v_id_pedido 
    FROM domicilios 
    WHERE id = p_id_domicilio;
    
    -- Actualizar la hora de entrega en el domicilio
    UPDATE domicilios 
    SET hora_entrega = p_hora_entrega 
    WHERE id = p_id_domicilio;
    
    -- Actualizar estado del pedido a 'Entregado' (ID 3)
    UPDATE pedidos 
    SET id_estado = 3 
    WHERE id = v_id_pedido;
END //

DELIMITER ;