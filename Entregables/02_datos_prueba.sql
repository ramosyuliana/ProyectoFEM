-- =====================================================================
-- FEM - Fondo de Empleados  |  SENA - ADSO
-- 02_datos_prueba.sql : datos de prueba (ejecutar después de 01_estructura.sql)
-- Los celulares son FICTICIOS. Para probar CallMeBot con un envío real,
-- cambie el celular de un empleado/usuario por el suyo (formato 57XXXXXXXXXX).
-- Las cuotas y el plan de pagos se calcularon con la fórmula del sistema francés.
-- =====================================================================
USE fem;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- Cargos (salario sugerido)
-- ---------------------------------------------------------------------
INSERT INTO cargo (id_cargo, nombre, salario) VALUES
(1, 'Gerente General',            12000000.00),
(2, 'Desarrollador Senior',        7000000.00),
(3, 'Analista de Software',        4500000.00),
(4, 'Disenador UX',                4000000.00),
(5, 'Analista de Recursos Humanos',3500000.00),
(6, 'Contador',                    4200000.00),
(7, 'Soporte Tecnico',             2800000.00);

-- ---------------------------------------------------------------------
-- Tipos de préstamo (valores del taller; tasa mensual en %)
-- ---------------------------------------------------------------------
INSERT INTO tipo_prestamo (id_tipo, nombre, monto_max, plazo_max, tasa) VALUES
(1, 'Vehiculo',  80000000.00, 60, 1.20),
(2, 'Libre',     20000000.00, 36, 1.80),
(3, 'Educativo', 15000000.00, 48, 0.90),
(4, 'Libranza',  10000000.00, 24, 1.50);

-- ---------------------------------------------------------------------
-- Usuarios del fondo (gerente y responsable)
-- ---------------------------------------------------------------------
INSERT INTO usuario (id_usuario, nombre, celular, correo, rol) VALUES
(1, 'Camila Sofia Benitez Arevalo', '573200000001', 'gerente@fem.test',     'gerente'),
(2, 'Hernan Dario Cely Pardo',      '573200000002', 'responsable@fem.test', 'responsable');

-- ---------------------------------------------------------------------
-- Empleados (8): el 7 NO está afiliado y el 8 está INACTIVO,
-- para probar RN-02 (solo activo y afiliado puede pedir préstamo).
-- ---------------------------------------------------------------------
INSERT INTO empleado (id_empleado, documento, nombres, apellidos, celular, correo, direccion, fecha_nacimiento, cargo_id, salario, activo) VALUES
(1, '1050123456', 'Carlos Andres',    'Perez Gomez',     '573101110001', 'carlos.perez@fem.test',   'Calle 10 # 5-20, Tunja',        '1988-03-14', 2, 7000000.00, TRUE),
(2, '1050234567', 'Maria Fernanda',   'Rojas Diaz',      '573102220002', 'maria.rojas@fem.test',    'Carrera 7 # 12-45, Tunja',      '1992-07-22', 3, 4500000.00, TRUE),
(3, '1050345678', 'Juan Camilo',      'Martinez Silva',  '573103330003', 'juan.martinez@fem.test',  'Avenida Norte # 30-10, Tunja',  '1995-11-02', 7, 2800000.00, TRUE),
(4, '1050456789', 'Laura Valentina',  'Castro Ruiz',     '573104440004', 'laura.castro@fem.test',   'Calle 20 # 8-33, Duitama',      '1990-05-30', 4, 4000000.00, TRUE),
(5, '1050567890', 'Andres Felipe',    'Torres Vargas',   '573105550005', 'andres.torres@fem.test',  'Carrera 9 # 15-60, Sogamoso',   '1987-09-18', 5, 3500000.00, TRUE),
(6, '1050678901', 'Diana Carolina',   'Herrera Mora',    '573106660006', 'diana.herrera@fem.test',  'Calle 5 # 3-12, Tunja',         '1991-01-27', 6, 4200000.00, TRUE),
(7, '1050789012', 'Sergio Alejandro', 'Ramirez Ortiz',   '573107770007', 'sergio.ramirez@fem.test', 'Transversal 4 # 9-50, Tunja',   '1998-12-09', 7, 2800000.00, TRUE),
(8, '1050890123', 'Paola Andrea',     'Gutierrez Pinto', '573108880008', 'paola.gutierrez@fem.test','Carrera 11 # 22-18, Tunja',    '1993-04-05', 3, 4500000.00, FALSE);

