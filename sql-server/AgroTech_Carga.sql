-- ========================================================================
-- Script de carga de datos - AgroTech (AgroData Labs)
-- Motor: Microsoft SQL Server
-- Requisito: ejecutar después de AgroTech.sql.
-- ------------------------------------------------------------------------
-- Carga datos de prueba realistas de cuatro fincas agroexportadoras
-- peruanas (Ica, Huaral, Piura y Virú) para la campaña 2026. El script se
-- puede reejecutar: primero vacía las tablas en orden inverso de
-- dependencia y luego inserta los registros con identificadores fijos
-- (SET IDENTITY_INSERT), de modo que las consultas del informe siempre
-- devuelven los mismos resultados.
-- ========================================================================
USE AgroTech;
GO
SET NOCOUNT ON;

-- 0. Vaciado previo (orden inverso de dependencia)
DELETE FROM AplicacionFertilizante;
DELETE FROM MantenimientoMaquinaria;
DELETE FROM TurnoTrabajo;
DELETE FROM Cultivo;
DELETE FROM Maquinaria;
DELETE FROM Empleado;
DELETE FROM Sector;
DELETE FROM TipoFertilizante;
DELETE FROM TipoSuelo;
DELETE FROM Rol;
DELETE FROM Finca;
GO
-- 1. Fincas registradas en la plataforma
SET IDENTITY_INSERT Finca ON;
INSERT INTO Finca (idFinca, nombreFinca, ruc, direccion, distrito, provincia, region, hectareasTotales, fechaRegistro, estado) VALUES
    (1, 'Fundo Santa Rosa', '20512345678', 'Panamericana Sur km 302', 'Santiago', 'Ica', 'Ica', 120.00, '2025-03-10', 1),
    (2, 'Agrícola Valle de Chancay', '20601234561', 'Carretera Huaral-Acos km 5', 'Huaral', 'Huaral', 'Lima', 85.50, '2025-04-02', 1),
    (3, 'Fundo Los Algarrobos', '20456789123', 'Sector Chapairá s/n', 'Castilla', 'Piura', 'Piura', 150.00, '2025-05-20', 1),
    (4, 'Agroexportadora Sol de Virú', '20398765432', 'Carretera Industrial s/n', 'Virú', 'Virú', 'La Libertad', 200.00, '2025-06-15', 1);
SET IDENTITY_INSERT Finca OFF;
PRINT 'Finca: 4 registros.';
GO

-- 2. Roles del personal
SET IDENTITY_INSERT Rol ON;
INSERT INTO Rol (idRol, nombreRol, descripcion, nivelAcceso, salarioBase) VALUES
    (1, 'Administrador de finca', 'Gestiona recursos, costos y personal de la finca', 5, 6500.00),
    (2, 'Ingeniero agrónomo', 'Planifica la nutrición y el manejo fitosanitario', 4, 4800.00),
    (3, 'Técnico de campo', 'Ejecuta y registra las labores en los sectores', 3, 2800.00),
    (4, 'Técnico de mantenimiento', 'Realiza el mantenimiento de la maquinaria', 2, 2500.00),
    (5, 'Operario agrícola', 'Realiza labores de campo por jornal', 1, 1300.00);
SET IDENTITY_INSERT Rol OFF;
PRINT 'Rol: 5 registros.';
GO

-- 3. Catálogo de tipos de suelo
SET IDENTITY_INSERT TipoSuelo ON;
INSERT INTO TipoSuelo (idTipoSuelo, nombreTipoSuelo, textura, phPromedio, retencionHidrica, descripcion) VALUES
    (1, 'Franco arenoso costero', 'Franco arenosa', 7.80, 18.00, 'Suelo de valle costero con buen drenaje'),
    (2, 'Arenoso desértico', 'Arenosa', 8.10, 10.00, 'Suelo de desierto habilitado con riego tecnificado'),
    (3, 'Franco limoso de valle', 'Franco limosa', 7.20, 32.00, 'Suelo aluvial de valle interandino bajo'),
    (4, 'Arcilloso aluvial', 'Arcillosa', 6.80, 45.00, 'Suelo pesado con alta retención de agua'),
    (5, 'Franco', 'Franca', 7.00, 28.00, 'Suelo equilibrado de alta fertilidad'),
    (6, 'Franco arcilloso', 'Franco arcillosa', 7.40, 38.00, 'Suelo de textura media a pesada');
SET IDENTITY_INSERT TipoSuelo OFF;
PRINT 'TipoSuelo: 6 registros.';
GO

-- 4. Catálogo de fertilizantes
SET IDENTITY_INSERT TipoFertilizante ON;
INSERT INTO TipoFertilizante (idTipoFertilizante, nombreComercial, composicionNPK, presentacion, unidadMedida, costoUnitario, esOrganico) VALUES
    (1, 'Urea agrícola 46%', '46-0-0', 'Granulado', 'kg', 2.80, 0),
    (2, 'Fosfato diamónico', '18-46-0', 'Granulado', 'kg', 3.90, 0),
    (3, 'Cloruro de potasio', '0-0-60', 'Granulado', 'kg', 3.10, 0),
    (4, 'Nitrato de calcio', '15-0-0', 'Soluble', 'kg', 4.20, 0),
    (5, 'Sulfato de potasio', '0-0-50', 'Soluble', 'kg', 4.80, 0),
    (6, 'Triple 20 foliar', '20-20-20', 'Soluble', 'kg', 6.50, 0),
    (7, 'Guano de isla', '10-10-2', 'Polvo', 'kg', 1.60, 1),
    (8, 'Ácidos húmicos líquidos', '1-0-5', 'Líquido', 'L', 12.00, 1);
