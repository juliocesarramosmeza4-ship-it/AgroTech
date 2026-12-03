-- ========================================================================
-- Medición, análisis y optimización de consultas - AgroTech
-- Motor: Microsoft SQL Server
-- Requisito: ejecutar después de AgroTech.sql, AgroTech_Carga.sql y
-- AgroTech_Consultas.sql. Ejecutar por pasos, con el plan de ejecución
-- real activado en SSMS (Consulta > Incluir plan de ejecución real, Ctrl+M).
-- ------------------------------------------------------------------------
-- Consulta analizada: C11 (horas trabajadas y costo de mano de obra por
-- empleado en un mes). En producción, TurnoTrabajo es la tabla de mayor
-- crecimiento: cada empleado registra un turno por día y sector, por lo que
-- en cuatro campañas supera fácilmente los 200 000 registros. Con los 122
-- registros de la carga de prueba no se aprecia ninguna diferencia, por eso
-- el paso 1 simula ese volumen y el paso 4 lo elimina.
-- ========================================================================
USE AgroTech;
GO

-- ------------------------------------------------------------------------
-- Paso 1. Simular el volumen de cuatro campañas (200 000 turnos)
-- ------------------------------------------------------------------------
SET NOCOUNT ON;
;WITH n AS (
    SELECT TOP (200000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
    FROM sys.all_objects AS a CROSS JOIN sys.all_objects AS b
)
INSERT INTO TurnoTrabajo (idEmpleado, idSector, fechaTurno, horaInicio, horaFin, actividad, observacion)
SELECT (n.i % 15) + 1,
       (n.i % 12) + 1,
       DATEADD(DAY, -(n.i % 1460), CAST('2026-10-31' AS DATE)),   -- nov-2022 a oct-2026
       '07:00', '15:00',
       'Carga de prueba de rendimiento', NULL
FROM n;
SELECT COUNT(*) AS turnosEnTabla FROM TurnoTrabajo;
GO

-- ------------------------------------------------------------------------
-- Paso 2. Medición ANTES de optimizar
-- Plan esperado: Clustered Index Scan sobre PK_TurnoTrabajo (lee toda la
-- tabla para quedarse con un solo mes) y sugerencia de índice faltante.
-- ------------------------------------------------------------------------
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT f.nombreFinca, e.nombres + ' ' + e.apellidos AS empleado, r.nombreRol, COUNT(*) AS turnos,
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
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- ------------------------------------------------------------------------
-- Paso 3. Optimización: índice no agrupado por fecha de turno que cubre
-- las columnas usadas por la consulta (INCLUDE), y nueva medición.
-- Plan esperado: Index Seek sobre IX_TurnoTrabajo_fechaTurno.
-- ------------------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_TurnoTrabajo_fechaTurno')
    CREATE NONCLUSTERED INDEX IX_TurnoTrabajo_fechaTurno
        ON TurnoTrabajo (fechaTurno)
        INCLUDE (idEmpleado, horaInicio, horaFin);
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT f.nombreFinca, e.nombres + ' ' + e.apellidos AS empleado, r.nombreRol, COUNT(*) AS turnos,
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
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- ------------------------------------------------------------------------
-- Paso 4. Eliminar el volumen simulado (el índice se conserva)
-- ------------------------------------------------------------------------
DELETE FROM TurnoTrabajo WHERE actividad = 'Carga de prueba de rendimiento';
SELECT COUNT(*) AS turnosEnTabla FROM TurnoTrabajo;
GO