-- ---------------------------------------------------------------------
-- Afiliaciones (empleados 1 a 6 y 8; el 7 no está afiliado)
-- ---------------------------------------------------------------------
INSERT INTO afiliacion (id_afiliacion, id_empleado, fecha_afiliacion, aporte_mensual, saldo_ahorro) VALUES
(1, 1, '2026-01-15', 200000.00, 0),
(2, 2, '2026-01-15', 150000.00, 0),
(3, 3, '2026-02-01', 100000.00, 0),
(4, 4, '2026-02-01', 120000.00, 0),
(5, 5, '2026-03-01', 100000.00, 0),
(6, 6, '2026-03-01', 130000.00, 0),
(7, 8, '2026-05-01', 150000.00, 0);

-- Aportes históricos de la empleada inactiva (junio y julio)
INSERT INTO aporte (id_afiliacion, periodo, valor, fecha_registro) VALUES
(7, '2026-06', 150000.00, '2026-06-30 08:00:00'),
(7, '2026-07', 150000.00, '2026-07-31 08:00:00');

-- Aportes de septiembre y octubre de los afiliados activos
INSERT INTO aporte (id_afiliacion, periodo, valor, fecha_registro)
SELECT a.id_afiliacion, '2026-09', a.aporte_mensual, '2026-09-30 08:00:00'
FROM afiliacion a JOIN empleado e ON e.id_empleado = a.id_empleado WHERE e.activo = TRUE;

INSERT INTO aporte (id_afiliacion, periodo, valor, fecha_registro)
SELECT a.id_afiliacion, '2026-10', a.aporte_mensual, '2026-10-31 08:00:00'
FROM afiliacion a JOIN empleado e ON e.id_empleado = a.id_empleado WHERE e.activo = TRUE;

-- El saldo de ahorro es la suma de los aportes registrados
UPDATE afiliacion a
SET a.saldo_ahorro = (SELECT COALESCE(SUM(p.valor), 0) FROM aporte p WHERE p.id_afiliacion = a.id_afiliacion);

-- ---------------------------------------------------------------------
-- Préstamos de ejemplo (uno por cada estado relevante) y su plan de pagos
--   1 Libranza  - María   : en_pago   (cuota 1 descontada en octubre)
--   2 Libre     - Laura   : solicitado, falta la firma del empleado
--   3 Educativo - Juan    : en_pago   (cuotas 1 y 2 descontadas)
--   4 Vehiculo  - Carlos  : aprobado  (con las dos firmas, aún sin descuento)
--   5 Libre     - Andrés  : solicitado, firmó el empleado, falta la gerente
-- ---------------------------------------------------------------------
INSERT INTO prestamo (id_prestamo, id_empleado, id_tipo, monto, plazo_meses, tasa, cuota_mensual, descuenta_nomina, estado, fecha_solicitud, fecha_aprobacion) VALUES
(1, 2, 4, 5000000.00, 12, 1.50, 458399.96, 1, 'en_pago', '2026-09-01', '2026-09-02'),
(2, 4, 2, 8000000.00, 24, 1.80, 413446.68, 0, 'solicitado', '2026-11-25', NULL),
(3, 3, 3, 6000000.00, 12, 0.90, 529730.37, 1, 'en_pago', '2026-08-05', '2026-08-06'),
(4, 1, 1, 40000000.00, 48, 1.20, 1101102.08, 1, 'aprobado', '2026-11-10', '2026-11-12'),
(5, 5, 2, 3000000.00, 12, 1.80, 280205.93, 1, 'solicitado', '2026-11-27', NULL);

