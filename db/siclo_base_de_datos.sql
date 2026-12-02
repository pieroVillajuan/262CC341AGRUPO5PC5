-- =====================================================================
-- SICLO - Sistema Integrado de Control Logístico
-- Urbano Express Perú S.A.
-- Base de datos PostgreSQL 16 - Script de creación (DDL) y datos iniciales
-- Curso: Ingeniería de Software (UNI) - Grupo 5 - Parte 3
-- Derivado del Diagrama de Clases del Diseño (clases persistentes)
--   * 46 tablas (43 de entidad + 3 de unión N:M), 67 claves foráneas
--   * Las subclases de Empleado se persisten en una sola tabla (empleado.cargo)
--   * Los sistemas externos (SUNAT, ServidorCorreo, EntidadFinanciera,
--     SistemaContable) son interfaces Java: no tienen tabla
-- =====================================================================

DROP SCHEMA IF EXISTS siclo CASCADE;
CREATE SCHEMA siclo;
SET search_path TO siclo, public;

-- ---------------------------------------------------------------
-- 1. TABLAS (orden de dependencias)
-- ---------------------------------------------------------------
CREATE TABLE guia_remision (
    id_guia_remision           BIGINT GENERATED ALWAYS AS IDENTITY,
    serie_numero               VARCHAR(20) NOT NULL,
    fecha_traslado             DATE NOT NULL,
    punto_partida              VARCHAR(100) NOT NULL,
    CONSTRAINT pk_guia_remision PRIMARY KEY (id_guia_remision),
    CONSTRAINT uk_guia_remision_serie_numero UNIQUE (serie_numero)
);
COMMENT ON TABLE guia_remision IS 'Persistencia de la clase GuiaRemision';

CREATE TABLE catalogo_productos (
    id_catalogo_productos      BIGINT GENERATED ALWAYS AS IDENTITY,
    version                    VARCHAR(10) NOT NULL,
    fecha_actualizacion        DATE NOT NULL,
    CONSTRAINT pk_catalogo_productos PRIMARY KEY (id_catalogo_productos)
);
COMMENT ON TABLE catalogo_productos IS 'Persistencia de la clase CatalogoProductos';

