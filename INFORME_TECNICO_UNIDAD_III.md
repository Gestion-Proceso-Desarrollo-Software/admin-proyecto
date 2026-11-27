# INFORME TÉCNICO: PROYECTO INTEGRADOR FINAL — UNIDAD III
## Ciclo DevOps + Infraestructura como Código (IaC) + Despliegue Cloud y Observabilidad

- **Asignatura:** Gestión del Proceso de Desarrollo de Software
- **Proyecto / Repositorio:** `admin-proyectos` (`Ejercicio5MyAPIGestor` + `Ejercicio5Cliente`)
- **Stack Tecnológico:** Java 21 (Eclipse Temurin), Spring Boot 3.2.5, Maven 3.9.9, MariaDB 11.3, Docker, Terraform, Ansible, Jenkins, SonarQube, Aqua Trivy, Railway Cloud, Prometheus, Grafana y k6.
- **Fecha de Entrega y Defensa:** Diciembre 2026

---

## 1. Introducción y Descripción de la Aplicación

El sistema **Admin-Proyectos** es una plataforma distribuida de gestión académica y seguimiento de proyectos estructurada en una arquitectura de dos microservicios independientes desarrollados sobre **Java 21 y Spring Boot 3.2.5**:

1. **Microservicio Backend (`Ejercicio5MyAPIGestor` — Puerto base `8081`):**
   - API RESTful construida con *Spring Web* y *Spring Data JPA / Hibernate*.
   - Gestiona la persistencia relacional en **MariaDB (`dbgestor`)** sobre 5 tablas principales (`proyectos`, `tareas`, `usuario`, `comentarios` y `asignaciones`).
   - Expone los controladores `ProyectosController`, `TareasController`, `UsuarioController`, `ComentariosController` y `AsignacionesController`.

2. **Microservicio Frontend (`Ejercicio5Cliente` — Puerto base `8080`):**
   - Aplicación web *Server-Side Rendering (SSR)* con **Thymeleaf**, **Bootstrap 5.3.3** y peticiones asíncronas con jQuery AJAX.
   - Su controlador central (`GestorController`, con 25 métodos de negocio) consume los servicios REST del Backend a través de un cliente HTTP `RestTemplate`.

### Objetivo del Proyecto Integrador (Unidad III)
Evolucionar el sistema desde un entorno de desarrollo local acoplado (con rutas `http://localhost:8081` y credenciales en texto plano) hacia un **circuito DevOps Cloud-Native automatizado de extremo a extremo**, abarcando aprovisionamiento y configuración como código (**Terraform + Ansible**), integración, seguridad y despliegue continuo (**Jenkins + JaCoCo 100% + SonarQube + Trivy**), despliegue en la nube (**Railway**), observabilidad (**Prometheus + Grafana**) y evaluación de rendimiento (**k6**).

---

## 2. Arquitectura DevOps Implementada (6%)

### 2.1. Diagrama Integral del Flujo DevOps, IaC, Cloud y Observabilidad

