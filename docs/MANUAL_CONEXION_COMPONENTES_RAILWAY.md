# Manual de conexión por componente y guion de demostración
### Proyecto integrador DevOps + IaC + Cloud — `admin-proyectos` en Railway (`ingenious-solace`)

> Diagnóstico hecho el **1 de diciembre de 2026** revisando el repositorio y el proyecto de Railway en vivo.
> Revisión presencial: **viernes 4 de diciembre**. Entrega digital: **lunes 7 de diciembre**.
> Este manual **no contiene contraseñas ni tokens**. Así deben quedarse también tus evidencias.

---

## 0. Resumen en 30 segundos

Tu proyecto ya está **casi completo**. Los 8 servicios de Railway están *Online* y la aplicación funciona de punta a punta
(Frontend → Backend → MySQL). Lo que falta es **arreglar 6 detalles** (sección 2) y **saber qué enseñar** en cada
componente (secciones 3 y 5).

| # | Servicio en Railway | URL pública | Estado verificado |
|---|---|---|---|
| 1 | `MySQL` (BD de la app) | sin URL pública (solo red privada) | ✅ Online, con volumen de 5 GB |
| 2 | `api-gestor-backend` | https://api-gestor-backend-production.up.railway.app | ✅ `/actuator/health` = UP, `db` = UP (MySQL) |
| 3 | `web-gestor-frontend` | https://web-gestor-frontend-production.up.railway.app | ✅ `/login` carga; `/consultarProyectos` trae datos del backend |
| 4 | `sonar-db` (PostgreSQL de Sonar) | sin URL pública | ✅ Online — ⚠️ **sin volumen** |
| 5 | `sonarqube` | https://sonarqube-production-0d300f7b.up.railway.app | ✅ `status: UP` (v26.5 Community) |
| 6 | `jenkins` | https://jenkins-production-e6a0bb43.up.railway.app | ✅ Online — ⚠️ **sin volumen** y **sin Docker daemon** |
| 7 | `prometheus` | https://prometheus-production-4d1c2021.up.railway.app | ✅ Scrapea backend y frontend (UP) — ⚠️ alerta falsa disparada |
| 8 | `grafana` | https://grafana-production-01a76bf0.up.railway.app | ✅ Online, datasource y dashboard aprovisionados — ⚠️ revisar URL de Prometheus |

---

## 1. Arquitectura: quién habla con quién

```mermaid
flowchart LR
    DEV["Desarrollador\n(git push)"] --> GH["GitHub\nGestion-Proceso-Desarrollo-Software/admin-proyecto\nrama main"]

    subgraph RAILWAY["Railway · proyecto ingenious-solace · entorno production"]
        direction LR
        JEN["Jenkins\n(CI: build, tests, JaCoCo,\nSonar, Trivy, smoke tests)"]
        SQ["SonarQube\n(SAST + Quality Gate)"]
        SQDB[("sonar-db\nPostgreSQL 15")]
        FE["web-gestor-frontend\nSpring Boot + Thymeleaf\n:8080"]
        BE["api-gestor-backend\nSpring Boot REST + JPA\n:8081"]
        DB[("MySQL 8\ndbgestor")]
        PROM["Prometheus\n(scrape cada 15s + alertas)"]
        GRAF["Grafana\n(dashboard)"]
    end

    USER["Usuario /\nk6 (carga)"] -->|HTTPS| FE
    USER -->|HTTPS API| BE
    FE -->|"RestTemplate → BACKEND_URL"| BE
    BE -->|"JDBC (SPRING_DATASOURCE_*)"| DB

    GH -->|"webhook / auto-deploy\n(Railway construye el Dockerfile)"| FE
    GH -->|auto-deploy| BE
    GH -->|"checkout"| JEN
    JEN -->|"mvn sonar:sonar + token"| SQ
    SQ -->|JDBC| SQDB
    JEN -->|"curl /actuator/health"| FE
    JEN -->|"curl /actuator/health"| BE

    PROM -->|"GET /actuator/prometheus"| BE
    PROM -->|"GET /actuator/prometheus"| FE
    GRAF -->|"PromQL (PROMETHEUS_URL)"| PROM

    TF["Terraform + Ansible\n(desde tu PC)"] -.->|"crea servicios + variables\n(API Railway)"| RAILWAY
    TF -.->|"smoke tests"| BE
```

