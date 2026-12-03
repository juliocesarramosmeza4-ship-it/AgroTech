# AgroTech – Base de datos

Proyecto del curso **Base de Datos (1ASI0787)**, sección 7935, de la Universidad Peruana de Ciencias Aplicadas (UPC), periodo 2026-20.
Equipo **AgroData Labs**.

AgroTech centraliza la información operativa de fincas agrícolas: sectores, personal, turnos, maquinaria y su mantenimiento, cultivos y aplicaciones de fertilizante. La solución combina dos modelos de datos (persistencia políglota):

| Modelo | Motor | Qué guarda |
|---|---|---|
| Relacional | Microsoft SQL Server | Datos maestros y transaccionales con integridad referencial (11 tablas) |
| No relacional (documentos) | MongoDB 9.0 Community Server | Lecturas de sensores IoT, bitácora de campo y análisis de laboratorio (3 colecciones) |

## Equipo

| Integrante | Consultas SQL Server | Consultas MongoDB |
|---|---|---|
| Fuero Ccaulla, Johann Málik | C01, C02, C03 | M01, M02 |
| Lecarnaque Ramos, Walter Daniel | C04, C05, C06 | M03, M04 |
| Ochoa Farfan, Josue Shahrukh | C07, C08, C09 | M05, M06 |
| Ramos Meza, Julio Cesar | C10, C11, C12 | M07, M08 |
| Sanchez Junes, André Fabrizzio | C13, C14, C15 | M09, M10 |

## Estructura del repositorio

```
AgroTechBaseDeDatos/
├── README.md
├── sql-server/
│   ├── AgroTech.sql                  # 1. Creación: 11 tablas, PK, FK, índices, CHECK, UNIQUE, DEFAULT
│   ├── AgroTech_Verificacion.sql     # 2. Verificación de índices de FK y restricciones CHECK
│   ├── AgroTech_Carga.sql            # 3. Carga de datos de prueba (4 fincas)
│   ├── AgroTech_Consultas.sql        # 4. 15 consultas: funciones, procedimientos, vista, trigger y cursor
│   └── AgroTech_Optimizacion.sql     # 5. Medición y optimización con planes de ejecución
├── mongodb/
│   ├── AgroTech_Mongo_Creacion.js    # 1. Colecciones con validación $jsonSchema e índices
│   ├── AgroTech_Mongo_Carga.js       # 2. Carga de 146 documentos y prueba de validación
│   └── AgroTech_Mongo_Consultas.js   # 3. 10 consultas con Aggregation Framework
└── diagramas/
    ├── diagrama_logico.png           # Diagrama entidad-relación lógico
    ├── diagrama_fisico.png           # Diagrama físico (ERD Editor)
    ├── AgroDataERD.json.erd          # Fuente del diagrama físico (extensión ERD Editor de VS Code)
    ├── diagrama_documentos_hackolade.png  # Diagrama de documentos de MongoDB (Hackolade Studio)
    └── AgroTech_Hackolade.json       # Modelo de Hackolade obtenido por ingeniería inversa
```

## Ejecución

### SQL Server

Requisitos: SQL Server 2019 o superior y SQL Server Management Studio (SSMS).

Ejecute los scripts de `sql-server/` en este orden:

1. `AgroTech.sql`: crea la base de datos `AgroTech` si no existe y vuelve a crear sus tablas.
2. `AgroTech_Verificacion.sql`: lista los índices de cada clave foránea y las restricciones CHECK, y prueba que una CHECK rechace un dato inválido (dentro de una transacción que se revierte).
3. `AgroTech_Carga.sql`: carga los datos de prueba de las 4 fincas.
4. `AgroTech_Consultas.sql`: crea y prueba las consultas C01 a C15. Las pruebas que modifican datos los restauran al final.
5. `AgroTech_Optimizacion.sql`: inserta 200 000 turnos simulados, mide la consulta C11, crea el índice `IX_TurnoTrabajo_fechaTurno` y vuelve a medir. Al final elimina los turnos simulados. Active el plan de ejecución real con `Ctrl + M` antes de ejecutarlo.

