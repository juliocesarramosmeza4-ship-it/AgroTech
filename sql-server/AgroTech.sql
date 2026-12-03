-- ========================================================================
-- Script de creación de base de datos - AgroTech (AgroData Labs)
-- Motor: Microsoft SQL Server 2019 o superior
-- Curso: 1ASI0787 Base de datos - TB1
-- ------------------------------------------------------------------------
-- Convenciones de nombres de restricciones e índices:
--   PK_<Tabla>                 Clave primaria
--   FK_<Tabla>_<TablaPadre>    Clave foránea
--   UQ_<Tabla>_<columna>       Restricción de unicidad
--   CK_<Tabla>_<regla>         Restricción de dominio (CHECK)
--   DF_<Tabla>_<columna>       Valor por defecto
--   IX_<Tabla>_<columna>       Índice no agrupado sobre clave foránea
-- Reglas de integridad referencial:
--   Todas las claves foráneas se declaran con ON DELETE NO ACTION y
--   ON UPDATE NO ACTION. No se permite eliminar un registro padre que
--   tenga registros hijos (se conserva el historial agronómico) y las
--   claves IDENTITY no se actualizan. La baja de fincas, sectores y
--   empleados es lógica, mediante la columna estado (BIT).
-- ========================================================================

IF DB_ID('AgroTech') IS NULL
    CREATE DATABASE AgroTech;
GO

USE AgroTech;
GO

-- Permite reejecutar el script en desarrollo: elimina las tablas en orden
-- inverso de dependencia.
DROP TABLE IF EXISTS AplicacionFertilizante;
DROP TABLE IF EXISTS MantenimientoMaquinaria;
DROP TABLE IF EXISTS TurnoTrabajo;
DROP TABLE IF EXISTS Cultivo;
DROP TABLE IF EXISTS Maquinaria;
DROP TABLE IF EXISTS Empleado;
DROP TABLE IF EXISTS Sector;
DROP TABLE IF EXISTS TipoFertilizante;
DROP TABLE IF EXISTS TipoSuelo;
DROP TABLE IF EXISTS Rol;
DROP TABLE IF EXISTS Finca;
GO

