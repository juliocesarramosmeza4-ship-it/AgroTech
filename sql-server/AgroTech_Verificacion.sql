-- ========================================================================
-- Script de verificación - AgroTech
-- Ejecutar DESPUÉS de AgroTech.sql (antes o después de AgroTech_Carga.sql).
-- Cada bloque genera la evidencia de una captura del informe (ver comentario "Captura" de cada bloque).
-- ========================================================================
USE AgroTech;
GO

-- ------------------------------------------------------------------------
-- Bloque 1 - Captura: "Fig_4_Indices_FK"
-- Cada clave foránea con el índice no agrupado que la soporta.
-- Resultado esperado: 13 filas y ninguna con "SIN ÍNDICE".
-- ------------------------------------------------------------------------
SELECT
    OBJECT_NAME(fk.parent_object_id)                         AS Tabla,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id)     AS ColumnaFK,
    fk.name                                                  AS ClaveForanea,
    OBJECT_NAME(fk.referenced_object_id)                     AS TablaReferenciada,
    fk.delete_referential_action_desc                        AS OnDelete,
    fk.update_referential_action_desc                        AS OnUpdate,
    ISNULL(ix.name, 'SIN ÍNDICE')                            AS IndiceQueLaSoporta
FROM sys.foreign_keys AS fk
JOIN sys.foreign_key_columns AS fkc
    ON fkc.constraint_object_id = fk.object_id
OUTER APPLY (
    SELECT TOP (1) i.name
    FROM sys.indexes AS i
    JOIN sys.index_columns AS ic
        ON ic.object_id = i.object_id AND ic.index_id = i.index_id
    WHERE i.object_id = fkc.parent_object_id
      AND ic.column_id = fkc.parent_column_id
      AND ic.key_ordinal = 1
      AND i.name LIKE 'IX[_]%'
) AS ix
ORDER BY Tabla, ColumnaFK;
GO

-- ------------------------------------------------------------------------
-- Bloque 2 - Captura: "Fig_5_Restricciones_CHECK"
-- Restricciones de dominio definidas en el motor.
-- Resultado esperado: 34 filas.
-- ------------------------------------------------------------------------
SELECT
    OBJECT_NAME(cc.parent_object_id)                         AS Tabla,
    cc.name                                                  AS Restriccion,
    cc.definition                                            AS Regla
FROM sys.check_constraints AS cc
ORDER BY Tabla, Restriccion;
GO

-- ------------------------------------------------------------------------
-- Bloque 3 - Captura: "Fig_6_Rechazo_CHECK"
-- Inserta datos válidos mínimos y luego intenta registrar valores
-- inconsistentes. Los intentos inválidos deben fallar con el error 547
-- ("La instrucción INSERT entró en conflicto con la restricción CHECK").
-- Todo se ejecuta dentro de una transacción que se revierte al final,
-- de modo que la base de datos queda vacía.
-- ------------------------------------------------------------------------
SET NOCOUNT ON;
BEGIN TRANSACTION;

DECLARE @idFinca INT, @idRol INT, @idEmpleado INT, @idMaquinaria INT;

INSERT INTO Finca (nombreFinca, ruc, region, hectareasTotales)
VALUES ('Finca de prueba', '20999999991', 'Ica', 10.00);
SET @idFinca = SCOPE_IDENTITY();

INSERT INTO Rol (nombreRol, nivelAcceso, salarioBase)
VALUES ('Rol de prueba', 2, 1800.00);
SET @idRol = SCOPE_IDENTITY();

INSERT INTO Empleado (idFinca, idRol, dni, nombres, apellidos, fechaIngreso)
VALUES (@idFinca, @idRol, '45678912', 'Carlos', 'Quispe Rojas', '2025-03-01');
SET @idEmpleado = SCOPE_IDENTITY();

-- Inserción válida: debe completarse.
INSERT INTO Maquinaria (idFinca, codigoInterno, nombreMaquinaria, tipoMaquinaria, estadoOperativo)
VALUES (@idFinca, 'TR-001', 'Tractor John Deere 5075E', 'Tractor', 'Operativo');
SET @idMaquinaria = SCOPE_IDENTITY();
PRINT 'OK  - Maquinaria con estadoOperativo = ''Operativo'' registrada.';

-- Prueba 1: estadoOperativo fuera del dominio.
BEGIN TRY
    INSERT INTO Maquinaria (idFinca, codigoInterno, nombreMaquinaria, tipoMaquinaria, estadoOperativo)
    VALUES (@idFinca, 'TR-002', 'Tractor Massey Ferguson', 'Tractor', 'Malogrado');
END TRY
BEGIN CATCH
    PRINT 'RECHAZADO - estadoOperativo = ''Malogrado'' -> Error '
          + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;

-- Prueba 2: tipoMantenimiento fuera del dominio.
BEGIN TRY
    INSERT INTO MantenimientoMaquinaria (idMaquinaria, idEmpleado, fechaMantenimiento, tipoMantenimiento, costo)
    VALUES (@idMaquinaria, @idEmpleado, '2026-10-15', 'Revision', 350.00);
END TRY
BEGIN CATCH
    PRINT 'RECHAZADO - tipoMantenimiento = ''Revision'' -> Error '
          + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;

-- Prueba 3: costo negativo.
BEGIN TRY
    INSERT INTO MantenimientoMaquinaria (idMaquinaria, idEmpleado, fechaMantenimiento, tipoMantenimiento, costo)
    VALUES (@idMaquinaria, @idEmpleado, '2026-10-15', 'Preventivo', -50.00);
END TRY
BEGIN CATCH
    PRINT 'RECHAZADO - costo = -50.00 -> Error '
          + CAST(ERROR_NUMBER() AS VARCHAR(10)) + ': ' + ERROR_MESSAGE();
END CATCH;

-- Inserción válida de mantenimiento: debe completarse.
INSERT INTO MantenimientoMaquinaria (idMaquinaria, idEmpleado, fechaMantenimiento, tipoMantenimiento, costo, proximaFecha)
VALUES (@idMaquinaria, @idEmpleado, '2026-10-15', 'Preventivo', 350.00, '2027-01-15');
PRINT 'OK  - Mantenimiento ''Preventivo'' registrado.';

ROLLBACK TRANSACTION;
PRINT 'Transacción revertida: la base de datos queda sin datos de prueba.';
SET NOCOUNT OFF;
GO
