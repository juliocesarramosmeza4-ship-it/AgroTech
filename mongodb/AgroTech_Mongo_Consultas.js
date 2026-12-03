// ========================================================================
// Consultas de la base de datos no relacional - AgroTech (AgroData Labs)
// Motor: MongoDB 9.0 Community Server | Cliente: mongosh o MongoDB Compass
// Requisito: ejecutar después de AgroTech_Mongo_Creacion.js y
// AgroTech_Mongo_Carga.js. Ejecución: mongosh --file AgroTech_Mongo_Consultas.js
// Cada integrante implementa dos (2) consultas.
// ========================================================================
db = db.getSiblingDB("agrotech");

/* ========================================================================
   INTEGRANTE 1: Fuero Ccaulla, Johann Málik
   ======================================================================== */

// M01. Alertas de humedad de suelo baja no atendidas (RF-02)
// Devuelve, por sector y día, solo las alertas pendientes ($elemMatch y $filter).
print("M01. Alertas de humedad de suelo baja no atendidas");
printjson(db.lecturasSensores.aggregate([
  { $match: { alertas: { $elemMatch: { tipo: "Humedad de suelo baja", atendida: false } } } },
  { $project: {
      _id: 0, finca: "$sector.nombreFinca", sector: "$sector.codigoSector",
      fecha: { $dateToString: { format: "%Y-%m-%d", date: "$fecha", timezone: "-05:00" } },
      alertasPendientes: { $filter: { input: "$alertas", as: "a",
        cond: { $and: [ { $eq: ["$$a.tipo", "Humedad de suelo baja"] }, { $eq: ["$$a.atendida", false] } ] } } } } },
  { $project: { finca: 1, sector: 1, fecha: 1, cantidad: { $size: "$alertasPendientes" },
                humedadMinima: { $min: "$alertasPendientes.valor" } } },
  { $sort: { fecha: 1, sector: 1 } }
]).toArray());

// M02. Indicadores ambientales semanales por finca (RF-02 y RF-07)
// Usa el resumen precalculado de cada bucket (patrón computed) para no recorrer las lecturas.
print("M02. Indicadores ambientales semanales por finca");
printjson(db.lecturasSensores.aggregate([
  { $match: { fecha: { $gte: ISODate("2026-11-21T00:00:00-05:00"), $lte: ISODate("2026-11-27T00:00:00-05:00") } } },
  { $group: {
      _id: "$sector.nombreFinca",
      humedadSueloPromedio: { $avg: "$resumen.humedadSueloPromedio" },
      temperaturaMaxima: { $max: "$resumen.temperaturaMax" },
      temperaturaMinima: { $min: "$resumen.temperaturaMin" },
      lecturas: { $sum: "$resumen.totalLecturas" },
      alertas: { $sum: { $size: { $ifNull: ["$alertas", []] } } } } },
  { $project: { _id: 0, finca: "$_id", humedadSueloPromedio: { $round: ["$humedadSueloPromedio", 2] },
                temperaturaMaxima: "$temperaturaMaxima", temperaturaMinima: "$temperaturaMinima",
                lecturas: "$lecturas", alertas: "$alertas" } },
  { $sort: { humedadSueloPromedio: 1 } }
]).toArray());

/* ========================================================================
   INTEGRANTE 2: Lecarnaque Ramos, Walter Daniel
   ======================================================================== */

// M03. Hora más calurosa de cada sector en la semana (RF-02)
// $unwind de las lecturas embebidas, ordenamiento y $first por sector.
print("M03. Hora más calurosa de cada sector en la semana");
printjson(db.lecturasSensores.aggregate([
  { $unwind: "$lecturas" },
  { $sort: { "lecturas.temperaturaAire": -1 } },
  { $group: { _id: "$sector.codigoSector", finca: { $first: "$sector.nombreFinca" },
              temperaturaMaxima: { $first: "$lecturas.temperaturaAire" },
              momento: { $first: "$lecturas.hora" },
              humedadSueloEnEseMomento: { $first: "$lecturas.humedadSuelo" } } },
  { $project: { _id: 0, sector: "$_id", finca: "$finca", temperaturaMaxima: "$temperaturaMaxima",
                momento: { $dateToString: { format: "%Y-%m-%d %H:%M", date: "$momento", timezone: "-05:00" } },
                humedadSueloEnEseMomento: "$humedadSueloEnEseMomento" } },
  { $sort: { temperaturaMaxima: -1 } }
]).toArray());