SET IDENTITY_INSERT TipoFertilizante OFF;
PRINT 'TipoFertilizante: 8 registros.';
GO

-- 5. Sectores de cada finca
SET IDENTITY_INSERT Sector ON;
INSERT INTO Sector (idSector, idFinca, idTipoSuelo, codigoSector, nombreSector, areaHectareas, latitud, longitud, sistemaRiego) VALUES
    (1, 1, 1, 'SR-01', 'Parrón norte', 35.00, -14.19, -75.71, 'Goteo'),
    (2, 1, 2, 'SR-02', 'Lote desierto este', 40.00, -14.19, -75.70, 'Goteo'),
    (3, 1, 1, 'SR-03', 'Lote espárrago sur', 30.00, -14.20, -75.72, 'Goteo'),
    (4, 2, 3, 'VC-01', 'Huerto alto', 25.00, -11.49, -77.20, 'Goteo'),
    (5, 2, 5, 'VC-02', 'Huerto bajo', 30.00, -11.50, -77.21, 'Aspersión'),
    (6, 2, 4, 'VC-03', 'Chacra ribereña', 20.00, -11.50, -77.21, 'Gravedad'),
    (7, 3, 6, 'LA-01', 'Mangal antiguo', 50.00, -5.18, -80.60, 'Gravedad'),
    (8, 3, 5, 'LA-02', 'Limonar nuevo', 45.00, -5.18, -80.59, 'Goteo'),
    (9, 3, 6, 'LA-03', 'Mangal joven', 40.00, -5.19, -80.60, 'Goteo'),
    (10, 4, 2, 'SV-01', 'Arándano bloque A', 60.00, -8.41, -78.75, 'Goteo'),
    (11, 4, 1, 'SV-02', 'Espárrago blanco', 70.00, -8.42, -78.76, 'Goteo'),
    (12, 4, 1, 'SV-03', 'Pimiento piquillo', 50.00, -8.43, -78.74, 'Aspersión');
SET IDENTITY_INSERT Sector OFF;
PRINT 'Sector: 12 registros.';
GO

-- 6. Personal de las fincas
SET IDENTITY_INSERT Empleado ON;
INSERT INTO Empleado (idEmpleado, idFinca, idRol, dni, nombres, apellidos, fechaNacimiento, fechaIngreso, telefono, correo) VALUES
    (1, 1, 1, '41235678', 'Rosa María', 'Quispe Huamán', '1982-05-14', '2025-03-15', '925988000', 'rosa.quispe@agrotech.pe'),
    (2, 1, 2, '45879123', 'Luis Alberto', 'Mendoza Torres', '1990-08-02', '2025-03-20', '952880483', 'luis.mendoza@agrotech.pe'),
    (3, 1, 3, '70123456', 'Héctor Raúl', 'Quispe Rojas', '1996-01-25', '2025-04-01', '977446522', 'hector.quispe@agrotech.pe'),
    (4, 1, 4, '46781234', 'Jorge', 'Huarcaya Pérez', '1988-11-09', '2025-04-05', '978695681', 'jorge.huarcaya@agrotech.pe'),
    (5, 2, 1, '40987654', 'Ana Lucía', 'Salazar Vega', '1985-02-28', '2025-04-10', '996865468', 'ana.salazar@agrotech.pe'),
    (6, 2, 2, '47123987', 'Miguel Ángel', 'Rivera Campos', '1992-06-17', '2025-04-12', '923775684', 'miguel.rivera@agrotech.pe'),
    (7, 2, 3, '72345981', 'Diego Armando', 'Paredes Chumpitaz', '1999-09-03', '2025-05-02', '939968745', 'diego.paredes@agrotech.pe'),
    (8, 3, 1, '42567890', 'Pedro', 'Castillo Zapata', '1980-07-21', '2025-05-25', '990668968', 'pedro.castillo@agrotech.pe'),
    (9, 3, 2, '48234567', 'Marco Antonio', 'Ramírez Flores', '2001-03-11', '2025-06-01', '993414184', 'marco.ramirez@agrotech.pe'),
    (10, 3, 4, '43456789', 'Wilmer', 'Chunga Ipanaqué', '1987-12-05', '2025-06-03', '984700087', 'wilmer.chunga@agrotech.pe'),
    (11, 3, 5, '74561238', 'Segundo', 'Ruiz Navarro', '1995-04-30', '2025-06-10', '966453983', 'segundo.ruiz@agrotech.pe'),
    (12, 4, 1, '41876543', 'Carmen Rosa', 'Vásquez Rodríguez', '1983-10-19', '2025-06-20', '986848884', 'carmen.vasquez@agrotech.pe'),
    (13, 4, 2, '46345678', 'Andrés', 'Gutiérrez Alva', '1991-01-08', '2025-06-22', '983526008', 'andres.gutierrez@agrotech.pe'),
    (14, 4, 3, '73219876', 'Kevin Josué', 'Polo Sánchez', '2007-02-14', '2025-07-01', '975888073', 'kevin.polo@agrotech.pe'),
    (15, 4, 4, '44987321', 'Raúl', 'Bazán Cruzado', '1986-08-27', '2025-07-03', '988721495', 'raul.bazan@agrotech.pe');
SET IDENTITY_INSERT Empleado OFF;
PRINT 'Empleado: 15 registros.';
GO