**Flujo completo (lo que debes poder explicar con tus palabras):**

1. Haces `git push` a `main` en GitHub.
2. **Railway** detecta el commit y reconstruye backend y frontend con su `Dockerfile` multi-stage (JDK 21 → JRE 21 Alpine, usuario sin privilegios). Solo pone la nueva versión si `/actuator/health` responde 200 (*healthcheck* en `railway.json`).
3. **Jenkins** ejecuta el pipeline (`Jenkinsfile` de la raíz): compila, corre pruebas JUnit, mide cobertura con JaCoCo, manda el análisis a **SonarQube** (que guarda resultados en **sonar-db**), escanea con **Trivy** y al final hace *smoke tests* contra las URLs de Railway.
4. El usuario entra al **frontend**; el frontend no toca la BD, le pide todo al **backend** por HTTP (`BACKEND_URL`); el backend usa JPA contra **MySQL**.
5. **Prometheus** lee cada 15 s `/actuator/prometheus` de backend y frontend y evalúa reglas de alerta (`alerts.yml`).
6. **Grafana** consulta a Prometheus y dibuja el tablero (disponibilidad, CPU, memoria, RPS, latencia, pool de conexiones).
7. **k6** genera carga controlada; mientras corre, en Grafana se ve el impacto. Los resultados (p95, throughput, errores) regresan como retroalimentación para el siguiente ciclo.
8. **Terraform** declara los servicios y variables de Railway; **Ansible** configura el stack local y verifica el despliegue cloud.

---

## 2. Problemas detectados y cómo corregirlos (en este orden)

> **Estado (1 dic 2026):** la parte de **código** de P1, P2, P3 y P5 ya está aplicada en el repositorio.
> Lo que queda pendiente se hace **a mano en Railway**:
>
> | Pendiente | Dónde |
> |---|---|
> | `git push` a `main` para que Prometheus y Jenkins tomen los cambios | tu terminal |
> | Cambiar `PROMETHEUS_URL` de Grafana a `https://${{prometheus.RAILWAY_PUBLIC_DOMAIN}}` y probar con “Save & test” | Railway → grafana → Variables |
> | Cambiar las contraseñas de Grafana y sonar-db (quedaron en el historial de Git); en sonarqube usar `${{sonar-db.POSTGRES_PASSWORD}}` y `${{sonar-db.POSTGRES_USER}}` | Railway → Variables |
> | Montar volúmenes (P4) | Railway → *Attach volume* |
> | Crear `iac/terraform/terraform.tfvars` (a partir de `terraform.tfvars.example`) y `.env` (a partir de `.env.example`) | tu PC (no se suben a Git) |
> | Importar o aplicar Terraform (P6) | tu PC |

### 🔴 P1 — Prometheus tiene una alerta `MicroservicioCaido` disparada permanentemente (falso positivo)
- **Evidencia:** en `https://prometheus-production-4d1c2021.up.railway.app/targets` el job `local-microservices` está **DOWN**: `lookup host.docker.internal ... no such host`.
- **Diagnóstico:** `monitoring/prometheus.yml` se usa tanto en local (docker-compose) como en Railway. En Railway no existe `host.docker.internal`, así que esos 2 targets siempre están caídos y la regla `up == 0` se dispara.
- **Corrección (✅ aplicada en código):** se separó la configuración:
  1. `monitoring/prometheus.local.yml` = config local (incluye el job `local-microservices`).
  2. `monitoring/prometheus.yml` (el que usa el `Dockerfile` de Railway) ya **no** tiene el bloque `local-microservices`.
  3. `docker-compose.monitoring.yml` y `iac/terraform/variables.tf` (`prometheus_config_path`) apuntan a `prometheus.local.yml`.
  4. Falta: `git push` → Railway redepliega Prometheus solo.
- **Resultado esperado:** en `/targets` solo 2 targets, ambos UP; en `/alerts` la regla queda *inactive*.
- **Esto va a la bitácora de incidencias** (es un ejemplo perfecto: problema → evidencia → diagnóstico → corrección → nueva ejecución).

