-- ========================================================================
-- Consultas, funciones, procedimientos almacenados y trigger - AgroTech
-- Motor: Microsoft SQL Server
-- Requisito: ejecutar después de AgroTech.sql y AgroTech_Carga.sql.
-- ------------------------------------------------------------------------
-- Cada integrante implementa tres (3) consultas. Cada bloque indica el
-- integrante, el requisito funcional (RF) que atiende y su propósito.
-- Las pruebas que modifican datos se ejecutan dentro de una transacción
-- que se revierte, para que los resultados del informe sean reproducibles.
-- Fecha de referencia de las consultas: 28/11/2026.
-- ========================================================================
USE AgroTech;
GO

/* ========================================================================
   INTEGRANTE 1: Fuero Ccaulla, Johann Málik
   ======================================================================== */

-- ------------------------------------------------------------------------
-- C01. Función escalar: costo de fertilización por hectárea de un cultivo
-- RF-10 | Permite comparar la eficiencia del gasto en nutrición entre
-- cultivos de distinta superficie.
-- ------------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_CostoFertilizacionHa (@idCultivo INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @costo DECIMAL(12,2), @area DECIMAL(10,2);

    SELECT @costo = ISNULL(SUM(a.costoTotal), 0)
    FROM AplicacionFertilizante AS a
    WHERE a.idCultivo = @idCultivo;

    SELECT @area = s.areaHectareas
    FROM Cultivo AS c
    JOIN Sector AS s ON s.idSector = c.idSector
    WHERE c.idCultivo = @idCultivo;

    IF @area IS NULL OR @area = 0
        RETURN NULL;

    RETURN @costo / @area;
END;
GO

-- Prueba C01: ranking de cultivos por costo de fertilización por hectárea
SELECT c.idCultivo, f.nombreFinca, s.codigoSector, c.nombreComun, c.variedad,
       s.areaHectareas,
       dbo.fn_CostoFertilizacionHa(c.idCultivo) AS costoPorHectarea
FROM Cultivo AS c
JOIN Sector AS s ON s.idSector = c.idSector
JOIN Finca  AS f ON f.idFinca  = s.idFinca
ORDER BY costoPorHectarea DESC;
GO

-- ------------------------------------------------------------------------
-- C02. Procedimiento: cultivos con gasto en fertilización mayor al promedio
-- RF-10 | HAVING + subconsulta + manejo de errores. Identifica los cultivos
-- cuyo costo total supera el costo promedio por cultivo (de una finca o de
-- toda la plataforma).
-- ------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.usp_CultivosSobreCostoPromedio
    @idFinca INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @idFinca IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Finca WHERE idFinca = @idFinca)
            THROW 50001, 'La finca indicada no existe.', 1;

        SELECT f.nombreFinca, s.codigoSector, c.nombreComun, c.variedad,
               COUNT(a.idAplicacion) AS aplicaciones,
               SUM(a.costoTotal)     AS costoTotal
        FROM AplicacionFertilizante AS a
        JOIN Cultivo AS c ON c.idCultivo = a.idCultivo
        JOIN Sector  AS s ON s.idSector  = c.idSector
        JOIN Finca   AS f ON f.idFinca   = s.idFinca
        WHERE @idFinca IS NULL OR s.idFinca = @idFinca
        GROUP BY f.nombreFinca, s.codigoSector, c.nombreComun, c.variedad
        HAVING SUM(a.costoTotal) > (
            SELECT AVG(t.total)
            FROM (SELECT SUM(a2.costoTotal) AS total
                  FROM AplicacionFertilizante AS a2
                  JOIN Cultivo AS c2 ON c2.idCultivo = a2.idCultivo
                  JOIN Sector  AS s2 ON s2.idSector  = c2.idSector
                  WHERE @idFinca IS NULL OR s2.idFinca = @idFinca
                  GROUP BY a2.idCultivo) AS t)
        ORDER BY costoTotal DESC;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Prueba C02
EXEC dbo.usp_CultivosSobreCostoPromedio;              -- toda la plataforma
EXEC dbo.usp_CultivosSobreCostoPromedio @idFinca = 4; -- Agroexportadora Sol de Virú
BEGIN TRY
    EXEC dbo.usp_CultivosSobreCostoPromedio @idFinca = 99; -- finca inexistente
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
END CATCH;
GO