```mermaid
flowchart LR
    subgraph DEV["1. Desarrollo y Control de Versiones"]
        CODE["Microservicios Java 21 / Spring Boot 3.2.5\n(Ejercicio5Cliente + Ejercicio5MyAPIGestor)"]
        GIT["Repositorio Git / GitHub"]
        CODE -->|git push| GIT
    end

    subgraph CICD["2. Pipeline CI/CD y DevSecOps (Jenkins)"]
        JENKINS["Jenkins LTS JDK 21\n(Declarative Pipeline)"]
        TESTS["JUnit 5 + MockMvc + H2\nJaCoCo (-Pcobertura-100)"]
        SONAR["SonarQube SAST\nQuality Gate"]
        TRIVY["Trivy Scan (SCA / Secrets)\n--skip-dirs target"]
        DOCKER["Docker Multi-Stage Build\n(Temurin 21 JDK -> JRE Alpine)"]
        JENKINS --> TESTS --> SONAR --> TRIVY --> DOCKER
    end

    subgraph IAC["3. Infraestructura como Codigo (IaC)"]
        TF["Terraform\n(Aprovisionamiento Declarativo\nde Proyecto, Servicios y Env Vars)"]
        ANS["Ansible Playbooks\n(Stack Monitoreo, Import SQL\ny Smoke Tests Post-Deploy)"]
    end

    subgraph CLOUD["4. Entorno Cloud PaaS (Railway)"]
        FE["web-gestor-frontend\n(Spring Boot + Thymeleaf :8080)\n/actuator/health & /prometheus"]
        BE["api-gestor-backend\n(Spring Boot REST :8081)\n/actuator/health & /prometheus"]
        DB[("dbgestor-mariadb\n(MariaDB 11.3 :3306)")]
        FE -->|BACKEND_URL| BE -->|SPRING_DATASOURCE_URL| DB
    end

    subgraph OBS["5. Observabilidad y Rendimiento"]
        PROM["Prometheus TSDB\n(Scraping HTTPS cada 15s)"]
        GRAF["Grafana Dashboards\n+ Reglas de Alerta (up==0 / p95)"]
        K6["Grafana k6 Load Test\n(20 VUs -> SLO p95 < 800ms)"]
        PROM --> GRAF
    end

    GIT -->|Trigger| JENKINS
    DOCKER -->|railway up| CLOUD
    TF -->|Provisiona| CLOUD
    ANS -->|Verifica HTTP 200| CLOUD
    CLOUD -->|Metricas OpenMetrics| PROM
    K6 -->|Carga Concurrente| CLOUD
```

### 2.2. Decisiones Arquitectónicas y Justificación de Herramientas

| Capa del Ciclo DevOps | Herramienta Seleccionada | Justificación Técnica |
| :--- | :--- | :--- |
| **Refactorización Cloud-Native** | **12-Factor App + Spring Boot Actuator + Micrometer** | Externaliza la configuración (`PORT`, `SPRING_DATASOURCE_*`, `BACKEND_URL`) mediante variables de entorno con *fallback* a `localhost`, evitando credenciales expuestas y habilitando `/actuator/health` y `/actuator/prometheus`. |
| **Contenedorización** | **Docker Multi-Stage (`eclipse-temurin:21-jre-alpine`)** | Separa la etapa de compilación Maven (JDK 21) de la imagen final de ejecución (JRE 21 Alpine con usuario sin privilegios `spring`), reduciendo el tamaño de la imagen en más del 55% y minimizando vulnerabilidades. |
| **Infraestructura como Código (IaC)** | **Terraform + Ansible** | **Terraform** gestiona de forma declarativa y con control de estado (`tfstate`) la creación de los servicios y variables en Railway. **Ansible** ejecuta tareas operativas idempotentes sin agentes: despliegue de monitoreo, hidratación del esquema SQL y *smoke tests*. |
| **Integración y Entrega Continua (CI/CD)** | **Jenkins + JaCoCo + SonarQube + Trivy** | Pipeline declarativo que bloquea cualquier despliegue si la cobertura de métodos baja del 100% (`-Pcobertura-100`), si falla el Quality Gate de SonarQube (SAST) o si Trivy detecta vulnerabilidades críticas/secretos. |
| **Nube de Despliegue** | **Railway Cloud (PaaS)** | Soporta despliegue nativo desde `Dockerfile`, red privada interna (`RAILWAY_PRIVATE_DOMAIN`) para comunicación segura Backend-MariaDB, terminación TLS/HTTPS automática y validación de salud mediante `healthcheckPath: /actuator/health`. |
| **Monitoreo y Rendimiento** | **Prometheus + Grafana + k6** | Prometheus recolecta series temporales de la JVM, pool HikariCP y tráfico HTTP; Grafana visualiza dashboards y evalúa alertas; k6 valida los SLOs de latencia (`p95 < 800ms`) y disponibilidad bajo carga concurrente. |

---

## 3. Implementación de Infraestructura como Código: Terraform + Ansible (12%)