### 🔴 P2 — Grafana: la URL de Prometheus en Terraform no coincide con la real
- **Evidencia:** `iac/terraform/main.tf` pone `PROMETHEUS_URL = https://prometheus-production-9f07.up.railway.app`, pero el dominio real es `prometheus-production-4d1c2021.up.railway.app`.
- **Qué hacer:**
  1. En Railway → servicio `grafana` → *Variables* → `PROMETHEUS_URL`. Ponle la **referencia** (así nunca se desfasa):
     `https://${{prometheus.RAILWAY_PUBLIC_DOMAIN}}`
  2. ✅ Ya aplicado en `main.tf`: `{ name = "PROMETHEUS_URL", value = "https://$${{prometheus.RAILWAY_PUBLIC_DOMAIN}}" }`.
  3. Entra a Grafana → *Connections → Data sources → Prometheus* → **Save & test** → debe decir *“Successfully queried the Prometheus API”*.
- **Captura obligatoria:** ese mensaje verde.

### 🔴 P3 — Contraseñas escritas en el repositorio (la rúbrica lo prohíbe)
- **Evidencia:** `iac/terraform/main.tf` (contraseña de `sonar-db`/SonarQube y de Grafana), `docker-compose.monitoring.yml` (Grafana), `iac/ansible/playbook-infra.yml` (default `linux`).
- **Corrección (✅ aplicada en código):**
  - `main.tf`: la contraseña de sonar-db sale de `var.sonar_db_password` y la de Grafana de `var.grafana_admin_password` (ambas `sensitive`, sin valor por defecto). SonarQube usa referencias `${{sonar-db.POSTGRES_USER}}` / `${{sonar-db.POSTGRES_PASSWORD}}`. Hay una `precondition` que impide hacer `apply` sin la contraseña.
  - `.gitignore` ignora `*.tfvars` (excepto `terraform.tfvars.example`) y `.env` (excepto `.env.example`).
  - `docker-compose.monitoring.yml` lee `GRAFANA_ADMIN_PASSWORD` del `.env`.
  - Ansible ya no trae `'linux'` por defecto: exige `DB_PASS` por variable de entorno cuando `IMPORT_DB=true`.
  - **Pendiente tuyo:** como ya quedaron en el historial de Git, **cambia esas contraseñas en Railway** (Grafana y sonar-db). Documenta esto en la bitácora: “secreto detectado por Trivy/revisión → rotado y externalizado”.

### 🟠 P4 — Jenkins, SonarQube y sonar-db no tienen volumen (se borran al redeplegar)
- **Riesgo:** si Jenkins se redepliega (por ejemplo, por un push que toque `jenkins-docker/`), **pierdes jobs, credenciales y la configuración de SonarQube**. Lo mismo con los proyectos/tokens de SonarQube si se reinicia `sonar-db`.
- **Corrección (hazlo HOY, antes de terminar de configurar):** Railway → servicio → clic derecho → *Attach volume*:
  | Servicio | Mount path |
  |---|---|
  | `jenkins` | `/var/jenkins_home` |
  | `sonar-db` | `/var/lib/postgresql/data` + variable `PGDATA=/var/lib/postgresql/data/pgdata` |
  | `sonarqube` (opcional) | `/opt/sonarqube/data` |
- ⚠️ Al montar el volumen el disco empieza **vacío**: tendrás que volver a configurar Jenkins (usuario admin, plugins, credenciales) y SonarQube (token). Por eso conviene hacerlo ya y no el jueves.

### 🟠 P5 — El `Jenkinsfile` usa `docker run`/`docker build`, pero en Railway no hay Docker daemon
- **Evidencia:** la imagen `jenkins-docker/Dockerfile` solo copia el **cliente** `docker`; Railway no permite Docker-in-Docker. Las etapas 4 (Trivy), 5 (Build Docker Images) y 6 (Deploy con `ghcr.io/railwayapp/cli`) del `Jenkinsfile` raíz van a fallar con *“Cannot connect to the Docker daemon”*.
- **Corrección (✅ aplicada en el `Jenkinsfile` de la raíz):** ahora tiene 6 etapas:
  1. Checkout & Prepare
  2. Build + pruebas + JaCoCo 100 % del **backend**
  3. Lo mismo para el **frontend** (en secuencia, no en paralelo, para no reventar la memoria del contenedor)
  4. **SonarQube** con `withSonarQubeEnv('SonarQube')` y `sonar.qualitygate.wait=true`: el build falla si el Quality Gate no pasa, sin necesitar webhook
  5. **Trivy** (v0.76.2, instalado en la imagen `jenkins-docker/Dockerfile` desde la imagen oficial `aquasec/trivy`): reporte en tabla y en JSON dentro de `reports/`
  6. **Smoke tests** contra Railway: health del backend y del frontend, `/login` y `POST /buscarProyectos`
  - Se quitaron *Build Docker Images* y *Deploy* porque la **CD la hace la integración GitHub → Railway** (cada push a `main` construye el `Dockerfile`). Así lo explicas: *“Jenkins es el CI y la compuerta de calidad; Railway es el CD”*.
  - Ya no necesita la credencial `railway-token`. Las claves de proyecto de Sonar salen de los `pom.xml` (`Ejercicio5MyAPIGestor` y `Ejercicio5Cliente`).