-- ------------------------------------------------------------------------
-- C03. Consulta: fertilizantes más utilizados por región
-- RF-09 y RF-10 | HAVING. Muestra los insumos aplicados al menos dos veces
-- en cada región, para negociar compras por volumen.
-- ------------------------------------------------------------------------
SELECT f.region, tf.nombreComercial, tf.composicionNPK,
       COUNT(*)                    AS aplicaciones,
       COUNT(DISTINCT a.idCultivo) AS cultivosAtendidos,
       SUM(a.cantidadAplicada)     AS cantidadTotal,
       tf.unidadMedida,
       SUM(a.costoTotal)           AS costoTotal
FROM AplicacionFertilizante AS a
JOIN TipoFertilizante AS tf ON tf.idTipoFertilizante = a.idTipoFertilizante
JOIN Cultivo AS c ON c.idCultivo = a.idCultivo
JOIN Sector  AS s ON s.idSector  = c.idSector
JOIN Finca   AS f ON f.idFinca   = s.idFinca
GROUP BY f.region, tf.nombreComercial, tf.composicionNPK, tf.unidadMedida
HAVING COUNT(*) >= 2
ORDER BY f.region, aplicaciones DESC, costoTotal DESC;
GO

/* ========================================================================
   INTEGRANTE 2: Lecarnaque Ramos, Walter Daniel
   ======================================================================== */

-- ------------------------------------------------------------------------
-- C04. Procedimiento: registro trazable de una aplicación de fertilizante
-- RF-10 | Transacción + validaciones de negocio + manejo de errores.
-- Calcula el costo a partir del catálogo y valida que el responsable
-- pertenezca a la finca del cultivo y tenga rol técnico o superior.
-- ------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.usp_RegistrarAplicacionFertilizante
    @idCultivo          INT,
    @idTipoFertilizante INT,
    @idEmpleado         INT,
    @fechaAplicacion    DATE,
    @cantidad           DECIMAL(10,2),
    @metodo             VARCHAR(40),
    @observacion        VARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @fincaCultivo INT, @estado VARCHAR(40), @siembra DATE, @costoUnitario DECIMAL(10,2);

        SELECT @fincaCultivo = s.idFinca, @estado = c.estadoFenologico, @siembra = c.fechaSiembra
        FROM Cultivo AS c JOIN Sector AS s ON s.idSector = c.idSector
        WHERE c.idCultivo = @idCultivo;

        IF @fincaCultivo IS NULL
            THROW 50010, 'El cultivo indicado no existe.', 1;
        IF @estado = 'Cosechado'
            THROW 50011, 'No se puede registrar una aplicación en un cultivo ya cosechado.', 1;

        SELECT @costoUnitario = costoUnitario FROM TipoFertilizante WHERE idTipoFertilizante = @idTipoFertilizante;
        IF @costoUnitario IS NULL
            THROW 50012, 'El tipo de fertilizante indicado no existe.', 1;

        IF NOT EXISTS (SELECT 1 FROM Empleado AS e JOIN Rol AS r ON r.idRol = e.idRol
                       WHERE e.idEmpleado = @idEmpleado AND e.estado = 1
                         AND e.idFinca = @fincaCultivo AND r.nivelAcceso >= 3)
            THROW 50013, 'El responsable debe ser un empleado activo de la misma finca con rol técnico o superior.', 1;

        IF @fechaAplicacion < @siembra OR @fechaAplicacion > CAST(GETDATE() AS DATE)
            THROW 50014, 'La fecha de aplicación debe estar entre la siembra y la fecha actual.', 1;

        BEGIN TRANSACTION;
            INSERT INTO AplicacionFertilizante
                (idCultivo, idTipoFertilizante, idEmpleado, fechaAplicacion,
                 cantidadAplicada, metodoAplicacion, costoTotal, observacion)
            VALUES
                (@idCultivo, @idTipoFertilizante, @idEmpleado, @fechaAplicacion,
                 @cantidad, @metodo, @cantidad * @costoUnitario, @observacion);
        COMMIT TRANSACTION;

        SELECT SCOPE_IDENTITY() AS idAplicacionRegistrada, @cantidad * @costoUnitario AS costoCalculado;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Prueba C04 (al final se elimina el registro de prueba)
EXEC dbo.usp_RegistrarAplicacionFertilizante
     @idCultivo = 1, @idTipoFertilizante = 4, @idEmpleado = 2,
     @fechaAplicacion = '2026-11-20', @cantidad = 450.00, @metodo = 'Fertirriego',
     @observacion = 'Refuerzo de calcio en maduración';