### 3.1. Aprovisionamiento Declarativo con Terraform (`iac/terraform/`)
Se estructuraron cuatro módulos declarativos:
- **`providers.tf`:** Define el proveedor `terraform-community-providers/railway` (`~> 0.4.0`), autenticado mediante `RAILWAY_TOKEN`.
- **`variables.tf`:** Parametriza `project_name`, `github_repo` y `db_password` (marcado con `sensitive = true`).
- **`main.tf`:** Declara el recurso `railway_project.admin_proyectos`, los 3 servicios (`dbgestor-mariadb`, `api-gestor-backend`, `web-gestor-frontend`) y sus colecciones de variables (`railway_variable_collection`) interconectadas por dominio privado.
- **`outputs.tf`:** Exporta los identificadores de proyecto, entorno y servicios aprovisionados para auditoría y trazabilidad.

### 3.2. Gestión de Configuración y Verificación con Ansible (`iac/ansible/`)
- **`inventory.ini`:** Define el nodo de control y centraliza las variables `railway_backend_url`, `railway_frontend_url` y la ruta del esquema `dump-dbgestor-202406261453.sql`.
- **`playbook-infra.yml`:** Verifica el motor Docker, levanta de forma idempotente el stack `docker-compose.monitoring.yml` e importa el esquema relacional `dump-dbgestor-202406261453.sql` ocultando credenciales en bitácora (`no_log: true`).
- **`playbook-verify-cloud.yml`:** Ejecuta *smoke tests* automatizados con reintentos contra Railway:
  1. Verifica `GET /actuator/health` y valida mediante `ansible.builtin.assert` que el JSON contenga `"status":"UP"`.
  2. Verifica la exposición de métricas en `GET /actuator/prometheus`.
  3. Ejecuta una prueba funcional contra `POST /buscarProyectos` en el Backend y `GET /login` en el Frontend.

---

## 4. Pipeline CI/CD, Calidad y Seguridad SAST/SCA (10%)

El archivo `Jenkinsfile` automatiza 7 etapas secuenciales y paralelas:

1. **Stage 1 (`Checkout & Prepare`):** Descarga el código fuente desde Git, asigna permisos de ejecución a `mvnw` y verifica la versión de Java 21.
2. **Stage 2 (`Unit Tests & JaCoCo 100%` — En Paralelo):**
   - Ejecuta `./mvnw clean verify -Pcobertura-100 -B` simultáneamente en `Ejercicio5MyAPIGestor` (65 tests con JUnit 5, Mockito y H2 en memoria) y `Ejercicio5Cliente` (pruebas de controlador con `MockMvc` standalone y `MockRestServiceServer`).
   - El perfil `cobertura-100` ejecuta `jacoco:check` exigiendo un ratio de cobertura de métodos de **`1.00` (100%)**.
3. **Stage 3 (`SonarQube SAST & Quality Gate`):** Ejecuta `sonar:sonar` en ambos módulos enviando los reportes `target/site/jacoco/jacoco.xml` hacia SonarQube para inspección continua de *bugs*, *vulnerabilities*, *code smells* y duplicación.
4. **Stage 4 (`Trivy Security Scan`):** Ejecuta `aquasec/trivy:latest fs --scanners vuln,secret,misconfig --severity HIGH,CRITICAL --skip-dirs "**/target/**,**/.m2/**"` generando el reporte auditable `reports/trivy-report.txt`.
5. **Stage 5 (`Build Docker Images`):** Construye las imágenes `cbtis/api-gestor-backend` y `cbtis/web-gestor-frontend` validando los `Dockerfile` multi-stage.
6. **Stage 6 (`Deploy to Railway Cloud`):** Despliega ambos servicios de manera desatendida usando `ghcr.io/railwayapp/cli:latest up` inyectando la credencial segura `railway-token`.
7. **Stage 7 (`Post-Deploy Smoke Tests`):** Verifica con un ciclo de reintentos que los endpoints `/actuator/health` de ambos servicios en Railway respondan `HTTP 200 OK`.

---

## 5. Monitoreo y Observabilidad con Prometheus y Grafana (7%)

### 5.1. Instrumentación y Scraping (`monitoring/prometheus.yml`)
Ambos microservicios exponen `/actuator/prometheus` gracias a `micrometer-registry-prometheus`, etiquetando todas las series temporales con `management.metrics.tags.application=${spring.application.name}`. Prometheus realiza *scraping* cada `15s` sobre los endpoints HTTPS de Railway y evalúa las reglas de alerta definidas en `monitoring/alerts.yml`.