INSERT INTO plan_pago (id_prestamo, numero, fecha_vencimiento, valor_cuota, interes, abono_capital, saldo, estado) VALUES
(1, 1, '2026-10-31', 458399.96, 75000.00, 383399.96, 4616600.04, 'pendiente'),
(1, 2, '2026-11-30', 458399.96, 69249.00, 389150.96, 4227449.08, 'pendiente'),
(1, 3, '2026-12-31', 458399.96, 63411.74, 394988.22, 3832460.86, 'pendiente'),
(1, 4, '2027-01-31', 458399.96, 57486.91, 400913.05, 3431547.81, 'pendiente'),
(1, 5, '2027-02-28', 458399.96, 51473.22, 406926.74, 3024621.07, 'pendiente'),
(1, 6, '2027-03-31', 458399.96, 45369.32, 413030.64, 2611590.43, 'pendiente'),
(1, 7, '2027-04-30', 458399.96, 39173.86, 419226.10, 2192364.33, 'pendiente'),
(1, 8, '2027-05-31', 458399.96, 32885.46, 425514.50, 1766849.83, 'pendiente'),
(1, 9, '2027-06-30', 458399.96, 26502.75, 431897.21, 1334952.62, 'pendiente'),
(1, 10, '2027-07-31', 458399.96, 20024.29, 438375.67, 896576.95, 'pendiente'),
(1, 11, '2027-08-31', 458399.96, 13448.65, 444951.31, 451625.64, 'pendiente'),
(1, 12, '2027-09-30', 458400.02, 6774.38, 451625.64, 0.00, 'pendiente'),
(2, 1, '2026-12-31', 413446.68, 144000.00, 269446.68, 7730553.32, 'pendiente'),
(2, 2, '2027-01-31', 413446.68, 139149.96, 274296.72, 7456256.60, 'pendiente'),
(2, 3, '2027-02-28', 413446.68, 134212.62, 279234.06, 7177022.54, 'pendiente'),
(2, 4, '2027-03-31', 413446.68, 129186.41, 284260.27, 6892762.27, 'pendiente'),
(2, 5, '2027-04-30', 413446.68, 124069.72, 289376.96, 6603385.31, 'pendiente'),
(2, 6, '2027-05-31', 413446.68, 118860.94, 294585.74, 6308799.57, 'pendiente'),
(2, 7, '2027-06-30', 413446.68, 113558.39, 299888.29, 6008911.28, 'pendiente'),
(2, 8, '2027-07-31', 413446.68, 108160.40, 305286.28, 5703625.00, 'pendiente'),
(2, 9, '2027-08-31', 413446.68, 102665.25, 310781.43, 5392843.57, 'pendiente'),
(2, 10, '2027-09-30', 413446.68, 97071.18, 316375.50, 5076468.07, 'pendiente'),
(2, 11, '2027-10-31', 413446.68, 91376.43, 322070.25, 4754397.82, 'pendiente'),
(2, 12, '2027-11-30', 413446.68, 85579.16, 327867.52, 4426530.30, 'pendiente'),
(2, 13, '2027-12-31', 413446.68, 79677.55, 333769.13, 4092761.17, 'pendiente'),
(2, 14, '2028-01-31', 413446.68, 73669.70, 339776.98, 3752984.19, 'pendiente'),
(2, 15, '2028-02-29', 413446.68, 67553.72, 345892.96, 3407091.23, 'pendiente'),
(2, 16, '2028-03-31', 413446.68, 61327.64, 352119.04, 3054972.19, 'pendiente'),
(2, 17, '2028-04-30', 413446.68, 54989.50, 358457.18, 2696515.01, 'pendiente'),
(2, 18, '2028-05-31', 413446.68, 48537.27, 364909.41, 2331605.60, 'pendiente'),
(2, 19, '2028-06-30', 413446.68, 41968.90, 371477.78, 1960127.82, 'pendiente'),
(2, 20, '2028-07-31', 413446.68, 35282.30, 378164.38, 1581963.44, 'pendiente'),
(2, 21, '2028-08-31', 413446.68, 28475.34, 384971.34, 1196992.10, 'pendiente'),
(2, 22, '2028-09-30', 413446.68, 21545.86, 391900.82, 805091.28, 'pendiente'),
(2, 23, '2028-10-31', 413446.68, 14491.64, 398955.04, 406136.24, 'pendiente'),
(2, 24, '2028-11-30', 413446.69, 7310.45, 406136.24, 0.00, 'pendiente'),
(3, 1, '2026-09-30', 529730.37, 54000.00, 475730.37, 5524269.63, 'pendiente'),
(3, 2, '2026-10-31', 529730.37, 49718.43, 480011.94, 5044257.69, 'pendiente'),
(3, 3, '2026-11-30', 529730.37, 45398.32, 484332.05, 4559925.64, 'pendiente'),
(3, 4, '2026-12-31', 529730.37, 41039.33, 488691.04, 4071234.60, 'pendiente'),
(3, 5, '2027-01-31', 529730.37, 36641.11, 493089.26, 3578145.34, 'pendiente'),
(3, 6, '2027-02-28', 529730.37, 32203.31, 497527.06, 3080618.28, 'pendiente'),
(3, 7, '2027-03-31', 529730.37, 27725.56, 502004.81, 2578613.47, 'pendiente'),
(3, 8, '2027-04-30', 529730.37, 23207.52, 506522.85, 2072090.62, 'pendiente'),
(3, 9, '2027-05-31', 529730.37, 18648.82, 511081.55, 1561009.07, 'pendiente'),
(3, 10, '2027-06-30', 529730.37, 14049.08, 515681.29, 1045327.78, 'pendiente'),
(3, 11, '2027-07-31', 529730.37, 9407.95, 520322.42, 525005.36, 'pendiente'),
(3, 12, '2027-08-31', 529730.41, 4725.05, 525005.36, 0.00, 'pendiente'),
(4, 1, '2026-12-31', 1101102.08, 480000.00, 621102.08, 39378897.92, 'pendiente'),
(4, 2, '2027-01-31', 1101102.08, 472546.78, 628555.30, 38750342.62, 'pendiente'),
(4, 3, '2027-02-28', 1101102.08, 465004.11, 636097.97, 38114244.65, 'pendiente'),
(4, 4, '2027-03-31', 1101102.08, 457370.94, 643731.14, 37470513.51, 'pendiente'),
(4, 5, '2027-04-30', 1101102.08, 449646.16, 651455.92, 36819057.59, 'pendiente'),
(4, 6, '2027-05-31', 1101102.08, 441828.69, 659273.39, 36159784.20, 'pendiente'),
(4, 7, '2027-06-30', 1101102.08, 433917.41, 667184.67, 35492599.53, 'pendiente'),
(4, 8, '2027-07-31', 1101102.08, 425911.19, 675190.89, 34817408.64, 'pendiente'),
(4, 9, '2027-08-31', 1101102.08, 417808.90, 683293.18, 34134115.46, 'pendiente'),
(4, 10, '2027-09-30', 1101102.08, 409609.39, 691492.69, 33442622.77, 'pendiente'),
(4, 11, '2027-10-31', 1101102.08, 401311.47, 699790.61, 32742832.16, 'pendiente'),
(4, 12, '2027-11-30', 1101102.08, 392913.99, 708188.09, 32034644.07, 'pendiente'),
(4, 13, '2027-12-31', 1101102.08, 384415.73, 716686.35, 31317957.72, 'pendiente'),
(4, 14, '2028-01-31', 1101102.08, 375815.49, 725286.59, 30592671.13, 'pendiente'),
(4, 15, '2028-02-29', 1101102.08, 367112.05, 733990.03, 29858681.10, 'pendiente'),
(4, 16, '2028-03-31', 1101102.08, 358304.17, 742797.91, 29115883.19, 'pendiente'),
(4, 17, '2028-04-30', 1101102.08, 349390.60, 751711.48, 28364171.71, 'pendiente'),
(4, 18, '2028-05-31', 1101102.08, 340370.06, 760732.02, 27603439.69, 'pendiente'),
(4, 19, '2028-06-30', 1101102.08, 331241.28, 769860.80, 26833578.89, 'pendiente'),
(4, 20, '2028-07-31', 1101102.08, 322002.95, 779099.13, 26054479.76, 'pendiente'),
(4, 21, '2028-08-31', 1101102.08, 312653.76, 788448.32, 25266031.44, 'pendiente'),
(4, 22, '2028-09-30', 1101102.08, 303192.38, 797909.70, 24468121.74, 'pendiente'),
(4, 23, '2028-10-31', 1101102.08, 293617.46, 807484.62, 23660637.12, 'pendiente'),
(4, 24, '2028-11-30', 1101102.08, 283927.65, 817174.43, 22843462.69, 'pendiente'),
(4, 25, '2028-12-31', 1101102.08, 274121.55, 826980.53, 22016482.16, 'pendiente'),
(4, 26, '2029-01-31', 1101102.08, 264197.79, 836904.29, 21179577.87, 'pendiente'),
(4, 27, '2029-02-28', 1101102.08, 254154.93, 846947.15, 20332630.72, 'pendiente'),
(4, 28, '2029-03-31', 1101102.08, 243991.57, 857110.51, 19475520.21, 'pendiente'),
(4, 29, '2029-04-30', 1101102.08, 233706.24, 867395.84, 18608124.37, 'pendiente'),
(4, 30, '2029-05-31', 1101102.08, 223297.49, 877804.59, 17730319.78, 'pendiente'),
(4, 31, '2029-06-30', 1101102.08, 212763.84, 888338.24, 16841981.54, 'pendiente'),
(4, 32, '2029-07-31', 1101102.08, 202103.78, 898998.30, 15942983.24, 'pendiente'),
(4, 33, '2029-08-31', 1101102.08, 191315.80, 909786.28, 15033196.96, 'pendiente'),
(4, 34, '2029-09-30', 1101102.08, 180398.36, 920703.72, 14112493.24, 'pendiente'),
(4, 35, '2029-10-31', 1101102.08, 169349.92, 931752.16, 13180741.08, 'pendiente'),
(4, 36, '2029-11-30', 1101102.08, 158168.89, 942933.19, 12237807.89, 'pendiente'),
(4, 37, '2029-12-31', 1101102.08, 146853.69, 954248.39, 11283559.50, 'pendiente'),
(4, 38, '2030-01-31', 1101102.08, 135402.71, 965699.37, 10317860.13, 'pendiente'),
(4, 39, '2030-02-28', 1101102.08, 123814.32, 977287.76, 9340572.37, 'pendiente'),
(4, 40, '2030-03-31', 1101102.08, 112086.87, 989015.21, 8351557.16, 'pendiente'),
(4, 41, '2030-04-30', 1101102.08, 100218.69, 1000883.39, 7350673.77, 'pendiente'),
(4, 42, '2030-05-31', 1101102.08, 88208.09, 1012893.99, 6337779.78, 'pendiente'),
(4, 43, '2030-06-30', 1101102.08, 76053.36, 1025048.72, 5312731.06, 'pendiente'),
(4, 44, '2030-07-31', 1101102.08, 63752.77, 1037349.31, 4275381.75, 'pendiente'),
(4, 45, '2030-08-31', 1101102.08, 51304.58, 1049797.50, 3225584.25, 'pendiente'),
(4, 46, '2030-09-30', 1101102.08, 38707.01, 1062395.07, 2163189.18, 'pendiente'),
(4, 47, '2030-10-31', 1101102.08, 25958.27, 1075143.81, 1088045.37, 'pendiente'),
(4, 48, '2030-11-30', 1101101.91, 13056.54, 1088045.37, 0.00, 'pendiente'),
(5, 1, '2027-01-31', 280205.93, 54000.00, 226205.93, 2773794.07, 'pendiente'),
(5, 2, '2027-02-28', 280205.93, 49928.29, 230277.64, 2543516.43, 'pendiente'),
(5, 3, '2027-03-31', 280205.93, 45783.30, 234422.63, 2309093.80, 'pendiente'),
(5, 4, '2027-04-30', 280205.93, 41563.69, 238642.24, 2070451.56, 'pendiente'),
(5, 5, '2027-05-31', 280205.93, 37268.13, 242937.80, 1827513.76, 'pendiente'),
(5, 6, '2027-06-30', 280205.93, 32895.25, 247310.68, 1580203.08, 'pendiente'),
(5, 7, '2027-07-31', 280205.93, 28443.66, 251762.27, 1328440.81, 'pendiente'),
(5, 8, '2027-08-31', 280205.93, 23911.93, 256294.00, 1072146.81, 'pendiente'),
(5, 9, '2027-09-30', 280205.93, 19298.64, 260907.29, 811239.52, 'pendiente'),
(5, 10, '2027-10-31', 280205.93, 14602.31, 265603.62, 545635.90, 'pendiente'),
(5, 11, '2027-11-30', 280205.93, 9821.45, 270384.48, 275251.42, 'pendiente'),
(5, 12, '2027-12-31', 280205.95, 4954.53, 275251.42, 0.00, 'pendiente');