CREATE TABLE producto (
    id_producto                BIGINT GENERATED ALWAYS AS IDENTITY,
    codigo                     VARCHAR(40) NOT NULL,
    nombre                     VARCHAR(100) NOT NULL,
    unidad_medida              VARCHAR(20) NOT NULL,
    tipo                       VARCHAR(30) NOT NULL,
    id_catalogo_productos      BIGINT NOT NULL,
    CONSTRAINT pk_producto PRIMARY KEY (id_producto),
    CONSTRAINT uk_producto_codigo UNIQUE (codigo),
    CONSTRAINT fk_producto_catalogo_productos FOREIGN KEY (id_catalogo_productos) REFERENCES catalogo_productos (id_catalogo_productos) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE producto IS 'Persistencia de la clase Producto';

CREATE TABLE especificacion_producto (
    id_especificacion_producto BIGINT GENERATED ALWAYS AS IDENTITY,
    caracteristicas            VARCHAR(255),
    marca                      VARCHAR(100),
    modelo                     VARCHAR(100),
    id_producto                BIGINT NOT NULL,
    CONSTRAINT pk_especificacion_producto PRIMARY KEY (id_especificacion_producto),
    CONSTRAINT uk_especificacion_producto_id_producto UNIQUE (id_producto),
    CONSTRAINT fk_especificacion_producto_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE especificacion_producto IS 'Persistencia de la clase EspecificacionProducto';

CREATE TABLE almacen (
    id_almacen                 BIGINT GENERATED ALWAYS AS IDENTITY,
    codigo                     VARCHAR(40) NOT NULL,
    nombre                     VARCHAR(100) NOT NULL,
    ubicacion                  VARCHAR(100) NOT NULL,
    posiciones                 INTEGER NOT NULL,
    CONSTRAINT pk_almacen PRIMARY KEY (id_almacen),
    CONSTRAINT uk_almacen_codigo UNIQUE (codigo),
    CONSTRAINT ck_almacen_1 CHECK (posiciones >= 0)
);
COMMENT ON TABLE almacen IS 'Persistencia de la clase Almacen';

CREATE TABLE cuenta_bancaria (
    id_cuenta_bancaria         BIGINT GENERATED ALWAYS AS IDENTITY,
    banco                      VARCHAR(100) NOT NULL,
    nro_cuenta                 VARCHAR(30) NOT NULL,
    moneda                     VARCHAR(3) NOT NULL,
    CONSTRAINT pk_cuenta_bancaria PRIMARY KEY (id_cuenta_bancaria),
    CONSTRAINT uk_cuenta_bancaria_nro_cuenta UNIQUE (nro_cuenta),
    CONSTRAINT ck_cuenta_bancaria_1 CHECK (moneda IN ('PEN', 'USD'))
);
COMMENT ON TABLE cuenta_bancaria IS 'Persistencia de la clase CuentaBancaria';

CREATE TABLE cartera_proveedores (
    id_cartera_proveedores     BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha_actualizacion        DATE NOT NULL,
    CONSTRAINT pk_cartera_proveedores PRIMARY KEY (id_cartera_proveedores)
);
COMMENT ON TABLE cartera_proveedores IS 'Persistencia de la clase CarteraProveedores';

CREATE TABLE politica_bancarizacion (
    id_politica_bancarizacion  BIGINT GENERATED ALWAYS AS IDENTITY,
    umbral_soles               NUMERIC(14,2) NOT NULL,
    umbral_dolares             NUMERIC(14,2) NOT NULL,
    CONSTRAINT pk_politica_bancarizacion PRIMARY KEY (id_politica_bancarizacion),
    CONSTRAINT ck_politica_bancarizacion_1 CHECK (umbral_soles >= 0),
    CONSTRAINT ck_politica_bancarizacion_2 CHECK (umbral_dolares >= 0),
    CONSTRAINT ck_politica_bancarizacion_3 CHECK (umbral_soles > 0 AND umbral_dolares > 0)
);
COMMENT ON TABLE politica_bancarizacion IS 'Persistencia de la clase PoliticaBancarizacion';

CREATE TABLE registro_obligaciones (
    id_registro_obligaciones   BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha_apertura             DATE NOT NULL,
    periodo                    VARCHAR(7) NOT NULL,
    CONSTRAINT pk_registro_obligaciones PRIMARY KEY (id_registro_obligaciones)
);
COMMENT ON TABLE registro_obligaciones IS 'Persistencia de la clase RegistroObligaciones';

CREATE TABLE empresa (
    id_empresa                 BIGINT GENERATED ALWAYS AS IDENTITY,
    ruc                        VARCHAR(11) NOT NULL,
    razon_social               VARCHAR(100) NOT NULL,
    nombre_comercial           VARCHAR(100) NOT NULL,
    CONSTRAINT pk_empresa PRIMARY KEY (id_empresa),
    CONSTRAINT uk_empresa_ruc UNIQUE (ruc)
);
COMMENT ON TABLE empresa IS 'Persistencia de la clase Empresa';

CREATE TABLE rol (
    id_rol                     BIGINT GENERATED ALWAYS AS IDENTITY,
    nombre                     VARCHAR(100) NOT NULL,
    descripcion                VARCHAR(255) NOT NULL,
    CONSTRAINT pk_rol PRIMARY KEY (id_rol),
    CONSTRAINT uk_rol_nombre UNIQUE (nombre)
);
COMMENT ON TABLE rol IS 'Persistencia de la clase Rol';

CREATE TABLE permiso (
    id_permiso                 BIGINT GENERATED ALWAYS AS IDENTITY,
    codigo                     VARCHAR(40) NOT NULL,
    descripcion                VARCHAR(255) NOT NULL,
    CONSTRAINT pk_permiso PRIMARY KEY (id_permiso),
    CONSTRAINT uk_permiso_codigo UNIQUE (codigo)
);
COMMENT ON TABLE permiso IS 'Persistencia de la clase Permiso';

CREATE TABLE rol_permiso (
    id_rol                     BIGINT NOT NULL,
    id_permiso                 BIGINT NOT NULL,
    CONSTRAINT pk_rol_permiso PRIMARY KEY (id_rol, id_permiso),
    CONSTRAINT fk_rol_permiso_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rol_permiso_permiso FOREIGN KEY (id_permiso) REFERENCES permiso (id_permiso) ON UPDATE CASCADE ON DELETE CASCADE
);
COMMENT ON TABLE rol_permiso IS 'Tabla de unión otorga';

CREATE TABLE proveedor (
    id_proveedor               BIGINT GENERATED ALWAYS AS IDENTITY,
    ruc                        VARCHAR(11) NOT NULL,
    razon_social               VARCHAR(100) NOT NULL,
    contacto                   VARCHAR(100),
    telefono                   VARCHAR(20),
    correo                     VARCHAR(120) NOT NULL,
    direccion                  VARCHAR(255),
    estado                     VARCHAR(20) DEFAULT 'ACTIVO' NOT NULL,
    id_cartera_proveedores     BIGINT NOT NULL,
    CONSTRAINT pk_proveedor PRIMARY KEY (id_proveedor),
    CONSTRAINT uk_proveedor_ruc UNIQUE (ruc),
    CONSTRAINT ck_proveedor_1 CHECK (estado IN ('ACTIVO', 'INACTIVO')),
    CONSTRAINT fk_proveedor_cartera_proveedores FOREIGN KEY (id_cartera_proveedores) REFERENCES cartera_proveedores (id_cartera_proveedores) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE proveedor IS 'Persistencia de la clase Proveedor';

CREATE TABLE area (
    id_area                    BIGINT GENERATED ALWAYS AS IDENTITY,
    codigo                     VARCHAR(40) NOT NULL,
    nombre                     VARCHAR(100) NOT NULL,
    id_empresa                 BIGINT NOT NULL,
    CONSTRAINT pk_area PRIMARY KEY (id_area),
    CONSTRAINT uk_area_codigo UNIQUE (codigo),
    CONSTRAINT fk_area_empresa FOREIGN KEY (id_empresa) REFERENCES empresa (id_empresa) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE area IS 'Persistencia de la clase Area';

CREATE TABLE factura (
    id_factura                 BIGINT GENERATED ALWAYS AS IDENTITY,
    serie_numero               VARCHAR(20) NOT NULL,
    fecha_emision              DATE NOT NULL,
    importe_total              NUMERIC(14,2) NOT NULL,
    forma_pago                 VARCHAR(30) NOT NULL,
    fecha_vencimiento          DATE NOT NULL,
    id_proveedor               BIGINT NOT NULL,
    CONSTRAINT pk_factura PRIMARY KEY (id_factura),
    CONSTRAINT uk_factura_serie_numero UNIQUE (serie_numero),
    CONSTRAINT ck_factura_1 CHECK (importe_total >= 0),
    CONSTRAINT ck_factura_2 CHECK (fecha_vencimiento >= fecha_emision),
    CONSTRAINT fk_factura_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE factura IS 'Persistencia de la clase Factura';

CREATE TABLE empleado (
    id_empleado                BIGINT GENERATED ALWAYS AS IDENTITY,
    dni                        VARCHAR(8) NOT NULL,
    nombres                    VARCHAR(100) NOT NULL,
    apellidos                  VARCHAR(100) NOT NULL,
    correo                     VARCHAR(120) NOT NULL,
    cargo                      VARCHAR(30) NOT NULL,
    id_area                    BIGINT NOT NULL,
    CONSTRAINT pk_empleado PRIMARY KEY (id_empleado),
    CONSTRAINT uk_empleado_id_cargo UNIQUE (id_empleado, cargo),
    CONSTRAINT uk_empleado_dni UNIQUE (dni),
    CONSTRAINT ck_empleado_1 CHECK (cargo IN ('JEFE_LOGISTICA', 'ASISTENTE_LOGISTICA', 'TESORERO', 'ASISTENTE_CONTABILIDAD', 'GERENTE_FINANCIERO', 'GERENTE_GENERAL')),
    CONSTRAINT fk_empleado_area FOREIGN KEY (id_area) REFERENCES area (id_area) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE empleado IS 'Persistencia de la clase Empleado (y subclases: JefeLogistica, AsistenteLogistica, Tesorero, AsistenteContabilidad, GerenteFinanciero, GerenteGeneral)';

CREATE TABLE acuerdo_comercial (
    id_acuerdo_comercial       BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha_firma                DATE NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'VIGENTE' NOT NULL,
    id_proveedor               BIGINT NOT NULL,
    id_jefe_logistica          BIGINT NOT NULL,
    cargo_jefe_logistica       VARCHAR(30) GENERATED ALWAYS AS ('JEFE_LOGISTICA') STORED,
    CONSTRAINT pk_acuerdo_comercial PRIMARY KEY (id_acuerdo_comercial),
    CONSTRAINT uk_acuerdo_comercial_nro UNIQUE (nro),
    CONSTRAINT ck_acuerdo_comercial_1 CHECK (estado IN ('VIGENTE', 'VENCIDO', 'ANULADO')),
    CONSTRAINT fk_acuerdo_comercial_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_acuerdo_comercial_jefe_logistica FOREIGN KEY (id_jefe_logistica, cargo_jefe_logistica) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT
);
COMMENT ON TABLE acuerdo_comercial IS 'Persistencia de la clase AcuerdoComercial';

CREATE TABLE solicitud_cotizacion (
    id_solicitud_cotizacion    BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha                      DATE NOT NULL,
    fecha_limite               DATE NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'EMITIDA' NOT NULL,
    id_jefe_logistica          BIGINT NOT NULL,
    cargo_jefe_logistica       VARCHAR(30) GENERATED ALWAYS AS ('JEFE_LOGISTICA') STORED,
    CONSTRAINT pk_solicitud_cotizacion PRIMARY KEY (id_solicitud_cotizacion),
    CONSTRAINT uk_solicitud_cotizacion_nro UNIQUE (nro),
    CONSTRAINT ck_solicitud_cotizacion_1 CHECK (estado IN ('EMITIDA', 'NOTIFICADA', 'CERRADA')),
    CONSTRAINT ck_solicitud_cotizacion_2 CHECK (fecha_limite >= fecha),
    CONSTRAINT fk_solicitud_cotizacion_jefe_logistica FOREIGN KEY (id_jefe_logistica, cargo_jefe_logistica) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT
);
COMMENT ON TABLE solicitud_cotizacion IS 'Persistencia de la clase SolicitudCotizacion';

CREATE TABLE liquidacion (
    id_liquidacion             BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha                      DATE NOT NULL,
    monto_total                NUMERIC(14,2) NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'EMITIDA' NOT NULL,
    id_tesorero                BIGINT NOT NULL,
    cargo_tesorero             VARCHAR(30) GENERATED ALWAYS AS ('TESORERO') STORED,
    id_gerente_financiero      BIGINT NOT NULL,
    cargo_gerente_financiero   VARCHAR(30) GENERATED ALWAYS AS ('GERENTE_FINANCIERO') STORED,
    CONSTRAINT pk_liquidacion PRIMARY KEY (id_liquidacion),
    CONSTRAINT uk_liquidacion_nro UNIQUE (nro),
    CONSTRAINT ck_liquidacion_1 CHECK (monto_total >= 0),
    CONSTRAINT ck_liquidacion_2 CHECK (estado IN ('EMITIDA', 'APROBADA', 'RECHAZADA')),
    CONSTRAINT fk_liquidacion_tesorero FOREIGN KEY (id_tesorero, cargo_tesorero) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT,
    CONSTRAINT fk_liquidacion_gerente_financiero FOREIGN KEY (id_gerente_financiero, cargo_gerente_financiero) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT
);
COMMENT ON TABLE liquidacion IS 'Persistencia de la clase Liquidacion';

CREATE TABLE usuario (
    id_usuario                 BIGINT GENERATED ALWAYS AS IDENTITY,
    usuario                    VARCHAR(100) NOT NULL,
    clave_hash                 VARCHAR(255) NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'ACTIVO' NOT NULL,
    ultimo_acceso              TIMESTAMP,
    id_empleado                BIGINT NOT NULL,
    CONSTRAINT pk_usuario PRIMARY KEY (id_usuario),
    CONSTRAINT uk_usuario_usuario UNIQUE (usuario),
    CONSTRAINT uk_usuario_id_empleado UNIQUE (id_empleado),
    CONSTRAINT ck_usuario_1 CHECK (estado IN ('ACTIVO', 'BLOQUEADO', 'INACTIVO')),
    CONSTRAINT fk_usuario_empleado FOREIGN KEY (id_empleado) REFERENCES empleado (id_empleado) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE usuario IS 'Persistencia de la clase Usuario';

CREATE TABLE notificacion (
    id_notificacion            BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha_hora                 TIMESTAMP NOT NULL,
    destinatario               VARCHAR(100) NOT NULL,
    asunto                     VARCHAR(100) NOT NULL,
    tipo                       VARCHAR(30) NOT NULL,
    id_empleado                BIGINT,
    CONSTRAINT pk_notificacion PRIMARY KEY (id_notificacion),
    CONSTRAINT fk_notificacion_empleado FOREIGN KEY (id_empleado) REFERENCES empleado (id_empleado) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE notificacion IS 'Persistencia de la clase Notificacion';

CREATE TABLE reporte (
    id_reporte                 BIGINT GENERATED ALWAYS AS IDENTITY,
    tipo                       VARCHAR(30) NOT NULL,
    periodo                    VARCHAR(7) NOT NULL,
    formato                    VARCHAR(10) NOT NULL,
    id_registro_obligaciones   BIGINT NOT NULL,
    id_empleado                BIGINT NOT NULL,
    CONSTRAINT pk_reporte PRIMARY KEY (id_reporte),
    CONSTRAINT fk_reporte_registro_obligaciones FOREIGN KEY (id_registro_obligaciones) REFERENCES registro_obligaciones (id_registro_obligaciones) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_reporte_empleado FOREIGN KEY (id_empleado) REFERENCES empleado (id_empleado) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE reporte IS 'Persistencia de la clase Reporte';

CREATE TABLE usuario_rol (
    id_usuario                 BIGINT NOT NULL,
    id_rol                     BIGINT NOT NULL,
    CONSTRAINT pk_usuario_rol PRIMARY KEY (id_usuario, id_rol),
    CONSTRAINT fk_usuario_rol_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_usuario_rol_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON UPDATE CASCADE ON DELETE CASCADE
);
COMMENT ON TABLE usuario_rol IS 'Tabla de unión tiene';

CREATE TABLE solicitud_proveedor (
    id_solicitud_cotizacion    BIGINT NOT NULL,
    id_proveedor               BIGINT NOT NULL,
    CONSTRAINT pk_solicitud_proveedor PRIMARY KEY (id_solicitud_cotizacion, id_proveedor),
    CONSTRAINT fk_solicitud_proveedor_solicitud_cotizacion FOREIGN KEY (id_solicitud_cotizacion) REFERENCES solicitud_cotizacion (id_solicitud_cotizacion) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_solicitud_proveedor_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE CASCADE
);
COMMENT ON TABLE solicitud_proveedor IS 'Tabla de unión se dirige a';

CREATE TABLE documento_adjunto (
    id_documento_adjunto       BIGINT GENERATED ALWAYS AS IDENTITY,
    nombre                     VARCHAR(100) NOT NULL,
    tipo                       VARCHAR(30) NOT NULL,
    ruta                       VARCHAR(255) NOT NULL,
    id_acuerdo_comercial       BIGINT NOT NULL,
    CONSTRAINT pk_documento_adjunto PRIMARY KEY (id_documento_adjunto),
    CONSTRAINT uk_documento_adjunto_id_acuerdo_comercial UNIQUE (id_acuerdo_comercial),
    CONSTRAINT fk_documento_adjunto_acuerdo_comercial FOREIGN KEY (id_acuerdo_comercial) REFERENCES acuerdo_comercial (id_acuerdo_comercial) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE documento_adjunto IS 'Persistencia de la clase DocumentoAdjunto';

CREATE TABLE condicion_comercial (
    id_condicion_comercial     BIGINT GENERATED ALWAYS AS IDENTITY,
    monto                      NUMERIC(14,2) NOT NULL,
    fecha_pago                 DATE NOT NULL,
    forma_pago                 VARCHAR(30) NOT NULL,
    id_acuerdo_comercial       BIGINT NOT NULL,
    CONSTRAINT pk_condicion_comercial PRIMARY KEY (id_condicion_comercial),
    CONSTRAINT ck_condicion_comercial_1 CHECK (monto >= 0),
    CONSTRAINT fk_condicion_comercial_acuerdo_comercial FOREIGN KEY (id_acuerdo_comercial) REFERENCES acuerdo_comercial (id_acuerdo_comercial) ON UPDATE CASCADE ON DELETE CASCADE
);
COMMENT ON TABLE condicion_comercial IS 'Persistencia de la clase CondicionComercial';

CREATE TABLE item_solicitud (
    id_item_solicitud          BIGINT GENERATED ALWAYS AS IDENTITY,
    cantidad                   INTEGER NOT NULL,
    descripcion                VARCHAR(255) NOT NULL,
    id_solicitud_cotizacion    BIGINT NOT NULL,
    id_producto                BIGINT NOT NULL,
    CONSTRAINT pk_item_solicitud PRIMARY KEY (id_item_solicitud),
    CONSTRAINT ck_item_solicitud_1 CHECK (cantidad >= 0),
    CONSTRAINT ck_item_solicitud_2 CHECK (cantidad > 0),
    CONSTRAINT fk_item_solicitud_solicitud_cotizacion FOREIGN KEY (id_solicitud_cotizacion) REFERENCES solicitud_cotizacion (id_solicitud_cotizacion) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_item_solicitud_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE item_solicitud IS 'Persistencia de la clase ItemSolicitud';

CREATE TABLE cotizacion (
    id_cotizacion              BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha                      DATE NOT NULL,
    moneda                     VARCHAR(3) NOT NULL,
    vigencia                   DATE NOT NULL,
    monto_total                NUMERIC(14,2) NOT NULL,
    forma_pago                 VARCHAR(30) NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'REGISTRADA' NOT NULL,
    motivo_archivo             VARCHAR(255),
    id_proveedor               BIGINT NOT NULL,
    id_solicitud_cotizacion    BIGINT NOT NULL,
    id_jefe_logistica          BIGINT NOT NULL,
    cargo_jefe_logistica       VARCHAR(30) GENERATED ALWAYS AS ('JEFE_LOGISTICA') STORED,
    CONSTRAINT pk_cotizacion PRIMARY KEY (id_cotizacion),
    CONSTRAINT uk_cotizacion_nro UNIQUE (nro),
    CONSTRAINT ck_cotizacion_1 CHECK (moneda IN ('PEN', 'USD')),
    CONSTRAINT ck_cotizacion_2 CHECK (monto_total >= 0),
    CONSTRAINT ck_cotizacion_3 CHECK (estado IN ('REGISTRADA', 'APROBADA', 'ARCHIVADA')),
    CONSTRAINT ck_cotizacion_4 CHECK (vigencia >= fecha),
    CONSTRAINT fk_cotizacion_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cotizacion_solicitud_cotizacion FOREIGN KEY (id_solicitud_cotizacion) REFERENCES solicitud_cotizacion (id_solicitud_cotizacion) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cotizacion_jefe_logistica FOREIGN KEY (id_jefe_logistica, cargo_jefe_logistica) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT
);
COMMENT ON TABLE cotizacion IS 'Persistencia de la clase Cotizacion';

CREATE TABLE pago (
    id_pago                    BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha                      DATE NOT NULL,
    monto                      NUMERIC(14,2) NOT NULL,
    medio                      VARCHAR(30) NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'REGISTRADO' NOT NULL,
    id_liquidacion             BIGINT NOT NULL,
    CONSTRAINT pk_pago PRIMARY KEY (id_pago),
    CONSTRAINT ck_pago_1 CHECK (monto >= 0),
    CONSTRAINT ck_pago_2 CHECK (estado IN ('REGISTRADO', 'CONFIRMADO')),
    CONSTRAINT fk_pago_liquidacion FOREIGN KEY (id_liquidacion) REFERENCES liquidacion (id_liquidacion) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE pago IS 'Persistencia de la clase Pago';

CREATE TABLE bitacora (
    id_bitacora                BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha_hora                 TIMESTAMP NOT NULL,
    nombre_usuario             VARCHAR(100) NOT NULL,
    operacion                  VARCHAR(100) NOT NULL,
    entidad                    VARCHAR(100) NOT NULL,
    id_usuario                 BIGINT NOT NULL,
    CONSTRAINT pk_bitacora PRIMARY KEY (id_bitacora),
    CONSTRAINT fk_bitacora_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE bitacora IS 'Persistencia de la clase Bitacora';

CREATE TABLE orden_compra (
    id_orden_compra            BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha                      DATE NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'GENERADA' NOT NULL,
    fecha_envio                DATE,
    monto_total                NUMERIC(14,2) NOT NULL,
    id_cotizacion              BIGINT NOT NULL,
    id_acuerdo_comercial       BIGINT NOT NULL,
    id_proveedor               BIGINT NOT NULL,
    CONSTRAINT pk_orden_compra PRIMARY KEY (id_orden_compra),
    CONSTRAINT uk_orden_compra_nro UNIQUE (nro),
    CONSTRAINT uk_orden_compra_id_cotizacion UNIQUE (id_cotizacion),
    CONSTRAINT ck_orden_compra_1 CHECK (estado IN ('GENERADA', 'ENVIADA', 'RECEPCIONADA', 'ANULADA')),
    CONSTRAINT ck_orden_compra_2 CHECK (monto_total >= 0),
    CONSTRAINT fk_orden_compra_cotizacion FOREIGN KEY (id_cotizacion) REFERENCES cotizacion (id_cotizacion) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_orden_compra_acuerdo_comercial FOREIGN KEY (id_acuerdo_comercial) REFERENCES acuerdo_comercial (id_acuerdo_comercial) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_orden_compra_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE orden_compra IS 'Persistencia de la clase OrdenCompra';

CREATE TABLE item_cotizacion (
    id_item_cotizacion         BIGINT GENERATED ALWAYS AS IDENTITY,
    cantidad                   INTEGER NOT NULL,
    precio_unitario            NUMERIC(14,2) NOT NULL,
    subtotal                   NUMERIC(14,2) NOT NULL,
    id_cotizacion              BIGINT NOT NULL,
    id_item_solicitud          BIGINT NOT NULL,
    CONSTRAINT pk_item_cotizacion PRIMARY KEY (id_item_cotizacion),
    CONSTRAINT uk_item_cotizacion_cot_item UNIQUE (id_cotizacion, id_item_solicitud),
    CONSTRAINT ck_item_cotizacion_1 CHECK (cantidad >= 0),
    CONSTRAINT ck_item_cotizacion_2 CHECK (precio_unitario >= 0),
    CONSTRAINT ck_item_cotizacion_3 CHECK (subtotal >= 0),
    CONSTRAINT ck_item_cotizacion_4 CHECK (cantidad > 0),
    CONSTRAINT fk_item_cotizacion_cotizacion FOREIGN KEY (id_cotizacion) REFERENCES cotizacion (id_cotizacion) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_item_cotizacion_item_solicitud FOREIGN KEY (id_item_solicitud) REFERENCES item_solicitud (id_item_solicitud) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE item_cotizacion IS 'Persistencia de la clase ItemCotizacion';

CREATE TABLE cheque (
    id_cheque                  BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    banco                      VARCHAR(100) NOT NULL,
    monto                      NUMERIC(14,2) NOT NULL,
    fecha_emision              DATE NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'EMITIDO' NOT NULL,
    id_pago                    BIGINT NOT NULL,
    id_cuenta_bancaria         BIGINT NOT NULL,
    id_gerente_financiero      BIGINT NOT NULL,
    cargo_gerente_financiero   VARCHAR(30) GENERATED ALWAYS AS ('GERENTE_FINANCIERO') STORED,
    id_politica_bancarizacion  BIGINT NOT NULL,
    CONSTRAINT pk_cheque PRIMARY KEY (id_cheque),
    CONSTRAINT uk_cheque_nro UNIQUE (nro),
    CONSTRAINT uk_cheque_id_pago UNIQUE (id_pago),
    CONSTRAINT ck_cheque_1 CHECK (monto >= 0),
    CONSTRAINT ck_cheque_2 CHECK (estado IN ('EMITIDO', 'FIRMADO', 'ENVIADO', 'COBRADO')),
    CONSTRAINT fk_cheque_pago FOREIGN KEY (id_pago) REFERENCES pago (id_pago) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cheque_cuenta_bancaria FOREIGN KEY (id_cuenta_bancaria) REFERENCES cuenta_bancaria (id_cuenta_bancaria) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cheque_gerente_financiero FOREIGN KEY (id_gerente_financiero, cargo_gerente_financiero) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT,
    CONSTRAINT fk_cheque_politica_bancarizacion FOREIGN KEY (id_politica_bancarizacion) REFERENCES politica_bancarizacion (id_politica_bancarizacion) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE cheque IS 'Persistencia de la clase Cheque';

CREATE TABLE firma_cheque (
    id_firma_cheque            BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha                      TIMESTAMP NOT NULL,
    firmante                   VARCHAR(100) NOT NULL,
    id_cheque                  BIGINT NOT NULL,
    id_gerente_general         BIGINT NOT NULL,
    cargo_gerente_general      VARCHAR(30) GENERATED ALWAYS AS ('GERENTE_GENERAL') STORED,
    CONSTRAINT pk_firma_cheque PRIMARY KEY (id_firma_cheque),
    CONSTRAINT uk_firma_cheque_id_cheque UNIQUE (id_cheque),
    CONSTRAINT fk_firma_cheque_cheque FOREIGN KEY (id_cheque) REFERENCES cheque (id_cheque) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_firma_cheque_gerente_general FOREIGN KEY (id_gerente_general, cargo_gerente_general) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT
);
COMMENT ON TABLE firma_cheque IS 'Persistencia de la clase FirmaCheque';

CREATE TABLE item_orden_compra (
    id_item_orden_compra       BIGINT GENERATED ALWAYS AS IDENTITY,
    cantidad                   INTEGER NOT NULL,
    precio_unitario            NUMERIC(14,2) NOT NULL,
    subtotal                   NUMERIC(14,2) NOT NULL,
    id_orden_compra            BIGINT NOT NULL,
    id_producto                BIGINT NOT NULL,
    CONSTRAINT pk_item_orden_compra PRIMARY KEY (id_item_orden_compra),
    CONSTRAINT ck_item_orden_compra_1 CHECK (cantidad >= 0),
    CONSTRAINT ck_item_orden_compra_2 CHECK (precio_unitario >= 0),
    CONSTRAINT ck_item_orden_compra_3 CHECK (subtotal >= 0),
    CONSTRAINT ck_item_orden_compra_4 CHECK (cantidad > 0),
    CONSTRAINT fk_item_orden_compra_orden_compra FOREIGN KEY (id_orden_compra) REFERENCES orden_compra (id_orden_compra) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_item_orden_compra_producto FOREIGN KEY (id_producto) REFERENCES producto (id_producto) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE item_orden_compra IS 'Persistencia de la clase ItemOrdenCompra';

CREATE TABLE recepcion (
    id_recepcion               BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha_hora                 TIMESTAMP NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'REGISTRADA' NOT NULL,
    id_asistente_logistica     BIGINT NOT NULL,
    cargo_asistente_logistica  VARCHAR(30) GENERATED ALWAYS AS ('ASISTENTE_LOGISTICA') STORED,
    id_orden_compra            BIGINT NOT NULL,
    id_almacen                 BIGINT NOT NULL,
    id_factura                 BIGINT NOT NULL,
    id_guia_remision           BIGINT NOT NULL,
    CONSTRAINT pk_recepcion PRIMARY KEY (id_recepcion),
    CONSTRAINT uk_recepcion_nro UNIQUE (nro),
    CONSTRAINT uk_recepcion_id_factura UNIQUE (id_factura),
    CONSTRAINT uk_recepcion_id_guia_remision UNIQUE (id_guia_remision),
    CONSTRAINT ck_recepcion_1 CHECK (estado IN ('REGISTRADA', 'CONFORME', 'OBSERVADA')),
    CONSTRAINT fk_recepcion_asistente_logistica FOREIGN KEY (id_asistente_logistica, cargo_asistente_logistica) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT,
    CONSTRAINT fk_recepcion_orden_compra FOREIGN KEY (id_orden_compra) REFERENCES orden_compra (id_orden_compra) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_recepcion_almacen FOREIGN KEY (id_almacen) REFERENCES almacen (id_almacen) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_recepcion_factura FOREIGN KEY (id_factura) REFERENCES factura (id_factura) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_recepcion_guia_remision FOREIGN KEY (id_guia_remision) REFERENCES guia_remision (id_guia_remision) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE recepcion IS 'Persistencia de la clase Recepcion';

CREATE TABLE devolucion (
    id_devolucion              BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha                      DATE NOT NULL,
    motivo                     VARCHAR(255) NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'REGISTRADA' NOT NULL,
    id_recepcion               BIGINT NOT NULL,
    id_proveedor               BIGINT NOT NULL,
    CONSTRAINT pk_devolucion PRIMARY KEY (id_devolucion),
    CONSTRAINT uk_devolucion_nro UNIQUE (nro),
    CONSTRAINT uk_devolucion_id_recepcion UNIQUE (id_recepcion),
    CONSTRAINT ck_devolucion_1 CHECK (estado IN ('REGISTRADA', 'NOTIFICADA', 'ATENDIDA')),
    CONSTRAINT fk_devolucion_recepcion FOREIGN KEY (id_recepcion) REFERENCES recepcion (id_recepcion) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_devolucion_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE devolucion IS 'Persistencia de la clase Devolucion';

CREATE TABLE envio_cheque (
    id_envio_cheque            BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha                      DATE NOT NULL,
    medio                      VARCHAR(30) NOT NULL,
    receptor                   VARCHAR(100) NOT NULL,
    id_cheque                  BIGINT NOT NULL,
    id_proveedor               BIGINT NOT NULL,
    CONSTRAINT pk_envio_cheque PRIMARY KEY (id_envio_cheque),
    CONSTRAINT uk_envio_cheque_id_cheque UNIQUE (id_cheque),
    CONSTRAINT fk_envio_cheque_cheque FOREIGN KEY (id_cheque) REFERENCES cheque (id_cheque) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_envio_cheque_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE envio_cheque IS 'Persistencia de la clase EnvioCheque';

CREATE TABLE orden_internamiento (
    id_orden_internamiento     BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha_emision              TIMESTAMP NOT NULL,
    tiempo_emision_min         INTEGER NOT NULL,
    id_recepcion               BIGINT NOT NULL,
    id_factura                 BIGINT NOT NULL,
    CONSTRAINT pk_orden_internamiento PRIMARY KEY (id_orden_internamiento),
    CONSTRAINT uk_orden_internamiento_nro UNIQUE (nro),
    CONSTRAINT uk_orden_internamiento_id_recepcion UNIQUE (id_recepcion),
    CONSTRAINT uk_orden_internamiento_id_factura UNIQUE (id_factura),
    CONSTRAINT ck_orden_internamiento_1 CHECK (tiempo_emision_min >= 0),
    CONSTRAINT ck_orden_internamiento_2 CHECK (tiempo_emision_min >= 0),
    CONSTRAINT fk_orden_internamiento_recepcion FOREIGN KEY (id_recepcion) REFERENCES recepcion (id_recepcion) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_orden_internamiento_factura FOREIGN KEY (id_factura) REFERENCES factura (id_factura) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE orden_internamiento IS 'Persistencia de la clase OrdenInternamiento';

CREATE TABLE obligacion_pago (
    id_obligacion_pago         BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    importe                    NUMERIC(14,2) NOT NULL,
    fecha_vencimiento          DATE NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'PENDIENTE' NOT NULL,
    tipo_acreedor              VARCHAR(20) NOT NULL,
    id_tesorero                BIGINT NOT NULL,
    cargo_tesorero             VARCHAR(30) GENERATED ALWAYS AS ('TESORERO') STORED,
    id_orden_internamiento     BIGINT NOT NULL,
    id_proveedor               BIGINT NOT NULL,
    id_registro_obligaciones   BIGINT NOT NULL,
    CONSTRAINT pk_obligacion_pago PRIMARY KEY (id_obligacion_pago),
    CONSTRAINT uk_obligacion_pago_nro UNIQUE (nro),
    CONSTRAINT uk_obligacion_pago_id_orden_internamiento UNIQUE (id_orden_internamiento),
    CONSTRAINT ck_obligacion_pago_1 CHECK (importe >= 0),
    CONSTRAINT ck_obligacion_pago_2 CHECK (estado IN ('PENDIENTE', 'PAGADA', 'VENCIDA')),
    CONSTRAINT ck_obligacion_pago_3 CHECK (tipo_acreedor IN ('PROVEEDOR', 'ESPECIAL')),
    CONSTRAINT fk_obligacion_pago_tesorero FOREIGN KEY (id_tesorero, cargo_tesorero) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT,
    CONSTRAINT fk_obligacion_pago_orden_internamiento FOREIGN KEY (id_orden_internamiento) REFERENCES orden_internamiento (id_orden_internamiento) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_obligacion_pago_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_obligacion_pago_registro_obligaciones FOREIGN KEY (id_registro_obligaciones) REFERENCES registro_obligaciones (id_registro_obligaciones) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE obligacion_pago IS 'Persistencia de la clase ObligacionPago';

CREATE TABLE detalle_liquidacion (
    id_detalle_liquidacion     BIGINT GENERATED ALWAYS AS IDENTITY,
    importe                    NUMERIC(14,2) NOT NULL,
    id_liquidacion             BIGINT NOT NULL,
    id_obligacion_pago         BIGINT NOT NULL,
    CONSTRAINT pk_detalle_liquidacion PRIMARY KEY (id_detalle_liquidacion),
    CONSTRAINT uk_detalle_liquidacion_id_obligacion_pago UNIQUE (id_obligacion_pago),
    CONSTRAINT ck_detalle_liquidacion_1 CHECK (importe >= 0),
    CONSTRAINT fk_detalle_liquidacion_liquidacion FOREIGN KEY (id_liquidacion) REFERENCES liquidacion (id_liquidacion) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detalle_liquidacion_obligacion_pago FOREIGN KEY (id_obligacion_pago) REFERENCES obligacion_pago (id_obligacion_pago) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE detalle_liquidacion IS 'Persistencia de la clase DetalleLiquidacion';

CREATE TABLE asiento_contable (
    id_asiento_contable        BIGINT GENERATED ALWAYS AS IDENTITY,
    nro                        VARCHAR(20) NOT NULL,
    fecha                      DATE NOT NULL,
    glosa                      VARCHAR(255) NOT NULL,
    debe                       NUMERIC(14,2) NOT NULL,
    haber                      NUMERIC(14,2) NOT NULL,
    id_asistente_contabilidad  BIGINT NOT NULL,
    cargo_asistente_contabilidad VARCHAR(30) GENERATED ALWAYS AS ('ASISTENTE_CONTABILIDAD') STORED,
    id_obligacion_pago         BIGINT NOT NULL,
    CONSTRAINT pk_asiento_contable PRIMARY KEY (id_asiento_contable),
    CONSTRAINT uk_asiento_contable_nro UNIQUE (nro),
    CONSTRAINT uk_asiento_contable_id_obligacion_pago UNIQUE (id_obligacion_pago),
    CONSTRAINT ck_asiento_contable_1 CHECK (debe >= 0),
    CONSTRAINT ck_asiento_contable_2 CHECK (haber >= 0),
    CONSTRAINT ck_asiento_contable_3 CHECK (debe = haber),
    CONSTRAINT fk_asiento_contable_asistente_contabilidad FOREIGN KEY (id_asistente_contabilidad, cargo_asistente_contabilidad) REFERENCES empleado (id_empleado, cargo) ON DELETE RESTRICT,
    CONSTRAINT fk_asiento_contable_obligacion_pago FOREIGN KEY (id_obligacion_pago) REFERENCES obligacion_pago (id_obligacion_pago) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE asiento_contable IS 'Persistencia de la clase AsientoContable';

CREATE TABLE item_recepcion (
    id_item_recepcion          BIGINT GENERATED ALWAYS AS IDENTITY,
    cantidad_recibida          INTEGER NOT NULL,
    estado_item                VARCHAR(20) DEFAULT 'CONFORME' NOT NULL,
    conforme                   BOOLEAN NOT NULL,
    id_recepcion               BIGINT NOT NULL,
    id_item_orden_compra       BIGINT NOT NULL,
    CONSTRAINT pk_item_recepcion PRIMARY KEY (id_item_recepcion),
    CONSTRAINT uk_item_recepcion_rec_item UNIQUE (id_recepcion, id_item_orden_compra),
    CONSTRAINT ck_item_recepcion_1 CHECK (cantidad_recibida >= 0),
    CONSTRAINT ck_item_recepcion_2 CHECK (estado_item IN ('CONFORME', 'OBSERVADO', 'RECHAZADO')),
    CONSTRAINT fk_item_recepcion_recepcion FOREIGN KEY (id_recepcion) REFERENCES recepcion (id_recepcion) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_item_recepcion_item_orden_compra FOREIGN KEY (id_item_orden_compra) REFERENCES item_orden_compra (id_item_orden_compra) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE item_recepcion IS 'Persistencia de la clase ItemRecepcion';

CREATE TABLE cronograma_pago (
    id_cronograma_pago         BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha_programada           DATE NOT NULL,
    monto                      NUMERIC(14,2) NOT NULL,
    id_obligacion_pago         BIGINT NOT NULL,
    CONSTRAINT pk_cronograma_pago PRIMARY KEY (id_cronograma_pago),
    CONSTRAINT ck_cronograma_pago_1 CHECK (monto >= 0),
    CONSTRAINT fk_cronograma_pago_obligacion_pago FOREIGN KEY (id_obligacion_pago) REFERENCES obligacion_pago (id_obligacion_pago) ON UPDATE CASCADE ON DELETE CASCADE
);
COMMENT ON TABLE cronograma_pago IS 'Persistencia de la clase CronogramaPago';

CREATE TABLE alerta_vencimiento (
    id_alerta_vencimiento      BIGINT GENERATED ALWAYS AS IDENTITY,
    fecha                      DATE NOT NULL,
    tipo                       VARCHAR(30) NOT NULL,
    mensaje                    VARCHAR(255) NOT NULL,
    estado                     VARCHAR(20) DEFAULT 'GENERADA' NOT NULL,
    id_obligacion_pago         BIGINT NOT NULL,
    id_notificacion            BIGINT NOT NULL,
    CONSTRAINT pk_alerta_vencimiento PRIMARY KEY (id_alerta_vencimiento),
    CONSTRAINT uk_alerta_vencimiento_id_notificacion UNIQUE (id_notificacion),
    CONSTRAINT ck_alerta_vencimiento_1 CHECK (estado IN ('GENERADA', 'NOTIFICADA')),
    CONSTRAINT fk_alerta_vencimiento_obligacion_pago FOREIGN KEY (id_obligacion_pago) REFERENCES obligacion_pago (id_obligacion_pago) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_alerta_vencimiento_notificacion FOREIGN KEY (id_notificacion) REFERENCES notificacion (id_notificacion) ON UPDATE CASCADE ON DELETE RESTRICT
);
COMMENT ON TABLE alerta_vencimiento IS 'Persistencia de la clase AlertaVencimiento';

-- ---------------------------------------------------------------
-- 2. ÍNDICES sobre claves foráneas
-- ---------------------------------------------------------------
CREATE INDEX ix_producto_id_catalogo_productos ON producto (id_catalogo_productos);
CREATE INDEX ix_rol_permiso_id_permiso ON rol_permiso (id_permiso);
CREATE INDEX ix_proveedor_id_cartera_proveedores ON proveedor (id_cartera_proveedores);
CREATE INDEX ix_area_id_empresa ON area (id_empresa);
CREATE INDEX ix_factura_id_proveedor ON factura (id_proveedor);
CREATE INDEX ix_empleado_id_area ON empleado (id_area);
CREATE INDEX ix_acuerdo_comercial_id_proveedor ON acuerdo_comercial (id_proveedor);
CREATE INDEX ix_acuerdo_comercial_id_jefe_logistica ON acuerdo_comercial (id_jefe_logistica);
CREATE INDEX ix_solicitud_cotizacion_id_jefe_logistica ON solicitud_cotizacion (id_jefe_logistica);
CREATE INDEX ix_liquidacion_id_tesorero ON liquidacion (id_tesorero);
CREATE INDEX ix_liquidacion_id_gerente_financiero ON liquidacion (id_gerente_financiero);
CREATE INDEX ix_notificacion_id_empleado ON notificacion (id_empleado);
CREATE INDEX ix_reporte_id_registro_obligaciones ON reporte (id_registro_obligaciones);
CREATE INDEX ix_reporte_id_empleado ON reporte (id_empleado);
CREATE INDEX ix_usuario_rol_id_rol ON usuario_rol (id_rol);
CREATE INDEX ix_solicitud_proveedor_id_proveedor ON solicitud_proveedor (id_proveedor);
CREATE INDEX ix_condicion_comercial_id_acuerdo_comercial ON condicion_comercial (id_acuerdo_comercial);
CREATE INDEX ix_item_solicitud_id_solicitud_cotizacion ON item_solicitud (id_solicitud_cotizacion);
CREATE INDEX ix_item_solicitud_id_producto ON item_solicitud (id_producto);
CREATE INDEX ix_cotizacion_id_proveedor ON cotizacion (id_proveedor);
CREATE INDEX ix_cotizacion_id_solicitud_cotizacion ON cotizacion (id_solicitud_cotizacion);
CREATE INDEX ix_cotizacion_id_jefe_logistica ON cotizacion (id_jefe_logistica);
CREATE INDEX ix_pago_id_liquidacion ON pago (id_liquidacion);
CREATE INDEX ix_bitacora_id_usuario ON bitacora (id_usuario);
CREATE INDEX ix_orden_compra_id_acuerdo_comercial ON orden_compra (id_acuerdo_comercial);
CREATE INDEX ix_orden_compra_id_proveedor ON orden_compra (id_proveedor);
CREATE INDEX ix_item_cotizacion_id_cotizacion ON item_cotizacion (id_cotizacion);
CREATE INDEX ix_item_cotizacion_id_item_solicitud ON item_cotizacion (id_item_solicitud);
CREATE INDEX ix_cheque_id_cuenta_bancaria ON cheque (id_cuenta_bancaria);
CREATE INDEX ix_cheque_id_gerente_financiero ON cheque (id_gerente_financiero);
CREATE INDEX ix_cheque_id_politica_bancarizacion ON cheque (id_politica_bancarizacion);
CREATE INDEX ix_firma_cheque_id_gerente_general ON firma_cheque (id_gerente_general);
CREATE INDEX ix_item_orden_compra_id_orden_compra ON item_orden_compra (id_orden_compra);
CREATE INDEX ix_item_orden_compra_id_producto ON item_orden_compra (id_producto);
CREATE INDEX ix_recepcion_id_asistente_logistica ON recepcion (id_asistente_logistica);
CREATE INDEX ix_recepcion_id_orden_compra ON recepcion (id_orden_compra);
CREATE INDEX ix_recepcion_id_almacen ON recepcion (id_almacen);
CREATE INDEX ix_devolucion_id_proveedor ON devolucion (id_proveedor);
CREATE INDEX ix_envio_cheque_id_proveedor ON envio_cheque (id_proveedor);
CREATE INDEX ix_obligacion_pago_id_tesorero ON obligacion_pago (id_tesorero);
CREATE INDEX ix_obligacion_pago_id_proveedor ON obligacion_pago (id_proveedor);
CREATE INDEX ix_obligacion_pago_id_registro_obligaciones ON obligacion_pago (id_registro_obligaciones);
CREATE INDEX ix_detalle_liquidacion_id_liquidacion ON detalle_liquidacion (id_liquidacion);
CREATE INDEX ix_asiento_contable_id_asistente_contabilidad ON asiento_contable (id_asistente_contabilidad);
CREATE INDEX ix_item_recepcion_id_recepcion ON item_recepcion (id_recepcion);
CREATE INDEX ix_item_recepcion_id_item_orden_compra ON item_recepcion (id_item_orden_compra);
CREATE INDEX ix_cronograma_pago_id_obligacion_pago ON cronograma_pago (id_obligacion_pago);
CREATE INDEX ix_alerta_vencimiento_id_obligacion_pago ON alerta_vencimiento (id_obligacion_pago);
CREATE INDEX ix_cotizacion_estado ON cotizacion (estado);
CREATE INDEX ix_orden_compra_estado ON orden_compra (estado);
CREATE INDEX ix_obligacion_pago_estado ON obligacion_pago (estado);
CREATE INDEX ix_obligacion_pago_fecha_vencimiento ON obligacion_pago (fecha_vencimiento);
CREATE INDEX ix_bitacora_fecha_hora ON bitacora (fecha_hora);
CREATE INDEX ix_liquidacion_estado ON liquidacion (estado);

-- ---------------------------------------------------------------
-- 3. VISTAS Y FUNCIONES DE CONSULTA
-- ---------------------------------------------------------------
CREATE VIEW v_cuadro_comparativo AS
SELECT s.nro AS solicitud, c.nro AS cotizacion, p.ruc, p.razon_social, c.moneda,
       c.monto_total, c.forma_pago, c.vigencia, c.estado
FROM cotizacion c
JOIN solicitud_cotizacion s ON s.id_solicitud_cotizacion = c.id_solicitud_cotizacion
JOIN proveedor p            ON p.id_proveedor = c.id_proveedor;

CREATE VIEW v_obligaciones_pendientes AS
SELECT o.nro, p.ruc, p.razon_social, o.importe, o.fecha_vencimiento,
       (o.fecha_vencimiento - CURRENT_DATE) AS dias_para_vencer, o.estado
FROM obligacion_pago o
JOIN proveedor p ON p.id_proveedor = o.id_proveedor
WHERE o.estado IN ('PENDIENTE','VENCIDA');

CREATE VIEW v_liquidacion_detalle AS
SELECT l.nro AS liquidacion, l.estado, o.nro AS obligacion, d.importe
FROM liquidacion l
JOIN detalle_liquidacion d ON d.id_liquidacion = l.id_liquidacion
JOIN obligacion_pago o     ON o.id_obligacion_pago = d.id_obligacion_pago;

CREATE FUNCTION fn_obligaciones_por_vencer(p_dias INTEGER)
RETURNS TABLE (nro VARCHAR, razon_social VARCHAR, fecha_vencimiento DATE, importe NUMERIC)
LANGUAGE sql STABLE AS $$
    SELECT o.nro, p.razon_social, o.fecha_vencimiento, o.importe
    FROM obligacion_pago o JOIN proveedor p ON p.id_proveedor = o.id_proveedor
    WHERE o.estado = 'PENDIENTE' AND o.fecha_vencimiento <= CURRENT_DATE + p_dias
    ORDER BY o.fecha_vencimiento;
$$;

-- Regla de negocio: una obligación pagada no puede volver a PENDIENTE
CREATE FUNCTION fn_obligacion_estado() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.estado = 'PAGADA' AND NEW.estado <> 'PAGADA' THEN
        RAISE EXCEPTION 'La obligación % ya fue pagada y no puede cambiar de estado', OLD.nro;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tg_obligacion_estado BEFORE UPDATE OF estado ON obligacion_pago
    FOR EACH ROW EXECUTE FUNCTION fn_obligacion_estado();

-- ---------------------------------------------------------------
-- 4. DATOS INICIALES (semillas)
-- ---------------------------------------------------------------
INSERT INTO empresa (ruc, razon_social, nombre_comercial) VALUES
    ('20100123456', 'Urbano Express Perú S.A.', 'Urbano Express');
INSERT INTO area (codigo, nombre, id_empresa) VALUES
    ('LOG', 'Logística', (SELECT id_empresa FROM empresa WHERE ruc = '20100123456')),
    ('FIN', 'Finanzas', (SELECT id_empresa FROM empresa WHERE ruc = '20100123456')),
    ('CON', 'Contabilidad', (SELECT id_empresa FROM empresa WHERE ruc = '20100123456')),
    ('GER', 'Gerencia General', (SELECT id_empresa FROM empresa WHERE ruc = '20100123456'));
INSERT INTO empleado (dni, nombres, apellidos, correo, cargo, id_area) VALUES
    ('40111222', 'Carlos', 'Ramírez Soto', 'cramirez@urbanoexpress.pe', 'JEFE_LOGISTICA', (SELECT id_area FROM area WHERE codigo = 'LOG')),
    ('40222333', 'Lucía', 'Paredes Vega', 'lparedes@urbanoexpress.pe', 'ASISTENTE_LOGISTICA', (SELECT id_area FROM area WHERE codigo = 'LOG')),
    ('40333444', 'Marco', 'Salazar Peña', 'msalazar@urbanoexpress.pe', 'TESORERO', (SELECT id_area FROM area WHERE codigo = 'FIN')),
    ('40444555', 'Rosa', 'Quispe Mamani', 'rquispe@urbanoexpress.pe', 'ASISTENTE_CONTABILIDAD', (SELECT id_area FROM area WHERE codigo = 'CON')),
    ('40555666', 'Jorge', 'Valdivia Ríos', 'jvaldivia@urbanoexpress.pe', 'GERENTE_FINANCIERO', (SELECT id_area FROM area WHERE codigo = 'FIN')),
    ('40666777', 'Elena', 'Castañeda Luna', 'ecastaneda@urbanoexpress.pe', 'GERENTE_GENERAL', (SELECT id_area FROM area WHERE codigo = 'GER'));
INSERT INTO rol (nombre, descripcion) VALUES
    ('Jefe de Logística', 'Rol operativo: Jefe de Logística'),
    ('Asistente de Logística', 'Rol operativo: Asistente de Logística'),
    ('Tesorero', 'Rol operativo: Tesorero'),
    ('Asistente de Contabilidad', 'Rol operativo: Asistente de Contabilidad'),
    ('Gerente Financiero', 'Rol operativo: Gerente Financiero'),
    ('Gerente General', 'Rol operativo: Gerente General');
INSERT INTO permiso (codigo, descripcion) VALUES
    ('COMPRAS_GESTIONAR', 'Gestionar compras a proveedores'),
    ('RECEPCION_REGISTRAR', 'Registrar recepción e internamiento'),
    ('OBLIGACIONES_REGISTRAR', 'Registrar obligaciones de pago'),
    ('PAGO_LIQUIDAR', 'Emitir liquidaciones'),
    ('PAGO_APROBAR', 'Aprobar liquidaciones y emitir cheques'),
    ('CHEQUE_FIRMAR', 'Firmar cheques'),
    ('CONTABILIDAD_REGISTRAR', 'Registrar asientos contables'),
    ('REPORTES_CONSULTAR', 'Consultar reportes y bitácora');
INSERT INTO rol_permiso (id_rol, id_permiso) VALUES
    ((SELECT id_rol FROM rol WHERE nombre = 'Jefe de Logística'), (SELECT id_permiso FROM permiso WHERE codigo = 'COMPRAS_GESTIONAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Jefe de Logística'), (SELECT id_permiso FROM permiso WHERE codigo = 'RECEPCION_REGISTRAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Jefe de Logística'), (SELECT id_permiso FROM permiso WHERE codigo = 'REPORTES_CONSULTAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Asistente de Logística'), (SELECT id_permiso FROM permiso WHERE codigo = 'RECEPCION_REGISTRAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Tesorero'), (SELECT id_permiso FROM permiso WHERE codigo = 'OBLIGACIONES_REGISTRAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Tesorero'), (SELECT id_permiso FROM permiso WHERE codigo = 'PAGO_LIQUIDAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Tesorero'), (SELECT id_permiso FROM permiso WHERE codigo = 'REPORTES_CONSULTAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Asistente de Contabilidad'), (SELECT id_permiso FROM permiso WHERE codigo = 'CONTABILIDAD_REGISTRAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Gerente Financiero'), (SELECT id_permiso FROM permiso WHERE codigo = 'PAGO_APROBAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Gerente Financiero'), (SELECT id_permiso FROM permiso WHERE codigo = 'REPORTES_CONSULTAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Gerente General'), (SELECT id_permiso FROM permiso WHERE codigo = 'CHEQUE_FIRMAR')),
    ((SELECT id_rol FROM rol WHERE nombre = 'Gerente General'), (SELECT id_permiso FROM permiso WHERE codigo = 'REPORTES_CONSULTAR'));
INSERT INTO usuario (usuario, clave_hash, estado, id_empleado) VALUES
    ('cramirez', '$2b$12$HASH_DE_EJEMPLO_cramirez', 'ACTIVO', (SELECT id_empleado FROM empleado WHERE dni = '40111222')),
    ('lparedes', '$2b$12$HASH_DE_EJEMPLO_lparedes', 'ACTIVO', (SELECT id_empleado FROM empleado WHERE dni = '40222333')),
    ('msalazar', '$2b$12$HASH_DE_EJEMPLO_msalazar', 'ACTIVO', (SELECT id_empleado FROM empleado WHERE dni = '40333444')),
    ('rquispe', '$2b$12$HASH_DE_EJEMPLO_rquispe', 'ACTIVO', (SELECT id_empleado FROM empleado WHERE dni = '40444555')),
    ('jvaldivia', '$2b$12$HASH_DE_EJEMPLO_jvaldivia', 'ACTIVO', (SELECT id_empleado FROM empleado WHERE dni = '40555666')),
    ('ecastaneda', '$2b$12$HASH_DE_EJEMPLO_ecastaneda', 'ACTIVO', (SELECT id_empleado FROM empleado WHERE dni = '40666777'));
INSERT INTO usuario_rol (id_usuario, id_rol) VALUES
    ((SELECT id_usuario FROM usuario WHERE usuario = 'cramirez'), (SELECT id_rol FROM rol WHERE nombre = 'Jefe de Logística')),
    ((SELECT id_usuario FROM usuario WHERE usuario = 'lparedes'), (SELECT id_rol FROM rol WHERE nombre = 'Asistente de Logística')),
    ((SELECT id_usuario FROM usuario WHERE usuario = 'msalazar'), (SELECT id_rol FROM rol WHERE nombre = 'Tesorero')),
    ((SELECT id_usuario FROM usuario WHERE usuario = 'rquispe'), (SELECT id_rol FROM rol WHERE nombre = 'Asistente de Contabilidad')),
    ((SELECT id_usuario FROM usuario WHERE usuario = 'jvaldivia'), (SELECT id_rol FROM rol WHERE nombre = 'Gerente Financiero')),
    ((SELECT id_usuario FROM usuario WHERE usuario = 'ecastaneda'), (SELECT id_rol FROM rol WHERE nombre = 'Gerente General'));
INSERT INTO cartera_proveedores (fecha_actualizacion) VALUES (CURRENT_DATE);
INSERT INTO catalogo_productos (version, fecha_actualizacion) VALUES ('1.0', CURRENT_DATE);
INSERT INTO registro_obligaciones (fecha_apertura, periodo) VALUES (CURRENT_DATE, to_char(CURRENT_DATE,'YYYY-MM'));
INSERT INTO politica_bancarizacion (umbral_soles, umbral_dolares) VALUES (2000.00, 500.00);
INSERT INTO almacen (codigo, nombre, ubicacion, posiciones) VALUES ('ALM-01','Almacén Central','Callao, Av. Argentina 1500',240);
INSERT INTO producto (codigo, nombre, unidad_medida, tipo, id_catalogo_productos) VALUES
    ('PRD-001', 'Neumático 295/80 R22.5', 'UNIDAD', 'REPUESTO', (SELECT id_catalogo_productos FROM catalogo_productos ORDER BY 1 LIMIT 1)),
    ('PRD-002', 'Aceite de motor 15W-40 (balde 5 gal)', 'BALDE', 'INSUMO', (SELECT id_catalogo_productos FROM catalogo_productos ORDER BY 1 LIMIT 1)),
    ('PRD-003', 'Filtro de aire industrial', 'UNIDAD', 'REPUESTO', (SELECT id_catalogo_productos FROM catalogo_productos ORDER BY 1 LIMIT 1));
INSERT INTO especificacion_producto (caracteristicas, marca, modelo, id_producto) VALUES
    ('Radial, uso mixto', 'Bridgestone', 'M840', (SELECT id_producto FROM producto WHERE codigo = 'PRD-001')),
    ('API CK-4', 'Shell', 'Rimula R4', (SELECT id_producto FROM producto WHERE codigo = 'PRD-002'));
INSERT INTO proveedor (ruc, razon_social, contacto, telefono, correo, direccion, estado, id_cartera_proveedores) VALUES
    ('20512345678', 'Llantas del Perú S.A.C.', 'Andrea Flores', '014445566', 'ventas@llantasperu.pe', 'Av. Colonial 2300, Lima', 'ACTIVO', (SELECT id_cartera_proveedores FROM cartera_proveedores ORDER BY 1 LIMIT 1)),
    ('20523456789', 'Lubricantes Andinos S.R.L.', 'Pedro Ccori', '014447788', 'ventas@lubandinos.pe', 'Av. Argentina 800, Callao', 'ACTIVO', (SELECT id_cartera_proveedores FROM cartera_proveedores ORDER BY 1 LIMIT 1)),
    ('20534567890', 'Repuestos Pesados S.A.', 'Julia Medina', '014449900', 'contacto@reppesados.pe', 'Av. Industrial 450, Lima', 'ACTIVO', (SELECT id_cartera_proveedores FROM cartera_proveedores ORDER BY 1 LIMIT 1));
INSERT INTO cuenta_bancaria (banco, nro_cuenta, moneda) VALUES
    ('BCP', '193-1234567-0-11', 'PEN'),
    ('BBVA', '0011-0123-0200456789', 'USD');