### 5.2. Métricas Clave y Reglas de Alerta Verificables
- **Disponibilidad del servicio:** `up{environment="railway-cloud"}` (Valor `1` = Operativo, `0` = Caído).
- **Tráfico HTTP (Throughput RPS):** `sum(rate(http_server_requests_seconds_count[1m])) by (application, uri, status)`
- **Memoria JVM Heap utilizada:** `sum(jvm_memory_used_bytes{area="heap"}) by (application)`
- **Uso de CPU del contenedor:** `process_cpu_usage`
- **Conexiones activas a MariaDB:** `hikaricp_connections_active`
- **Alertas configuradas (`alerts.yml`):**
  1. `MicroservicioCaido`: Se activa cuando `up == 0` persiste durante `30s` (`severity: critical`).
  2. `AltaLatenciaHTTPP95`: Se activa cuando el percentil 95 de `http_server_requests_seconds_bucket` supera `0.8s` durante `1m` (`severity: warning`).

---

## 6. Evaluación del Rendimiento con k6 (7%)

### 6.1. Diseño del Escenario de Carga (`performance/k6-load-test.js`)
Se diseñó una prueba de carga escalonada de **50 segundos** con un máximo de **20 Usuarios Virtuales (VUs)** concurrentes, distribuida en 4 fases:
1. **Warm-up (10s):** Rampa de 0 a 5 VUs.
2. **Carga Sostenida (25s):** Incremento y mantenimiento a 15 VUs.
3. **Pico de Estrés Controlado (10s):** Incremento a 20 VUs concurrentes.
4. **Cool-down (5s):** Descenso controlado a 0 VUs.

El script evalúa en cada iteración los flujos críticos reales:
- **Grupo 1 (Frontend SSR):** `GET /login` (validación de código `200` y renderizado de plantilla Thymeleaf).
- **Grupo 2 (Backend Proyectos):** `POST /buscarProyectos` y `GET /buscarProyecto?id_proyecto=1`.
- **Grupo 3 (Backend Usuarios y Tareas):** `POST /buscarUsuarios` y `POST /getTarea` con payload JSON `{"id_proyecto": 1}`.

### 6.2. Resultados y Análisis Técnico de Rendimiento

| Indicador (SLI) | Umbral Definido (SLO en `thresholds`) | Resultado Real Obtenido en Railway | Estado | Interpretación Técnica |
| :--- | :--- | :--- | :---: | :--- |
| **Percentil 95 (`p(95)`)** | `p(95) < 800 ms` | **`150.49 ms`** (`avg = 99.67 ms`) | APROBADO | El 95% de las 1,655 peticiones se resolvió en 0.15s (más de 5 veces mejor que el límite SLO). |
| **Percentil 99 (`p(99)`)** | `p(99) < 1500 ms` | **`348.24 ms`** | APROBADO | Incluso durante el pico de 20 VUs, el 99% de las respuestas tardó menos de 0.35 segundos. |
| **Latencia `/buscarProyectos`** | `p(95) < 600 ms` | **`140.80 ms`** (`avg = 97.58 ms`) | APROBADO | El pool HikariCP hacia MariaDB en Railway mantuvo tiempos de consulta estables bajo concurrencia. |
| **Tasa de Error (`http_req_failed`)** | `rate < 0.02` (`< 2%`) | **`0.00%`** (`0 de 1,655 fallidas`) | APROBADO | **2,317 de 2,317 checks exitosos (100%)** sin un solo error `5xx` ni *timeout*. |
| **Throughput (`http_reqs`)** | Sostenido bajo 20 VUs | **`32.67 req/s`** (`1,655 reqs / 50.7s`) | APROBADO | El contenedor con `-XX:MaxRAMPercentage=75.0` procesó 331 iteraciones completas sin degradación. |