BEGIN TRY
    EXEC dbo.usp_RegistrarAplicacionFertilizante   -- cultivo ya cosechado
         @idCultivo = 3, @idTipoFertilizante = 1, @idEmpleado = 2,
         @fechaAplicacion = '2026-11-20', @cantidad = 100.00, @metodo = 'Edáfico';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
END CATCH;
BEGIN TRY
    EXEC dbo.usp_RegistrarAplicacionFertilizante   -- empleado de otra finca
         @idCultivo = 1, @idTipoFertilizante = 1, @idEmpleado = 9,
         @fechaAplicacion = '2026-11-20', @cantidad = 100.00, @metodo = 'Edáfico';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
END CATCH;
DELETE FROM AplicacionFertilizante WHERE idAplicacion > 49;   -- limpieza de la prueba
GO

-- ------------------------------------------------------------------------
-- C05. Vista de trazabilidad de aplicaciones de fertilizante
-- RF-10 | Responde quién aplicó qué insumo, dónde, cuándo, cuánto y cómo.
-- ------------------------------------------------------------------------
CREATE OR ALTER VIEW dbo.vw_TrazabilidadAplicaciones
AS
SELECT a.idAplicacion, a.fechaAplicacion,
       f.nombreFinca, s.codigoSector, s.nombreSector,
       c.nombreComun AS cultivo, c.variedad, c.estadoFenologico,
       tf.nombreComercial AS fertilizante, tf.composicionNPK,
       a.cantidadAplicada, tf.unidadMedida, a.metodoAplicacion, a.costoTotal,
       e.nombres + ' ' + e.apellidos AS responsable, r.nombreRol
FROM AplicacionFertilizante AS a
JOIN Cultivo          AS c  ON c.idCultivo           = a.idCultivo
JOIN Sector           AS s  ON s.idSector            = c.idSector
JOIN Finca            AS f  ON f.idFinca             = s.idFinca
JOIN TipoFertilizante AS tf ON tf.idTipoFertilizante = a.idTipoFertilizante
JOIN Empleado         AS e  ON e.idEmpleado          = a.idEmpleado
JOIN Rol              AS r  ON r.idRol               = e.idRol;
GO

-- Prueba C05: historial de aplicaciones del Fundo Santa Rosa
SELECT fechaAplicacion, codigoSector, cultivo, variedad, fertilizante, composicionNPK,
       cantidadAplicada, unidadMedida, metodoAplicacion, costoTotal, responsable, nombreRol
FROM dbo.vw_TrazabilidadAplicaciones
WHERE nombreFinca = 'Fundo Santa Rosa'
ORDER BY fechaAplicacion;
GO

-- ------------------------------------------------------------------------
-- C06. Función con valor de tabla: consumo de fertilizantes por periodo
-- RF-09 y RF-10 | Resume, para una finca y un rango de fechas, el consumo
-- y el costo por insumo con su participación en el gasto total.
-- ------------------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_ConsumoFertilizantePorPeriodo
    (@idFinca INT, @desde DATE, @hasta DATE)
RETURNS TABLE
AS
RETURN
    SELECT tf.nombreComercial, tf.composicionNPK, tf.esOrganico,
           COUNT(*)                AS aplicaciones,
           SUM(a.cantidadAplicada) AS cantidadTotal,
           tf.unidadMedida,
           SUM(a.costoTotal)       AS costoTotal,
           CAST(100.0 * SUM(a.costoTotal) / SUM(SUM(a.costoTotal)) OVER () AS DECIMAL(5,2)) AS porcentajeDelGasto
    FROM AplicacionFertilizante AS a
    JOIN TipoFertilizante AS tf ON tf.idTipoFertilizante = a.idTipoFertilizante
    JOIN Cultivo AS c ON c.idCultivo = a.idCultivo
    JOIN Sector  AS s ON s.idSector  = c.idSector
    WHERE s.idFinca = @idFinca
      AND a.fechaAplicacion BETWEEN @desde AND @hasta
    GROUP BY tf.nombreComercial, tf.composicionNPK, tf.esOrganico, tf.unidadMedida;
GO

