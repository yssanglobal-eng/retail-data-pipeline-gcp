# Pipeline ETL y BI para Retail (`GCP • BigQuery • Python • Google Workspace`)

Proyecto de ingeniería y analítica de datos de extremo a extremo (*End-to-End*) diseñado para simular el flujo operativo de un área comercial retail: integración de datos transaccionales masivos (CSV) con catálogos comerciales administrados manualmente en **Google Sheets**, transformación automatizada, modelado analítico en **BigQuery** y visualización ejecutiva en **Looker Studio**.

---

![Dashboard Ejecutivo Looker Studio](dashboard-retail-pipeline-gcp.png) 

**[Ver Dashboard Interactivo en Looker Studio](https://datastudio.google.com/reporting/4d2d1ce1-9060-4842-9aab-d06df4971321)**
---

## Arquitectura del Flujo de Datos

```text
               [ 1. FUENTES DE DATOS ]
        ┌─────────────────┴─────────────────┐
        ▼                                   ▼
CSV Transaccionales (Orders)       Google Sheets (Catálogos)
        │                                   │
        ▼                                   ▼
   Python (Pandas)                 Google Apps Script
 (Limpieza y ETL)                  (Validación y Sync)
        │                                   │
        └─────────────────┬─────────────────┘
                          ▼
               [ 2. DATA WAREHOUSE ]
                  Google BigQuery
           (Vistas Analíticas y Modelo SQL)
                          │
                          ▼
               [ 3. VISUALIZACIÓN BI ]
                   Looker Studio
            (Dashboard Ejecutivo y KPIs)
```
---
## Stack Tecnológico  

* Procesamiento y Limpieza (ETL): **Python (pandas), Jupyter Notebooks**

* Automatización en Google Workspace: **Google Sheets, Google Apps Script (.js)**

* Almacenamiento y Modelado Cloud: **Google Cloud Platform (GCP) — BigQuery (SQL estándar, JOINs, agregaciones, vistas analíticas)**

* Business Intelligence: **Looker Studio (dashboards interactivos y métricas comerciales)**

* Control de Versiones: **Git / GitHub**


---
## Estructura del Proyecto

```text
retail-data-pipeline-gcp/
├── data_cleaning_python/       # Extracción, limpieza y validación de datos transaccionales (Python/Pandas)
├── automation_apps_script/     # Scripts en Google Apps Script para validar y preparar catálogos en Sheets
├── sql_bigquery_models/        # Consultas SQL, creación de vistas analíticas y KPIs comerciales en BigQuery
├── docs/                       # Evidencia visual del dashboard en Looker Studio y arquitectura
└── README.md
```

## Componentes del Pipeline. 

1. Ingesta y limpieza transaccional (Python / Pandas)
    - Normalización de tipos de datos, manejo de valores nulos y estandarización de catálogos de productos y órdenes (+3M de registros historicos de retail).
    - Validación de integridad referencial entre órdenes, productos y departamentos antes de la carga analítica.

2. Gobernanza y Automatización de Catálogos (Google Sheets + Apps Script) 
    - Administración de catálogos maestros de departamentos y pasillos (Catalogo_Comercial_Maestro) simulando reglas de negocio comerciales ( presupuestos y responsables de categoría). 
    - Script automatizado en Google Apps Script para detectar celdas vacías, eliminar duplicados, estandarizar texto y registrar auditoría de actualización. 

3. Modelado Analítico (Google BigQuery)
    - Integración de tablas transaccionales y catálogos maestros mediante vistas SQL optimizadas.
    - Cálculo de métricas comerciales clave: volumen de órdenes, tasa de recompra (reorder rate), frecuencia de compra por departamento y desempeño por categría.

4. Tablero Ejecutivo (Looker Studio)
    - Conexión directa a las vistas de BigQuery para monitoreo de KPIs comerciales, tendencias de demanda por día/hora y participación por departamento.


  ## Contacto 

  Adrián Armando Sánchez Angulo -- Ingeniero Industrial y de Sistemas 
  Correo: sanchezzadrian12@gmail.com
  LinkedIn: linkedin.com/in/adrian-sanchez-63b22427a 