-- ---------------------------------------------------------------------
-- Firmas de los préstamos (OTP ficticios)
-- ---------------------------------------------------------------------
INSERT INTO firma (doc_tipo, referencia_id, firmante, nombre_firmante, celular_destino, codigo_otp, enviado_el, firmado_el, estado, intentos_fallidos) VALUES
-- Préstamo 1: dos firmas -> aprobado
('prestamo', 1, 'empleado', 'Maria Fernanda Rojas Diaz',      '573102220002', '482913', '2026-09-01 10:00:00', '2026-09-01 10:03:41', 'firmado', 0),
('prestamo', 1, 'gerente',  'Camila Sofia Benitez Arevalo',   '573200000001', '715204', '2026-09-01 10:03:42', '2026-09-02 08:15:10', 'firmado', 1),
-- Préstamo 2: el empleado aún no firma (código pendiente)
('prestamo', 2, 'empleado', 'Laura Valentina Castro Ruiz',   '573104440004', '337765', '2026-11-25 15:30:00', NULL, 'pendiente', 0),
-- Préstamo 3: dos firmas -> aprobado
('prestamo', 3, 'empleado', 'Juan Camilo Martinez Silva',     '573103330003', '120948', '2026-08-05 09:00:00', '2026-08-05 09:02:20', 'firmado', 0),
('prestamo', 3, 'gerente',  'Camila Sofia Benitez Arevalo',   '573200000001', '905512', '2026-08-05 09:02:21', '2026-08-06 07:50:33', 'firmado', 0),
-- Préstamo 4: dos firmas -> aprobado
('prestamo', 4, 'empleado', 'Carlos Andres Perez Gomez',      '573101110001', '660371', '2026-11-10 14:00:00', '2026-11-10 14:04:05', 'firmado', 0),
('prestamo', 4, 'gerente',  'Camila Sofia Benitez Arevalo',   '573200000001', '248830', '2026-11-10 14:04:06', '2026-11-12 09:12:47', 'firmado', 0),
-- Préstamo 5: firmó el empleado; la gerente tiene un código vencido y uno nuevo pendiente
('prestamo', 5, 'empleado', 'Andres Felipe Torres Vargas',    '573105550005', '591047', '2026-11-27 11:00:00', '2026-11-27 11:01:50', 'firmado', 0),
('prestamo', 5, 'gerente',  'Camila Sofia Benitez Arevalo',   '573200000001', '873019', '2026-11-27 11:01:51', NULL, 'vencido', 3),
('prestamo', 5, 'gerente',  'Camila Sofia Benitez Arevalo',   '573200000001', '402689', '2026-11-27 11:20:00', NULL, 'pendiente', 0);