-- Prueba C06: consumo de la Agroexportadora Sol de Virú en la campaña 2026
SELECT * FROM dbo.fn_ConsumoFertilizantePorPeriodo(4, '2026-01-01', '2026-12-31')
ORDER BY costoTotal DESC;
GO

/* ========================================================================
   INTEGRANTE 3: Ochoa Farfan, Josue Shahrukh
   ======================================================================== */

-- ------------------------------------------------------------------------
-- C07. Trigger histórico y de control sobre Maquinaria
-- RF-05 | Registra en HistorialEstadoMaquinaria cada cambio de estado
-- operativo u horas de uso (histórico) e impide que las horas de uso
-- disminuyan (control).
-- ------------------------------------------------------------------------
IF OBJECT_ID('dbo.HistorialEstadoMaquinaria', 'U') IS NULL
CREATE TABLE dbo.HistorialEstadoMaquinaria (
    idHistorial       INT IDENTITY(1,1) NOT NULL,
    idMaquinaria      INT               NOT NULL,
    estadoAnterior    VARCHAR(20)       NOT NULL,
    estadoNuevo       VARCHAR(20)       NOT NULL,
    horasUsoAnterior  DECIMAL(10,2)     NOT NULL,
    horasUsoNuevo     DECIMAL(10,2)     NOT NULL,
    fechaCambio       DATETIME2(0)      NOT NULL CONSTRAINT DF_HistorialEstadoMaquinaria_fechaCambio DEFAULT (SYSDATETIME()),
    usuario           SYSNAME           NOT NULL CONSTRAINT DF_HistorialEstadoMaquinaria_usuario DEFAULT (SUSER_SNAME()),
    CONSTRAINT PK_HistorialEstadoMaquinaria PRIMARY KEY (idHistorial),
    CONSTRAINT FK_HistorialEstadoMaquinaria_Maquinaria FOREIGN KEY (idMaquinaria)
        REFERENCES Maquinaria (idMaquinaria) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_HistorialEstadoMaquinaria_idMaquinaria')
    CREATE NONCLUSTERED INDEX IX_HistorialEstadoMaquinaria_idMaquinaria
        ON dbo.HistorialEstadoMaquinaria (idMaquinaria);
GO

CREATE OR ALTER TRIGGER dbo.trg_Maquinaria_HistorialYControl
ON dbo.Maquinaria
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Control: las horas de uso acumuladas nunca pueden disminuir
    IF EXISTS (SELECT 1 FROM inserted AS i JOIN deleted AS d ON d.idMaquinaria = i.idMaquinaria
               WHERE i.horasUso < d.horasUso)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50020, 'Las horas de uso de una máquina no pueden disminuir.', 1;
    END;

    -- Histórico: registrar los cambios de estado operativo u horas de uso
    INSERT INTO dbo.HistorialEstadoMaquinaria
        (idMaquinaria, estadoAnterior, estadoNuevo, horasUsoAnterior, horasUsoNuevo)
    SELECT i.idMaquinaria, d.estadoOperativo, i.estadoOperativo, d.horasUso, i.horasUso
    FROM inserted AS i
    JOIN deleted  AS d ON d.idMaquinaria = i.idMaquinaria
    WHERE i.estadoOperativo <> d.estadoOperativo
       OR i.horasUso        <> d.horasUso;
END;
GO

-- Prueba C07 (los cambios se revierten al final)
BEGIN TRANSACTION;
    UPDATE Maquinaria SET estadoOperativo = 'En mantenimiento' WHERE idMaquinaria = 1;
    UPDATE Maquinaria SET horasUso = horasUso + 12.50          WHERE idMaquinaria IN (3, 4);
    SELECT h.idHistorial, m.codigoInterno, h.estadoAnterior, h.estadoNuevo,
           h.horasUsoAnterior, h.horasUsoNuevo, h.fechaCambio, h.usuario
    FROM dbo.HistorialEstadoMaquinaria AS h
    JOIN Maquinaria AS m ON m.idMaquinaria = h.idMaquinaria
    ORDER BY h.idHistorial;
    BEGIN TRY
        UPDATE Maquinaria SET horasUso = horasUso - 100 WHERE idMaquinaria = 7;  -- debe rechazarse
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

-- ------------------------------------------------------------------------
-- C08. Procedimiento: registro de un mantenimiento de maquinaria
-- RF-06 | Transacción + IF-ELSE + manejo de errores. Al cerrar un
-- mantenimiento la máquina vuelve a quedar 'Operativo'; ese cambio activa
-- el trigger C07 y queda en el historial.
-- ------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.usp_RegistrarMantenimiento
    @idMaquinaria  INT,
    @idEmpleado    INT,
    @fecha         DATE,
    @tipo          VARCHAR(20),
    @descripcion   VARCHAR(250),
    @costo         DECIMAL(10,2),
    @horasParada   DECIMAL(6,2),
    @proximaFecha  DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @fincaMaquina INT;
        SELECT @fincaMaquina = idFinca FROM Maquinaria WHERE idMaquinaria = @idMaquinaria;

        IF @fincaMaquina IS NULL
            THROW 50030, 'La máquina indicada no existe.', 1;
        IF NOT EXISTS (SELECT 1 FROM Empleado WHERE idEmpleado = @idEmpleado
                                                AND idFinca = @fincaMaquina AND estado = 1)
            THROW 50031, 'El técnico debe ser un empleado activo de la misma finca que la máquina.', 1;

        IF @tipo = 'Preventivo'
        BEGIN
            IF @proximaFecha IS NULL
                SET @proximaFecha = DATEADD(DAY, 90, @fecha);   -- ciclo preventivo por defecto
        END
        ELSE IF @tipo = 'Correctivo'
            SET @proximaFecha = NULL;
        ELSE
            THROW 50032, 'El tipo de mantenimiento debe ser Preventivo o Correctivo.', 1;

        BEGIN TRANSACTION;
            INSERT INTO MantenimientoMaquinaria
                (idMaquinaria, idEmpleado, fechaMantenimiento, tipoMantenimiento,
                 descripcion, costo, horasParada, proximaFecha)
            VALUES
                (@idMaquinaria, @idEmpleado, @fecha, @tipo,
                 @descripcion, @costo, @horasParada, @proximaFecha);

            UPDATE Maquinaria
            SET estadoOperativo = 'Operativo'
            WHERE idMaquinaria = @idMaquinaria AND estadoOperativo <> 'Operativo';
        COMMIT TRANSACTION;

        SELECT SCOPE_IDENTITY() AS idMantenimientoRegistrado, @proximaFecha AS proximaFecha;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Prueba C08 (al final se restauran los datos originales)
EXEC dbo.usp_RegistrarMantenimiento
     @idMaquinaria = 2, @idEmpleado = 4, @fecha = '2026-11-25', @tipo = 'Correctivo',
     @descripcion = 'Cambio de bomba de pistones', @costo = 2850.00, @horasParada = 36.00;
SELECT codigoInterno, estadoOperativo FROM Maquinaria WHERE idMaquinaria = 2;
SELECT estadoAnterior, estadoNuevo, fechaCambio FROM dbo.HistorialEstadoMaquinaria WHERE idMaquinaria = 2;
BEGIN TRY
    EXEC dbo.usp_RegistrarMantenimiento        -- técnico de otra finca
         @idMaquinaria = 1, @idEmpleado = 10, @fecha = '2026-11-25', @tipo = 'Preventivo',
         @descripcion = 'Cambio de aceite y filtros', @costo = 300.00, @horasParada = 3.00;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
END CATCH;
-- Limpieza de la prueba
DELETE FROM MantenimientoMaquinaria WHERE idMantenimiento > 19;
UPDATE Maquinaria SET estadoOperativo = 'En mantenimiento' WHERE idMaquinaria = 2;
DELETE FROM dbo.HistorialEstadoMaquinaria;
GO

-- ------------------------------------------------------------------------
-- C09. Consulta: máquinas con gasto correctivo superior al promedio
-- RF-06 | HAVING + subconsulta. Señala las máquinas candidatas a
-- renovación por su costo y tiempo de paro en reparaciones.
-- ------------------------------------------------------------------------
SELECT m.codigoInterno, m.nombreMaquinaria, f.nombreFinca, m.anioFabricacion,
       COUNT(*)            AS correctivos,
       SUM(mm.costo)       AS costoCorrectivo,
       SUM(mm.horasParada) AS horasParada
FROM MantenimientoMaquinaria AS mm
JOIN Maquinaria AS m ON m.idMaquinaria = mm.idMaquinaria
JOIN Finca      AS f ON f.idFinca      = m.idFinca
WHERE mm.tipoMantenimiento = 'Correctivo'
GROUP BY m.codigoInterno, m.nombreMaquinaria, f.nombreFinca, m.anioFabricacion
HAVING SUM(mm.costo) > (
    SELECT AVG(x.total)
    FROM (SELECT SUM(costo) AS total
          FROM MantenimientoMaquinaria
          WHERE tipoMantenimiento = 'Correctivo'
          GROUP BY idMaquinaria) AS x)
ORDER BY costoCorrectivo DESC;
GO

/* ========================================================================
   INTEGRANTE 4: Ramos Meza, Julio Cesar
   ======================================================================== */

-- ------------------------------------------------------------------------
-- C10. Procedimiento de reporte con cursor e IF-ELSE
-- RF-05 y RF-06 | Recorre las fincas con un cursor, calcula sus
-- indicadores de mantenimiento del año y las clasifica con IF-ELSE en
-- CRÍTICO, EN OBSERVACIÓN u ÓPTIMO.
-- ------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.usp_ReporteMantenimientoPorFinca
    @anio INT = 2026
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idFinca INT, @nombre VARCHAR(100),
            @preventivos INT, @correctivos INT, @costo DECIMAL(12,2),
            @horas DECIMAL(10,2), @fueraServicio INT, @clasificacion VARCHAR(20);

    CREATE TABLE #Reporte (
        finca VARCHAR(100), preventivos INT, correctivos INT, costoTotal DECIMAL(12,2),
        horasParada DECIMAL(10,2), maquinasFueraServicio INT, clasificacion VARCHAR(20));

    BEGIN TRY
        IF @anio < 2000 OR @anio > YEAR(GETDATE())
            THROW 50040, 'El año del reporte no es válido.', 1;

        DECLARE cur_fincas CURSOR LOCAL FAST_FORWARD FOR
            SELECT idFinca, nombreFinca FROM Finca WHERE estado = 1 ORDER BY idFinca;

        OPEN cur_fincas;
        FETCH NEXT FROM cur_fincas INTO @idFinca, @nombre;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @preventivos = ISNULL(SUM(CASE WHEN mm.tipoMantenimiento = 'Preventivo' THEN 1 ELSE 0 END), 0),
                   @correctivos = ISNULL(SUM(CASE WHEN mm.tipoMantenimiento = 'Correctivo' THEN 1 ELSE 0 END), 0),
                   @costo       = ISNULL(SUM(mm.costo), 0),
                   @horas       = ISNULL(SUM(mm.horasParada), 0)
            FROM MantenimientoMaquinaria AS mm
            JOIN Maquinaria AS m ON m.idMaquinaria = mm.idMaquinaria
            WHERE m.idFinca = @idFinca AND YEAR(mm.fechaMantenimiento) = @anio;

            SELECT @fueraServicio = COUNT(*) FROM Maquinaria
            WHERE idFinca = @idFinca AND estadoOperativo = 'Fuera de servicio';

            IF @fueraServicio > 0 OR @correctivos > @preventivos
                SET @clasificacion = 'CRÍTICO';
            ELSE IF @horas > 40 OR @correctivos > 0
                SET @clasificacion = 'EN OBSERVACIÓN';
            ELSE
                SET @clasificacion = 'ÓPTIMO';

            INSERT INTO #Reporte VALUES (@nombre, @preventivos, @correctivos, @costo, @horas, @fueraServicio, @clasificacion);
            PRINT CONCAT(@nombre, ': ', @clasificacion, ' (', @correctivos, ' correctivos, ', @horas, ' h de paro)');

            FETCH NEXT FROM cur_fincas INTO @idFinca, @nombre;
        END;

        CLOSE cur_fincas;
        DEALLOCATE cur_fincas;

        SELECT * FROM #Reporte ORDER BY clasificacion, costoTotal DESC;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_fincas') >= 0 CLOSE cur_fincas;
        IF CURSOR_STATUS('local', 'cur_fincas') >= -1 DEALLOCATE cur_fincas;
        THROW;
    END CATCH