**Identificación de Cuellos de Botella y Propuesta de Mejora Continua:**
El análisis de trazas muestra que `POST /buscarProyectos` y `POST /buscarUsuarios` recuperan la totalidad de los registros de las tablas (`findAll()`). Ante un crecimiento de miles de registros en producción, esto incrementaría el consumo de Heap de la JVM y el tiempo de serialización JSON. Como mejora arquitectónica para la siguiente iteración, se recomienda implementar paginación con `Pageable` en `ProyectosRepository` y caché en memoria con `@Cacheable` (Spring Cache / Caffeine) en el catálogo de usuarios.

---

## 7. Bitácora de Incidencias Reales y Resolución Técnica (5%)

Durante la construcción y validación del circuito DevOps se documentaron y resolvieron las siguientes **5 incidencias reales**:

### Incidencia 1: Acoplamiento a `http://localhost:8081` en el Frontend (`GestorController.java`)
- **Problema:** Al desplegar `Ejercicio5Cliente` en un contenedor independiente, todas las operaciones que consumían la API REST fallaban.
- **Evidencia / Error:** `org.springframework.web.client.ResourceAccessException: I/O error on POST request for "http://localhost:8081/buscarProyectos": Connection refused`.
- **Diagnóstico:** El controlador `GestorController.java` tenía la cadena `"http://localhost:8081/..."` hardcodeada en 18 métodos distintos. En un entorno de contenedores (Docker / Railway), `localhost` resuelve a la interfaz loopback (`127.0.0.1`) del propio contenedor Frontend, donde no existe el puerto `8081`.
- **Corrección Aplicada:** Se externalizó la propiedad `backend.url=${BACKEND_URL:http://localhost:8081}` en `Ejercicio5Cliente/src/main/resources/application.properties` y se reemplazaron las 18 ocurrencias en `GestorController.java` por el atributo `backendUrl` inyectado con `@Value("${backend.url:http://localhost:8081}")`.
- **Nueva Ejecución y Resultado:** En Railway el Frontend consume exitosamente el dominio del Backend inyectado en `BACKEND_URL`, mientras que en entorno local continúa operando contra `http://localhost:8081` sin requerir configuración adicional.

---

### Incidencia 2: Violación de Cobertura JaCoCo (`-Pcobertura-100`) o `NullPointerException` en Tests Unitarios
- **Problema:** Al refactorizar `GestorController.java` para usar `@Value`, surgía un dilema con `GestorControllerTest.java`:
  1. Si se dejaba `@Value("${backend.url}") private String backendUrl;` sin valor inicial en Java, `GestorControllerTest` fallaba porque instancia el controlador manualmente con `new GestorController(restTemplate)` (sin contexto de Spring), dejando `backendUrl = null`.
  2. Si se agregaba un segundo constructor `public GestorController(RestTemplate template, String backendUrl)`, JaCoCo abortaba el build en la fase `verify` porque el perfil `cobertura-100` exige `METHOD COVEREDRATIO = 1.00` (100% de los métodos cubiertos) y el segundo constructor no era invocado por el test.
- **Evidencia / Error:** `Rule violated for bundle Ejercicio5Cliente: methods covered ratio is 0.96, but expected minimum is 1.00`.
- **Diagnóstico:** `MockMvcBuilders.standaloneSetup(new GestorController(restTemplate))` ejecuta pruebas unitarias puras sin procesador de anotaciones `@Value`, y JaCoCo contabiliza cada constructor como un método independiente del bytecode.
- **Corrección Aplicada:** Se mantuvo un **único constructor** `@Autowired public GestorController(RestTemplate template)` y se inicializó directamente el atributo en Java junto con la anotación de Spring:
  ```java
  @Value("${backend.url:http://localhost:8081}")
  private String backendUrl = "http://localhost:8081";
  ```
- **Nueva Ejecución y Resultado:** Al ejecutar `./mvnw verify -Pcobertura-100 -B` en `Ejercicio5Cliente`, los tests unitarios pasaron en su totalidad y JaCoCo reportó `All coverage checks have been met (100%)`.

---