// M04. Ranking de sectores por cantidad de alertas y tipo (RF-02)
print("M04. Ranking de sectores por cantidad de alertas");
printjson(db.lecturasSensores.aggregate([
  { $unwind: "$alertas" },
  { $group: { _id: { sector: "$sector.codigoSector", finca: "$sector.nombreFinca", tipo: "$alertas.tipo" },
              cantidad: { $sum: 1 },
              pendientes: { $sum: { $cond: ["$alertas.atendida", 0, 1] } } } },
  { $group: { _id: { sector: "$_id.sector", finca: "$_id.finca" },
              totalAlertas: { $sum: "$cantidad" }, pendientes: { $sum: "$pendientes" },
              porTipo: { $push: { tipo: "$_id.tipo", cantidad: "$cantidad" } } } },
  { $project: { _id: 0, sector: "$_id.sector", finca: "$_id.finca", totalAlertas: "$totalAlertas",
                pendientes: "$pendientes", porTipo: "$porTipo" } },
  { $sort: { totalAlertas: -1 } },
  { $limit: 5 }
]).toArray());

/* ========================================================================
   INTEGRANTE 3: Ochoa Farfan, Josue Shahrukh
   ======================================================================== */

// M05. Registros de plagas con infestación media o alta (RF-08)
// Consulta sobre el subdocumento polimórfico "detalle" de los registros de tipo Plaga.
print("M05. Registros de plagas con infestación media o alta");
printjson(db.bitacoraCampo.find(
  { tipoRegistro: "Plaga", "detalle.nivelInfestacion": { $in: ["Medio", "Alto"] } },
  { _id: 0, fecha: { $dateToString: { format: "%Y-%m-%d", date: "$fechaRegistro", timezone: "-05:00" } },
    cultivo: "$cultivo.nombreComun", sector: "$cultivo.codigoSector", plaga: "$detalle.plaga",
    nivel: "$detalle.nivelInfestacion", plantasAfectadasPct: "$detalle.porcentajePlantasAfectadas",
    accion: "$detalle.accionRecomendada", registradoPor: "$registradoPor.nombreCompleto" }
).sort({ "detalle.porcentajePlantasAfectadas": -1 }).toArray());

// M06. Cosecha registrada por cultivo y calidad de exportación (RF-08)
print("M06. Cosecha registrada por cultivo y calidad de exportación");
printjson(db.bitacoraCampo.aggregate([
  { $match: { tipoRegistro: "Cosecha" } },
  { $group: { _id: { cultivo: "$cultivo.nombreComun", variedad: "$cultivo.variedad", sector: "$cultivo.codigoSector" },
              registros: { $sum: 1 },
              kilosCosechados: { $sum: "$detalle.cantidadKg" },
              exportacionPromedioPct: { $avg: "$detalle.calidad.exportacionPct" },
              descartePromedioPct: { $avg: "$detalle.calidad.descartePct" } } },
  { $project: { _id: 0, cultivo: "$_id.cultivo", variedad: "$_id.variedad", sector: "$_id.sector",
                registros: "$registros", kilosCosechados: "$kilosCosechados",
                kilosExportables: { $round: [{ $multiply: ["$kilosCosechados", { $divide: ["$exportacionPromedioPct", 100] }] }, 0] },
                exportacionPromedioPct: { $round: ["$exportacionPromedioPct", 1] },
                descartePromedioPct: { $round: ["$descartePromedioPct", 1] } } },
  { $sort: { kilosCosechados: -1 } }
]).toArray());

/* ========================================================================
   INTEGRANTE 4: Ramos Meza, Julio Cesar
   ======================================================================== */

// M07. Registros de bitácora por empleado y tipo, y registros sin sincronizar (RF-04)
print("M07. Registros de bitácora por empleado y tipo");
printjson(db.bitacoraCampo.aggregate([
  { $group: { _id: { empleado: "$registradoPor.nombreCompleto", rol: "$registradoPor.rol", finca: "$cultivo.nombreFinca" },
              total: { $sum: 1 },
              sinSincronizar: { $sum: { $cond: ["$sincronizado", 0, 1] } },
              tipos: { $addToSet: "$tipoRegistro" },
              ultimoRegistro: { $max: "$fechaRegistro" } } },
  { $project: { _id: 0, empleado: "$_id.empleado", rol: "$_id.rol", finca: "$_id.finca", total: "$total",
                sinSincronizar: "$sinSincronizar", tipos: "$tipos", ultimoRegistro: { $dateToString: { format: "%Y-%m-%d", date: "$ultimoRegistro", timezone: "-05:00" } } } },
  { $sort: { total: -1 } }
]).toArray());