END;
GO

-- Prueba C10
EXEC dbo.usp_ReporteMantenimientoPorFinca @anio = 2026;
BEGIN TRY
    EXEC dbo.usp_ReporteMantenimientoPorFinca @anio = 1990;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
END CATCH;
GO

-- ------------------------------------------------------------------------
-- C11. Consulta: horas trabajadas y costo de mano de obra por empleado
-- RF-03 y RF-04 | HAVING. Empleados con 40 horas o más en noviembre de
-- 2026 y su costo estimado (salario base / 192 h mensuales).
-- ------------------------------------------------------------------------
SELECT f.nombreFinca, e.nombres + ' ' + e.apellidos AS empleado, r.nombreRol,
       COUNT(*) AS turnos,
       CAST(SUM(DATEDIFF(MINUTE, t.horaInicio, t.horaFin)) / 60.0 AS DECIMAL(6,1)) AS horasTrabajadas,
       CAST(SUM(DATEDIFF(MINUTE, t.horaInicio, t.horaFin)) / 60.0 * r.salarioBase / 192 AS DECIMAL(10,2)) AS costoManoObra
FROM TurnoTrabajo AS t
JOIN Empleado AS e ON e.idEmpleado = t.idEmpleado
JOIN Rol      AS r ON r.idRol      = e.idRol
JOIN Finca    AS f ON f.idFinca    = e.idFinca
WHERE t.fechaTurno >= '2026-11-01' AND t.fechaTurno < '2026-12-01'
GROUP BY f.nombreFinca, e.nombres, e.apellidos, r.nombreRol, r.salarioBase
HAVING SUM(DATEDIFF(MINUTE, t.horaInicio, t.horaFin)) / 60.0 >= 40
ORDER BY horasTrabajadas DESC;
GO