-- ---------------------------------------------------------------------
-- Actualizaciones de datos con firma (RF-13 a RF-16)
-- ---------------------------------------------------------------------
INSERT INTO actualizacion_datos (id_actualizacion, id_empleado, id_usuario, datos_nuevos, estado, fecha_solicitud, fecha_aplicacion) VALUES
(1, 2, 2, JSON_OBJECT('correo', 'maria.rojas@fem.test', 'direccion', 'Carrera 7 # 12-45, Tunja'), 'firmada',   '2026-10-05 09:00:00', '2026-10-05 09:04:12'),
(2, 6, 2, JSON_OBJECT('direccion', 'Calle 8 # 4-20, Tunja'),                                       'pendiente', '2026-11-30 16:00:00', NULL);

INSERT INTO firma (doc_tipo, referencia_id, firmante, nombre_firmante, celular_destino, codigo_otp, enviado_el, firmado_el, estado, intentos_fallidos) VALUES
('actualizacion_datos', 1, 'empleado', 'Maria Fernanda Rojas Diaz', '573102220002', '314159', '2026-10-05 09:00:01', '2026-10-05 09:04:12', 'firmado',   0),
('actualizacion_datos', 2, 'empleado', 'Diana Carolina Herrera Mora','573106660006', '271828', '2026-11-30 16:00:01', NULL,                  'pendiente', 0);