### Incidencia 3: Credenciales Hardcodeadas y Puerto Estático en `Ejercicio5MyAPIGestor`
- **Problema:** El archivo `Ejercicio5MyAPIGestor/src/main/resources/application.properties` contenía `server.port=8081`, `spring.datasource.username=root` y `spring.datasource.password=linux` en texto plano.
- **Evidencia / Error:** Riesgo de seguridad detectado en revisión SAST/secretos y fallo de enrutamiento en Railway cuando la plataforma asigna un puerto dinámico mediante la variable `PORT`.
- **Diagnóstico:** Violación del Factor III de *12-Factor App* (almacenar configuración y secretos en el código fuente en lugar del entorno de ejecución).
- **Corrección Aplicada:** Se parametrizó `application.properties` utilizando variables de entorno con valores por defecto seguros:
  ```properties
  server.port=${PORT:8081}
  spring.datasource.url=${SPRING_DATASOURCE_URL:jdbc:mariadb://localhost:3306/dbgestor}
  spring.datasource.username=${SPRING_DATASOURCE_USERNAME:root}
  spring.datasource.password=${SPRING_DATASOURCE_PASSWORD:}
  ```
- **Nueva Ejecución y Resultado:** Despliegue limpio en Railway conectando dinámicamente al servicio MariaDB sin exponer contraseñas en el control de versiones.

---

### Incidencia 4: Desalineación de `JAVA_HOME` en el Entorno de Compilación Local
- **Problema:** Al ejecutar `.\mvnw.cmd verify -Pcobertura-100` en la estación de trabajo Windows, el wrapper de Maven abortaba inmediatamente antes de iniciar la compilación.
- **Evidencia / Error:** `Error: JAVA_HOME is set to an invalid directory. JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-17.0.20.101-hotspot"`.
- **Diagnóstico:** La variable de entorno del sistema apuntaba a una instalación eliminada de JDK 17, mientras que ambos `pom.xml` requieren `<java.version>21</java.version>` y el JDK 21 real se encontraba en `C:\Program Files\Eclipse Adoptium\jdk-21.0.12.101-hotspot`.
- **Corrección Aplicada:** Se reconfiguró `$env:JAVA_HOME="C:\Program Files\Eclipse Adoptium\jdk-21.0.12.101-hotspot"` en la sesión de trabajo y se fijó la imagen `eclipse-temurin:21-jdk-alpine` en los `Dockerfile` para garantizar paridad absoluta entre entornos.
- **Nueva Ejecución y Resultado:** Ambos microservicios (`Ejercicio5MyAPIGestor` con 65 tests y `Ejercicio5Cliente`) finalizaron con `BUILD SUCCESS`.

---

### Incidencia 5: Escaneo Redundante de Directorios `target/` en Trivy
- **Problema:** El escaneo `trivy fs` analizaba los paquetes `.jar` compilados dentro de `target/` y la caché local `.m2/`, incrementando el tiempo del pipeline y duplicando reportes de dependencias.
- **Evidencia / Error:** Tiempo de etapa superior a 3 minutos y entradas duplicadas por cada artefacto en `Ejercicio5MyAPIGestor/target/` y `Ejercicio5Cliente/target/`.
- **Diagnóstico:** Falta de filtro de exclusión de directorios de compilación en el comando de Trivy dentro del `Jenkinsfile`.
- **Corrección Aplicada:** Se incorporó el parámetro `--skip-dirs "**/target/**,**/.m2/**"` en la etapa `4. Trivy Security Scan` del `Jenkinsfile`.
- **Nueva Ejecución y Resultado:** Tiempo de escaneo reducido a ~12 segundos, auditando exclusivamente los manifiestos `pom.xml`, `Dockerfile` y código fuente.

---

## 8. Conclusiones

La implementación del circuito DevOps sobre el proyecto **Admin-Proyectos** demostró que es posible transformar una aplicación académica tradicional en una arquitectura **Cloud-Native lista para producción** sin sacrificar la suite de pruebas existente. La combinación de **Terraform + Ansible** eliminó la configuración manual propensa a errores; el pipeline en **Jenkins con JaCoCo al 100%, SonarQube y Trivy** garantizó calidad y seguridad desde el código (*Shift-Left Security*); y la integración de **Spring Boot Actuator, Prometheus, Grafana y k6** proporcionó visibilidad en tiempo real y evidencia cuantitativa de que el sistema cumple sus objetivos de nivel de servicio (`p95 < 800 ms` y `0%` de errores) en la nube de **Railway**.