-- ------------------------------------------------------------------------
-- C12. Procedimiento: sectores sin actividad registrada
-- RF-02 y RF-04 | Subconsultas correlacionadas + manejo de errores.
-- Alerta de los sectores activos sin turnos en los últimos N días.
-- ------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.usp_SectoresSinActividad
    @fechaReferencia DATE,
    @dias            INT = 7
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @dias NOT BETWEEN 1 AND 90
            THROW 50050, 'El número de días debe estar entre 1 y 90.', 1;

        SELECT f.nombreFinca, s.codigoSector, s.nombreSector, s.sistemaRiego,
               (SELECT MAX(t.fechaTurno) FROM TurnoTrabajo AS t
                WHERE t.idSector = s.idSector) AS ultimoTurno,
               DATEDIFF(DAY, (SELECT MAX(t.fechaTurno) FROM TurnoTrabajo AS t
                              WHERE t.idSector = s.idSector), @fechaReferencia) AS diasSinActividad
        FROM Sector AS s
        JOIN Finca  AS f ON f.idFinca = s.idFinca
        WHERE s.estado = 1
          AND NOT EXISTS (SELECT 1 FROM TurnoTrabajo AS t
                          WHERE t.idSector = s.idSector
                            AND t.fechaTurno >  DATEADD(DAY, -@dias, @fechaReferencia)
                            AND t.fechaTurno <= @fechaReferencia)
        ORDER BY diasSinActividad DESC;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Prueba C12