- El `Ejercicio5MyAPIGestor/Jenkinsfile` (con `docker inspect jenkins`) es del Jenkins **local** de la Unidad II; úsalo como evidencia histórica, no en Railway.

### 🟡 P6 — Terraform tiene los recursos de Railway, pero no hay prueba de que se hayan aplicado
- **Evidencia:** `enable_railway_cloud = false` por defecto y la URL de Prometheus no coincide → los servicios parecen creados a mano en el panel.
- **Qué hacer para que valga el 12 % de IaC** (elige una):
  - **Opción A (la más honesta y rápida):** importar lo que ya existe al estado de Terraform y demostrar que `terraform plan` no tiene diferencias:
    ```powershell
    cd iac/terraform
    terraform init
    terraform import 'railway_service.backend[0]' 60a10499-fec2-428b-a08d-ebca2094f98a
    terraform import 'railway_service.frontend[0]' 705e7c62-93d2-4883-a9ea-512f9923002c
    terraform plan -var enable_railway_cloud=true
    ```
    (Revisa en la documentación del provider `terraform-community-providers/railway` el formato de import de `railway_variable_collection`; si no lo soporta, deja que Terraform las reescriba con `apply`.)
  - **Opción B:** crear un **entorno nuevo** en Railway (p. ej. `staging`) y hacer `terraform apply` completo contra él; captura cómo aparecen los servicios solos.
  - En cualquier caso, ejecuta el **bloque local** (`terraform apply` → Prometheus + Grafana en Docker Desktop) y el **playbook de Ansible** contra Railway (sección 3.10).
- Los IDs de proyecto/entorno/servicio no son secretos; el **token de Railway sí** (`$env:TF_VAR_railway_token`, nunca en archivos).

---

## 3. Manual por componente

Para cada componente: **qué es → con quién se conecta → qué variables debe tener → cómo verificarlo → qué mostrar en la demo.**
Las variables se ponen en Railway → servicio → pestaña **Variables**. Usa siempre **referencias** `${{Servicio.VARIABLE}}`
en lugar de copiar valores: si cambia un dominio o una contraseña, todo se actualiza solo.

### 3.1 GitHub (control de versiones)
- **Conecta con:** Railway (auto-deploy de backend, frontend, jenkins, prometheus, grafana desde `main`) y Jenkins (checkout).
- **Cada servicio de Railway tiene un *Root Directory*** (Settings → Source):
  `Ejercicio5MyAPIGestor`, `Ejercicio5Cliente`, `jenkins-docker`, `monitoring`, `monitoring/grafana`.
- **Mostrar:** historial de commits con mensajes descriptivos (`git log --oneline`), estructura de carpetas, que los `Dockerfile`/IaC están versionados, y que **no** hay secretos.

### 3.2 MySQL (base de datos de la aplicación)
- **Conecta con:** solo el backend, por red privada (`MySQL.railway.internal:3306`).
- **Variables que expone** (las crea Railway): `MYSQLHOST`, `MYSQLPORT`, `MYSQLDATABASE`, `MYSQLUSER`, `MYSQLPASSWORD`.
- **Verificar:** Railway → `MySQL` → pestaña **Data** → tablas `usuario`, `proyectos`, `tareas`, `comentarios`, `asignaciones` con registros. El proyecto `id 197 "My API Rest"` ya existe.
- **Mostrar:** la pestaña Data con las tablas; luego crear un proyecto desde el frontend y **refrescar** Data para ver la fila nueva (eso prueba la integración completa).

