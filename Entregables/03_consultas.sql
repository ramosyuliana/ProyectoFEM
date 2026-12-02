-- =====================================================================
-- FEM - Fondo de Empleados  |  SENA - ADSO
-- 03_consultas.sql : consultas de la sección 6.2 del taller y de apoyo
-- Está en sql/consultas/ para que Docker NO la ejecute al iniciar la BD.
-- Ejecutar manualmente: mysql -u root -p fem < sql/consultas/03_consultas.sql
-- =====================================================================
USE fem;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;   -- evita conflicto de collation con las variables @

-- ---------------------------------------------------------------------
-- C1. Empleados con el total de sus cuotas mensuales y el porcentaje que
--     representan de su salario. Se cuentan los préstamos vigentes
--     (solicitado, aprobado, en_pago), igual que la regla RN-05.
--     Se muestra también el porcentaje incluyendo el aporte (RN-05: <= 50 %).
-- ---------------------------------------------------------------------
SELECT e.id_empleado,
       CONCAT(e.nombres, ' ', e.apellidos)                       AS empleado,
       e.salario,
       COALESCE(SUM(p.cuota_mensual), 0)                         AS total_cuotas,
       ROUND(COALESCE(SUM(p.cuota_mensual), 0) / e.salario * 100, 2) AS pct_cuotas_salario,
       COALESCE(a.aporte_mensual, 0)                             AS aporte_mensual,
       ROUND((COALESCE(SUM(p.cuota_mensual), 0) + COALESCE(a.aporte_mensual, 0))
             / e.salario * 100, 2)                               AS pct_endeudamiento_rn05
FROM empleado e
LEFT JOIN afiliacion a ON a.id_empleado = e.id_empleado
LEFT JOIN prestamo   p ON p.id_empleado = e.id_empleado
                      AND p.estado IN ('solicitado', 'aprobado', 'en_pago')
GROUP BY e.id_empleado, e.nombres, e.apellidos, e.salario, a.aporte_mensual
ORDER BY pct_endeudamiento_rn05 DESC;

-- ---------------------------------------------------------------------
-- C2. Total de descuentos por nómina de un período, por empleado.
--     Cambie el valor de @periodo (formato AAAA-MM).
-- ---------------------------------------------------------------------
SET @periodo = '2026-10';

SELECT e.id_empleado,
       CONCAT(e.nombres, ' ', e.apellidos)                                   AS empleado,
       SUM(CASE WHEN d.concepto = 'aporte' THEN d.valor ELSE 0 END)          AS aporte_fondo,
       SUM(CASE WHEN d.concepto = 'cuota'  THEN d.valor ELSE 0 END)          AS cuotas_prestamos,
       SUM(d.valor)                                                          AS total_descuento
FROM descuento_nomina d
JOIN empleado e ON e.id_empleado = d.id_empleado
WHERE d.periodo = @periodo
GROUP BY e.id_empleado, e.nombres, e.apellidos
ORDER BY empleado;

-- Total recaudado en el período (RF-22)
SELECT @periodo AS periodo, SUM(valor) AS total_recaudado
FROM descuento_nomina
WHERE periodo = @periodo;

-- ---------------------------------------------------------------------
-- C3. Préstamos aprobados (con las dos firmas) y préstamos pendientes de firma.
--     Un código reenviado deja filas 'vencido'; solo cuentan las 'firmado'.
-- ---------------------------------------------------------------------
SELECT p.id_prestamo,
       CONCAT(e.nombres, ' ', e.apellidos)  AS empleado,
       tp.nombre                            AS tipo,
       p.monto,
       p.estado,
       MAX(CASE WHEN f.firmante = 'empleado' AND f.estado = 'firmado' THEN 1 ELSE 0 END) AS firma_empleado,
       MAX(CASE WHEN f.firmante = 'gerente'  AND f.estado = 'firmado' THEN 1 ELSE 0 END) AS firma_gerente,
       CASE
         WHEN MAX(CASE WHEN f.firmante = 'empleado' AND f.estado = 'firmado' THEN 1 ELSE 0 END) = 1
          AND MAX(CASE WHEN f.firmante = 'gerente'  AND f.estado = 'firmado' THEN 1 ELSE 0 END) = 1
         THEN 'CON LAS DOS FIRMAS'
         ELSE 'PENDIENTE DE FIRMA'
       END AS situacion_firmas
