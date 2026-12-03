// ========================================================================
// Script de creación de colecciones con validación de esquema - AgroTech (AgroData Labs)
// Motor: MongoDB 9.0 Community Server | Cliente: mongosh o MongoDB Compass
// Ejecución: mongosh --file AgroTech_Mongo_Creacion.js
// ========================================================================
db = db.getSiblingDB("agrotech");

// Permite reejecutar el script: elimina las colecciones si existen
["lecturasSensores", "bitacoraCampo", "analisisLaboratorio"].forEach(c => db.getCollection(c).drop());

// ------------------------------------------------------------------------
// Colección lecturasSensores
// ------------------------------------------------------------------------
db.createCollection("lecturasSensores", {
  validator: { $jsonSchema: {
    "bsonType": "object",
    "title": "Lecturas diarias de sensores de un sector (patrón bucket)",
    "required": [
      "sector",
      "fecha",
      "sensores",
      "lecturas",
      "resumen"
    ],
    "properties": {
      "sector": {
        "bsonType": "object",
        "required": [
          "idSector",
          "codigoSector",
          "idFinca",
          "nombreFinca"
        ],
        "properties": {
          "idSector": {
            "bsonType": "int",
            "minimum": 1
          },
          "codigoSector": {
            "bsonType": "string",
            "pattern": "^[A-Z]{2}-[0-9]{2}$"
          },
          "nombreSector": {
            "bsonType": "string"
          },
          "idFinca": {
            "bsonType": "int",
            "minimum": 1
          },
          "nombreFinca": {
            "bsonType": "string",
            "minLength": 3
          }
        }
      },
      "fecha": {
        "bsonType": "date"
      },
      "sensores": {
        "bsonType": "array",
        "minItems": 1,
        "items": {
          "bsonType": "object",
          "required": [
            "codigo",
            "tipo"
          ],
          "properties": {
            "codigo": {
              "bsonType": "string"
            },
            "tipo": {
              "bsonType": "string"
            },
            "unidad": {
              "bsonType": "string"
            }
          }
        }
      },
      "lecturas": {
        "bsonType": "array",
        "minItems": 1,
        "maxItems": 288,
        "items": {
          "bsonType": "object",
          "required": [
            "hora",
            "humedadSuelo",
            "temperaturaAire"
          ],
          "properties": {
            "hora": {
              "bsonType": "date"
            },
            "humedadSuelo": {
              "bsonType": [
                "double",
                "int"
              ],
              "minimum": 0,
              "maximum": 100
            },
            "temperaturaAire": {
              "bsonType": [
                "double",
                "int"
              ],
              "minimum": -10,
              "maximum": 55
            },
            "humedadRelativa": {
              "bsonType": [
                "double",
                "int"
              ],
              "minimum": 0,
              "maximum": 100
            },
            "conductividadElectrica": {
              "bsonType": [
                "double",
                "int"
              ],
              "minimum": 0
            },
            "phSuelo": {
              "bsonType": [
                "double",
                "int"
              ],
              "minimum": 0,
              "maximum": 14
            }
          }
        }
      },
      "resumen": {
        "bsonType": "object",
        "required": [
          "totalLecturas",
          "humedadSueloPromedio",
          "temperaturaMax",
          "temperaturaMin"
        ],
        "properties": {
          "totalLecturas": {
            "bsonType": "int",
            "minimum": 1
          },
          "humedadSueloPromedio": {
            "bsonType": [
              "double",
              "int"
            ]
          },
          "temperaturaMax": {
            "bsonType": [
              "double",
              "int"
            ]
          },
          "temperaturaMin": {
            "bsonType": [
              "double",
              "int"
            ]
          }
        }
      },
      "alertas": {
        "bsonType": "array",
        "items": {
          "bsonType": "object",
          "required": [
            "tipo",
            "valor",
            "hora",
            "atendida"
          ],
          "properties": {
            "tipo": {
              "enum": [
                "Humedad de suelo baja",
                "Temperatura alta",
                "Conductividad alta"
              ]
            },
            "valor": {
              "bsonType": [
                "double",
                "int"
              ]
            },
            "hora": {
              "bsonType": "date"
            },
            "atendida": {
              "bsonType": "bool"
            }
          }
        }
      }
    }
  } },
  validationLevel: "strict",
  validationAction: "error"
});