### 3.3 Backend — `api-gestor-backend` (Spring Boot REST + JPA)
- **Conecta con:** MySQL (salida), Frontend y k6 (entrada), Prometheus (le lee métricas), Jenkins (smoke test).
- **Variables:**
  | Variable | Valor recomendado |
  |---|---|
  | `SPRING_DATASOURCE_URL` | `jdbc:mariadb://${{MySQL.MYSQLHOST}}:${{MySQL.MYSQLPORT}}/${{MySQL.MYSQLDATABASE}}` |
  | `SPRING_DATASOURCE_USERNAME` | `${{MySQL.MYSQLUSER}}` |
  | `SPRING_DATASOURCE_PASSWORD` | `${{MySQL.MYSQLPASSWORD}}` |
  | `JPA_DDL_AUTO` | `update` |
  | `PORT` | `8081` |
- **Verificar (en el navegador o PowerShell):**
  ```powershell
  Invoke-RestMethod https://api-gestor-backend-production.up.railway.app/actuator/health
  ```
  ```powershell
  Invoke-RestMethod -Method Post https://api-gestor-backend-production.up.railway.app/buscarProyectos
  ```
  Debe salir `status: UP` con `db: UP (MySQL)` y la lista de proyectos en JSON.
- **Mostrar:** `/actuator/health` (salud + BD), `/actuator/prometheus` (métricas crudas), *Deploy Logs* de Railway con el arranque de Spring (“Started Ejercicio5MyApiGestorApplication”), y el `Dockerfile` multi-stage.

### 3.4 Frontend — `web-gestor-frontend` (Spring Boot + Thymeleaf)
- **Conecta con:** Backend (sale por `BACKEND_URL`), usuario/navegador (entrada), Prometheus.
- **Importante:** el navegador **no** llama al backend; el JavaScript llama a rutas del propio frontend (`/consultarProyectos`, `/obtenerTareas`…) y el `GestorController` las reenvía al backend con `RestTemplate`. Por eso no hay problemas de CORS.
- **Variables:**
  | Variable | Valor recomendado |
  |---|---|
  | `BACKEND_URL` | `http://${{api-gestor-backend.RAILWAY_PRIVATE_DOMAIN}}:8081` (red privada) — o `https://${{api-gestor-backend.RAILWAY_PUBLIC_DOMAIN}}` |
  | `PORT` | `8080` |
- **Verificar:** abre https://web-gestor-frontend-production.up.railway.app/login, inicia sesión, ve a *Inicio* y que aparezcan los proyectos (vienen de MySQL a través del backend).
- **Mostrar (el demo funcional, 2 min):** registrar usuario → login → crear proyecto → abrir proyecto → crear tarea → agregar comentario → editar/eliminar. Después enseñar la fila en MySQL (3.2).

### 3.5 sonar-db (PostgreSQL 15 para SonarQube)
- **Conecta con:** solo SonarQube, por red privada (puerto 5432).
- **Variables:** `POSTGRES_USER=sonar`, `POSTGRES_DB=sonarqube`, `POSTGRES_PASSWORD=<secreto, generado>`, `PGDATA=/var/lib/postgresql/data/pgdata` + volumen (P4).
- **Mostrar:** solo explicarlo: “SonarQube necesita una BD propia para guardar historial de análisis; está aislada de la BD de la app”.

### 3.6 SonarQube (calidad + SAST)
- **Conecta con:** sonar-db (salida), Jenkins (le manda análisis; SonarQube responde el Quality Gate).
- **Variables:**
  | Variable | Valor |
  |---|---|
  | `SONAR_JDBC_URL` | `jdbc:postgresql://${{sonar-db.RAILWAY_PRIVATE_DOMAIN}}:5432/sonarqube` |
  | `SONAR_JDBC_USERNAME` | `${{sonar-db.POSTGRES_USER}}` |
  | `SONAR_JDBC_PASSWORD` | `${{sonar-db.POSTGRES_PASSWORD}}` |
  | `SONAR_ES_BOOTSTRAP_CHECKS_DISABLE` | `true` |
  | `PORT` | `9000` |
- **Configurar una vez:** entrar con admin → cambiar contraseña → *My Account → Security → Generate token* (tipo *Global Analysis*). Ese token va a Jenkins, **nunca** al repo.
- **(Opcional) Webhook para Quality Gate:** *Administration → Configuration → Webhooks →* `https://jenkins-production-e6a0bb43.up.railway.app/sonarqube-webhook/` (necesario si usas `waitForQualityGate`).
- **Mostrar:** los 2 proyectos (backend y frontend) con Quality Gate **Passed**, cobertura importada de JaCoCo, y la pestaña *Issues / Security Hotspots* con hallazgos **clasificados** (corregido / falso positivo justificado).