FROM prestamo p
JOIN empleado e        ON e.id_empleado = p.id_empleado
JOIN tipo_prestamo tp  ON tp.id_tipo    = p.id_tipo
LEFT JOIN firma f      ON f.doc_tipo = 'prestamo' AND f.referencia_id = p.id_prestamo
GROUP BY p.id_prestamo, e.nombres, e.apellidos, tp.nombre, p.monto, p.estado
ORDER BY situacion_firmas, p.id_prestamo;

-- ---------------------------------------------------------------------
-- C4. Total recaudado por tipo de préstamo (cuotas descontadas por nómina).
-- ---------------------------------------------------------------------
SELECT tp.nombre                    AS tipo_prestamo,
       COUNT(d.id_descuento)        AS cuotas_descontadas,
       COALESCE(SUM(d.valor), 0)    AS total_recaudado
FROM tipo_prestamo tp
LEFT JOIN prestamo p          ON p.id_tipo = tp.id_tipo
LEFT JOIN descuento_nomina d  ON d.id_prestamo = p.id_prestamo AND d.concepto = 'cuota'
GROUP BY tp.id_tipo, tp.nombre
ORDER BY total_recaudado DESC;

-- =====================================================================
-- CONSULTAS DE APOYO (reportes y estado de cuenta)
-- =====================================================================

-- RF-23: préstamos por tipo y estado
SELECT tp.nombre AS tipo, p.estado, COUNT(*) AS cantidad, SUM(p.monto) AS monto_total
FROM prestamo p
JOIN tipo_prestamo tp ON tp.id_tipo = p.id_tipo
GROUP BY tp.nombre, p.estado
ORDER BY tp.nombre, p.estado;

-- RF-07: estado de cuenta de un afiliado (cambie el id)
SET @id_empleado = 2;

SELECT CONCAT(e.nombres, ' ', e.apellidos) AS afiliado,
       a.fecha_afiliacion, a.aporte_mensual, a.saldo_ahorro
FROM afiliacion a
JOIN empleado e ON e.id_empleado = a.id_empleado
WHERE a.id_empleado = @id_empleado;

SELECT p.id_prestamo, tp.nombre AS tipo, p.monto, p.cuota_mensual, p.estado,
       SUM(CASE WHEN pp.estado = 'pagada'    THEN 1 ELSE 0 END) AS cuotas_pagadas,
       SUM(CASE WHEN pp.estado = 'pendiente' THEN 1 ELSE 0 END) AS cuotas_pendientes
FROM prestamo p
JOIN tipo_prestamo tp ON tp.id_tipo = p.id_tipo
JOIN plan_pago pp     ON pp.id_prestamo = p.id_prestamo
WHERE p.id_empleado = @id_empleado
  AND p.estado IN ('solicitado', 'aprobado', 'en_pago')
GROUP BY p.id_prestamo, tp.nombre, p.monto, p.cuota_mensual, p.estado;

-- RF-11: plan de pagos de un préstamo (cambie el id)
SELECT numero, fecha_vencimiento, valor_cuota, interes, abono_capital, saldo, estado
FROM plan_pago
WHERE id_prestamo = 1
ORDER BY numero;

-- RF-24: bloque de firmas de un préstamo para el PDF
SELECT firmante, nombre_firmante, firmado_el, codigo_otp
FROM firma
WHERE doc_tipo = 'prestamo' AND referencia_id = 1 AND estado = 'firmado'
ORDER BY firmado_el;