// ------------------------------------------------------------------------
// Colección bitacoraCampo
// ------------------------------------------------------------------------
db.createCollection("bitacoraCampo", {
  validator: { $jsonSchema: {
    "bsonType": "object",
    "title": "Registro de la bitácora de campo (patrón polimórfico)",
    "required": [
      "fechaRegistro",
      "tipoRegistro",
      "cultivo",
      "registradoPor",
      "detalle"
    ],
    "properties": {
      "fechaRegistro": {
        "bsonType": "date"
      },
      "tipoRegistro": {
        "enum": [
          "Plaga",
          "Fenologia",
          "Riego",
          "Clima",
          "Cosecha"
        ]
      },
      "cultivo": {
        "bsonType": "object",
        "required": [
          "idCultivo",
          "nombreComun",
          "codigoSector"
        ],
        "properties": {
          "idCultivo": {
            "bsonType": "int",
            "minimum": 1
          },
          "nombreComun": {
            "bsonType": "string"
          },
          "codigoSector": {
            "bsonType": "string",
            "pattern": "^[A-Z]{2}-[0-9]{2}$"
          }
        }
      },
      "registradoPor": {
        "bsonType": "object",
        "required": [
          "idEmpleado",
          "nombreCompleto",
          "rol"
        ],
        "properties": {
          "idEmpleado": {
            "bsonType": "int",
            "minimum": 1
          }
        }
      },
      "ubicacion": {
        "bsonType": "object",
        "required": [
          "type",
          "coordinates"
        ],
        "properties": {
          "type": {
            "enum": [
              "Point"
            ]
          },
          "coordinates": {
            "bsonType": "array",
            "minItems": 2,
            "maxItems": 2,
            "items": {
              "bsonType": [
                "double",
                "int"
              ]
            }
          }
        }
      },
      "detalle": {
        "bsonType": "object"
      },
      "evidencias": {
        "bsonType": "array",
        "items": {
          "bsonType": "object",
          "required": [
            "tipo",
            "url"
          ],
          "properties": {
            "tipo": {
              "enum": [
                "foto",
                "video",
                "audio"
              ]
            },
            "url": {
              "bsonType": "string",
              "pattern": "^https://"
            }
          }
        }
      },
      "etiquetas": {
        "bsonType": "array",
        "items": {
          "bsonType": "string"
        }
      },
      "sincronizado": {
        "bsonType": "bool"
      }
    },
    "anyOf": [
      {
        "properties": {
          "tipoRegistro": {
            "enum": [
              "Plaga"
            ]
          },
          "detalle": {
            "bsonType": "object",
            "required": [
              "plaga",
              "nivelInfestacion",
              "porcentajePlantasAfectadas"
            ],
            "properties": {
              "nivelInfestacion": {
                "enum": [
                  "Bajo",
                  "Medio",
                  "Alto"
                ]
              },
              "porcentajePlantasAfectadas": {
                "bsonType": [
                  "double",
                  "int"
                ],
                "minimum": 0,
                "maximum": 100
              }
            }
          }
        }
      },
      {
        "properties": {
          "tipoRegistro": {
            "enum": [
              "Fenologia"
            ]
          },
          "detalle": {
            "bsonType": "object",
            "required": [
              "estadoObservado",
              "porcentajeAvance"
            ],
            "properties": {
              "estadoObservado": {
                "enum": [
                  "Siembra",
                  "Germinación",
                  "Vegetativo",
                  "Floración",
                  "Fructificación",
                  "Maduración",
                  "Cosechado"
                ]
              },
              "porcentajeAvance": {
                "bsonType": [
                  "double",
                  "int"
                ],
                "minimum": 0,
                "maximum": 100
              }
            }
          }
        }
      },
      {
        "properties": {
          "tipoRegistro": {
            "enum": [
              "Riego"
            ]
          },
          "detalle": {
            "bsonType": "object",
            "required": [
              "volumenM3",
              "duracionMin"
            ],
            "properties": {
              "volumenM3": {
                "bsonType": [
                  "double",
                  "int"
                ],
                "minimum": 0
              },
              "duracionMin": {
                "bsonType": [
                  "double",
                  "int"
                ],
                "minimum": 1
              }
            }
          }
        }
      },
      {
        "properties": {
          "tipoRegistro": {
            "enum": [
              "Clima"
            ]
          },
          "detalle": {
            "bsonType": "object",
            "required": [
              "evento"
            ]
          }
        }
      },
      {
        "properties": {
          "tipoRegistro": {
            "enum": [
              "Cosecha"
            ]
          },
          "detalle": {
            "bsonType": "object",
            "required": [
              "cantidadKg",
              "calidad"
            ],
            "properties": {
              "cantidadKg": {
                "bsonType": [
                  "double",
                  "int"
                ],
                "minimum": 1
              }
            }
          }
        }
      }
    ]
  } },
  validationLevel: "strict",
  validationAction: "error"
});