### 3.7 Jenkins (CI/CD)
- **Conecta con:** GitHub (checkout), SonarQube (análisis), backend/frontend (smoke tests).
- **Variables en Railway:** `PORT=8080`, `SONAR_HOST_URL=http://${{sonarqube.RAILWAY_PRIVATE_DOMAIN}}:9000`.
  Si el análisis falla con *Connection refused* por la red privada, usa la pública: `https://${{sonarqube.RAILWAY_PUBLIC_DOMAIN}}`.
- **Configurar en Jenkins (Manage Jenkins):**
  1. *Plugins:* Pipeline, Git, JUnit, JaCoCo, SonarQube Scanner (este ya lo instalaste).
  2. *Credentials → Secret text:* ID `sonar-token` (token de SonarQube).
  3. *System → SonarQube servers:* nombre `SonarQube`, URL = la de `SONAR_HOST_URL`, token `sonar-token`.
  4. Crea **dos jobs** (*New Item → Pipeline →* “Pipeline script from SCM” → Git → repo `https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto.git`, rama `*/main`):
     | Job | Script Path | Proyecto en SonarQube |
     |---|---|---|
     | `MicroservicioBackend` | `Ejercicio5MyAPIGestor/Jenkinsfile` | `admin-proyectos-backend` |
     | `MicroservicioFrontend` | `Ejercicio5Cliente/Jenkinsfile` | `admin-proyectos-frontend` |

     Cada uno tiene estas etapas: Verificar Entorno → Build, Test y JaCoCo → SonarQube y Quality Gate → Semgrep (SAST) → Trivy (SCA) → Smoke Test en Railway. Semgrep y Trivy vienen instalados en la imagen `jenkins-docker/Dockerfile`, porque en Railway no hay Docker. El `Jenkinsfile` de la raíz es la versión integral (los dos módulos en un solo job) y es opcional.
  5. El `Jenkinsfile` ya trae la corrección **P5**; solo necesita el servidor `SonarQube` configurado en el paso 3.
- **Mostrar:** *Stage View* con todas las etapas en verde, *Console Output* (pruebas, `BUILD SUCCESS`), resultados JUnit (tendencia de pruebas), reporte JaCoCo archivado, reporte de Trivy archivado y el historial de ejecuciones (incluida alguna **fallida y luego corregida** — eso vale para la bitácora).

### 3.8 Prometheus (métricas + alertas)
- **Conecta con:** backend y frontend (los lee por HTTPS en `/actuator/prometheus`), Grafana (Grafana lo consulta).
- **Archivos:** `monitoring/prometheus.yml` (targets) y `monitoring/alerts.yml` (reglas). Aplica **P1**.
- **Verificar / Mostrar:**
  - `/targets` → backend y frontend **UP**.
  - `/alerts` → reglas `MicroservicioCaido` y `AltaLatenciaHTTPP95`.
  - *Graph* → consulta `http_server_requests_seconds_count` o `up`.
  - **Demostración de alerta (muy recomendable):** baja temporalmente la réplica del backend o cambia su healthcheck; en ~30-45 s la alerta pasa a *Pending* → *Firing*. Restaura y vuelve a *Inactive*. Captura las tres fases.

### 3.9 Grafana (tablero)
- **Conecta con:** Prometheus (datasource `prometheus-gestor-uid`, URL en `PROMETHEUS_URL`).
- **Variables:** `GF_SECURITY_ADMIN_USER`, `GF_SECURITY_ADMIN_PASSWORD` (secreto), `GF_USERS_ALLOW_SIGN_UP=false`, `PORT=3000`, `PROMETHEUS_URL=https://${{prometheus.RAILWAY_PUBLIC_DOMAIN}}` (P2).
- **Dashboard aprovisionado:** “Admin-Proyectos (Railway Cloud)” con 6 paneles: disponibilidad (`up`), CPU, pool HikariCP, RPS, memoria heap, latencia media.
- **Mejora sugerida (5 min, sube puntos en “errores”):** agrega un panel de **tasa de errores 5xx**:
  `sum(rate(http_server_requests_seconds_count{environment="railway-cloud",status=~"5.."}[1m])) by (application)`
  y uno de **latencia p95**:
  `histogram_quantile(0.95, sum(rate(http_server_requests_seconds_bucket{environment="railway-cloud"}[1m])) by (le, application))`
  (para que p95 tenga datos, agrega en ambos `application.properties`: `management.metrics.distribution.percentiles-histogram.http.server.requests=true`).
