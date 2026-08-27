# 🍕 Pizzería Don Piccolo - Sistema de Base de Datos

Sistema relacional de gestión desarrollado en MySQL para automatizar la operación logística, control de inventario en tiempo real, facturación y análisis financiero de la **Pizzería Don Piccolo**.

---

## 🚀 Características Principales

* **Control de Inventario Automático:** Descuento en tiempo real de insumos según la receta técnica de cada pizza vendida.
* **Facturación Inteligente:** Cálculo automatizado del valor total de órdenes sumando ítems, costo de domicilio e Impoconsumo/IVA (8%).
* **Gestión Logística de Flota:** Monitoreo de disponibilidad de repartidores y actualización de estados de entrega.
* **Auditoría Financiera:** Historial automático de modificaciones en los precios base de los productos.
* **Reportería y Analítica:** Vistas optimizadas para clientes frecuentes, métricas de repartidores y alertas de insumos faltantes.

---

## 📐 Estructura de la Base de Datos

El modelo relacional se compone de 13 tablas organizadas en 4 módulos operativos:

* **Gestión de Usuarios:** `persona`, `clientes`, `repartidores`.
* **Catálogo y Recetario:** `pizzas`, `categorias_pizza`, `tamaños`, `ingredientes`, `receta_pizza`.
* **Ventas y Facturación:** `pedidos`, `detalles_pedido`, `pagos`, `metodos_pago`, `estados_pedido`, `historial_precios`.
* **Logística:** `domicilios`.

---

## ⚙️ Lógica Programada (Objetos de Base de Datos)

### 🧮 Funciones (`fn_`)

* `fn_calcular_total_pedido(p_id_pedido)`: Retorna el monto final a cobrar consolidando productos, tarifa de envío e impuestos.
* `fn_ganancia_neta_diaria(p_fecha)`: Retorna la utilidad neta diaria restando el costo unitario de ingredientes consumidos a las ventas totales.

### ⚙️ Procedimientos Almacenados (`sp_`)

* `sp_marcar_pedido_entregado(p_id_domicilio, p_hora_entrega)`: Registra la hora de llegada de un domicilio y actualiza el estado del pedido a *Entregado*.

### ⚡ Triggers (`trg_`)

* `trg_descontar_stock_ingredientes`: Descuenta del inventario los ingredientes requeridos multiplicados por la cantidad de pizzas ordenadas (`AFTER INSERT` en `detalles_pedido`).
* `trg_auditoria_precio_pizza`: Guarda en `historial_precios` el valor anterior, nuevo y fecha ante cualquier cambio de tarifa (`BEFORE UPDATE` en `pizzas`).
* `trg_liberar_repartidor`: Marca al repartidor como disponible (`disponible = 1`) inmediatamente al finalizar una entrega (`AFTER UPDATE` en `domicilios`).

### 👁️ Vistas (`vw_`)

* `vw_resumen_pedidos_cliente`: Acumulado de pedidos y total gastado por cliente.
* `vw_desempeno_repartidores`: Historial de entregas realizadas y promedio de tiempo por zona en minutos.
* `vw_stock_ingredientes_critico`: Alerta temprana de insumos con stock por debajo del mínimo permitido.

---

## 🛠️ Requisitos e Instalación

1. **Requisitos:** MySQL Server 8.0+ / MySQL Workbench.
2. **Despliegue:**
* Ejecutar el script de estructura DDL y datos iniciales DML.
* Ejecutar el script de **Funciones**, **Procedimientos** y **Triggers**.
* Crear las **Vistas** de consulta.


3. **Verificación:** Correr el bloque de consultas comunes para probar la reactividad de los disparadores y funciones.
