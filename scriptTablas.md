-- MySQL Workbench Forward Engineering

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- -----------------------------------------------------
-- Schema mydb
-- -----------------------------------------------------
-- -----------------------------------------------------
-- Schema pizzeria_don_piccolo
-- -----------------------------------------------------
DROP SCHEMA IF EXISTS `pizzeria_don_piccolo` ;

-- -----------------------------------------------------
-- Schema pizzeria_don_piccolo
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `pizzeria_don_piccolo` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci ;
USE `pizzeria_don_piccolo` ;

-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`persona`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`persona` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`persona` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(45) NOT NULL,
  `telefono` VARCHAR(45) NOT NULL,
  `direccion` VARCHAR(45) NOT NULL,
  `email` VARCHAR(45) NOT NULL,
  PRIMARY KEY (`id`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`clientes`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`clientes` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`clientes` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `fecha_registro` DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `id`
    FOREIGN KEY (`id`)
    REFERENCES `pizzeria_don_piccolo`.`persona` (`id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`repartidores`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`repartidores` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`repartidores` (
  `id_repartidor` INT NOT NULL AUTO_INCREMENT,
  `zona_asignada` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`id_repartidor`),
  CONSTRAINT `id_r`
    FOREIGN KEY (`id_repartidor`)
    REFERENCES `pizzeria_don_piccolo`.`persona` (`id`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`categorias_pizza`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`categorias_pizza` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`categorias_pizza` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(50) NOT NULL,
  `descripcion` TEXT NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`tamaños`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`tamaños` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`tamaños` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(30) NOT NULL,
  `multiplicador_precio` DECIMAL(3,2) NOT NULL DEFAULT 1.00,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`ingredientes`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`ingredientes` ;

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


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`metodos_pago`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`metodos_pago` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`metodos_pago` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`estados_pedido`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`estados_pedido` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`estados_pedido` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`pizzas`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`pizzas` ;

CREATE TABLE IF NOT EXISTS `pizzeria_don_piccolo`.`pizzas` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `id_categoria` INT NOT NULL,
  `nombre` VARCHAR(80) NOT NULL,
  `precio_base` DECIMAL(10,2) NOT NULL,
  `disponible` TINYINT NULL DEFAULT TRUE,
  PRIMARY KEY (`id`),
  UNIQUE INDEX (`nombre` ASC) VISIBLE,
  INDEX (`id_categoria` ASC) VISIBLE,
  CONSTRAINT ``
    FOREIGN KEY (`id_categoria`)
    REFERENCES `pizzeria_don_piccolo`.`categorias_pizza` (`id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`receta_pizza`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`receta_pizza` ;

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


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`historial_precios`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`historial_precios` ;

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


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`pedidos`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`pedidos` ;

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


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`detalles_pedido`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`detalles_pedido` ;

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


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`domicilios`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`domicilios` ;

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


-- -----------------------------------------------------
-- Table `pizzeria_don_piccolo`.`pagos`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `pizzeria_don_piccolo`.`pagos` ;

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