-- 7. Maquinaria de cada finca
SET IDENTITY_INSERT Maquinaria ON;
INSERT INTO Maquinaria (idMaquinaria, idFinca, codigoInterno, nombreMaquinaria, tipoMaquinaria, marca, modelo, anioFabricacion, horasUso, estadoOperativo) VALUES
    (1, 1, 'SR-TR-01', 'Tractor John Deere 5075E', 'Tractor', 'John Deere', '5075E', 2021, 3250.50, 'Operativo'),
    (2, 1, 'SR-PU-01', 'Pulverizadora de arrastre 2000 L', 'Pulverizadora', 'Jacto', 'Arbus 2000', 2022, 1480.00, 'En mantenimiento'),
    (3, 2, 'VC-TR-01', 'Tractor Massey Ferguson 4275', 'Tractor', 'Massey Ferguson', '4275', 2018, 6120.00, 'Operativo'),
    (4, 2, 'VC-BR-01', 'Bomba de riego centrífuga 15 HP', 'Bomba de riego', 'Pedrollo', 'F 50/200', 2020, 8900.00, 'Operativo'),
    (5, 3, 'LA-TR-01', 'Tractor New Holland TT4.75', 'Tractor', 'New Holland', 'TT4.75', 2019, 5400.00, 'Fuera de servicio'),
    (6, 3, 'LA-IM-01', 'Rastra de discos 20 x 24', 'Implemento', 'Baldan', 'GCR 20', 2017, 2100.00, 'Operativo'),
    (7, 4, 'SV-CO-01', 'Cosechadora de espárrago autopropulsada', 'Cosechadora', 'Kirpy', 'AS-200', 2023, 950.00, 'Operativo'),
    (8, 4, 'SV-PU-01', 'Pulverizadora autopropulsada 3000 L', 'Pulverizadora', 'Jacto', 'Uniport 3030', 2023, 1220.00, 'Operativo');
SET IDENTITY_INSERT Maquinaria OFF;
PRINT 'Maquinaria: 8 registros.';
GO

-- 8. Cultivos por sector (campaña 2026)
SET IDENTITY_INSERT Cultivo ON;
INSERT INTO Cultivo (idCultivo, idSector, nombreComun, nombreCientifico, variedad, fechaSiembra, fechaCosechaEstimada, densidadSiembra, estadoFenologico, rendimientoEstimado) VALUES
    (1, 1, 'Uva de mesa', 'Vitis vinifera', 'Red Globe', '2026-06-15', '2026-12-20', 1600.00, 'Maduración', 28.50),
    (2, 2, 'Uva de mesa', 'Vitis vinifera', 'Sweet Globe', '2026-07-01', '2027-01-15', 1600.00, 'Fructificación', 30.00),
    (3, 3, 'Espárrago verde', 'Asparagus officinalis', 'UC-157 F2', '2026-05-10', '2026-11-30', 25000.00, 'Cosechado', 11.20),
    (4, 4, 'Palta', 'Persea americana', 'Hass', '2026-03-01', '2027-02-28', 400.00, 'Floración', 14.00),
    (5, 5, 'Mandarina', 'Citrus reticulata', 'W. Murcott', '2026-04-15', '2026-12-15', 625.00, 'Fructificación', 35.00),
    (6, 6, 'Maíz amarillo duro', 'Zea mays', 'PM-212', '2026-08-20', '2026-12-30', 62500.00, 'Vegetativo', 9.50),
    (7, 6, 'Maíz amarillo duro', 'Zea mays', 'PM-212', '2026-02-10', '2026-06-20', 62500.00, 'Cosechado', 8.70),
    (8, 7, 'Mango', 'Mangifera indica', 'Kent', '2026-05-01', '2027-01-31', 100.00, 'Floración', 18.00),
    (9, 8, 'Limón', 'Citrus aurantiifolia', 'Sutil', '2026-04-01', '2026-12-31', 400.00, 'Fructificación', 20.00),
    (10, 9, 'Mango', 'Mangifera indica', 'Edward', '2026-06-01', '2027-02-15', 156.00, 'Vegetativo', 15.00),
    (11, 10, 'Arándano', 'Vaccinium corymbosum', 'Biloxi', '2026-05-15', '2026-12-10', 6600.00, 'Maduración', 16.50),
    (12, 11, 'Espárrago blanco', 'Asparagus officinalis', 'Atlas', '2026-04-20', '2026-11-25', 22000.00, 'Cosechado', 12.80),
    (13, 11, 'Espárrago blanco', 'Asparagus officinalis', 'Atlas', '2026-09-01', '2027-03-15', 22000.00, 'Germinación', 12.00),
    (14, 12, 'Pimiento piquillo', 'Capsicum annuum', 'Lodosa', '2026-07-10', '2026-12-05', 33000.00, 'Fructificación', 25.00),
    (15, 3, 'Espárrago verde', 'Asparagus officinalis', 'UC-157 F2', '2026-10-20', '2027-04-30', 25000.00, 'Siembra', 11.00);
SET IDENTITY_INSERT Cultivo OFF;
PRINT 'Cultivo: 15 registros.';
GO

