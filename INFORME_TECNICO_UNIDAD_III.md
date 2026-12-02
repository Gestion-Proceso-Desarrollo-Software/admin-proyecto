# INFORME TÉCNICO — PROYECTO INTEGRADOR FINAL (UNIDAD III)
## Ciclo DevOps + Infraestructura como Código + Despliegue Cloud

| | |
|---|---|
| **Asignatura** | Gestión del Proceso de Desarrollo de Software |
| **Proyecto** | `admin-proyectos` — Gestor de proyectos académicos (`Ejercicio5MyAPIGestor` + `Ejercicio5Cliente`) |
| **Integrantes** | [Nombre completo — matrícula] |
| **Docente** | [Nombre del docente] |
| **Institución / Grupo** | [Institución — carrera — grupo] |
| **Repositorio** | https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto |
| **Nube** | Railway — proyecto `ingenious-solace`, entorno `production`, región `us-west2` |
| **Fecha** | 1–2 de diciembre de 2026 (revisión presencial: 4 de diciembre; entrega: 7 de diciembre) |

> Este informe no contiene contraseñas, tokens ni llaves privadas. Las capturas citadas como **[Cn]** están en la sección 12 (anexos) y deben mostrar los valores sensibles ocultos.

---

## Índice
1. [Objetivo y alcance](#1-objetivo-y-alcance)
2. [Descripción de la aplicación](#2-descripción-de-la-aplicación)
3. [Tecnologías seleccionadas y justificación](#3-tecnologías-seleccionadas-y-justificación)
4. [Arquitectura DevOps y flujo](#4-arquitectura-devops-y-flujo)
5. [Infraestructura como Código (Terraform + Ansible)](#5-infraestructura-como-código-terraform--ansible)
6. [Despliegue cloud e integración](#6-despliegue-cloud-e-integración)
7. [CI/CD, pruebas, calidad y seguridad](#7-cicd-pruebas-calidad-y-seguridad)
8. [Monitoreo y observabilidad](#8-monitoreo-y-observabilidad)
9. [Evaluación del rendimiento](#9-evaluación-del-rendimiento)
10. [Bitácora de incidencias](#10-bitácora-de-incidencias)
11. [Conclusiones, limitaciones y referencias](#11-conclusiones-limitaciones-y-referencias)
12. [Anexos: reproducción y capturas](#12-anexos-reproducción-y-capturas)

---

## 1. Objetivo y alcance

**Objetivo.** Diseñar, implementar y demostrar un circuito DevOps funcional para la aplicación `admin-proyectos`. Incluye:
- infraestructura automatizada como código, desplegada en un servicio cloud;
- control de versiones, CI/CD, pruebas, calidad y seguridad;
- monitoreo con alertas y evaluación del rendimiento.

**Alcance.**

| Incluido | Fuera de alcance |
|---|---|
| 2 microservicios Spring Boot (frontend y backend) y su base de datos MySQL en Railway | Alta disponibilidad multi-región y réplicas |
| Aprovisionamiento y configuración de los 8 servicios de Railway con Terraform; verificación con Ansible | Trazas distribuidas (OpenTelemetry) |
| Pipelines Jenkins: build, pruebas JUnit, cobertura JaCoCo, SonarQube, Semgrep y Trivy | Notificación de alertas por correo o chat (Alertmanager) |
| Monitoreo con Prometheus y Grafana, alertas y demostración de falla | Pruebas de estrés hasta el punto de quiebre |
| Prueba de carga controlada con k6 | Cambios funcionales a la aplicación |

---

## 2. Descripción de la aplicación

Sistema web para administrar proyectos, tareas, usuarios, asignaciones y comentarios.

| Componente | Tecnología | Responsabilidad |
|---|---|---|
| **Frontend** `Ejercicio5Cliente` (puerto 8080) | Spring Boot 3.2.5, Thymeleaf, Bootstrap, jQuery | Interfaz web. Su controlador `GestorController` recibe las peticiones AJAX del navegador y las reenvía al backend con `RestTemplate` (patrón *Backend for Frontend*: el navegador nunca llama directo a la API, por lo que no hay problemas de CORS). |
| **Backend** `Ejercicio5MyAPIGestor` (puerto 8081) | Spring Boot 3.2.5, Spring Data JPA, driver MariaDB | API REST con 5 controladores (`Proyectos`, `Tareas`, `Usuario`, `Comentarios`, `Asignaciones`) sobre 5 tablas. |
| **Base de datos** | MySQL 8 (Railway, con volumen persistente) | Esquema `dbgestor`; el backend lo actualiza con `JPA_DDL_AUTO=update`. |

Ambos servicios usan **Java 21** y exponen `/actuator/health` y `/actuator/prometheus` (Spring Boot Actuator + Micrometer).

---

## 3. Tecnologías seleccionadas y justificación

| Capacidad (rúbrica) | Herramienta y versión | Justificación |
|---|---|---|
| Versionado | Git + GitHub | Historial trazable; cada cambio de esta unidad entró por *pull request* (PR #1 a #13). |
| Contenedores | Docker multi-stage (`eclipse-temurin:21-jdk-alpine` → `21-jre-alpine`, usuario sin privilegios) | La imagen final no incluye el JDK ni Maven, y el proceso no corre como root. |
| Nube | **Railway** (PaaS) | Construye cada `Dockerfile` desde GitHub, ofrece red privada entre servicios, HTTPS automático, volúmenes y un healthcheck que impide publicar versiones rotas. |
| IaC — aprovisionamiento | **Terraform 1.17.2** + provider `terraform-community-providers/railway` **0.6.3** | Declarativo, con estado y `plan` previo. Permite importar recursos existentes y comprobar que el código coincide con la nube. |
| IaC — configuración/verificación | **Ansible** (playbooks sin agente, ejecutados en WSL Ubuntu) | Verificación idempotente post-despliegue de todo el circuito y configuración local (stack de monitoreo, importación del esquema SQL). |
| CI | **Jenkins** (`jenkins/jenkins:lts-jdk21`) en Railway | Pipelines declarativos versionados (`Jenkinsfile` por microservicio). |
| CD | Integración **GitHub → Railway** | Cada push a `main` redespliega solo el servicio cuya carpeta cambió (*watch patterns*). Jenkins actúa como compuerta de calidad y verifica el despliegue. |
| Pruebas y cobertura | JUnit 5, Mockito, MockMvc, H2 · Surefire · **JaCoCo 0.8.12** (perfil `cobertura-100`) | El build falla si un método evaluable queda sin cubrir. |
| Calidad / SAST | **SonarQube Community 26.5** (+ PostgreSQL 15) · **Semgrep 1.187.0** | Sonar aporta calidad, *code smells*, hotspots y Quality Gate. Semgrep agrega reglas OWASP, Java y de secretos. |
| SCA / secretos | **Trivy 0.76.2** | Vulnerabilidades de dependencias, secretos y misconfiguraciones (HIGH/CRITICAL). |
| Monitoreo | **Prometheus 2.51.0** + **Grafana 10.4.1** | Scraping de Micrometer, reglas de alerta y dashboard aprovisionado desde archivos versionados. |
| Rendimiento | **k6 2.4.0** | Escenarios en código, umbrales (SLO) que deciden aprobado/reprobado y reporte HTML. |

**Terraform y Ansible tienen alcances distintos:**
- **Terraform** responde *qué existe y cómo está configurado*: servicios, imágenes o repositorio, volúmenes, región, política de reinicio, *watch patterns* y variables.
- **Ansible** responde *si todo funciona e interactúa como debe*: verificación de 17 puntos del circuito y tareas operativas locales.

---

## 4. Arquitectura DevOps y flujo

```mermaid
flowchart LR
    DEV["Desarrollador"] -->|"git push / PR"| GH["GitHub\nadmin-proyecto (main)"]

    subgraph IAC["IaC (equipo local)"]
        TF["Terraform 1.17\nprovider railway 0.6.3"]
        ANS["Ansible\nplaybook-verify-cloud"]
    end

    subgraph RW["Railway · ingenious-solace · production · us-west2"]
        direction LR
        FE["web-gestor-frontend\nSpring Boot + Thymeleaf :8080"]
        BE["api-gestor-backend\nSpring Boot REST :8081"]
        DB[("MySQL 8\nmysql-volume")]
        JEN["Jenkins\n+ Semgrep + Trivy\njenkins-volume"]
        SQ["SonarQube 26.5"]
        SQDB[("sonar-db\nPostgreSQL 15\nsonar-db-volume")]
        PROM["Prometheus\n+ alerts.yml"]
        GRAF["Grafana\ndashboard as code"]
    end

    USR["Usuario / k6"] -->|HTTPS| FE
    USR -->|HTTPS| BE
    FE -->|"RestTemplate · BACKEND_URL (red privada)"| BE
    BE -->|"JDBC · SPRING_DATASOURCE_*"| DB

    GH -->|"auto-deploy por watch patterns (CD)"| FE & BE & JEN & PROM & GRAF
    GH -->|checkout| JEN
    JEN -->|"sonar:sonar + Quality Gate"| SQ --> SQDB
    JEN -->|"smoke tests"| FE & BE

    PROM -->|"scrape /actuator/prometheus 15 s"| FE & BE
    GRAF -->|PromQL| PROM

    TF -.->|"API Railway: servicios, volúmenes, variables"| RW
    ANS -.->|"17 verificaciones HTTPS"| RW
```

**Flujo de extremo a extremo:**
1. **Código:** el cambio entra a `main` por *pull request*.
2. **CD:** Railway detecta el push y reconstruye **solo** el servicio cuya carpeta cambió. Construye el `Dockerfile` multi-stage y publica la nueva versión **solo si `/actuator/health` responde 200** (`railway.json`); si falla, reintenta hasta 5 veces (`ON_FAILURE`).
3. **CI (Jenkins):** por cada microservicio ejecuta, en orden: entorno → build + pruebas + JaCoCo 100 % → SonarQube con Quality Gate → Semgrep → Trivy → smoke test contra Railway. Reportes archivados.
4. **Operación:** el usuario usa el frontend. El frontend llama al backend por la red privada, y el backend consulta MySQL.
5. **Monitoreo:** Prometheus lee métricas cada 15 s y evalúa 3 reglas de alerta. Grafana muestra disponibilidad, CPU, memoria, pool de conexiones, tráfico, latencia (media y p95), errores 5xx y alertas.
6. **Retroalimentación:** k6 mide el rendimiento contra los SLO. Las alertas y los reportes de calidad y seguridad generan incidencias que se corrigen con un nuevo PR (sección 10).
7. **IaC:** Terraform mantiene la configuración de los 8 servicios. Tras cada cambio, `terraform plan` debe responder *No changes*, y Ansible verifica que todo el circuito funcione.

---

## 5. Infraestructura como Código (Terraform + Ansible)

### 5.1 Terraform (`iac/terraform/`)

| Archivo | Contenido |
|---|---|
| `providers.tf` | Railway `~> 0.6.3` y Docker `~> 3.6`. El token se lee de `TF_VAR_railway_token` (variable de entorno, nunca en archivos). |
| `variables.tf` | IDs de proyecto y entorno (no secretos), región, repositorio, rama y conmutador del stack local. |
| `railway.tf` | Los **8 servicios** (MySQL, backend, frontend, sonar-db, sonarqube, jenkins, prometheus, grafana) con origen, región, política de reinicio y *watch patterns*. Incluye los **3 volúmenes** (`mysql-volume`, `sonar-db-volume`, `jenkins-volume`) y **7 colecciones de variables**. |
| `imports.tf` | 15 bloques `import` declarativos (Terraform ≥ 1.5) con los IDs reales, para adoptar los recursos existentes sin recrearlos. |
| `main.tf` | Stack local opcional (Prometheus + Grafana en Docker Desktop; `enable_local_stack`). |
| `outputs.tf` | IDs de servicios, tamaño de volúmenes y URLs públicas. |

**Gestión de secretos en la IaC:**
- **Sin contraseñas literales.** Las credenciales entre servicios usan **referencias** de Railway, por ejemplo `SPRING_DATASOURCE_PASSWORD = ${{MySQL.MYSQLPASSWORD}}`.
- **Contraseñas que solo viven en Railway:** `POSTGRES_PASSWORD`, `SONAR_JDBC_PASSWORD` y `GF_SECURITY_ADMIN_PASSWORD` no se declaran en Terraform.
- **Verificado en el código fuente del provider:** solo crea o borra las variables que lista cada colección, así que esas contraseñas nunca se tocan.

**Ejecución y resultados:**

| Paso | Resultado | Evidencia |
|---|---|---|
| Estado previo | `terraform state list` mostró 14 recursos creados antes con el provider 0.4: los servicios ya se habían aprovisionado con Terraform. | [C1] |
| `terraform init -upgrade` / `validate` | Provider 0.6.3 instalado · *Success! The configuration is valid.* | [C2] |
| `terraform plan` (1.ª versión) | `15 to import, 7 to change, 0 to destroy`. Se revisó cambio por cambio y se detectó un riesgo en SonarQube (incidencia 18). | [C3] |
| `terraform apply tfplan` | **15 importados, 7 modificados, 0 destruidos.** Railway quedó con *watch patterns* y `restartPolicyMaxRetries: 5` en los 5 servicios de GitHub, y las variables de Grafana y SonarQube por referencia. | [C4] |
| `terraform plan` posterior | ***No changes. Your infrastructure matches the configuration.*** → **reproducibilidad**: el código describe exactamente lo desplegado. | [C5] |

### 5.2 Ansible (`iac/ansible/`)

| Archivo | Función |
|---|---|
| `inventory.ini` | Nodo de control local y URLs de los 6 servicios públicos. |
| `playbook-verify-cloud.yml` | **17 tareas** de verificación post-despliegue (ver tabla). |
| `playbook-infra.yml` | Levanta el stack de monitoreo local (`docker-compose.monitoring.yml`) e importa el esquema SQL. Exige `DB_PASS` por variable de entorno y oculta el comando con `no_log`. |

| Tareas | Qué se verifica |
|---|---|
| 1–4 | Backend `UP`, **MySQL `UP`** (componente `db` de Actuator), métricas Prometheus y `POST /buscarProyectos` |
| 5–8 | Frontend `UP`, `GET /login` e **integración Frontend → Backend → MySQL** (`/consultarProyectos` devuelve proyectos reales) |
| 9–13 | Prometheus sano, **todos los targets UP**, reglas de alerta cargadas y Grafana con base de datos OK |
| 14–16 | SonarQube `UP` y Jenkins respondiendo |
| 17 | Resumen |

**Resultado:** `localhost : ok=17 changed=0 unreachable=0 failed=0` **[C6]**.

---

## 6. Despliegue cloud e integración

**Servicio cloud:** Railway, proyecto `ingenious-solace`, entorno `production`, región `us-west2`.

| Servicio | Origen | URL pública | Volumen |
|---|---|---|---|
| web-gestor-frontend | GitHub `Ejercicio5Cliente/` | https://web-gestor-frontend-production.up.railway.app | — |
| api-gestor-backend | GitHub `Ejercicio5MyAPIGestor/` | https://api-gestor-backend-production.up.railway.app | — |
| MySQL | `mysql:8` | (solo red privada) | `mysql-volume` |
| jenkins | GitHub `jenkins-docker/` | https://jenkins-production-e6a0bb43.up.railway.app | `jenkins-volume` |
| sonarqube | `sonarqube:26.5.0.122743-community` | https://sonarqube-production-0d300f7b.up.railway.app | — |
| sonar-db | `postgres:15-alpine` | (solo red privada) | `sonar-db-volume` |
| prometheus | GitHub `monitoring/` | https://prometheus-production-4d1c2021.up.railway.app | — |
| grafana | GitHub `monitoring/grafana/` | https://grafana-production-01a76bf0.up.railway.app | — |

**Verificación de frontend, backend y base de datos:**
- `GET /actuator/health` del backend → `{"status":"UP","components":{"db":{"status":"UP","details":{"database":"MySQL"}}}}` **[C7]**
- Frontend `/login` → HTTP 200, y flujo funcional (login, crear proyecto, crear tarea y comentario) **[C8]**
- Fila nueva visible en Railway → MySQL → *Data* tras crearla desde el frontend **[C9]**
- `POST /consultarProyectos` en el frontend devuelve los proyectos de MySQL a través del backend, lo que demuestra la integración (también lo valida Ansible, tarea 8).

---

## 7. CI/CD, pruebas, calidad y seguridad

### 7.1 Pipelines
Hay dos jobs *Pipeline script from SCM* sobre `main`. Ambos con *shallow clone*, `disableConcurrentBuilds()` y borrado del workspace al terminar.

| Job | Script | Proyecto SonarQube |
|---|---|---|
| `MicroservicioBackend` | `Ejercicio5MyAPIGestor/Jenkinsfile` | `admin-proyectos-backend` |
| `MicroservicioFrontend` | `Ejercicio5Cliente/Jenkinsfile` | `admin-proyectos-frontend` |

Etapas: **Verificar Entorno → Build, Test y JaCoCo → SonarQube y Quality Gate → Semgrep (SAST) → Trivy (SCA) → Smoke Test Railway**. Se archivan `reportes/` (Semgrep y Trivy en TXT y JSON) y `target/site/jacoco/` **[C10, C11]**.

### 7.2 Resultados

| Métrica | Backend | Frontend |
|---|---|---|
| Pruebas (Surefire) | **65** ejecutadas, 0 fallos, 0 errores | **49** ejecutadas, 0 fallos, 0 errores |
| Cobertura JaCoCo (perfil `cobertura-100`) | *All coverage checks have been met* · Sonar: **100 %** (268 líneas) | *All coverage checks have been met* · Sonar: **100 %** (244 líneas) |
| Exclusión de cobertura | `**/*Application.java` (solo contiene `main`) | igual |
| SonarQube Quality Gate | **PASSED** | **PASSED** |
| SonarQube calificaciones | Seguridad **D** (18), Confiabilidad **C** (5), Mantenibilidad **A** (122), duplicación 0 % · 839 LOC | Seguridad **A** (0), Confiabilidad **A** (0), Mantenibilidad **A** (107), duplicación 0 % · 647 LOC |
| Semgrep | 108 reglas · 25 archivos · **1 hallazgo** | 174 reglas · 76 archivos · **1 hallazgo** |
| Trivy (HIGH/CRITICAL) | [completar con `reportes/trivy-backend.txt`] | [completar con `reportes/trivy-frontend.txt`] |

**[C12–C15]**

### 7.3 Clasificación de hallazgos

| Herramienta | Hallazgo | Clasificación | Justificación / acción |
|---|---|---|---|
| Semgrep (ambos) | `spring-actuator-dangerous-endpoints-enabled` en `application.properties` | **Riesgo aceptado** | Solo se exponen `health`, `info`, `metrics` y `prometheus`. El healthcheck de Railway y Prometheus los necesitan. No se exponen endpoints peligrosos (`env`, `heapdump`, `shutdown`). |
| SonarQube backend | 18 issues de seguridad (calificación D) | [clasificar en Sonar → *Issues → Security*: corregido / falso positivo / aceptado] | El Quality Gate pasa porque evalúa el código nuevo; los issues son del código heredado. |
| Trivy | [según reporte] | [según reporte] | — |
| Revisión manual | Contraseñas en `main.tf`, `docker-compose` y Ansible | **Corregido** | Incidencia 3 (PR #1); se rotaron las contraseñas. |

---

## 8. Monitoreo y observabilidad

**Instrumentación:** Actuator + Micrometer en ambos servicios, con etiqueta `application`, y el histograma de latencias HTTP habilitado (`percentiles-histogram`, PR #11).

**Recolección:** Prometheus (`monitoring/prometheus.yml`) lee `/actuator/prometheus` por HTTPS cada 15 s. Tiene **2 targets, ambos UP [C16]**.

**Dashboard** de Grafana *Admin-Proyectos (Railway Cloud)*, versionado en `monitoring/grafana/dashboard.json` y aprovisionado automáticamente **[C17]**:

| Panel | Métrica / PromQL |
|---|---|
| Disponibilidad | `up{environment="railway-cloud"}` |
| CPU | `process_cpu_usage` |
| Pool MySQL | `hikaricp_connections_active` / `idle` |
| Peticiones por segundo | `rate(http_server_requests_seconds_count[1m])` por endpoint y estado |
| Memoria heap JVM | `jvm_memory_used_bytes{area="heap"}` |
| Latencia media | `rate(..._sum[1m]) / rate(..._count[1m])` |
| **Latencia p95** (línea SLO 800 ms) | `histogram_quantile(0.95, …_bucket)` |
| **Errores 5xx (%)** | 5xx / total |
| **Alertas FIRING** y tabla de detalle | `ALERTS` |

**Alertas** (`monitoring/alerts.yml`):

| Regla | Condición | Severidad |
|---|---|---|
| `MicroservicioCaido` | `up == 0` durante 30 s | critical |
| `AltaLatenciaHTTPP95` | p95 > 0.8 s durante 1 min | warning |
| `TasaErrores5xx` | más del 5 % de respuestas 5xx durante 1 min | warning |

**Logs:** Railway → *Deploy Logs* y *HTTP Logs* de cada servicio **[C18]**.

**Demostración de falla controlada (2 de diciembre, UTC):**

| Momento | Estado | Evidencia |
|---|---|---|
| Antes de 02:15 | 3 reglas *Inactive*, 2 targets UP, contador de alertas en 0 | [C19] |
| ~02:15 | Se elimina el deployment de `web-gestor-frontend` en Railway | — |
| 02:15:50 | `MicroservicioCaido` → **PENDING** (`job=railway-web-gestor-frontend`) | [C20] |
| ~02:16:20 | Tras `for: 30s` → **FIRING** (critical). Grafana: frontend **DOWN**, contador **1** y detalle en la tabla | [C21, C22] |
| Tras redeploy | Frontend UP · regla **Inactive (3)** · contador **0** | [C23, C24] |

**Trazas:** no aplica en esta versión; ver limitaciones.

---

## 9. Evaluación del rendimiento

Detalle completo en [`docs/ANALISIS_RENDIMIENTO_K6.md`](docs/ANALISIS_RENDIMIENTO_K6.md). Reportes originales: `performance/k6-summary.json` y `performance/k6-report.html`.

**Escenario** (`performance/k6-load-test.js`):
- Rampa de 50 s: 0 → 5 → 15 → **20 usuarios virtuales** → 0.
- Cada iteración ejecuta `GET /login`, `POST /buscarProyectos`, `GET /buscarProyecto?id_proyecto=197`, `POST /buscarUsuarios` y `POST /getTarea`, más 1 s de espera.
- Solo lectura y contra servicios propios.

| Métrica | Umbral (SLO) | Corrida 1 | Corrida 2 (con Grafana) |
|---|---|---|---|
| Peticiones · throughput | — | 1710 · **33.8 req/s** | 1740 · **34.4 req/s** |
| Errores HTTP | < 2 % | **0.00 %** | **0.00 %** |
| p95 | < 800 ms | **98.23 ms** ✅ | **97.04 ms** ✅ |
| p99 | < 1500 ms | **150.56 ms** ✅ | — |
| p95 `/buscarProyectos` | < 600 ms | **103.55 ms** ✅ | **98.70 ms** ✅ |
| Checks | — | 2394/2394 | 2436/2436 |

**[C25–C28]**

**Análisis:**
- **La latencia es sobre todo red.** El mínimo (~63 ms) es el viaje de ida y vuelta a `us-west2`; el servidor añade unos 20 ms en la mediana.
- **No hubo degradación** al subir de 5 a 20 usuarios. El backend usó como máximo ~1 vCPU de 8.
- **El máximo aislado de 799 ms** corresponde al *handshake* TLS y al calentamiento de la JVM, y no afecta al p99.
- **Es reproducible:** entre corridas el p95 varió menos de 1.5 ms.
- **Coincide con Grafana:** el panel de tráfico muestra ~7 req/s por cada uno de los 5 endpoints, es decir, ~34 req/s en total.

---

## 10. Bitácora de incidencias

Formato: **problema → evidencia → diagnóstico → corrección → nueva ejecución y resultado.** Las incidencias 1–4 provienen de la refactorización *cloud-native* de las unidades anteriores. Las incidencias 5–23 ocurrieron en esta unidad y se corrigieron mediante PRs del repositorio o cambios en Railway.

### Refactorización cloud-native

**1. Frontend acoplado a `http://localhost:8081`**
- **Evidencia:** `ResourceAccessException: I/O error on POST request for "http://localhost:8081/buscarProyectos": Connection refused`.
- **Diagnóstico:** en un contenedor, `localhost` es el propio frontend.
- **Corrección:** `backend.url=${BACKEND_URL:http://localhost:8081}` y la URL inyectada con `@Value` en `GestorController`.
- **Resultado:** en Railway el frontend consume el backend por `BACKEND_URL`; en local sigue funcionando sin configurar nada.

**2. Cobertura JaCoCo < 100 % al inyectar la URL**
- **Evidencia:** `methods covered ratio is 0.96, but expected minimum is 1.00`.
- **Diagnóstico:** un segundo constructor no lo cubrían las pruebas `standaloneSetup`.
- **Corrección:** un único constructor y el campo `@Value("${backend.url:…}") private String backendUrl = "http://localhost:8081";`.
- **Resultado:** *All coverage checks have been met*.

**3. Credenciales y puerto fijos en `application.properties`**
- **Evidencia:** `spring.datasource.password=linux` en texto plano (detectado por SonarQube/Trivy).
- **Diagnóstico:** viola el factor III de *12-Factor App*.
- **Corrección:** `${PORT:8081}` y `${SPRING_DATASOURCE_*}`.
- **Resultado:** despliegue en Railway con variables de entorno; sin secretos en el código.

**4. `JAVA_HOME` apuntando a un JDK 17 eliminado**
- **Evidencia:** `JAVA_HOME is set to an invalid directory`.
- **Corrección:** `JAVA_HOME` al JDK 21 y la imagen `eclipse-temurin:21` en los Dockerfile para tener paridad.
- **Resultado:** `BUILD SUCCESS` en ambos módulos.

### Despliegue y monitoreo

**5. Alerta `MicroservicioCaido` disparada permanentemente (falso positivo)**
- **Evidencia:** en `/targets` de Prometheus, `lookup host.docker.internal … no such host`.
- **Diagnóstico:** el mismo `prometheus.yml` servía para local y para Railway.
- **Corrección:** se separaron `prometheus.yml` (nube) y `prometheus.local.yml` (local) — **PR #1**.
- **Resultado:** 2/2 targets UP y 0 alertas activas.

**6. URL de Prometheus inexistente en la configuración de Grafana**
- **Evidencia:** `main.tf` apuntaba a `prometheus-production-9f07…`, pero el dominio real es `…-4d1c2021`.
- **Corrección:** referencia `https://${{prometheus.RAILWAY_PUBLIC_DOMAIN}}` — **PR #1**.
- **Resultado:** el datasource de Grafana consulta Prometheus y el dashboard muestra datos ([C17]).

**7. Contraseñas en el repositorio**
- **Evidencia:** contraseñas literales en `main.tf`, `docker-compose.monitoring.yml` y `playbook-infra.yml` (default `linux`).
- **Corrección:** variables `sensitive`, `.env` y `*.tfvars` ignorados, plantillas `.example` — **PR #1**. Además se rotaron las contraseñas en Railway.
- **Resultado:** ninguna contraseña en el código.

**8. El pipeline usaba `docker run` / `docker build`, pero Railway no tiene Docker daemon**
- **Diagnóstico:** el contenedor de Jenkins solo traía el cliente `docker`.
- **Corrección:** Trivy como binario y CD delegado a GitHub → Railway — **PR #1**.
- **Resultado:** pipeline ejecutable en Railway.

**9. SonarQube con HTTP 500 al iniciar sesión**
- **Evidencia:** `ERROR: relation "internal_properties" does not exist`.
- **Diagnóstico:** sonar-db se redesplegó **sin volumen** y perdió el esquema; SonarQube solo lo crea al arrancar.
- **Corrección:** volumen persistente en sonar-db y reinicio de SonarQube.
- **Resultado:** `status: UP` y login funcional.

**10. Volumen montado en el servicio equivocado**
- **Evidencia:** `sonarqube-volume` estaba montado en **sonarqube** en `/var/lib/postgresql/data`, mientras sonar-db seguía sin volumen.
- **Corrección:** se eliminó ese volumen y se creó `sonar-db-volume` en sonar-db.
- **Resultado:** datos de SonarQube persistentes.

**11. SonarQube con HTTP 502 tras montar el volumen**
- **Evidencia:** `FATAL: terminating connection due to administrator command`, y después `SonarQube is stopped`.
- **Diagnóstico:** PostgreSQL se reinició mientras SonarQube migraba su esquema.
- **Corrección:** reinicio de SonarQube.
- **Resultado:** `STARTING` → `UP` en ~30 s.

**12. Jenkins se caía en bucle tras montar su volumen**
- **Evidencia:** `touch: cannot touch '/var/jenkins_home/copy_reference_file.log': Permission denied`.
- **Diagnóstico:** los volúmenes de Railway se montan como root y Jenkins corre como el usuario `jenkins`.
- **Corrección:** `RAILWAY_RUN_UID=0` (ahora declarado en Terraform).
- **Resultado:** *Jenkins is fully up and running* y la configuración persiste entre redeploys.

### Pipeline CI en Railway

**13. ZIP de Maven corrupto**
- **Evidencia:** `java.util.zip.ZipException: zip END header not found` (en `Installer.unzip`).
- **Diagnóstico:** dos builds simultáneos (workspace `@2`) descargaron el mismo ZIP a la vez.
- **Corrección:** `disableConcurrentBuilds()`, caché de Maven en el volumen y validación de ZIPs — **PR #2**.
- **Resultado:** la etapa de build pasa.

**14. Disco de Jenkins lleno (I)**
- **Evidencia:** `FileSystemException: /var/jenkins_home/jobs/MicroservicioBackend: No space left on device`; métrica de disco en 4.99/5 GB; *Built-In Node offline*.
- **Diagnóstico:** `workspace` ocupaba 3.86 GB (clones de ~2.2 GB cada uno) y `caches` 0.54 GB.
- **Corrección:** limpieza desde el Script Console (quedaron 4.41 GB libres) y `post { cleanup { deleteDir() } }` — **PR #4**.
- **Resultado:** los jobs se ejecutan.

**15. No se podía construir la imagen de Jenkins: Trivy**
- **Evidencia:** el binario de Trivy v0.58.1 en GitHub Releases respondía **HTTP 404**.
- **Corrección:** copiar el binario desde la imagen oficial `aquasec/trivy:0.76.2` (multi-stage) — **PR #5**.

**16. No se podía construir la imagen de Jenkins: Semgrep (I)**
- **Evidencia:** `execvp pysemgrep: No such file or directory`.
- **Corrección:** el venv de Semgrep agregado al `PATH` — **PR #6**.

**17. No se podía construir la imagen de Jenkins: Semgrep (II)**
- **Evidencia:** `ModuleNotFoundError: No module named 'pkg_resources'` (Python 3.13).
- **Corrección:** Semgrep 1.187.0 y `setuptools<81` — **PR #7**.
- **Resultado:** la imagen trae Semgrep 1.187.0 y Trivy 0.76.2.

**18. Trivy bloqueado por Maven Central**
- **Evidencia:** `remote Maven repository returned 429 Too Many Requests … Retry-After: 1800`.
- **Diagnóstico:** Trivy resolvía los POM padre en línea desde la IP compartida de Railway.
- **Corrección:** `--offline-scan` y análisis del JAR compilado — **PR #8**.

**19. Disco lleno (II) en el pipeline frontend**
- **Evidencia:** `No space left on device` durante Trivy.
- **Diagnóstico:** 440 MB de imágenes y videos en `static/`, replicados en `target/classes`, el JAR y `.jar.original`; además, las carpetas `target/` estaban versionadas (~500 MB).
- **Corrección:** `git rm --cached */target`, borrado de copias tras compilar, exclusión de `static/` en Trivy — **PR #9** — y *shallow clone* en los jobs.
- **Resultado:** **los dos pipelines en verde**.

### Observabilidad e IaC

**20. La alerta de latencia p95 nunca podía dispararse**
- **Evidencia:** `count(http_server_requests_seconds_bucket)` devolvía 0 series.
- **Corrección:** `percentiles-histogram` habilitado; paneles de p95, 5xx y alertas; regla `TasaErrores5xx` — **PR #11**.
- **Resultado:** 207 series de histograma y p95 visible en Grafana.

**21. `terraform plan` con `14 to destroy`**
- **Evidencia:** el plan generado con el código antiguo (bloque Railway desactivado y provider 0.4.6) borraba los 14 recursos.
- **Diagnóstico:** el código y el estado local estaban desfasados respecto a lo desplegado.
- **Corrección:** se borró el plan sin aplicarlo, se apartó el estado antiguo como evidencia y se usó el código nuevo con bloques `import` — **PR #12**.
- **Resultado:** `15 to import, 0 to destroy`.

**22. El plan habría roto la conexión de SonarQube**
- **Evidencia:** el plan cambiaba `SONAR_JDBC_PASSWORD` a `${{sonar-db.POSTGRES_PASSWORD}}`; al compararlos, **los valores eran distintos**.
- **Diagnóstico:** PostgreSQL solo aplica `POSTGRES_PASSWORD` al inicializar el volumen.
- **Corrección:** esa contraseña se gestiona solo en Railway — **PR #13**.
- **Resultado:** `apply` sin afectar a SonarQube (sigue `UP`).

**23. Token de Railway expuesto**
- **Evidencia:** el token quedó en el historial de una sesión de trabajo.
- **Corrección:** el token se revocó de inmediato y se creó uno nuevo, que se usa solo como variable de entorno de la sesión.
- **Lección:** los secretos nunca se pegan en chats, archivos ni capturas.

---

## 11. Conclusiones, limitaciones y referencias

### Conclusiones
- El circuito DevOps funciona de extremo a extremo y está **verificado de forma automática**: Ansible da `ok=17 failed=0`, y Terraform confirma que el código coincide con la nube (*No changes*).
- La IaC no es decorativa: `terraform plan` **evitó dos fallas reales** (incidencias 21 y 22) antes de tocar la infraestructura.
- La calidad está protegida por compuertas automáticas: el build falla si la cobertura baja del 100 % o si no pasa el Quality Gate. Semgrep y Trivy complementan el análisis de seguridad.
- El monitoreo detectó una falla real en menos de 1 minuto y se recuperó solo tras el redeploy.
- La aplicación cumple sus SLO con amplio margen (p95 ≈ 98 ms frente a 800 ms) y 0 % de errores bajo 20 usuarios concurrentes.
- La mayoría de las incidencias fueron de **plataforma**: límites de disco, ausencia de Docker daemon, rate limiting y volúmenes. Resolverlas fue la parte central del aprendizaje DevOps.

### Limitaciones
- **Jenkins:** corre como root dentro de su contenedor (`RAILWAY_RUN_UID=0`) para poder escribir en el volumen. Tiene un solo nodo y 5 GB de disco.
- **SonarQube backend:** la calificación de seguridad D corresponde a issues del código heredado que siguen pendientes de clasificar o corregir.
- **Observabilidad:** sin trazas distribuidas (OpenTelemetry) ni notificaciones (Alertmanager). Los logs se consultan en Railway, no en Grafana (Loki).
- **Rendimiento:** prueba de carga moderada, desde un solo origen y solo de lectura; no se buscó el punto de quiebre.
- **Assets del frontend:** el repositorio y la imagen pesan mucho por ~440 MB de imágenes y videos estáticos.

### Referencias verificables
- Repositorio y PRs #1–#13: https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto/pulls?q=is%3Apr+is%3Amerged
- Servicios desplegados: URLs de la sección 6.
- Provider de Terraform para Railway: https://registry.terraform.io/providers/terraform-community-providers/railway/latest/docs
- Railway Docs (volúmenes, variables de referencia, *watch paths*): https://docs.railway.com
- Spring Boot Actuator / Micrometer: https://docs.spring.io/spring-boot/reference/actuator/
- Prometheus (*alerting rules*): https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/
- Grafana provisioning: https://grafana.com/docs/grafana/latest/administration/provisioning/
- k6 thresholds: https://grafana.com/docs/k6/latest/using-k6/thresholds/
- Trivy: https://trivy.dev · Semgrep: https://semgrep.dev/docs · SonarQube: https://docs.sonarsource.com/sonarqube-community-build/
- Documentos del proyecto: [`docs/MANUAL_CONEXION_COMPONENTES_RAILWAY.md`](docs/MANUAL_CONEXION_COMPONENTES_RAILWAY.md) y [`docs/ANALISIS_RENDIMIENTO_K6.md`](docs/ANALISIS_RENDIMIENTO_K6.md)

---

## 12. Anexos: reproducción y capturas

### 12.1 Instrucciones de reproducción (configuración segura)

```powershell
# 1. Código
git clone https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto.git
cd admin-proyecto

# 2. Pruebas y cobertura locales (Java 21)
cd Ejercicio5MyAPIGestor; .\mvnw.cmd clean verify -Pcobertura-100; cd ..
cd Ejercicio5Cliente;     .\mvnw.cmd clean verify -Pcobertura-100; cd ..

# 3. Infraestructura (token SOLO como variable de entorno de la sesión)
cd iac\terraform
$env:TF_VAR_railway_token = "<token de https://railway.com/account/tokens>"
terraform init
terraform plan -out=tfplan      # revisar: 0 to destroy
terraform apply tfplan
terraform plan                  # debe responder: No changes
```

```bash
# 4. Verificación del circuito (WSL / Linux)
cd iac/ansible
ansible-playbook -i inventory.ini playbook-verify-cloud.yml   # ok=17 failed=0
```

```powershell
# 5. Rendimiento
k6 run -e FRONTEND_URL=https://web-gestor-frontend-production.up.railway.app -e BACKEND_URL=https://api-gestor-backend-production.up.railway.app --summary-export performance/k6-summary.json performance/k6-load-test.js
```

**Secretos:**
- Nunca se versionan: `.env`, `*.tfvars` y `*.tfstate` están en `.gitignore`.
- Las contraseñas de las aplicaciones viven solo en Railway, y entre servicios se usan referencias `${{Servicio.VAR}}`.
- El token de SonarQube está en las credenciales de Jenkins.

### 12.2 Índice de capturas

| ID | Captura | Sección |
|---|---|---|
| C1 | `terraform state list` del estado previo (14 recursos, provider 0.4) | 5.1 |
| C2 | `terraform init -upgrade` + `terraform validate` | 5.1 |
| C3 | `terraform plan` (15 to import, 7 to change, 0 to destroy) | 5.1 |
| C4 | `terraform apply` (15 imported, 7 changed, 0 destroyed) | 5.1 |
| C5 | `terraform plan` → *No changes* | 5.1 |
| C6 | Ansible: tarea 17 (resumen) + PLAY RECAP `ok=17 failed=0` | 5.2 |
| C7 | `/actuator/health` del backend con `db: UP` | 6 |
| C8 | Frontend: login, inicio con proyectos, proyecto con tareas | 6 |
| C9 | Railway → MySQL → *Data* con el registro creado | 6 |
| C10 | Jenkins *Stage View* en verde — MicroservicioBackend | 7 |
| C11 | Jenkins *Stage View* en verde — MicroservicioFrontend | 7 |
| C12 | *Test Result* (65 y 49 pruebas) | 7 |
| C13 | SonarQube *Overview* backend y frontend (Quality Gate Passed, 100 %) | 7 |
| C14 | Salida de Semgrep (`reportes/semgrep-*.txt`) | 7 |
| C15 | Salida de Trivy (`reportes/trivy-*.txt`) | 7 |
| C16 | Prometheus *Targets* (2/2 UP) | 8 |
| C17 | Dashboard de Grafana completo | 8 |
| C18 | Railway *Deploy Logs* del backend (arranque de Spring Boot) | 8 |
| C19–C24 | Ciclo de la alerta: Inactive → Pending → Firing → Grafana DOWN → recuperación | 8 |
| C25 | Terminal de k6 (umbrales ✓) | 9 |
| C26 | `performance/k6-report.html` | 9 |
| C27 | Grafana durante k6 (pico de RPS, p95) | 9 |
| C28 | Railway → *Metrics* del backend durante la prueba | 9 |
| C29 | Railway: vista del proyecto con los 8 servicios Online y los volúmenes | 6 |
| C30 | Historial de PRs #1–#13 en GitHub | 10 |
