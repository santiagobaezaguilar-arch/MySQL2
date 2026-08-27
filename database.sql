-- ============================================================
-- 1. CREACIÓN DE LA BASE DE DATOS Y TABLAS (ESTRUCTURA)
-- ============================================================
SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

DROP SCHEMA IF EXISTS `pizzeria_don_piccolo` ;
CREATE SCHEMA IF NOT EXISTS `pizzeria_don_piccolo` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci ;
USE `pizzeria_don_piccolo` ;

-- Tabla Persona
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`persona` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(45) NOT NULL,
  `telefono` VARCHAR(45) NOT NULL,
  `direccion` VARCHAR(45) NOT NULL,
  `email` VARCHAR(45) NOT NULL,
  PRIMARY KEY (`id`))
ENGINE = InnoDB;

-- Tabla Clientes
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`clientes` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `fecha_registro` DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `id_persona_cliente`
    FOREIGN KEY (`id`)
    REFERENCES `pizzeria_don_piccolo`.`persona` (`id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;

-- Tabla Repartidores
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`repartidores` (
  `id_repartidor` INT NOT NULL AUTO_INCREMENT,
  `zona_asignada` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id_repartidor`),
  CONSTRAINT `id_persona_repartidor`
    FOREIGN KEY (`id_repartidor`)
    REFERENCES `pizzeria_don_piccolo`.`persona` (`id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;

-- Tabla Categorías Pizza
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`categorias_pizza` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(50) NOT NULL,
  `descripcion` TEXT NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;

-- Tabla Tamaños
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`tamaños` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(30) NOT NULL,
  `multiplicador_precio` DECIMAL(3,2) NOT NULL DEFAULT 1.00,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;

-- Tabla Ingredientes
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`ingredientes` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(80) NOT NULL,
  `stock_actual` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `stock_minimo` DECIMAL(10,2) NOT NULL DEFAULT 10.00,
  `costo_unitario` DECIMAL(10,2) NOT NULL,
  `unidad_medida` VARCHAR(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;

-- Tabla Métodos de Pago (CORREGIDO: VARCHAR aumentado de 30 a 50)
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`metodos_pago` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;

-- Tabla Estados Pedido
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`estados_pedido` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;

-- Tabla Pizzas
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`pizzas` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `id_categoria` INT NOT NULL,
  `nombre` VARCHAR(80) NOT NULL,
  `precio_base` DECIMAL(10,2) NOT NULL,
  `disponible` TINYINT NULL DEFAULT TRUE,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE,
  INDEX (`id_categoria` ASC) VISIBLE,
  CONSTRAINT `fk_pizzas_categoria`
    FOREIGN KEY (`id_categoria`)
    REFERENCES `pizzeria_don_piccolo`.`categorias_pizza` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- Tabla Receta Pizza
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`receta_pizza` (
  `id_pizza` INT NOT NULL,
  `id_ingrediente` INT NOT NULL,
  `cantidad_requerida` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`id_pizza`, `id_ingrediente`),
  INDEX `id_ingredientes_idx` (`id_ingrediente` ASC) VISIBLE,
  CONSTRAINT `id_pizzas`
    FOREIGN KEY (`id_pizza`)
    REFERENCES `pizzeria_don_piccolo`.`pizzas` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `id_ingredientes`
    FOREIGN KEY (`id_ingrediente`)
    REFERENCES `pizzeria_don_piccolo`.`ingredientes` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- Tabla Historial Precios
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`historial_precios` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `id_pizza` INT NOT NULL,
  `precio_anterior` DECIMAL(10,2) NOT NULL,
  `precio_nuevo` DECIMAL(10,2) NOT NULL,
  `fecha_cambio` DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  INDEX `id_pizzas_hp` (`id_pizza` ASC) VISIBLE,
  CONSTRAINT `id_pizzas_hp`
    FOREIGN KEY (`id_pizza`)
    REFERENCES `pizzeria_don_piccolo`.`pizzas` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- Tabla Pedidos
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`pedidos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `id_cliente` INT NOT NULL,
  `id_estado` INT NOT NULL,
  `fecha_hora` DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
  `total` DECIMAL(10,2) NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  INDEX `idx_pedidos_cliente` (`id_cliente` ASC) VISIBLE,
  INDEX `idx_pedidos_fecha` (`fecha_hora` ASC) VISIBLE,
  INDEX `id_clientes_pedidos` (`id_cliente` ASC) VISIBLE,
  INDEX `id_clientes_ep` (`id_estado` ASC) VISIBLE,
  CONSTRAINT `id_clientes_pedidos`
    FOREIGN KEY (`id_cliente`)
    REFERENCES `pizzeria_don_piccolo`.`clientes` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `id_clientes_ep`
    FOREIGN KEY (`id_estado`)
    REFERENCES `pizzeria_don_piccolo`.`estados_pedido` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- Tabla Detalles Pedido
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`detalles_pedido` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `id_pedido` INT NOT NULL,
  `id_pizza` INT NOT NULL,
  `id_tamanio` INT NOT NULL,
  `cantidad` INT NOT NULL DEFAULT 1,
  `precio_unitario` DECIMAL(10,2) NOT NULL,
  `subtotal` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  INDEX `id_detalles_pe` (`id_pedido` ASC) VISIBLE,
  INDEX `id_detalles_pepi` (`id_pizza` ASC) VISIBLE,
  INDEX `id_detalles_peta` (`id_tamanio` ASC) VISIBLE,
  CONSTRAINT `id_detalles_pe`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `pizzeria_don_piccolo`.`pedidos` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `id_detalles_pepi`
    FOREIGN KEY (`id_pizza`)
    REFERENCES `pizzeria_don_piccolo`.`pizzas` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `id_detalles_peta`
    FOREIGN KEY (`id_tamanio`)
    REFERENCES `pizzeria_don_piccolo`.`tamaños` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- Tabla Domicilios
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`domicilios` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `id_pedido` INT NOT NULL,
  `id_repartidor` INT NOT NULL,
  `hora_salida` DATETIME NULL DEFAULT NULL,
  `hora_entrega` DATETIME NULL DEFAULT NULL,
  `distancia_km` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `costo_envio` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `id_domicilios_pe` (`id_pedido` ASC) VISIBLE,
  INDEX `idx_domicilios_repartidor` (`id_repartidor` ASC) VISIBLE,
  INDEX `id_domicilios_re` (`id_repartidor` ASC) VISIBLE,
  CONSTRAINT `id_domicilios_pe`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `pizzeria_don_piccolo`.`pedidos` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `id_domicilios_re`
    FOREIGN KEY (`id_repartidor`)
    REFERENCES `pizzeria_don_piccolo`.`repartidores` (`id_repartidor`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;

-- Tabla Pagos
CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`pagos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `id_pedido` INT NOT NULL,
  `id_metodo_pago` INT NOT NULL,
  `monto` DECIMAL(10,2) NOT NULL,
  `fecha_pago` DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  INDEX `id_pagos_pe` (`id_pedido` ASC) VISIBLE,
  INDEX `id_pagos_mepa` (`id_metodo_pago` ASC) VISIBLE,
  CONSTRAINT `id_pagos_pe`
    FOREIGN KEY (`id_pedido`)
    REFERENCES `pizzeria_don_piccolo`.`pedidos` (`id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `id_pagos_mepa`
    FOREIGN KEY (`id_metodo_pago`)
    REFERENCES `pizzeria_don_piccolo`.`metodos_pago` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;

SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;


-- ============================================================
-- 2. INSERCIÓN DE DATOS DE PRUEBA (DML)
-- ============================================================

-- Personas (1-10 Clientes, 11-15 Repartidores)
INSERT INTO `persona` (`id`, `nombre`, `telefono`, `direccion`, `email`) VALUES
(1, 'Carlos Mendoza', '3151234567', 'Calle 36 # 15-24, Centro', 'carlos.mendoza@email.com'),
(2, 'Ana María Gómez', '3189876543', 'Carrera 27 # 45-12, Sotomayor', 'ana.gomez@email.com'),
(3, 'Luis Fernando Ríos', '3004567890', 'Calle 56 # 22-05, Cabecera', 'luis.rios@email.com'),
(4, 'Andrea Paola Silva', '3123456789', 'Transversal 12 # 89-30, Cañaveral', 'andrea.silva@email.com'),
(5, 'Jorge Eliecer Torres', '3167654321', 'Carrera 15 # 10-08, Provenza', 'jorge.torres@email.com'),
(6, 'Sofía Valentina Cruz', '3112223344', 'Calle 105 # 24-18, Provenza', 'sofia.cruz@email.com'),
(7, 'Mateo Villamizar', '3178889900', 'Carrera 33 # 52-40, Cabecera', 'mateo.v@email.com'),
(8, 'Diana Marcela Ruiz', '3015556677', 'Calle 48 # 28-15, Sotomayor', 'diana.ruiz@email.com'),
(9, 'Camilo Andrés Suarez', '3149990011', 'Anillo Vial # 12-45, Girón', 'camilo.suarez@email.com'),
(10, 'Laura Katherine Peña', '3103334455', 'Calle 200 # 12-04, Florida', 'laura.pena@email.com'),
(11, 'Jhonatan Sneider Barajas', '3201112233', 'Base Repartidores Norte', 'jhonatan.b@pizzeria.com'),
(12, 'Edwin Alexander Rueda', '3214445566', 'Base Repartidores Sur', 'edwin.r@pizzeria.com'),
(13, 'Brayan Alexis Delgado', '3227778899', 'Base Repartidores Centro', 'brayan.d@pizzeria.com'),
(14, 'Kevin Daniel Moreno', '3230001122', 'Base Repartidores Cabecera', 'kevin.m@pizzeria.com'),
(15, 'Cristian Camilo Duarte', '3243334455', 'Base Repartidores Cañaveral', 'cristian.d@pizzeria.com');

-- Clientes
INSERT INTO `clientes` (`id`, `fecha_registro`) VALUES
(1, '2026-01-15 10:30:00'),
(2, '2026-02-01 14:20:00'),
(3, '2026-02-10 09:15:00'),
(4, '2026-03-05 18:45:00'),
(5, '2026-03-20 11:00:00'),
(6, '2026-04-02 16:30:00'),
(7, '2026-04-18 12:10:00'),
(8, '2026-05-01 20:00:00'),
(9, '2026-05-15 15:25:00'),
(10, '2026-06-01 08:50:00');

-- Repartidores
INSERT INTO `repartidores` (`id_repartidor`, `zona_asignada`) VALUES
(11, 'Zona Norte'),
(12, 'Zona Sur'),
(13, 'Zona Centro'),
(14, 'Zona Cabecera'),
(15, 'Zona Cañaveral');

-- Configuración
INSERT INTO `categorias_pizza` (`id`, `nombre`, `descripcion`) VALUES
(1, 'Clásica', 'Pizzas tradicionales con ingredientes estándar'),
(2, 'Especial', 'Especialidades de la casa con combinaciones únicas'),
(3, 'Vegetariana', 'Opciones 100% vegetarianas con vegetales frescos'),
(4, 'Gourmet', 'Pizzas con ingredientes premium y quesos madurados');

INSERT INTO `tamaños` (`id`, `nombre`, `multiplicador_precio`) VALUES
(1, 'Personal', 1.00),
(2, 'Mediana', 1.35),
(3, 'Familiar', 1.70);

INSERT INTO `metodos_pago` (`id`, `nombre`) VALUES
(1, 'Efectivo'),
(2, 'Tarjeta de Crédito/Débito'),
(3, 'Aplicación Móvil (Nequi/Daviplata)');

INSERT INTO `estados_pedido` (`id`, `nombre`) VALUES
(1, 'Pendiente'),
(2, 'En preparación'),
(3, 'Entregado'),
(4, 'Cancelado');

-- Ingredientes
INSERT INTO `ingredientes` (`id`, `nombre`, `stock_actual`, `stock_minimo`, `costo_unitario`, `unidad_medida`) VALUES
(1, 'Masa de Pizza Base', 150.00, 30.00, 1200.00, 'unidades'),
(2, 'Salsa de Tomate San Marzano', 45.00, 10.00, 800.00, 'litros'),
(3, 'Queso Mozzarella', 35.00, 8.00, 15000.00, 'kg'),
(4, 'Pepperoni Italiano', 18.00, 5.00, 22000.00, 'kg'),
(5, 'Jamón Premium', 12.00, 4.00, 16000.00, 'kg'),
(6, 'Piña Calada', 10.00, 3.00, 7000.00, 'kg'),
(7, 'Champiñones Frescos', 2.50, 6.00, 12000.00, 'kg'),
(8, 'Pimentón Verde/Rojo', 8.00, 3.00, 4500.00, 'kg'),
(9, 'Aceitunas Negras', 1.80, 4.00, 18000.00, 'kg'),
(10, 'Tocineta Ahumada', 14.00, 5.00, 25000.00, 'kg'),
(11, 'Pollo Desmechado', 3.00, 7.00, 14000.00, 'kg');

-- Pizzas
INSERT INTO `pizzas` (`id`, `id_categoria`, `nombre`, `precio_base`, `disponible`) VALUES
(1, 1, 'Margarita Tradicional', 24000.00, 1),
(2, 1, 'Pepperoni Lovers', 28000.00, 1),
(3, 2, 'Hawaiana Don Piccolo', 30000.00, 1),
(4, 3, 'Vegetariana Suprema', 29000.00, 1),
(5, 2, 'Carnes y Tocineta', 36000.00, 1),
(6, 4, 'Pollo y Champiñones Gourmet', 34000.00, 1);

-- Recetas
INSERT INTO `receta_pizza` (`id_pizza`, `id_ingrediente`, `cantidad_requerida`) VALUES
(1, 1, 1.00), (1, 2, 0.15), (1, 3, 0.20),
(2, 1, 1.00), (2, 2, 0.15), (2, 3, 0.20), (2, 4, 0.15),
(3, 1, 1.00), (3, 2, 0.15), (3, 3, 0.20), (3, 5, 0.12), (3, 6, 0.15),
(4, 1, 1.00), (4, 2, 0.15), (4, 3, 0.15), (4, 7, 0.10), (4, 8, 0.10), (4, 9, 0.05),
(5, 1, 1.00), (5, 2, 0.15), (5, 3, 0.25), (5, 4, 0.10), (5, 5, 0.10), (5, 10, 0.12),
(6, 1, 1.00), (6, 2, 0.15), (6, 3, 0.20), (6, 7, 0.12), (6, 11, 0.15);

-- Historial Precios
INSERT INTO `historial_precios` (`id`, `id_pizza`, `precio_anterior`, `precio_nuevo`, `fecha_cambio`) VALUES
(1, 1, 22000.00, 24000.00, '2026-06-01 08:00:00'),
(2, 3, 28000.00, 30000.00, '2026-06-01 08:00:00'),
(3, 5, 34000.00, 36000.00, '2026-07-01 08:00:00');

-- Pedidos
INSERT INTO `pedidos` (`id`, `id_cliente`, `id_estado`, `fecha_hora`, `total`) VALUES
(1, 1, 3, '2026-08-01 19:10:00', 40500.00),
(2, 1, 3, '2026-08-05 20:15:00', 32400.00),
(3, 1, 3, '2026-08-10 13:00:00', 48600.00),
(4, 1, 3, '2026-08-14 21:00:00', 37800.00),
(5, 1, 3, '2026-08-18 19:45:00', 61200.00),
(6, 1, 3, '2026-08-22 20:30:00', 40500.00),
(7, 2, 3, '2026-08-02 18:30:00', 51000.00),
(8, 2, 3, '2026-08-12 20:00:00', 32400.00),
(9, 3, 3, '2026-08-03 12:30:00', 45900.00),
(10, 4, 3, '2026-08-08 19:20:00', 61200.00),
(11, 5, 3, '2026-08-15 21:10:00', 39150.00),
(12, 6, 3, '2026-08-16 13:15:00', 32400.00),
(13, 7, 3, '2026-08-19 20:40:00', 48600.00),
(14, 8, 2, '2026-08-25 11:30:00', 37800.00),
(15, 9, 1, '2026-08-25 11:45:00', 51000.00),
(16, 10, 4, '2026-08-20 18:00:00', 32400.00);

-- Detalles Pedido
INSERT INTO `detalles_pedido` (`id`, `id_pedido`, `id_pizza`, `id_tamanio`, `cantidad`, `precio_unitario`, `subtotal`) VALUES
(1, 1, 3, 2, 1, 40500.00, 40500.00),
(2, 2, 1, 2, 1, 32400.00, 32400.00),
(3, 3, 2, 3, 1, 47600.00, 47600.00),
(4, 4, 2, 2, 1, 37800.00, 37800.00),
(5, 5, 5, 2, 1, 48600.00, 48600.00),
(6, 6, 3, 2, 1, 40500.00, 40500.00),
(7, 7, 5, 1, 1, 36000.00, 36000.00),
(8, 8, 1, 2, 1, 32400.00, 32400.00),
(9, 9, 6, 2, 1, 45900.00, 45900.00),
(10, 10, 5, 3, 1, 61200.00, 61200.00),
(11, 11, 4, 2, 1, 39150.00, 39150.00),
(12, 12, 1, 2, 1, 32400.00, 32400.00),
(13, 13, 5, 2, 1, 48600.00, 48600.00),
(14, 14, 2, 2, 1, 37800.00, 37800.00),
(15, 15, 3, 3, 1, 51000.00, 51000.00),
(16, 16, 1, 2, 1, 32400.00, 32400.00);

-- Domicilios
INSERT INTO `domicilios` (`id`, `id_pedido`, `id_repartidor`, `hora_salida`, `hora_entrega`, `distancia_km`, `costo_envio`) VALUES
(1, 1, 13, '2026-08-01 19:25:00', '2026-08-01 19:50:00', 3.50, 5000.00),
(2, 2, 14, '2026-08-05 20:30:00', '2026-08-05 20:52:00', 2.10, 4000.00),
(3, 3, 14, '2026-08-10 13:15:00', '2026-08-10 13:40:00', 2.80, 4000.00),
(4, 4, 15, '2026-08-14 21:15:00', '2026-08-14 21:45:00', 5.20, 7000.00),
(5, 5, 12, '2026-08-18 20:00:00', '2026-08-18 20:35:00', 4.10, 6000.00),
(6, 6, 13, '2026-08-22 20:45:00', '2026-08-22 21:08:00', 1.90, 4000.00),
(7, 7, 14, '2026-08-02 18:45:00', '2026-08-02 19:10:00', 2.50, 4000.00),
(8, 8, 14, '2026-08-12 20:15:00', '2026-08-12 20:38:00', 2.20, 4000.00),
(9, 9, 14, '2026-08-03 12:45:00', '2026-08-03 13:12:00', 3.10, 5000.00),
(10, 10, 15, '2026-08-08 19:35:00', '2026-08-08 20:10:00', 6.00, 8000.00),
(11, 11, 12, '2026-08-15 21:25:00', '2026-08-15 21:50:00', 3.80, 5000.00),
(12, 12, 12, '2026-08-16 13:30:00', '2026-08-16 13:55:00', 3.00, 5000.00),
(13, 13, 14, '2026-08-19 20:55:00', '2026-08-19 21:20:00', 2.70, 4000.00);

-- Pagos
INSERT INTO `pagos` (`id`, `id_pedido`, `id_metodo_pago`, `monto`, `fecha_pago`) VALUES
(1, 1, 3, 40500.00, '2026-08-01 19:10:00'),
(2, 2, 1, 32400.00, '2026-08-05 20:52:00'),
(3, 3, 2, 48600.00, '2026-08-10 13:00:00'),
(4, 4, 3, 37800.00, '2026-08-14 21:00:00'),
(5, 5, 2, 61200.00, '2026-08-18 19:45:00'),
(6, 6, 1, 40500.00, '2026-08-22 21:08:00'),
(7, 7, 2, 51000.00, '2026-08-02 18:30:00'),
(8, 8, 3, 32400.00, '2026-08-12 20:00:00'),
(9, 9, 1, 45900.00, '2026-08-03 13:12:00'),
(10, 10, 2, 61200.00, '2026-08-08 19:20:00'),
(11, 11, 3, 39150.00, '2026-08-15 21:10:00'),
(12, 12, 1, 32400.00, '2026-08-16 13:55:00'),
(13, 13, 2, 48600.00, '2026-08-19 20:40:00');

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