// ------------------------------------------------------------------------
// Colección analisisLaboratorio
// ------------------------------------------------------------------------
db.createCollection("analisisLaboratorio", {
  validator: { $jsonSchema: {
    "bsonType": "object",
    "title": "Análisis de laboratorio de suelo, foliar o agua (patrón de atributos)",
    "required": [
      "codigoMuestra",
      "tipoAnalisis",
      "sector",
      "fechaMuestreo",
      "laboratorio",
      "parametros"
    ],
    "properties": {
      "codigoMuestra": {
        "bsonType": "string",
        "pattern": "^LAB-[0-9]{4}-[0-9]{4}$"
      },
      "tipoAnalisis": {
        "enum": [
          "Suelo",
          "Foliar",
          "Agua"
        ]
      },
      "sector": {
        "bsonType": "object",
        "required": [
          "idSector",
          "codigoSector"
        ],
        "properties": {
          "idSector": {
            "bsonType": "int",
            "minimum": 1
          },
          "codigoSector": {
            "bsonType": "string",
            "pattern": "^[A-Z]{2}-[0-9]{2}$"
          }
        }
      },
      "fechaMuestreo": {
        "bsonType": "date"
      },
      "laboratorio": {
        "bsonType": "object",
        "required": [
          "nombre"
        ],
        "properties": {
          "nombre": {
            "bsonType": "string"
          },
          "acreditadoINACAL": {
            "bsonType": "bool"
          }
        }
      },
      "parametros": {
        "bsonType": "array",
        "minItems": 1,
        "items": {
          "bsonType": "object",
          "required": [
            "nombre",
            "valor",
            "unidad"
          ],
          "properties": {
            "nombre": {
              "bsonType": "string"
            },
            "valor": {
              "bsonType": [
                "double",
                "int"
              ]
            },
            "unidad": {
              "bsonType": "string"
            },
            "minOptimo": {
              "bsonType": [
                "double",
                "int"
              ]
            },
            "maxOptimo": {
              "bsonType": [
                "double",
                "int"
              ]
            }
          }
        }
      },
      "recomendacion": {
        "bsonType": "string"
      }
    }
  } },
  validationLevel: "strict",
  validationAction: "error"
});

// ------------------------------------------------------------------------
// Índices
// ------------------------------------------------------------------------
db.lecturasSensores.createIndex({ "sector.idSector": 1, fecha: -1 }, { unique: true, name: "ux_sector_fecha" });
db.lecturasSensores.createIndex({ "alertas.tipo": 1, "alertas.atendida": 1 }, { name: "ix_alertas" });
db.bitacoraCampo.createIndex({ "cultivo.idCultivo": 1, fechaRegistro: -1 }, { name: "ix_cultivo_fecha" });
db.bitacoraCampo.createIndex({ tipoRegistro: 1, fechaRegistro: -1 }, { name: "ix_tipo_fecha" });
db.bitacoraCampo.createIndex({ ubicacion: "2dsphere" }, { name: "ix_ubicacion_geo" });
db.analisisLaboratorio.createIndex({ codigoMuestra: 1 }, { unique: true, name: "ux_codigoMuestra" });
db.analisisLaboratorio.createIndex({ "sector.idSector": 1, fechaMuestreo: -1 }, { name: "ix_sector_fecha" });
db.analisisLaboratorio.createIndex({ "parametros.nombre": 1, "parametros.valor": 1 }, { name: "ix_parametros" });

print("Colecciones creadas:");
printjson(db.getCollectionNames().sort());