EXEC dbo.usp_SectoresSinActividad @fechaReferencia = '2026-11-28', @dias = 5;
BEGIN TRY
    EXEC dbo.usp_SectoresSinActividad @fechaReferencia = '2026-11-28', @dias = 120;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
END CATCH;
GO

/* ========================================================================
   INTEGRANTE 5: Sanchez Junes, André Fabrizzio
   ======================================================================== */

-- ------------------------------------------------------------------------
-- C13. Consulta: cultivos próximos a cosecha
-- RF-08 | Cultivos que se cosechan en los próximos 60 días, con su
-- producción proyectada (rendimiento estimado x área del sector).
-- ------------------------------------------------------------------------
DECLARE @hoy DATE = '2026-11-28';
SELECT f.nombreFinca, s.codigoSector, c.nombreComun, c.variedad, c.estadoFenologico,
       c.fechaCosechaEstimada,
       DATEDIFF(DAY, @hoy, c.fechaCosechaEstimada)              AS diasParaCosecha,
       ts.nombreTipoSuelo,
       CAST(c.rendimientoEstimado * s.areaHectareas AS DECIMAL(10,2)) AS produccionProyectadaT
FROM Cultivo AS c
JOIN Sector    AS s  ON s.idSector     = c.idSector
JOIN Finca     AS f  ON f.idFinca      = s.idFinca
JOIN TipoSuelo AS ts ON ts.idTipoSuelo = s.idTipoSuelo
WHERE c.estadoFenologico <> 'Cosechado'
  AND c.fechaCosechaEstimada BETWEEN @hoy AND DATEADD(DAY, 60, @hoy)