- **Logs:** Grafana no tiene Loki aquí; los **registros** se muestran en Railway → servicio → *Deploy Logs* / *HTTP Logs* (filtra por `@status:500`). Explícalo así.
- **Mostrar:** el dashboard **mientras corre k6** (las gráficas de RPS y latencia suben), “Save & test” del datasource, y las alertas de Prometheus.

### 3.10 Terraform + Ansible (IaC)
- **Terraform** (`iac/terraform`): bloque A = Prometheus + Grafana locales en Docker; bloque B = 7 servicios de Railway + sus variables (MySQL se creó desde la plantilla de Railway y se referencia).
  ```powershell
  cd iac/terraform
  terraform init
  terraform validate
  terraform plan
  terraform apply
  ```
  Con Railway: `$env:TF_VAR_railway_token="..."; terraform plan -var enable_railway_cloud=true -var railway_project_id=4f5d54cb-3de0-4dd3-99e6-d09adad22445 -var railway_environment_id=d5776eb7-2902-4995-ae04-2e3da3838e3b` (ver **P6**).
- **Ansible** (`iac/ansible`, en Windows córrelo desde **WSL**):
  ```bash
  cd iac/ansible
  ansible-playbook -i inventory.ini playbook-verify-cloud.yml
  ```
  Verifica health del backend y frontend en Railway, `/actuator/prometheus`, `POST /buscarProyectos` y `GET /login`.
- **Justificación que te van a pedir:** *Terraform* = **aprovisionamiento** declarativo (qué recursos existen y con qué variables); *Ansible* = **configuración y verificación** (levantar stack local, importar el dump SQL, smoke tests post-despliegue). Se complementan.
- **Mostrar:** el código, la salida de `terraform plan/apply` y la salida verde de `ansible-playbook` (`ok=… failed=0`).

### 3.11 k6 (rendimiento)
- **Conecta con:** frontend y backend públicos (solo **tus** servicios — la rúbrica lo exige).
  ```powershell
  k6 run -e FRONTEND_URL=https://web-gestor-frontend-production.up.railway.app -e BACKEND_URL=https://api-gestor-backend-production.up.railway.app --summary-export performance/k6-summary.json performance/k6-load-test.js
  ```
- Escenario: 50 s, rampa 5 → 15 → 20 usuarios virtuales. Umbrales: errores < 2 %, p95 < 800 ms, p99 < 1500 ms.
- **Mostrar / reportar:** tabla con `http_reqs` (throughput, req/s), `http_req_duration` avg/p90/**p95**/p99, `http_req_failed` (tasa de error), checks ✓/✗ y si los *thresholds* pasaron. Pon junto una captura de Grafana del mismo intervalo y **escribe el análisis**: qué endpoint fue el más lento, si hubo errores y por qué, y qué mejorarías (índices en BD, caché, réplicas).

---

## 4. Cómo debe funcionar todo junto (prueba de extremo a extremo)

Haz esta secuencia el jueves como ensayo; si todo pasa, estás listo:

1. Cambio pequeño en el código (p. ej. un texto en `login.html`) → `git commit` → `git push`.
2. Railway: el frontend muestra un **nuevo deployment** (Building → Deploying → Active) y el cambio se ve en la URL.
3. Jenkins: *Build Now* (o webhook) → todas las etapas en verde.
4. SonarQube: nuevo análisis con la fecha de hoy, Quality Gate Passed.
5. Frontend: login → crear proyecto → aparece en MySQL (pestaña Data).
6. Prometheus `/targets`: 2/2 UP. Grafana: dashboard con datos.
7. Corre k6 → Grafana muestra el pico de RPS → k6 termina con thresholds ✓.
8. (Opcional) provoca la alerta y restáurala.
9. `ansible-playbook playbook-verify-cloud.yml` → `failed=0`.

---

## 5. Guion de la demostración presencial (≈15 min) mapeado a la rúbrica