-- 9. Turnos de trabajo (octubre y noviembre de 2026)
SET IDENTITY_INSERT TurnoTrabajo ON;
INSERT INTO TurnoTrabajo (idTurno, idEmpleado, idSector, fechaTurno, horaInicio, horaFin, actividad, observacion) VALUES
    (1, 13, 11, '2026-10-01', '08:00:00', '14:00:00', 'Limpieza de canales de riego', NULL),
    (2, 3, 2, '2026-10-02', '07:00:00', '15:00:00', 'Deshierbo manual', 'Se detectó presencia de trips'),
    (3, 7, 4, '2026-10-02', '08:00:00', '16:00:00', 'Aplicación de fertilizante', NULL),
    (4, 14, 12, '2026-10-02', '08:00:00', '16:00:00', 'Riego y control de presión de goteros', NULL),
    (5, 3, 2, '2026-10-03', '07:00:00', '13:00:00', 'Deshierbo manual', 'Sin incidencias'),
    (6, 11, 8, '2026-10-03', '06:00:00', '12:00:00', 'Instalación de mallas antiáfidos', 'Se detectó presencia de trips'),
    (7, 14, 11, '2026-10-03', '08:00:00', '14:00:00', 'Limpieza de canales de riego', 'Falta de agua en el reservorio'),
    (8, 3, 2, '2026-10-05', '08:00:00', '16:00:00', 'Riego y control de presión de goteros', 'Falta de agua en el reservorio'),
    (9, 7, 4, '2026-10-05', '06:00:00', '14:00:00', 'Deshierbo manual', 'Se detectó presencia de trips'),
    (10, 11, 8, '2026-10-05', '07:00:00', '11:00:00', 'Monitoreo de plagas', 'Sin incidencias'),
    (11, 14, 10, '2026-10-05', '08:00:00', '16:00:00', 'Raleo de racimos', 'Sin incidencias'),
    (12, 2, 3, '2026-10-06', '07:00:00', '15:00:00', 'Aplicación de fertilizante', 'Sin incidencias'),
    (13, 6, 6, '2026-10-06', '07:00:00', '13:00:00', 'Monitoreo de plagas', 'Sin incidencias'),
    (14, 13, 12, '2026-10-06', '07:00:00', '15:00:00', 'Cosecha y acopio', 'Sin incidencias'),
    (15, 14, 11, '2026-10-06', '08:00:00', '14:00:00', 'Muestreo de suelo', 'Sin incidencias'),
    (16, 3, 2, '2026-10-07', '07:00:00', '15:00:00', 'Riego y control de presión de goteros', 'Gotero obstruido en línea 12'),
    (17, 7, 5, '2026-10-07', '07:00:00', '11:00:00', 'Muestreo de suelo', 'Sin incidencias'),
    (18, 14, 10, '2026-10-07', '07:00:00', '15:00:00', 'Deshierbo manual', 'Sin incidencias'),
    (19, 2, 2, '2026-10-08', '07:00:00', '11:00:00', 'Limpieza de canales de riego', NULL),
    (20, 6, 4, '2026-10-08', '06:00:00', '12:00:00', 'Muestreo de suelo', 'Se detectó presencia de trips'),
    (21, 7, 4, '2026-10-08', '08:00:00', '12:00:00', 'Deshierbo manual', NULL),
    (22, 9, 9, '2026-10-08', '07:00:00', '15:00:00', 'Cosecha y acopio', 'Falta de agua en el reservorio'),
    (23, 14, 11, '2026-10-08', '08:00:00', '16:00:00', 'Muestreo de suelo', NULL),
    (24, 7, 6, '2026-10-09', '08:00:00', '16:00:00', 'Deshierbo manual', NULL),
    (25, 7, 6, '2026-10-10', '07:00:00', '15:00:00', 'Limpieza de canales de riego', 'Sin incidencias'),
    (26, 11, 9, '2026-10-10', '06:00:00', '12:00:00', 'Deshierbo manual', NULL),
    (27, 7, 6, '2026-10-12', '07:00:00', '11:00:00', 'Muestreo de suelo', NULL),
    (28, 14, 11, '2026-10-12', '07:00:00', '11:00:00', 'Raleo de racimos', 'Sin incidencias'),
    (29, 2, 1, '2026-10-13', '06:00:00', '14:00:00', 'Monitoreo de plagas', 'Se detectó presencia de trips'),
    (30, 7, 6, '2026-10-13', '08:00:00', '12:00:00', 'Limpieza de canales de riego', 'Se detectó presencia de trips'),
    (31, 11, 7, '2026-10-13', '06:00:00', '14:00:00', 'Riego y control de presión de goteros', 'Se detectó presencia de trips'),
    (32, 14, 10, '2026-10-13', '07:00:00', '15:00:00', 'Riego y control de presión de goteros', 'Gotero obstruido en línea 12'),
    (33, 11, 9, '2026-10-14', '06:00:00', '10:00:00', 'Poda de formación', 'Gotero obstruido en línea 12'),
    (34, 14, 11, '2026-10-15', '07:00:00', '13:00:00', 'Cosecha y acopio', NULL),
    (35, 2, 3, '2026-10-20', '06:00:00', '10:00:00', 'Poda de formación', NULL),
    (36, 6, 6, '2026-10-20', '06:00:00', '10:00:00', 'Aplicación de fertilizante', 'Se detectó presencia de trips'),
    (37, 7, 6, '2026-10-20', '08:00:00', '12:00:00', 'Aplicación de fertilizante', 'Se detectó presencia de trips'),
    (38, 9, 9, '2026-10-20', '08:00:00', '12:00:00', 'Aplicación de fertilizante', NULL),
    (39, 11, 9, '2026-10-21', '08:00:00', '12:00:00', 'Cosecha y acopio', 'Se detectó presencia de trips'),
    (40, 2, 2, '2026-10-22', '07:00:00', '11:00:00', 'Aplicación de fertilizante', NULL),
    (41, 7, 5, '2026-10-22', '07:00:00', '11:00:00', 'Deshierbo manual', NULL),
    (42, 14, 11, '2026-10-22', '07:00:00', '13:00:00', 'Instalación de mallas antiáfidos', 'Se detectó presencia de trips'),
    (43, 11, 9, '2026-10-23', '07:00:00', '13:00:00', 'Deshierbo manual', 'Gotero obstruido en línea 12'),
    (44, 14, 12, '2026-10-23', '08:00:00', '14:00:00', 'Aplicación de fertilizante', 'Sin incidencias'),
    (45, 3, 2, '2026-10-24', '06:00:00', '14:00:00', 'Limpieza de canales de riego', 'Gotero obstruido en línea 12'),
    (46, 7, 5, '2026-10-24', '08:00:00', '14:00:00', 'Deshierbo manual', NULL),
    (47, 3, 1, '2026-10-26', '08:00:00', '14:00:00', 'Muestreo de suelo', NULL),
    (48, 11, 7, '2026-10-26', '08:00:00', '12:00:00', 'Riego y control de presión de goteros', NULL),
    (49, 3, 3, '2026-10-27', '07:00:00', '11:00:00', 'Instalación de mallas antiáfidos', 'Sin incidencias'),
    (50, 11, 9, '2026-10-27', '06:00:00', '10:00:00', 'Muestreo de suelo', NULL),
    (51, 14, 12, '2026-10-27', '08:00:00', '16:00:00', 'Aplicación de fertilizante', 'Sin incidencias'),
    (52, 3, 1, '2026-10-28', '06:00:00', '10:00:00', 'Muestreo de suelo', NULL),
    (53, 2, 3, '2026-10-29', '06:00:00', '10:00:00', 'Riego y control de presión de goteros', 'Se detectó presencia de trips'),
    (54, 3, 3, '2026-10-29', '07:00:00', '13:00:00', 'Muestreo de suelo', 'Gotero obstruido en línea 12'),
    (55, 6, 5, '2026-10-29', '06:00:00', '14:00:00', 'Riego y control de presión de goteros', 'Falta de agua en el reservorio'),
    (56, 7, 4, '2026-10-29', '07:00:00', '11:00:00', 'Muestreo de suelo', NULL),
    (57, 9, 9, '2026-10-29', '07:00:00', '15:00:00', 'Monitoreo de plagas', NULL),
    (58, 11, 8, '2026-10-29', '07:00:00', '11:00:00', 'Cosecha y acopio', NULL),
    (59, 3, 3, '2026-10-30', '08:00:00', '14:00:00', 'Poda de formación', NULL),
    (60, 7, 4, '2026-10-30', '07:00:00', '11:00:00', 'Muestreo de suelo', NULL),
    (61, 11, 7, '2026-10-30', '08:00:00', '12:00:00', 'Aplicación de fertilizante', NULL),
    (62, 3, 1, '2026-10-31', '08:00:00', '16:00:00', 'Riego y control de presión de goteros', NULL),
    (63, 11, 9, '2026-10-31', '08:00:00', '14:00:00', 'Riego y control de presión de goteros', 'Se detectó presencia de trips'),
    (64, 14, 11, '2026-10-31', '08:00:00', '16:00:00', 'Poda de formación', 'Falta de agua en el reservorio'),
    (65, 3, 1, '2026-11-02', '06:00:00', '10:00:00', 'Limpieza de canales de riego', 'Gotero obstruido en línea 12'),
    (66, 2, 1, '2026-11-03', '06:00:00', '12:00:00', 'Muestreo de suelo', NULL),
    (67, 9, 9, '2026-11-03', '06:00:00', '14:00:00', 'Raleo de racimos', 'Gotero obstruido en línea 12'),
    (68, 11, 8, '2026-11-03', '08:00:00', '12:00:00', 'Muestreo de suelo', 'Gotero obstruido en línea 12'),
    (69, 14, 12, '2026-11-04', '08:00:00', '12:00:00', 'Cosecha y acopio', 'Falta de agua en el reservorio'),
    (70, 7, 4, '2026-11-05', '06:00:00', '10:00:00', 'Raleo de racimos', NULL),
    (71, 11, 7, '2026-11-05', '07:00:00', '13:00:00', 'Aplicación de fertilizante', 'Se detectó presencia de trips'),
    (72, 13, 11, '2026-11-05', '07:00:00', '13:00:00', 'Muestreo de suelo', NULL),
    (73, 3, 3, '2026-11-06', '07:00:00', '15:00:00', 'Deshierbo manual', NULL),
    (74, 11, 8, '2026-11-06', '07:00:00', '13:00:00', 'Monitoreo de plagas', 'Falta de agua en el reservorio'),
    (75, 7, 5, '2026-11-07', '08:00:00', '16:00:00', 'Raleo de racimos', 'Falta de agua en el reservorio'),
    (76, 3, 1, '2026-11-09', '08:00:00', '14:00:00', 'Cosecha y acopio', 'Falta de agua en el reservorio'),
    (77, 11, 8, '2026-11-09', '06:00:00', '10:00:00', 'Instalación de mallas antiáfidos', 'Sin incidencias'),
    (78, 14, 10, '2026-11-09', '07:00:00', '13:00:00', 'Deshierbo manual', NULL),
    (79, 3, 2, '2026-11-10', '07:00:00', '11:00:00', 'Aplicación de fertilizante', 'Se detectó presencia de trips'),
    (80, 7, 6, '2026-11-10', '06:00:00', '12:00:00', 'Instalación de mallas antiáfidos', NULL),
    (81, 14, 12, '2026-11-10', '07:00:00', '13:00:00', 'Raleo de racimos', NULL),
    (82, 3, 3, '2026-11-11', '08:00:00', '16:00:00', 'Monitoreo de plagas', 'Se detectó presencia de trips'),
    (83, 11, 7, '2026-11-11', '07:00:00', '15:00:00', 'Riego y control de presión de goteros', NULL),
    (84, 2, 1, '2026-11-12', '07:00:00', '15:00:00', 'Instalación de mallas antiáfidos', 'Gotero obstruido en línea 12'),
    (85, 6, 5, '2026-11-12', '07:00:00', '13:00:00', 'Riego y control de presión de goteros', NULL),
    (86, 7, 6, '2026-11-12', '06:00:00', '14:00:00', 'Aplicación de fertilizante', 'Falta de agua en el reservorio'),
    (87, 11, 8, '2026-11-12', '08:00:00', '14:00:00', 'Cosecha y acopio', 'Se detectó presencia de trips'),
    (88, 14, 12, '2026-11-12', '06:00:00', '10:00:00', 'Cosecha y acopio', NULL),
    (89, 3, 2, '2026-11-13', '06:00:00', '14:00:00', 'Poda de formación', 'Gotero obstruido en línea 12'),
    (90, 7, 4, '2026-11-13', '08:00:00', '14:00:00', 'Muestreo de suelo', 'Gotero obstruido en línea 12'),
    (91, 11, 9, '2026-11-13', '06:00:00', '10:00:00', 'Aplicación de fertilizante', NULL),
    (92, 14, 10, '2026-11-13', '06:00:00', '14:00:00', 'Muestreo de suelo', 'Gotero obstruido en línea 12'),
    (93, 3, 2, '2026-11-14', '08:00:00', '16:00:00', 'Cosecha y acopio', NULL),
    (94, 11, 8, '2026-11-14', '07:00:00', '13:00:00', 'Aplicación de fertilizante', 'Falta de agua en el reservorio'),
    (95, 11, 8, '2026-11-16', '07:00:00', '11:00:00', 'Aplicación de fertilizante', NULL),
    (96, 2, 2, '2026-11-17', '06:00:00', '14:00:00', 'Limpieza de canales de riego', NULL),
    (97, 3, 3, '2026-11-17', '08:00:00', '16:00:00', 'Muestreo de suelo', 'Gotero obstruido en línea 12'),
    (98, 6, 5, '2026-11-17', '07:00:00', '15:00:00', 'Muestreo de suelo', NULL),
    (99, 7, 6, '2026-11-17', '07:00:00', '13:00:00', 'Cosecha y acopio', NULL),
    (100, 13, 10, '2026-11-17', '07:00:00', '15:00:00', 'Limpieza de canales de riego', 'Se detectó presencia de trips'),
    (101, 14, 12, '2026-11-17', '06:00:00', '10:00:00', 'Monitoreo de plagas', 'Sin incidencias'),
    (102, 2, 2, '2026-11-19', '08:00:00', '14:00:00', 'Muestreo de suelo', NULL),
    (103, 3, 2, '2026-11-19', '07:00:00', '15:00:00', 'Muestreo de suelo', 'Sin incidencias'),
    (104, 6, 6, '2026-11-19', '06:00:00', '10:00:00', 'Muestreo de suelo', 'Se detectó presencia de trips'),
    (105, 7, 4, '2026-11-19', '08:00:00', '12:00:00', 'Instalación de mallas antiáfidos', NULL),
    (106, 11, 7, '2026-11-19', '07:00:00', '13:00:00', 'Poda de formación', 'Falta de agua en el reservorio'),
    (107, 14, 12, '2026-11-19', '07:00:00', '11:00:00', 'Poda de formación', 'Sin incidencias'),
    (108, 3, 2, '2026-11-21', '08:00:00', '12:00:00', 'Monitoreo de plagas', NULL),
    (109, 11, 7, '2026-11-21', '07:00:00', '15:00:00', 'Limpieza de canales de riego', 'Gotero obstruido en línea 12'),
    (110, 7, 4, '2026-11-23', '07:00:00', '11:00:00', 'Deshierbo manual', NULL),
    (111, 14, 12, '2026-11-23', '07:00:00', '13:00:00', 'Riego y control de presión de goteros', 'Falta de agua en el reservorio'),
    (112, 6, 5, '2026-11-24', '08:00:00', '14:00:00', 'Poda de formación', NULL),
    (113, 9, 8, '2026-11-24', '06:00:00', '12:00:00', 'Muestreo de suelo', NULL),
    (114, 11, 8, '2026-11-24', '08:00:00', '14:00:00', 'Cosecha y acopio', 'Sin incidencias'),
    (115, 13, 11, '2026-11-24', '08:00:00', '16:00:00', 'Muestreo de suelo', 'Sin incidencias'),
    (116, 14, 10, '2026-11-24', '06:00:00', '14:00:00', 'Deshierbo manual', NULL),
    (117, 3, 2, '2026-11-25', '08:00:00', '16:00:00', 'Poda de formación', 'Se detectó presencia de trips'),
    (118, 2, 2, '2026-11-26', '06:00:00', '14:00:00', 'Aplicación de fertilizante', NULL),
    (119, 11, 8, '2026-11-26', '07:00:00', '11:00:00', 'Poda de formación', NULL),
    (120, 13, 11, '2026-11-26', '07:00:00', '13:00:00', 'Instalación de mallas antiáfidos', 'Se detectó presencia de trips'),
    (121, 3, 3, '2026-11-27', '07:00:00', '13:00:00', 'Deshierbo manual', 'Gotero obstruido en línea 12'),
    (122, 14, 12, '2026-11-27', '08:00:00', '12:00:00', 'Aplicación de fertilizante', 'Falta de agua en el reservorio');