ORDER BY diasParaCosecha;
GO

-- ------------------------------------------------------------------------
-- C14. Consulta: rendimiento promedio por tipo de suelo
-- RF-07 y RF-08 | HAVING + subconsulta. Compara el rendimiento de cada
-- tipo de suelo con el promedio general para orientar la elección del
-- sector en la siguiente campaña.
-- ------------------------------------------------------------------------
SELECT ts.nombreTipoSuelo, ts.textura, ts.phPromedio,
       COUNT(c.idCultivo)                                AS cultivos,
       CAST(AVG(c.rendimientoEstimado) AS DECIMAL(6,2)) AS rendimientoPromedioTHa,
       CASE WHEN AVG(c.rendimientoEstimado) >= (SELECT AVG(rendimientoEstimado) FROM Cultivo)
            THEN 'Sobre el promedio' ELSE 'Bajo el promedio' END AS comparacion
FROM TipoSuelo AS ts
JOIN Sector  AS s ON s.idTipoSuelo = ts.idTipoSuelo
JOIN Cultivo AS c ON c.idSector    = s.idSector
GROUP BY ts.nombreTipoSuelo, ts.textura, ts.phPromedio
HAVING COUNT(c.idCultivo) >= 2
ORDER BY rendimientoPromedioTHa DESC;
GO

-- ------------------------------------------------------------------------
-- C15. Procedimiento: actualización controlada del estado fenológico
-- RF-08 | IF-ELSE + manejo de errores. Solo permite avanzar el estado en
-- el orden del ciclo del cultivo y exige que la cosecha no sea anterior a
-- la siembra más 30 días.
-- ------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.usp_ActualizarEstadoFenologico
    @idCultivo   INT,
    @nuevoEstado VARCHAR(40),
    @fecha       DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @estadoActual VARCHAR(40), @siembra DATE, @ordenActual INT, @ordenNuevo INT;

        SELECT @estadoActual = estadoFenologico, @siembra = fechaSiembra
        FROM Cultivo WHERE idCultivo = @idCultivo;

        IF @estadoActual IS NULL
            THROW 50060, 'El cultivo indicado no existe.', 1;

        SELECT @ordenActual = CASE @estadoActual WHEN 'Siembra' THEN 1 WHEN 'Germinación' THEN 2
                WHEN 'Vegetativo' THEN 3 WHEN 'Floración' THEN 4 WHEN 'Fructificación' THEN 5
                WHEN 'Maduración' THEN 6 WHEN 'Cosechado' THEN 7 END,
               @ordenNuevo  = CASE @nuevoEstado WHEN 'Siembra' THEN 1 WHEN 'Germinación' THEN 2
                WHEN 'Vegetativo' THEN 3 WHEN 'Floración' THEN 4 WHEN 'Fructificación' THEN 5
                WHEN 'Maduración' THEN 6 WHEN 'Cosechado' THEN 7 END;

        IF @ordenNuevo IS NULL
            THROW 50061, 'El estado fenológico indicado no es válido.', 1;
        ELSE IF @ordenNuevo <= @ordenActual
            THROW 50062, 'El estado fenológico solo puede avanzar en el ciclo del cultivo.', 1;
        ELSE IF @nuevoEstado = 'Cosechado' AND @fecha < DATEADD(DAY, 30, @siembra)
            THROW 50063, 'La cosecha no puede registrarse antes de 30 días desde la siembra.', 1;

        UPDATE Cultivo SET estadoFenologico = @nuevoEstado WHERE idCultivo = @idCultivo;

        SELECT idCultivo, nombreComun, variedad, @estadoActual AS estadoAnterior,
               estadoFenologico AS estadoNuevo
        FROM Cultivo WHERE idCultivo = @idCultivo;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Prueba C15 (los cambios se revierten al final)
BEGIN TRANSACTION;
    EXEC dbo.usp_ActualizarEstadoFenologico @idCultivo = 2, @nuevoEstado = 'Maduración', @fecha = '2026-11-28';
    BEGIN TRY
        EXEC dbo.usp_ActualizarEstadoFenologico @idCultivo = 1, @nuevoEstado = 'Floración', @fecha = '2026-11-28';
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS numeroError, ERROR_MESSAGE() AS mensaje;
    END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
GO

PRINT 'Consultas, funciones, procedimientos y trigger de AgroTech creados y probados.';
GO
