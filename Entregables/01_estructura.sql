-- =====================================================================
-- FEM - Fondo de Empleados  |  SENA - ADSO
-- 01_estructura.sql : creación de la base de datos y de todas las tablas
-- Motor: MySQL 8.0.16+ (los CHECK se aplican desde esa versión)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS fem
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE fem;

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 1. CARGO  (1) --- (N) EMPLEADO
--    El salario del cargo es el salario SUGERIDO; el salario real de
--    cada persona vive en empleado.salario.
-- ---------------------------------------------------------------------
CREATE TABLE cargo (
    id_cargo   INT AUTO_INCREMENT PRIMARY KEY,
    nombre     VARCHAR(50)   NOT NULL UNIQUE,
    salario    DECIMAL(12,2) NOT NULL,
    CONSTRAINT ck_cargo_salario CHECK (salario > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. EMPLEADO   (RN-01: documento y celular únicos)
--    Borrado lógico con el campo activo (RF-04).
-- ---------------------------------------------------------------------
CREATE TABLE empleado (
    id_empleado       INT AUTO_INCREMENT PRIMARY KEY,
    documento         VARCHAR(15)   NOT NULL UNIQUE,
    nombres           VARCHAR(60)   NOT NULL,
    apellidos         VARCHAR(60)   NOT NULL,
    celular           VARCHAR(15)   NOT NULL UNIQUE,   -- número de WhatsApp (OTP)
    correo            VARCHAR(80),
    direccion         VARCHAR(120),
    fecha_nacimiento  DATE          NOT NULL,
    cargo_id          INT           NOT NULL,
    salario           DECIMAL(12,2) NOT NULL,
    activo            BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_emp_cargo   FOREIGN KEY (cargo_id) REFERENCES cargo(id_cargo),
    CONSTRAINT ck_emp_salario CHECK (salario > 0)
) ENGINE=InnoDB;

CREATE INDEX idx_empleado_apellidos ON empleado (apellidos);   -- búsqueda RF-03

-- ---------------------------------------------------------------------
-- 3. USUARIO  (responsable del fondo y gerente)
--    No está en el diccionario del taller, pero la gerente necesita un
--    celular para recibir su OTP (RF-19) y el responsable edita datos (RF-13).
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario  INT AUTO_INCREMENT PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL,
    celular     VARCHAR(15)  NOT NULL UNIQUE,
    correo      VARCHAR(80),
    rol         VARCHAR(15)  NOT NULL,              -- responsable / gerente
    activo      BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_usuario_rol CHECK (rol IN ('responsable','gerente'))
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. AFILIACION  (1:1 con empleado)   RF-05
-- ---------------------------------------------------------------------
CREATE TABLE afiliacion (
    id_afiliacion    INT AUTO_INCREMENT PRIMARY KEY,
    id_empleado      INT           NOT NULL UNIQUE,     -- UNIQUE => relación 1 a 1
    fecha_afiliacion DATE          NOT NULL,
    aporte_mensual   DECIMAL(12,2) NOT NULL,
    saldo_ahorro     DECIMAL(14,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_afi_emp   FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT ck_afi_aporte CHECK (aporte_mensual > 0),
    CONSTRAINT ck_afi_saldo  CHECK (saldo_ahorro >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. APORTE  (historial de aportes mensuales)   RF-06
--    El servicio inserta el aporte y suma al saldo en UNA transacción.
-- ---------------------------------------------------------------------
CREATE TABLE aporte (
    id_aporte       INT AUTO_INCREMENT PRIMARY KEY,
    id_afiliacion   INT           NOT NULL,
    periodo         CHAR(7)       NOT NULL,             -- 'AAAA-MM'
    valor           DECIMAL(12,2) NOT NULL,
    fecha_registro  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_apo_afi FOREIGN KEY (id_afiliacion) REFERENCES afiliacion(id_afiliacion),
    CONSTRAINT ck_apo_valor CHECK (valor > 0)
) ENGINE=InnoDB;

CREATE INDEX idx_aporte_afiliacion_periodo ON aporte (id_afiliacion, periodo);

-- ---------------------------------------------------------------------
-- 6. TIPO_PRESTAMO   RF-08 (parámetros: monto máx., plazo máx., tasa)
-- ---------------------------------------------------------------------
CREATE TABLE tipo_prestamo (
    id_tipo    INT AUTO_INCREMENT PRIMARY KEY,
    nombre     VARCHAR(30)   NOT NULL UNIQUE,   -- Vehiculo, Libre, Educativo, Libranza
    monto_max  DECIMAL(12,2) NOT NULL,
    plazo_max  INT           NOT NULL,
    tasa       DECIMAL(5,2)  NOT NULL,          -- tasa MENSUAL en % (1.2 = 1.2 %)
    CONSTRAINT ck_tipo_monto CHECK (monto_max > 0),
    CONSTRAINT ck_tipo_plazo CHECK (plazo_max > 0),
    CONSTRAINT ck_tipo_tasa  CHECK (tasa >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. PRESTAMO   RF-09 / RN-02 / RN-03 / RN-04 / RN-05
--    Estados: solicitado -> aprobado -> en_pago -> pagado
--    RN-10: nunca se elimina (ver triggers al final).
-- ---------------------------------------------------------------------
CREATE TABLE prestamo (
    id_prestamo       INT AUTO_INCREMENT PRIMARY KEY,
    id_empleado       INT           NOT NULL,
    id_tipo           INT           NOT NULL,
    monto             DECIMAL(12,2) NOT NULL,
    plazo_meses       INT           NOT NULL,
    tasa              DECIMAL(5,2)  NOT NULL,       -- copia de la tasa del tipo al solicitar
    cuota_mensual     DECIMAL(12,2) NOT NULL,
    descuenta_nomina  BOOLEAN       NOT NULL DEFAULT TRUE,
    estado            VARCHAR(15)   NOT NULL DEFAULT 'solicitado',
    fecha_solicitud   DATE          NOT NULL,
    fecha_aprobacion  DATE          NULL,           -- se llena cuando hay las DOS firmas
    CONSTRAINT fk_pre_emp  FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT fk_pre_tipo FOREIGN KEY (id_tipo)     REFERENCES tipo_prestamo(id_tipo),
    CONSTRAINT ck_pre_monto  CHECK (monto > 0),
    CONSTRAINT ck_pre_plazo  CHECK (plazo_meses > 0),
    CONSTRAINT ck_pre_estado CHECK (estado IN ('solicitado','aprobado','en_pago','pagado'))
) ENGINE=InnoDB;

CREATE INDEX idx_prestamo_empleado ON prestamo (id_empleado, estado);

-- ---------------------------------------------------------------------
-- 8. PLAN_PAGO  (tabla de amortización)   RF-11
-- ---------------------------------------------------------------------
CREATE TABLE plan_pago (
    id_plan            INT AUTO_INCREMENT PRIMARY KEY,
    id_prestamo        INT           NOT NULL,
    numero             INT           NOT NULL,       -- número de cuota (1..n)
    fecha_vencimiento  DATE          NOT NULL,
    valor_cuota        DECIMAL(12,2) NOT NULL,
    interes            DECIMAL(12,2) NOT NULL,
    abono_capital      DECIMAL(12,2) NOT NULL,
    saldo              DECIMAL(12,2) NOT NULL,       -- saldo después de pagar la cuota
    estado             VARCHAR(10)   NOT NULL DEFAULT 'pendiente',
    CONSTRAINT fk_plan_pre FOREIGN KEY (id_prestamo) REFERENCES prestamo(id_prestamo),
    CONSTRAINT uq_plan_cuota UNIQUE (id_prestamo, numero),
    CONSTRAINT ck_plan_estado CHECK (estado IN ('pendiente','pagada'))
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 9. ACTUALIZACION_DATOS  (cambios pendientes de firma)   RF-13 / RN-07
--    Los datos propuestos se guardan en JSON y NO tocan empleado hasta
--    que el empleado firma con un OTP válido.
-- ---------------------------------------------------------------------
CREATE TABLE actualizacion_datos (
    id_actualizacion  INT AUTO_INCREMENT PRIMARY KEY,
    id_empleado       INT          NOT NULL,
    id_usuario        INT          NOT NULL,         -- responsable que propone el cambio
    datos_nuevos      JSON         NOT NULL,         -- ej: {"correo":"x@y.com","direccion":"..."}
    estado            VARCHAR(12)  NOT NULL DEFAULT 'pendiente',
    fecha_solicitud   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_aplicacion  DATETIME     NULL,
    CONSTRAINT fk_act_emp  FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT fk_act_usu  FOREIGN KEY (id_usuario)  REFERENCES usuario(id_usuario),
    CONSTRAINT ck_act_estado CHECK (estado IN ('pendiente','firmada','cancelada'))
) ENGINE=InnoDB;

CREATE INDEX idx_actualizacion_empleado ON actualizacion_datos (id_empleado, estado);

-- ---------------------------------------------------------------------
-- 10. FIRMA  (relación polimórfica: doc_tipo + referencia_id)
--     RF-14..RF-16, RF-18..RF-20, RN-06, RN-11
--     referencia_id apunta a prestamo.id_prestamo o a
--     actualizacion_datos.id_actualizacion según doc_tipo (no puede ser FK).
--     Cada reenvío de código genera una fila nueva; la anterior queda
--     en estado 'vencido' (historial, RN-10).
-- ---------------------------------------------------------------------
CREATE TABLE firma (
    id_firma           INT AUTO_INCREMENT PRIMARY KEY,
    doc_tipo           VARCHAR(20)  NOT NULL,        -- actualizacion_datos / prestamo
    referencia_id      INT          NOT NULL,
    firmante           VARCHAR(15)  NOT NULL,        -- empleado / gerente
    nombre_firmante    VARCHAR(120) NOT NULL,        -- se imprime en el PDF (RF-24)
    celular_destino    VARCHAR(15)  NOT NULL,        -- celular al que se envió el OTP
    codigo_otp         VARCHAR(6)   NOT NULL,
    enviado_el         DATETIME     NOT NULL,        -- base del vencimiento de 10 min
    firmado_el         DATETIME     NULL,
    estado             VARCHAR(12)  NOT NULL DEFAULT 'pendiente',
    intentos_fallidos  INT          NOT NULL DEFAULT 0,   -- RN-11: al 3.º se reenvía
    CONSTRAINT ck_firma_doc      CHECK (doc_tipo IN ('actualizacion_datos','prestamo')),
    CONSTRAINT ck_firma_firmante CHECK (firmante IN ('empleado','gerente')),
    CONSTRAINT ck_firma_estado   CHECK (estado IN ('pendiente','firmado','vencido')),
    CONSTRAINT ck_firma_otp      CHECK (codigo_otp REGEXP '^[0-9]{6}$'),
    CONSTRAINT ck_firma_intentos CHECK (intentos_fallidos >= 0)
) ENGINE=InnoDB;

CREATE INDEX idx_firma_documento ON firma (doc_tipo, referencia_id, firmante, estado);

-- ---------------------------------------------------------------------
-- 11. DESCUENTO_NOMINA   RF-21 / RF-22 / RN-09
--     prestamo_id es OPCIONAL: el descuento del aporte no apunta a
--     ningún préstamo. id_plan liga la cuota descontada con su fila del
--     plan de pagos (UNIQUE: una cuota no se descuenta dos veces).
-- ---------------------------------------------------------------------
CREATE TABLE descuento_nomina (
    id_descuento      INT AUTO_INCREMENT PRIMARY KEY,
    id_empleado       INT           NOT NULL,
    id_prestamo       INT           NULL,
    id_plan           INT           NULL,
    periodo           CHAR(7)       NOT NULL,         -- 'AAAA-MM'
    concepto          VARCHAR(10)   NOT NULL,         -- aporte / cuota
    valor             DECIMAL(12,2) NOT NULL,
    fecha_generacion  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_des_emp  FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT fk_des_pre  FOREIGN KEY (id_prestamo) REFERENCES prestamo(id_prestamo),
    CONSTRAINT fk_des_plan FOREIGN KEY (id_plan)     REFERENCES plan_pago(id_plan),
    CONSTRAINT uq_des_plan UNIQUE (id_plan),
    CONSTRAINT ck_des_concepto CHECK (concepto IN ('aporte','cuota')),
    CONSTRAINT ck_des_valor    CHECK (valor > 0),
    -- una cuota SIEMPRE trae préstamo y plan; un aporte NUNCA los trae
    CONSTRAINT ck_des_coherencia CHECK (
        (concepto = 'aporte' AND id_prestamo IS NULL AND id_plan IS NULL) OR
        (concepto = 'cuota'  AND id_prestamo IS NOT NULL AND id_plan IS NOT NULL)
    )
) ENGINE=InnoDB;

CREATE INDEX idx_descuento_periodo ON descuento_nomina (periodo, id_empleado);

-- ---------------------------------------------------------------------
-- RN-10: los registros de préstamos, planes, firmas, actualizaciones y
-- descuentos NO se eliminan (son el historial del fondo). Además de no
-- exponer endpoints DELETE, la base lo impide con triggers.
-- ---------------------------------------------------------------------
DELIMITER $$

CREATE TRIGGER trg_prestamo_no_delete BEFORE DELETE ON prestamo
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: los préstamos no se pueden eliminar';
END$$

CREATE TRIGGER trg_plan_pago_no_delete BEFORE DELETE ON plan_pago
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: el plan de pagos no se puede eliminar';
END$$

CREATE TRIGGER trg_firma_no_delete BEFORE DELETE ON firma
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: las firmas no se pueden eliminar';
END$$

CREATE TRIGGER trg_actualizacion_no_delete BEFORE DELETE ON actualizacion_datos
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: las actualizaciones de datos no se pueden eliminar';
END$$

CREATE TRIGGER trg_descuento_no_delete BEFORE DELETE ON descuento_nomina
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: los descuentos por nómina no se pueden eliminar';
END$$

DELIMITER ;