SET IDENTITY_INSERT TurnoTrabajo OFF;
PRINT 'TurnoTrabajo: 122 registros.';
GO

-- 10. Mantenimientos de maquinaria
SET IDENTITY_INSERT MantenimientoMaquinaria ON;
INSERT INTO MantenimientoMaquinaria (idMantenimiento, idMaquinaria, idEmpleado, fechaMantenimiento, tipoMantenimiento, descripcion, costo, horasParada, proximaFecha) VALUES
    (1, 1, 4, '2026-05-06', 'Preventivo', 'Revisión del sistema hidráulico', 217.85, 2.25, '2026-08-04'),
    (2, 1, 4, '2026-07-13', 'Correctivo', 'Reparación de bomba hidráulica', 2020.08, 50.73, NULL),
    (3, 2, 4, '2026-05-05', 'Preventivo', 'Calibración de boquillas', 251.96, 3.91, '2026-08-03'),
    (4, 2, 4, '2026-06-20', 'Preventivo', 'Calibración de boquillas', 259.04, 7.16, '2026-09-18'),
    (5, 2, 4, '2026-08-01', 'Correctivo', 'Reparación de fuga en tanque', 3071.90, 16.27, NULL),
    (6, 3, 6, '2026-05-09', 'Preventivo', 'Engrase general y revisión de neumáticos', 324.31, 4.82, '2026-08-07'),
    (7, 3, 6, '2026-07-17', 'Correctivo', 'Reparación de bomba hidráulica', 2060.11, 42.85, NULL),
    (8, 3, 6, '2026-09-21', 'Preventivo', 'Cambio de aceite y filtros', 199.40, 3.50, '2026-12-20'),
    (9, 4, 6, '2026-05-08', 'Preventivo', 'Limpieza de impulsor', 456.54, 5.54, '2026-08-06'),
    (10, 4, 6, '2026-07-20', 'Preventivo', 'Revisión de sellos y rodamientos', 624.36, 4.31, '2026-10-18'),
    (11, 5, 10, '2026-05-09', 'Preventivo', 'Engrase general y revisión de neumáticos', 318.50, 7.16, '2026-08-07'),
    (12, 5, 10, '2026-07-05', 'Correctivo', 'Reparación de bomba hidráulica', 3404.53, 46.82, NULL),
    (13, 6, 10, '2026-05-21', 'Preventivo', 'Ajuste y engrase de discos', 237.42, 4.21, '2026-08-19'),
    (14, 6, 10, '2026-07-04', 'Correctivo', 'Cambio de discos fracturados', 2226.13, 60.47, NULL),
    (15, 7, 15, '2026-05-05', 'Preventivo', 'Cambio de aceite y filtros', 294.83, 2.31, '2026-08-03'),
    (16, 7, 15, '2026-07-17', 'Preventivo', 'Cambio de aceite y filtros', 355.89, 3.53, '2026-10-15'),
    (17, 8, 15, '2026-05-25', 'Preventivo', 'Limpieza de filtros y tanque', 557.44, 5.37, '2026-08-23'),
    (18, 8, 15, '2026-08-08', 'Correctivo', 'Cambio de bomba de pistones', 1931.44, 64.96, NULL),
    (19, 8, 15, '2026-10-19', 'Preventivo', 'Calibración de boquillas', 476.33, 2.21, '2027-01-17');