Resultado de la optimización: las lecturas lógicas de C11 bajaron de 1596 a 4, y el plan pasó de un *Clustered Index Scan* a un *Index Seek*.

### MongoDB

Requisitos: MongoDB Community Server 9.0, MongoDB Shell (`mongosh`) y, opcionalmente, MongoDB Compass.

Si MongoDB no se instaló como servicio de Windows, primero inicie el servidor y deje la ventana abierta:

```
mkdir C:\data\db
"C:\Program Files\MongoDB\Server\9.0\bin\mongod.exe" --dbpath "C:\data\db"
```

Luego, desde la carpeta `mongodb/`:

```
mongosh --file AgroTech_Mongo_Creacion.js
mongosh --file AgroTech_Mongo_Carga.js
mongosh --file AgroTech_Mongo_Consultas.js
```

Los scripts crean la base `agrotech` con 84 documentos en `lecturasSensores`, 42 en `bitacoraCampo` y 20 en `analisisLaboratorio`. La carga incluye un documento inválido que la validación de esquema debe rechazar (error 121).

## Consultas

### SQL Server (`sql-server/AgroTech_Consultas.sql`)

| N.° | Consulta |
|---|---|
| C01 | Función escalar: costo de fertilización por hectárea de un cultivo |
| C02 | Procedimiento: cultivos con gasto en fertilización mayor al promedio (HAVING y subconsulta) |
| C03 | Fertilizantes más utilizados por región |
| C04 | Procedimiento: registro trazable de una aplicación de fertilizante (transacción y TRY/CATCH) |
| C05 | Vista de trazabilidad de aplicaciones de fertilizante |
| C06 | Función con valor de tabla: consumo de fertilizantes por periodo |
| C07 | Trigger histórico y de control sobre Maquinaria |
| C08 | Procedimiento: registro de un mantenimiento de maquinaria |
| C09 | Máquinas con gasto correctivo superior al promedio |
| C10 | Procedimiento de reporte con cursor e IF-ELSE |
| C11 | Horas trabajadas y costo de mano de obra por empleado |
| C12 | Procedimiento: sectores sin actividad registrada |
| C13 | Cultivos próximos a cosecha |
| C14 | Rendimiento promedio por tipo de suelo |
| C15 | Procedimiento: actualización controlada del estado fenológico |

### MongoDB (`mongodb/AgroTech_Mongo_Consultas.js`)

| N.° | Consulta |
|---|---|
| M01 | Alertas de humedad de suelo baja no atendidas |
| M02 | Indicadores ambientales semanales por finca |
| M03 | Hora más calurosa de cada sector en la semana |
| M04 | Ranking de sectores por cantidad de alertas y tipo |
| M05 | Registros de plagas con infestación media o alta |
| M06 | Cosecha registrada por cultivo y calidad de exportación |
| M07 | Registros de bitácora por empleado y tipo, y registros sin sincronizar |
| M08 | Registros de campo a menos de 2 km de un punto de inspección (índice 2dsphere) |
| M09 | Parámetros de laboratorio fuera del rango óptimo |
| M10 | Último análisis de suelo de cada sector junto con su humedad promedio medida ($lookup) |

## Diagramas

### Diagrama lógico

![Diagrama lógico](diagramas/diagrama_logico.png)

### Diagrama físico

![Diagrama físico](diagramas/diagrama_fisico.png)

### Diagrama de documentos (MongoDB)

Obtenido con Hackolade Studio mediante ingeniería inversa de la base `agrotech`.

![Diagrama de documentos](diagramas/diagrama_documentos_hackolade.png)

## Nota sobre los datos

Todos los datos son ficticios y se generaron para pruebas académicas. Los nombres de personas y fincas son inventados, y los resultados de laboratorio no provienen de análisis reales.