| Min | Qué muestras | Dónde | Criterio (peso) |
|---|---|---|---|
| 0-2 | Diagrama (sección 1) y explicación del flujo | Informe / este manual | Arquitectura DevOps (6 %) |
| 2-4 | Panel de Railway con los 8 servicios, variables con referencias `${{…}}`, volúmenes | Railway | Despliegue cloud (8 %) |
| 4-6 | App funcionando: login, crear proyecto/tarea; fila nueva en MySQL; `/actuator/health` | Frontend, Railway Data | Despliegue cloud e integración (8 %) |
| 6-8 | `terraform plan`/`apply` y `ansible-playbook` en vivo (o salida guardada) | Terminal | IaC (12 %) |
| 8-10 | Pipeline: Stage View, JUnit, JaCoCo, SonarQube Quality Gate, reporte Trivy | Jenkins + SonarQube | CI/CD, calidad y seguridad (10 %) |
| 10-13 | Targets y alertas en Prometheus; dashboard Grafana mientras corre k6; logs en Railway | Prometheus, Grafana, Railway | Monitoreo (7 %) + Rendimiento (7 %) |
| 13-15 | Bitácora: 2-3 incidencias reales (P1, P3, P5) con antes/después; preguntas | Informe | Informe (5 %) + Defensa (5 %) |

**Preguntas probables del profe y respuesta corta:**
- *¿Por qué Terraform y Ansible?* → Terraform crea/declara la infraestructura (idempotente, con estado); Ansible configura y verifica lo que ya existe.
- *¿Por qué el frontend no llama directo al backend desde el navegador?* → patrón BFF: el frontend Spring reenvía con `RestTemplate`, oculta el backend y evita CORS.
- *¿Cómo manejas secretos?* → variables de entorno en Railway con referencias, credenciales de Jenkins, `terraform.tfvars` ignorado, Trivy escanea secretos.
- *¿Qué pasa si se cae el backend?* → Railway lo reinicia (`ON_FAILURE`, 5 reintentos), el healthcheck evita desplegar versiones rotas y Prometheus dispara `MicroservicioCaido`.
- *¿Por qué JaCoCo al 100 %?* → perfil `cobertura-100`; las exclusiones (si hay) están justificadas en `evidencias/documentos/Explicacion_Cobertura_JaCoCo.md`.

---

## 6. Checklist de evidencias para el informe (lunes 7)

Nombra cada captura con fecha y criterio, p. ej. `U3-CLOUD-01_railway-8-servicios_2026-12-03.png`.

- [ ] **Arquitectura:** diagrama + justificación de cada herramienta.
- [ ] **IaC:** código de `iac/`, salida de `terraform init/validate/plan/apply`, salida de Ansible, captura de recursos creados.
- [ ] **Cloud:** panel de Railway (8 servicios Online), variables (con valores ocultos), `/actuator/health` de backend (con `db: UP`) y frontend, app funcionando, fila en MySQL.
- [ ] **CI/CD:** Stage View verde, Console Output, historial de builds (con una falla corregida), JUnit, JaCoCo.
- [ ] **Calidad/seguridad:** SonarQube Quality Gate de ambos proyectos, issues clasificados, reporte Trivy (`trivy-backend.json`, `trivy-frontend.json` o el del pipeline) y tabla de hallazgos con decisión (corregido / falso positivo / aceptado).
- [ ] **Monitoreo:** Prometheus targets 2/2 UP, reglas de alerta, alerta en Firing → resuelta, dashboard Grafana con CPU, memoria, disponibilidad, errores, latencia; logs de Railway.
- [ ] **Rendimiento:** script k6, `k6-summary.json`, tabla de resultados (p95, throughput, errores), captura de Grafana durante la prueba, análisis y conclusiones.
- [ ] **Bitácora de incidencias** (formato: problema → evidencia → diagnóstico → corrección → nueva ejecución → resultado). Candidatas reales: P1 (alerta falsa), P2 (URL Prometheus), P3 (secretos en repo), P4 (sin volúmenes), P5 (sin Docker daemon en Railway), y las que ya tienes de Sonar/Trivy (contraseña `linux` en `application.properties`).
- [ ] **Conclusiones y limitaciones:** p. ej. sin trazas distribuidas (OpenTelemetry no aplicado), Jenkins en un solo nodo sin Docker, plan gratuito de Railway con recursos limitados, sin Loki (logs en Railway).
- [ ] **Referencias verificables:** URL del repo, URLs de Railway, versiones (Java 21, Spring Boot 3.2.5, Prometheus 2.51, Grafana 10.4.1, SonarQube 26.5).