SET IDENTITY_INSERT MantenimientoMaquinaria OFF;
PRINT 'MantenimientoMaquinaria: 19 registros.';
GO

-- 11. Aplicaciones de fertilizante
SET IDENTITY_INSERT AplicacionFertilizante ON;
INSERT INTO AplicacionFertilizante (idAplicacion, idCultivo, idTipoFertilizante, idEmpleado, fechaAplicacion, cantidadAplicada, metodoAplicacion, costoTotal, observacion) VALUES
    (1, 1, 2, 3, '2026-09-02', 790.14, 'Edáfico', 3081.55, NULL),
    (2, 1, 1, 3, '2026-08-11', 976.87, 'Edáfico', 2735.24, NULL),
    (3, 2, 3, 3, '2026-07-24', 1585.42, 'Edáfico', 4914.80, NULL),
    (4, 2, 6, 3, '2026-07-19', 1010.93, 'Foliar', 6571.05, 'Se ajustó la dosis por análisis foliar'),
    (5, 2, 4, 3, '2026-07-28', 656.60, 'Fertirriego', 2757.72, 'Se ajustó la dosis por análisis foliar'),
    (6, 2, 2, 2, '2026-11-25', 1394.04, 'Edáfico', 5436.76, NULL),
    (7, 3, 4, 3, '2026-06-26', 1131.54, 'Fertirriego', 4752.47, 'Aplicación según plan nutricional'),
    (8, 3, 3, 3, '2026-07-25', 1081.95, 'Edáfico', 3354.05, NULL),
    (9, 3, 3, 3, '2026-06-03', 1774.31, 'Edáfico', 5500.36, NULL),
    (10, 4, 3, 6, '2026-08-18', 931.85, 'Edáfico', 2888.74, NULL),
    (11, 4, 7, 7, '2026-03-06', 475.79, 'Edáfico', 761.26, 'Se ajustó la dosis por análisis foliar'),
    (12, 4, 6, 7, '2026-08-26', 468.62, 'Foliar', 3046.03, NULL),
    (13, 5, 7, 6, '2026-05-19', 1634.85, 'Edáfico', 2615.76, 'Aplicación según plan nutricional'),
    (14, 5, 1, 6, '2026-07-07', 1762.79, 'Edáfico', 4935.81, 'Aplicación según plan nutricional'),
    (15, 5, 8, 7, '2026-10-19', 130.79, 'Fertirriego', 1569.48, NULL),
    (16, 6, 8, 6, '2026-11-10', 49.05, 'Fertirriego', 588.60, NULL),
    (17, 6, 5, 6, '2026-11-11', 432.87, 'Fertirriego', 2077.78, 'Aplicación según plan nutricional'),
    (18, 6, 5, 6, '2026-10-20', 1153.56, 'Fertirriego', 5537.09, 'Se ajustó la dosis por análisis foliar'),
    (19, 7, 2, 7, '2026-05-01', 386.61, 'Edáfico', 1507.78, 'Aplicación según plan nutricional'),
    (20, 7, 2, 7, '2026-05-29', 1061.20, 'Edáfico', 4138.68, 'Aplicación según plan nutricional'),
    (21, 7, 8, 7, '2026-05-24', 98.23, 'Fertirriego', 1178.76, 'Aplicación según plan nutricional'),
    (22, 7, 7, 6, '2026-04-13', 722.55, 'Edáfico', 1156.08, 'Aplicación según plan nutricional'),
    (23, 7, 1, 7, '2026-02-28', 484.12, 'Edáfico', 1355.54, 'Aplicación según plan nutricional'),
    (24, 8, 6, 9, '2026-10-30', 1123.22, 'Foliar', 7300.93, NULL),
    (25, 8, 3, 9, '2026-08-12', 2103.49, 'Edáfico', 6520.82, 'Se ajustó la dosis por análisis foliar'),
    (26, 8, 5, 9, '2026-10-10', 2801.94, 'Fertirriego', 13449.31, 'Se ajustó la dosis por análisis foliar'),
    (27, 9, 8, 9, '2026-11-13', 133.66, 'Fertirriego', 1603.92, 'Aplicación según plan nutricional'),
    (28, 9, 4, 9, '2026-10-11', 1283.11, 'Fertirriego', 5389.06, 'Se ajustó la dosis por análisis foliar'),
    (29, 9, 7, 9, '2026-07-28', 1963.64, 'Edáfico', 3141.82, NULL),
    (30, 9, 1, 9, '2026-10-11', 2294.24, 'Edáfico', 6423.87, 'Aplicación según plan nutricional'),
    (31, 10, 5, 9, '2026-08-02', 2041.91, 'Fertirriego', 9801.17, 'Aplicación según plan nutricional'),
    (32, 10, 4, 9, '2026-09-13', 624.30, 'Fertirriego', 2622.06, 'Se ajustó la dosis por análisis foliar'),
    (33, 10, 6, 9, '2026-11-12', 2137.45, 'Foliar', 13893.42, NULL),
    (34, 10, 1, 9, '2026-09-05', 792.58, 'Edáfico', 2219.22, NULL),
    (35, 10, 7, 9, '2026-10-09', 1451.19, 'Edáfico', 2321.90, NULL),
    (36, 11, 1, 13, '2026-08-23', 2372.44, 'Edáfico', 6642.83, NULL),
    (37, 11, 7, 13, '2026-07-14', 1232.43, 'Edáfico', 1971.89, 'Aplicación según plan nutricional'),
    (38, 11, 4, 13, '2026-09-03', 1767.23, 'Fertirriego', 7422.37, NULL),
    (39, 12, 6, 14, '2026-11-06', 3125.47, 'Foliar', 20315.56, 'Se ajustó la dosis por análisis foliar'),
    (40, 12, 2, 14, '2026-05-20', 3654.21, 'Edáfico', 14251.42, NULL),
    (41, 13, 3, 13, '2026-11-21', 1442.54, 'Edáfico', 4471.87, 'Aplicación según plan nutricional'),
    (42, 13, 8, 14, '2026-09-25', 270.55, 'Fertirriego', 3246.60, NULL),
    (43, 13, 2, 14, '2026-09-22', 1114.87, 'Edáfico', 4347.99, 'Se ajustó la dosis por análisis foliar'),
    (44, 13, 8, 14, '2026-09-14', 279.40, 'Fertirriego', 3352.80, 'Se ajustó la dosis por análisis foliar'),
    (45, 14, 1, 13, '2026-08-09', 1667.22, 'Edáfico', 4668.22, 'Se ajustó la dosis por análisis foliar'),
    (46, 14, 4, 13, '2026-09-18', 1705.37, 'Fertirriego', 7162.55, 'Aplicación según plan nutricional'),
    (47, 14, 3, 14, '2026-07-17', 2105.64, 'Edáfico', 6527.48, 'Aplicación según plan nutricional'),
    (48, 14, 2, 13, '2026-11-03', 2313.44, 'Edáfico', 9022.42, 'Aplicación según plan nutricional'),
    (49, 15, 2, 3, '2026-11-20', 1230.12, 'Edáfico', 4797.47, 'Aplicación según plan nutricional');
SET IDENTITY_INSERT AplicacionFertilizante OFF;
PRINT 'AplicacionFertilizante: 49 registros.';
GO
-- 12. Resumen de la carga
SELECT 'Finca' AS Tabla, COUNT(*) AS Registros FROM Finca
UNION ALL SELECT 'Rol', COUNT(*) FROM Rol
UNION ALL SELECT 'TipoSuelo', COUNT(*) FROM TipoSuelo
UNION ALL SELECT 'TipoFertilizante', COUNT(*) FROM TipoFertilizante
UNION ALL SELECT 'Sector', COUNT(*) FROM Sector
UNION ALL SELECT 'Empleado', COUNT(*) FROM Empleado
UNION ALL SELECT 'Maquinaria', COUNT(*) FROM Maquinaria
UNION ALL SELECT 'Cultivo', COUNT(*) FROM Cultivo
UNION ALL SELECT 'TurnoTrabajo', COUNT(*) FROM TurnoTrabajo
UNION ALL SELECT 'MantenimientoMaquinaria', COUNT(*) FROM MantenimientoMaquinaria
UNION ALL SELECT 'AplicacionFertilizante', COUNT(*) FROM AplicacionFertilizante;
GO