// M08. Registros de campo a menos de 2 km de un punto de inspección (RF-02)
// Consulta geoespacial con el índice 2dsphere: punto de inspección en el sector SR-01 del Fundo Santa Rosa (Ica).
print("M08. Registros de campo a menos de 2 km del punto de inspección");
printjson(db.bitacoraCampo.aggregate([
  { $geoNear: { near: { type: "Point", coordinates: [-75.7124, -14.1852] }, distanceField: "distanciaMetros",
                maxDistance: 2000, spherical: true } },
  { $project: { _id: 0, tipoRegistro: "$tipoRegistro", sector: "$cultivo.codigoSector", cultivo: "$cultivo.nombreComun",
                fecha: { $dateToString: { format: "%Y-%m-%d", date: "$fechaRegistro", timezone: "-05:00" } },
                distanciaMetros: { $round: ["$distanciaMetros", 0] } } },
  { $limit: 10 }
]).toArray());

/* ========================================================================
   INTEGRANTE 5: Sanchez Junes, André Fabrizzio
   ======================================================================== */

// M09. Parámetros de laboratorio fuera del rango óptimo (RF-07)
// Patrón de atributos: un solo índice sobre parametros.nombre sirve para cualquier parámetro.
print("M09. Parámetros de laboratorio fuera del rango óptimo");
printjson(db.analisisLaboratorio.aggregate([
  { $unwind: "$parametros" },
  { $match: { $expr: { $or: [ { $lt: ["$parametros.valor", "$parametros.minOptimo"] },
                              { $gt: ["$parametros.valor", "$parametros.maxOptimo"] } ] } } },
  { $group: { _id: "$parametros.nombre", muestrasFueraDeRango: { $sum: 1 },
              sectores: { $addToSet: "$sector.codigoSector" },
              valorMinimo: { $min: "$parametros.valor" }, valorMaximo: { $max: "$parametros.valor" },
              rangoOptimo: { $first: { $concat: [ { $toString: "$parametros.minOptimo" }, " - ",
                                                 { $toString: "$parametros.maxOptimo" }, " ", "$parametros.unidad" ] } } } },
  { $project: { _id: 0, parametro: "$_id", rangoOptimo: { $trim: { input: "$rangoOptimo" } },
                muestrasFueraDeRango: "$muestrasFueraDeRango", valorMinimo: "$valorMinimo", valorMaximo: "$valorMaximo",
                sectoresAfectados: { $size: "$sectores" } } },
  { $sort: { muestrasFueraDeRango: -1 } }
]).toArray());

// M10. Último análisis de suelo de cada sector junto con su humedad promedio medida (RF-02 y RF-07)
// $lookup entre colecciones para cruzar el análisis de laboratorio con las lecturas de sensores.
print("M10. Último análisis de suelo y humedad promedio medida por sector");
printjson(db.analisisLaboratorio.aggregate([
  { $match: { tipoAnalisis: "Suelo" } },
  { $sort: { fechaMuestreo: -1 } },
  { $group: { _id: "$sector.idSector", codigoSector: { $first: "$sector.codigoSector" },
              finca: { $first: "$sector.nombreFinca" }, fechaMuestreo: { $first: "$fechaMuestreo" },
              parametros: { $first: "$parametros" } } },
  { $lookup: { from: "lecturasSensores", localField: "_id", foreignField: "sector.idSector", as: "buckets" } },
  { $project: { _id: 0, sector: "$codigoSector", finca: "$finca",
                fechaMuestreo: { $dateToString: { format: "%Y-%m-%d", date: "$fechaMuestreo", timezone: "-05:00" } },
                materiaOrganicaPct: { $first: { $map: { input: { $filter: { input: "$parametros", as: "p",
                                       cond: { $eq: ["$$p.nombre", "Materia orgánica"] } } }, as: "m", in: "$$m.valor" } } },
                humedadSueloPromedioSemana: { $round: [{ $avg: "$buckets.resumen.humedadSueloPromedio" }, 2] } } },
  { $sort: { humedadSueloPromedioSemana: 1 } }
]).toArray());
