USE `pizzeria_don_piccolo`;

DELIMITER //

-- 1. Trigger de actualización automática de stock de ingredientes
DROP TRIGGER IF EXISTS trg_descontar_stock_ingredientes //
CREATE TRIGGER trg_descontar_stock_ingredientes
AFTER INSERT ON detalles_pedido
FOR EACH ROW
BEGIN
    UPDATE ingredientes i
    JOIN receta_pizza rp ON i.id = rp.id_ingrediente
    SET i.stock_actual = i.stock_actual - (rp.cantidad_requerida * NEW.cantidad)
    WHERE rp.id_pizza = NEW.id_pizza;
END //

-- 2. Trigger de auditoría de modificación de precios
DROP TRIGGER IF EXISTS trg_auditoria_precio_pizza //
CREATE TRIGGER trg_auditoria_precio_pizza
BEFORE UPDATE ON pizzas
FOR EACH ROW
BEGIN
    IF OLD.precio_base <> NEW.precio_base THEN
        INSERT INTO historial_precios (id_pizza, precio_anterior, precio_nuevo, fecha_cambio)
        VALUES (OLD.id, OLD.precio_base, NEW.precio_base, NOW());
    END IF;
END //

-- 3. Trigger para marcar repartidor como disponible al finalizar domicilio
DROP TRIGGER IF EXISTS trg_liberar_repartidor //
CREATE TRIGGER trg_liberar_repartidor
AFTER UPDATE ON domicilios
FOR EACH ROW
BEGIN
    IF OLD.hora_entrega IS NULL AND NEW.hora_entrega IS NOT NULL THEN
        UPDATE repartidores 
        SET disponible = 1 
        WHERE id_repartidor = NEW.id_repartidor;
    END IF;
END //

DELIMITER ;