-- ========================================================================
-- 1. Tablas independientes (catálogos y finca)
-- ========================================================================
CREATE TABLE Finca (
    idFinca           INT IDENTITY(1,1) NOT NULL,
    nombreFinca       VARCHAR(100)      NOT NULL,
    ruc               CHAR(11)          NOT NULL,
    direccion         VARCHAR(150)      NULL,
    distrito          VARCHAR(60)       NULL,
    provincia         VARCHAR(60)       NULL,
    region            VARCHAR(60)       NULL,
    hectareasTotales  DECIMAL(10,2)     NOT NULL,
    fechaRegistro     DATE              NOT NULL CONSTRAINT DF_Finca_fechaRegistro DEFAULT (CAST(GETDATE() AS DATE)),
    estado            BIT               NOT NULL CONSTRAINT DF_Finca_estado DEFAULT (1),
    CONSTRAINT PK_Finca PRIMARY KEY (idFinca),
    CONSTRAINT UQ_Finca_ruc UNIQUE (ruc),
    CONSTRAINT CK_Finca_ruc CHECK (LEN(ruc) = 11 AND ruc NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_Finca_hectareasTotales CHECK (hectareasTotales > 0)
);

CREATE TABLE Rol (
    idRol        INT IDENTITY(1,1) NOT NULL,
    nombreRol    VARCHAR(50)       NOT NULL,
    descripcion  VARCHAR(200)      NULL,
    nivelAcceso  TINYINT           NOT NULL,
    salarioBase  DECIMAL(10,2)     NOT NULL,
    CONSTRAINT PK_Rol PRIMARY KEY (idRol),
    CONSTRAINT UQ_Rol_nombreRol UNIQUE (nombreRol),
    CONSTRAINT CK_Rol_nivelAcceso CHECK (nivelAcceso BETWEEN 1 AND 5),
    CONSTRAINT CK_Rol_salarioBase CHECK (salarioBase > 0)
);

CREATE TABLE TipoSuelo (
    idTipoSuelo       INT IDENTITY(1,1) NOT NULL,
    nombreTipoSuelo   VARCHAR(60)       NOT NULL,
    textura           VARCHAR(40)       NOT NULL,
    phPromedio        DECIMAL(4,2)      NULL,
    retencionHidrica  DECIMAL(5,2)      NULL,
    descripcion       VARCHAR(200)      NULL,
    CONSTRAINT PK_TipoSuelo PRIMARY KEY (idTipoSuelo),
    CONSTRAINT UQ_TipoSuelo_nombreTipoSuelo UNIQUE (nombreTipoSuelo),
    CONSTRAINT CK_TipoSuelo_textura CHECK (textura IN ('Arenosa', 'Franco arenosa', 'Franca', 'Franco limosa', 'Limosa', 'Franco arcillosa', 'Arcillosa')),
    CONSTRAINT CK_TipoSuelo_phPromedio CHECK (phPromedio BETWEEN 0 AND 14),
    CONSTRAINT CK_TipoSuelo_retencionHidrica CHECK (retencionHidrica BETWEEN 0 AND 100)
);

CREATE TABLE TipoFertilizante (
    idTipoFertilizante  INT IDENTITY(1,1) NOT NULL,
    nombreComercial     VARCHAR(80)       NOT NULL,
    composicionNPK      VARCHAR(20)       NOT NULL,
    presentacion        VARCHAR(40)       NOT NULL,
    unidadMedida        VARCHAR(15)       NOT NULL,
    costoUnitario       DECIMAL(10,2)     NOT NULL,
    esOrganico          BIT               NOT NULL CONSTRAINT DF_TipoFertilizante_esOrganico DEFAULT (0),
    CONSTRAINT PK_TipoFertilizante PRIMARY KEY (idTipoFertilizante),
    CONSTRAINT UQ_TipoFertilizante_nombreComercial UNIQUE (nombreComercial),
    CONSTRAINT CK_TipoFertilizante_composicionNPK CHECK (composicionNPK LIKE '[0-9]%-[0-9]%-[0-9]%'),
    CONSTRAINT CK_TipoFertilizante_presentacion CHECK (presentacion IN ('Granulado', 'Líquido', 'Soluble', 'Polvo')),
    CONSTRAINT CK_TipoFertilizante_unidadMedida CHECK (unidadMedida IN ('kg', 'g', 'L', 'mL', 't')),
    CONSTRAINT CK_TipoFertilizante_costoUnitario CHECK (costoUnitario >= 0)
);

-- ========================================================================
-- 2. Tablas con dependencias de primer nivel
-- ========================================================================
CREATE TABLE Sector (
    idSector       INT IDENTITY(1,1) NOT NULL,
    idFinca        INT               NOT NULL,
    idTipoSuelo    INT               NOT NULL,
    codigoSector   VARCHAR(20)       NOT NULL,
    nombreSector   VARCHAR(80)       NULL,
    areaHectareas  DECIMAL(10,2)     NOT NULL,
    latitud        DECIMAL(9,6)      NULL,
    longitud       DECIMAL(9,6)      NULL,
    sistemaRiego   VARCHAR(40)       NOT NULL,
    estado         BIT               NOT NULL CONSTRAINT DF_Sector_estado DEFAULT (1),
    CONSTRAINT PK_Sector PRIMARY KEY (idSector),
    CONSTRAINT FK_Sector_Finca FOREIGN KEY (idFinca)
        REFERENCES Finca (idFinca) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Sector_TipoSuelo FOREIGN KEY (idTipoSuelo)
        REFERENCES TipoSuelo (idTipoSuelo) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT UQ_Sector_idFinca_codigoSector UNIQUE (idFinca, codigoSector),
    CONSTRAINT CK_Sector_areaHectareas CHECK (areaHectareas > 0),
    CONSTRAINT CK_Sector_latitud CHECK (latitud BETWEEN -90 AND 90),
    CONSTRAINT CK_Sector_longitud CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT CK_Sector_sistemaRiego CHECK (sistemaRiego IN ('Goteo', 'Aspersión', 'Gravedad'))
);

CREATE TABLE Empleado (
    idEmpleado       INT IDENTITY(1,1) NOT NULL,
    idFinca          INT               NOT NULL,
    idRol            INT               NOT NULL,
    dni              CHAR(8)           NOT NULL,
    nombres          VARCHAR(60)       NOT NULL,
    apellidos        VARCHAR(60)       NOT NULL,
    fechaNacimiento  DATE              NULL,
    fechaIngreso     DATE              NOT NULL,
    telefono         VARCHAR(15)       NULL,
    correo           VARCHAR(100)      NULL,
    estado           BIT               NOT NULL CONSTRAINT DF_Empleado_estado DEFAULT (1),
    CONSTRAINT PK_Empleado PRIMARY KEY (idEmpleado),
    CONSTRAINT FK_Empleado_Finca FOREIGN KEY (idFinca)
        REFERENCES Finca (idFinca) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Empleado_Rol FOREIGN KEY (idRol)
        REFERENCES Rol (idRol) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT UQ_Empleado_dni UNIQUE (dni),
    CONSTRAINT CK_Empleado_dni CHECK (LEN(dni) = 8 AND dni NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_Empleado_fechas CHECK (fechaNacimiento < fechaIngreso),
    CONSTRAINT CK_Empleado_correo CHECK (correo LIKE '%_@_%._%')
);

CREATE TABLE Maquinaria (
    idMaquinaria      INT IDENTITY(1,1) NOT NULL,
    idFinca           INT               NOT NULL,
    codigoInterno     VARCHAR(20)       NOT NULL,
    nombreMaquinaria  VARCHAR(80)       NOT NULL,
    tipoMaquinaria    VARCHAR(50)       NOT NULL,
    marca             VARCHAR(50)       NULL,
    modelo            VARCHAR(50)       NULL,
    anioFabricacion   SMALLINT          NULL,
    horasUso          DECIMAL(10,2)     NOT NULL CONSTRAINT DF_Maquinaria_horasUso DEFAULT (0),
    estadoOperativo   VARCHAR(20)       NOT NULL CONSTRAINT DF_Maquinaria_estadoOperativo DEFAULT ('Operativo'),
    CONSTRAINT PK_Maquinaria PRIMARY KEY (idMaquinaria),
    CONSTRAINT FK_Maquinaria_Finca FOREIGN KEY (idFinca)
        REFERENCES Finca (idFinca) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT UQ_Maquinaria_codigoInterno UNIQUE (codigoInterno),
    CONSTRAINT CK_Maquinaria_tipoMaquinaria CHECK (tipoMaquinaria IN ('Tractor', 'Cosechadora', 'Pulverizadora', 'Bomba de riego', 'Implemento')),
    CONSTRAINT CK_Maquinaria_anioFabricacion CHECK (anioFabricacion BETWEEN 1950 AND YEAR(GETDATE()) + 1),
    CONSTRAINT CK_Maquinaria_horasUso CHECK (horasUso >= 0),
    CONSTRAINT CK_Maquinaria_estadoOperativo CHECK (estadoOperativo IN ('Operativo', 'En mantenimiento', 'Fuera de servicio'))
);

-- ========================================================================
-- 3. Tablas con dependencias de segundo nivel
-- ========================================================================
CREATE TABLE Cultivo (
    idCultivo             INT IDENTITY(1,1) NOT NULL,
    idSector              INT               NOT NULL,
    nombreComun           VARCHAR(60)       NOT NULL,
    nombreCientifico      VARCHAR(80)       NULL,
    variedad              VARCHAR(60)       NULL,
    fechaSiembra          DATE              NOT NULL,
    fechaCosechaEstimada  DATE              NULL,
    densidadSiembra       DECIMAL(10,2)     NULL,
    estadoFenologico      VARCHAR(40)       NOT NULL CONSTRAINT DF_Cultivo_estadoFenologico DEFAULT ('Siembra'),
    rendimientoEstimado   DECIMAL(10,2)     NULL,
    CONSTRAINT PK_Cultivo PRIMARY KEY (idCultivo),
    CONSTRAINT FK_Cultivo_Sector FOREIGN KEY (idSector)
        REFERENCES Sector (idSector) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT CK_Cultivo_fechas CHECK (fechaCosechaEstimada > fechaSiembra),
    CONSTRAINT CK_Cultivo_densidadSiembra CHECK (densidadSiembra > 0),
    CONSTRAINT CK_Cultivo_estadoFenologico CHECK (estadoFenologico IN ('Siembra', 'Germinación', 'Vegetativo', 'Floración', 'Fructificación', 'Maduración', 'Cosechado')),
    CONSTRAINT CK_Cultivo_rendimientoEstimado CHECK (rendimientoEstimado >= 0)
);

CREATE TABLE TurnoTrabajo (
    idTurno      INT IDENTITY(1,1) NOT NULL,
    idEmpleado   INT               NOT NULL,
    idSector     INT               NOT NULL,
    fechaTurno   DATE              NOT NULL,
    horaInicio   TIME(0)           NOT NULL,
    horaFin      TIME(0)           NOT NULL,
    actividad    VARCHAR(120)      NOT NULL,
    observacion  VARCHAR(250)      NULL,
    CONSTRAINT PK_TurnoTrabajo PRIMARY KEY (idTurno),
    CONSTRAINT FK_TurnoTrabajo_Empleado FOREIGN KEY (idEmpleado)
        REFERENCES Empleado (idEmpleado) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_TurnoTrabajo_Sector FOREIGN KEY (idSector)
        REFERENCES Sector (idSector) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT CK_TurnoTrabajo_horas CHECK (horaFin > horaInicio)
);

CREATE TABLE MantenimientoMaquinaria (
    idMantenimiento     INT IDENTITY(1,1) NOT NULL,
    idMaquinaria        INT               NOT NULL,
    idEmpleado          INT               NOT NULL,
    fechaMantenimiento  DATE              NOT NULL,
    tipoMantenimiento   VARCHAR(20)       NOT NULL,
    descripcion         VARCHAR(250)      NULL,
    costo               DECIMAL(10,2)     NOT NULL CONSTRAINT DF_MantenimientoMaquinaria_costo DEFAULT (0),
    horasParada         DECIMAL(6,2)      NOT NULL CONSTRAINT DF_MantenimientoMaquinaria_horasParada DEFAULT (0),
    proximaFecha        DATE              NULL,
    CONSTRAINT PK_MantenimientoMaquinaria PRIMARY KEY (idMantenimiento),
    CONSTRAINT FK_MantenimientoMaquinaria_Maquinaria FOREIGN KEY (idMaquinaria)
        REFERENCES Maquinaria (idMaquinaria) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_MantenimientoMaquinaria_Empleado FOREIGN KEY (idEmpleado)
        REFERENCES Empleado (idEmpleado) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT CK_MantenimientoMaquinaria_tipoMantenimiento CHECK (tipoMantenimiento IN ('Preventivo', 'Correctivo')),
    CONSTRAINT CK_MantenimientoMaquinaria_costo CHECK (costo >= 0),
    CONSTRAINT CK_MantenimientoMaquinaria_horasParada CHECK (horasParada >= 0),
    CONSTRAINT CK_MantenimientoMaquinaria_proximaFecha CHECK (proximaFecha > fechaMantenimiento)
);

-- ========================================================================
-- 4. Tablas con dependencias de tercer nivel
-- ========================================================================
CREATE TABLE AplicacionFertilizante (
    idAplicacion        INT IDENTITY(1,1) NOT NULL,
    idCultivo           INT               NOT NULL,
    idTipoFertilizante  INT               NOT NULL,
    idEmpleado          INT               NOT NULL,
    fechaAplicacion     DATE              NOT NULL,
    cantidadAplicada    DECIMAL(10,2)     NOT NULL,
    metodoAplicacion    VARCHAR(40)       NOT NULL,
    costoTotal          DECIMAL(10,2)     NOT NULL,
    observacion         VARCHAR(250)      NULL,
    CONSTRAINT PK_AplicacionFertilizante PRIMARY KEY (idAplicacion),
    CONSTRAINT FK_AplicacionFertilizante_Cultivo FOREIGN KEY (idCultivo)
        REFERENCES Cultivo (idCultivo) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_AplicacionFertilizante_TipoFertilizante FOREIGN KEY (idTipoFertilizante)
        REFERENCES TipoFertilizante (idTipoFertilizante) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_AplicacionFertilizante_Empleado FOREIGN KEY (idEmpleado)
        REFERENCES Empleado (idEmpleado) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT CK_AplicacionFertilizante_cantidadAplicada CHECK (cantidadAplicada > 0),
    CONSTRAINT CK_AplicacionFertilizante_metodoAplicacion CHECK (metodoAplicacion IN ('Fertirriego', 'Foliar', 'Edáfico')),
    CONSTRAINT CK_AplicacionFertilizante_costoTotal CHECK (costoTotal >= 0)
);
GO

-- ========================================================================
-- 5. Índices no agrupados sobre claves foráneas
-- ------------------------------------------------------------------------
-- SQL Server crea índices automáticamente solo para PRIMARY KEY y UNIQUE,
-- no para FOREIGN KEY. Estos índices aceleran los JOIN entre tablas
-- padre e hija y la verificación de integridad al eliminar registros
-- padre. El índice de Sector(idFinca) queda cubierto por la restricción
-- UQ_Sector_idFinca_codigoSector, cuya primera columna es idFinca; se
-- declara igualmente un índice propio para mantener la regla de un índice
-- explícito por cada clave foránea.
-- ========================================================================
CREATE NONCLUSTERED INDEX IX_Sector_idFinca                         ON Sector (idFinca);
CREATE NONCLUSTERED INDEX IX_Sector_idTipoSuelo                     ON Sector (idTipoSuelo);
CREATE NONCLUSTERED INDEX IX_Empleado_idFinca                       ON Empleado (idFinca);
CREATE NONCLUSTERED INDEX IX_Empleado_idRol                         ON Empleado (idRol);
CREATE NONCLUSTERED INDEX IX_Maquinaria_idFinca                     ON Maquinaria (idFinca);
CREATE NONCLUSTERED INDEX IX_Cultivo_idSector                       ON Cultivo (idSector);
CREATE NONCLUSTERED INDEX IX_TurnoTrabajo_idEmpleado                ON TurnoTrabajo (idEmpleado);
CREATE NONCLUSTERED INDEX IX_TurnoTrabajo_idSector                  ON TurnoTrabajo (idSector);
CREATE NONCLUSTERED INDEX IX_MantenimientoMaquinaria_idMaquinaria   ON MantenimientoMaquinaria (idMaquinaria);
CREATE NONCLUSTERED INDEX IX_MantenimientoMaquinaria_idEmpleado     ON MantenimientoMaquinaria (idEmpleado);
CREATE NONCLUSTERED INDEX IX_AplicacionFertilizante_idCultivo       ON AplicacionFertilizante (idCultivo);
CREATE NONCLUSTERED INDEX IX_AplicacionFertilizante_idTipoFertilizante ON AplicacionFertilizante (idTipoFertilizante);
CREATE NONCLUSTERED INDEX IX_AplicacionFertilizante_idEmpleado      ON AplicacionFertilizante (idEmpleado);
GO

PRINT 'Base de datos AgroTech creada: 11 tablas, 13 claves foráneas, 13 índices sobre claves foráneas y restricciones CHECK.';
GO