-- ---------------------------------------------------------------------
-- Descuentos por nómina de septiembre y octubre de 2026 (RN-09: solo
-- préstamos aprobados) y cuotas del plan marcadas como pagadas.
-- ---------------------------------------------------------------------
-- Aportes (solo empleados activos y afiliados)
INSERT INTO descuento_nomina (id_empleado, id_prestamo, id_plan, periodo, concepto, valor, fecha_generacion)
SELECT a.id_empleado, NULL, NULL, '2026-09', 'aporte', a.aporte_mensual, '2026-09-28 18:00:00'
FROM afiliacion a JOIN empleado e ON e.id_empleado = a.id_empleado WHERE e.activo = TRUE;

INSERT INTO descuento_nomina (id_empleado, id_prestamo, id_plan, periodo, concepto, valor, fecha_generacion)
SELECT a.id_empleado, NULL, NULL, '2026-10', 'aporte', a.aporte_mensual, '2026-10-28 18:00:00'
FROM afiliacion a JOIN empleado e ON e.id_empleado = a.id_empleado WHERE e.activo = TRUE;

-- Cuotas: septiembre -> préstamo 3 cuota 1 | octubre -> préstamo 1 cuota 1 y préstamo 3 cuota 2
INSERT INTO descuento_nomina (id_empleado, id_prestamo, id_plan, periodo, concepto, valor, fecha_generacion)
SELECT p.id_empleado, pp.id_prestamo, pp.id_plan, '2026-09', 'cuota', pp.valor_cuota, '2026-09-28 18:00:00'
FROM plan_pago pp JOIN prestamo p ON p.id_prestamo = pp.id_prestamo
WHERE pp.id_prestamo = 3 AND pp.numero = 1;

INSERT INTO descuento_nomina (id_empleado, id_prestamo, id_plan, periodo, concepto, valor, fecha_generacion)
SELECT p.id_empleado, pp.id_prestamo, pp.id_plan, '2026-10', 'cuota', pp.valor_cuota, '2026-10-28 18:00:00'
FROM plan_pago pp JOIN prestamo p ON p.id_prestamo = pp.id_prestamo
WHERE (pp.id_prestamo = 1 AND pp.numero = 1) OR (pp.id_prestamo = 3 AND pp.numero = 2);

UPDATE plan_pago SET estado = 'pagada'
WHERE id_plan IN (SELECT id_plan FROM descuento_nomina WHERE id_plan IS NOT NULL);
