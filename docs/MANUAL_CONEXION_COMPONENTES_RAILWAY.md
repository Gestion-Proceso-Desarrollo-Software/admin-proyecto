# Manual de operación y guía de defensa
### Proyecto integrador DevOps + IaC + Cloud — `admin-proyectos` en Railway (`ingenious-solace`)

> Actualizado el **2 de diciembre de 2026**, con todo el circuito funcionando y verificado.
> **Defensa presencial: viernes 4 de diciembre** · Entrega digital: lunes 7 de diciembre.
> Este manual no contiene contraseñas ni tokens. Así deben quedar también tus capturas y tu pantalla durante la demo.

**Contenido:**
1. [Estado actual](#1-estado-actual-en-30-segundos)
2. [Arquitectura](#2-arquitectura-quién-habla-con-quién)
3. [Manual por componente](#3-manual-por-componente)
4. [Prueba de extremo a extremo](#4-prueba-de-extremo-a-extremo-ensayo-del-jueves)
5. [Preparación de la defensa](#5-preparación-de-la-defensa)
6. [Guion de la demostración (15 min)](#6-guion-de-la-demostración-15-min)
7. [Plan B si algo falla](#7-plan-b-si-algo-falla-en-vivo)
8. [Banco de preguntas del profesor](#8-banco-de-preguntas-del-profesor)
9. [Checklist de entrega](#9-checklist-de-entrega-lunes-7)

---

## 1. Estado actual en 30 segundos

Los **8 servicios** están Online en Railway, administrados por **Terraform** y verificados por **Ansible** (`ok=17 failed=0`).

| Servicio | URL | Estado verificado |
|---|---|---|
| `web-gestor-frontend` | https://web-gestor-frontend-production.up.railway.app | ✅ `/login` 200; integración Front → Back → MySQL |
| `api-gestor-backend` | https://api-gestor-backend-production.up.railway.app | ✅ `/actuator/health` UP con `db: UP` (MySQL) |
| `MySQL` | solo red privada | ✅ volumen `mysql-volume` |
| `jenkins` | https://jenkins-production-e6a0bb43.up.railway.app | ✅ volumen `jenkins-volume`; Semgrep 1.187.0 y Trivy 0.76.2 en la imagen |
| `sonarqube` | https://sonarqube-production-0d300f7b.up.railway.app | ✅ UP; Quality Gate PASSED en los 2 proyectos |
| `sonar-db` | solo red privada | ✅ volumen `sonar-db-volume` |
| `prometheus` | https://prometheus-production-4d1c2021.up.railway.app | ✅ 2/2 targets UP; 3 reglas de alerta |
| `grafana` | https://grafana-production-01a76bf0.up.railway.app | ✅ dashboard de 10 paneles |

| Criterio (peso) | Estado | Evidencia principal |
|---|---|---|
| Arquitectura (6 %) | ✅ | Figura 1 del informe + `docs/arquitectura-devops.png` |
| IaC (12 %) | ✅ | `terraform import/apply` → *No changes*; Ansible `ok=17` |
| Cloud (8 %) | ✅ | 8 servicios Online e integración verificada |
| CI/CD, calidad y seguridad (10 %) | ✅ | 2 pipelines en verde; 65 + 49 pruebas; 100 % de cobertura; SonarQube, Semgrep y Trivy |
| Monitoreo (7 %) | ✅ | Dashboard, 3 alertas y demo Inactive → Pending → Firing → Inactive |
| Rendimiento (7 %) | ✅ | k6: p95 98 ms, 0 % de errores (2 corridas) |
| Informe (5 %) | ✅ | `INFORME_TECNICO_UNIDAD_III.md` / `.docx` (falta pegar las capturas) |
| Defensa (5 %) | ⏳ | Esta guía |

**Pendientes antes del viernes** (ninguno bloquea la demo):
- Completar la portada del informe y pegar las capturas en el Anexo 12.3.
- Anotar en el informe los resultados de Trivy (`reportes/trivy-*.txt` en Jenkins).
- Clasificar los 18 issues de seguridad del backend en SonarQube.
- Confirmar que el token de Railway que se expuso ya está **revocado**.

---

## 2. Arquitectura: quién habla con quién

![Arquitectura DevOps](arquitectura-devops.png)

| Conexión | Cómo | Configuración |
|---|---|---|
| Usuario / k6 → Frontend | HTTPS público | Dominio de Railway |
| Frontend → Backend | HTTP por la **red privada** de Railway | `BACKEND_URL = http://${{api-gestor-backend.RAILWAY_PRIVATE_DOMAIN}}:8081` |
| Backend → MySQL | JDBC por red privada | `SPRING_DATASOURCE_*` = referencias a `${{MySQL.*}}` |
| GitHub → Railway (CD) | Auto-deploy por push a `main` | *Watch patterns*: cada servicio se redespliega solo si cambia su carpeta |
| GitHub → Jenkins (CI) | Checkout (*shallow clone*) | Jobs *Pipeline script from SCM* |
| Jenkins → SonarQube | `sonar:sonar` + espera del Quality Gate | Servidor `SonarQube` configurado en Jenkins + credencial con el token |
| SonarQube → sonar-db | JDBC por red privada | `SONAR_JDBC_URL` y `SONAR_JDBC_USERNAME` por referencia; contraseña solo en Railway |
| Prometheus → Front/Back | HTTPS a `/actuator/prometheus` cada 15 s | `monitoring/prometheus.yml` |
| Grafana → Prometheus | PromQL | `PROMETHEUS_URL = https://${{prometheus.RAILWAY_PUBLIC_DOMAIN}}` |
| Terraform → Railway | API de Railway | `iac/terraform/` + `TF_VAR_railway_token` |
| Ansible → todo | 17 verificaciones HTTPS | `iac/ansible/playbook-verify-cloud.yml` |

**El flujo en una frase (apréndetela):**
> *"Hago push a GitHub. Railway redespliega solo el servicio que cambió y no publica la versión nueva si su healthcheck falla. Jenkins compila, prueba con 100 % de cobertura, pasa SonarQube, Semgrep y Trivy, y verifica el despliegue. Prometheus vigila los servicios cada 15 segundos y dispara alertas. Grafana lo muestra. Terraform garantiza que la infraestructura es la que dice el código, y Ansible comprueba que todo funcione junto."*

---

## 3. Manual por componente

Para cada componente: **qué es → con quién se conecta → configuración → cómo verificarlo → qué mostrar.**
Las variables están declaradas en `iac/terraform/railway.tf`. Si cambias una en el panel de Railway, `terraform plan` lo detecta.

### 3.1 GitHub
- **Repo:** https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto, rama `main`.
- **Carpetas clave:**

  | Carpeta | Contenido |
  |---|---|
  | `Ejercicio5MyAPIGestor/` | Backend + su `Jenkinsfile` |
  | `Ejercicio5Cliente/` | Frontend + su `Jenkinsfile` |
  | `jenkins-docker/` | Imagen de Jenkins |
  | `monitoring/` | Prometheus y Grafana |
  | `iac/` | Terraform y Ansible |
  | `performance/` | k6 |
  | `docs/` | Manuales y análisis |

- **Mostrar:**
  - La pestaña *Pull requests → Closed*, con los PRs #1–#14: cada corrección quedó trazada con su descripción.
  - Que el repo **no tiene secretos**: `.gitignore` excluye `.env`, `*.tfvars` y `*.tfstate`.

### 3.2 MySQL
- **Conecta con:** solo el backend, por red privada.
- **Configuración:** imagen `mysql:8` con el comando de arranque de la plantilla de Railway y el volumen `mysql-volume` en `/var/lib/mysql`.
- **Verificar:** Railway → `MySQL` → **Data**. Deben aparecer las tablas `usuario`, `proyectos`, `tareas`, `comentarios` y `asignaciones`; el proyecto 197 *My API Rest* ya existe.
- **Mostrar:** crea un proyecto desde el frontend y **refresca** *Data* para ver la fila nueva. Eso demuestra la integración completa.

### 3.3 Backend — `api-gestor-backend`
- **Conecta con:** MySQL (salida); frontend, k6 y Ansible (entrada); Prometheus (métricas).
- **Variables:** `PORT=8081`, `JPA_DDL_AUTO=update` y `SPRING_DATASOURCE_URL / USERNAME / PASSWORD`, todas por referencia a MySQL.
- **Imagen:** `Dockerfile` multi-stage (JDK 21 para compilar → JRE 21 Alpine para correr, con el usuario sin privilegios `spring`).
- **`railway.json`:** healthcheck en `/actuator/health` y reinicio `ON_FAILURE` con hasta 5 reintentos.
- **Verificar:**
  ```powershell
  Invoke-RestMethod https://api-gestor-backend-production.up.railway.app/actuator/health
  ```
- **Mostrar:** `/actuator/health` (salud + BD), `/actuator/prometheus` (métricas crudas) y *Deploy Logs* con el arranque de Spring Boot.

### 3.4 Frontend — `web-gestor-frontend`
- **Conecta con:** el backend por `BACKEND_URL` (red privada) y con el navegador.
- **Patrón BFF:** el navegador **nunca** llama al backend. El JavaScript llama a rutas del frontend (`/consultarProyectos`, `/obtenerTareas`…) y `GestorController` las reenvía con `RestTemplate`. Así el backend no necesita CORS y la URL interna no se expone.
- **Mostrar:** login → crear proyecto → abrir proyecto → crear tarea → comentar.

### 3.5 sonar-db (PostgreSQL 15)
- **Conecta con:** solo SonarQube, por red privada.
- **Configuración:** `POSTGRES_USER=sonar`, `POSTGRES_DB=sonarqube` y `PGDATA=/var/lib/postgresql/data/pgdata`, con el volumen `sonar-db-volume`. **La contraseña vive solo en Railway.**
- **Dato importante:** PostgreSQL solo aplica `POSTGRES_PASSWORD` **la primera vez** que inicializa el volumen. Por eso no se referencia desde SonarQube (incidencia 22).

### 3.6 SonarQube
- **Conecta con:** sonar-db (salida) y Jenkins (recibe los análisis y responde el Quality Gate).
- **Configuración:** `SONAR_JDBC_URL` y `SONAR_JDBC_USERNAME` por referencia; `SONAR_JDBC_PASSWORD` solo en Railway; `SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=true`.
- **Proyectos:** `admin-proyectos-backend` y `admin-proyectos-frontend`.
- **Mostrar:** el *Overview* de cada proyecto:
  - Quality Gate **Passed** y cobertura **100 %**.
  - *Issues* clasificados.
  - Backend: seguridad D por 18 issues del código heredado; frontend: todo en A.

### 3.7 Jenkins
- **Imagen** (`jenkins-docker/Dockerfile`): `jenkins/jenkins:lts-jdk21` + **Trivy 0.76.2** (copiado de `aquasec/trivy`) + **Semgrep 1.187.0** (venv de Python). Railway no tiene Docker daemon, así que nada de `docker run` dentro de Jenkins.
- **Volumen:** `jenkins-volume` en `/var/jenkins_home` con `RAILWAY_RUN_UID=0`, porque el volumen se monta como root.
- **Configuración en Jenkins:**
  - Plugins Pipeline, Git, JUnit y SonarQube Scanner.
  - Credencial *Secret text* `sonar-token`.
  - Servidor `SonarQube` (nombre exacto) con la URL pública de SonarQube.
- **Jobs** (ambos *Pipeline script from SCM*, rama `*/main`, **Shallow clone depth 1**):

  | Job | Script Path |
  |---|---|
  | `MicroservicioBackend` | `Ejercicio5MyAPIGestor/Jenkinsfile` |
  | `MicroservicioFrontend` | `Ejercicio5Cliente/Jenkinsfile` |

- **Etapas:** Verificar Entorno → Build, Test y JaCoCo (`-Pcobertura-100`) → SonarQube y Quality Gate (`sonar.qualitygate.wait=true`) → Semgrep → Trivy (`--offline-scan`) → Smoke Test Railway.
- **Protecciones:** `disableConcurrentBuilds()` y `deleteDir()` al terminar, porque el disco es de 5 GB.
- **Duración aproximada:** backend ~3–4 min; frontend ~4–5 min.
- **Regla de oro:** corre **un job a la vez**.

### 3.8 Prometheus
- `monitoring/prometheus.yml`: scrape cada 15 s de `/actuator/prometheus` en el backend y el frontend (HTTPS).
- `monitoring/alerts.yml`:

  | Regla | Condición | Severidad |
  |---|---|---|
  | `MicroservicioCaido` | `up == 0` durante 30 s | critical |
  | `AltaLatenciaHTTPP95` | p95 > 800 ms durante 1 min | warning |
  | `TasaErrores5xx` | más del 5 % de respuestas 5xx durante 1 min | warning |

- **Mostrar:** `/targets` (2/2 UP), `/alerts` (3 reglas) y, en *Graph*, la consulta `up`.

### 3.9 Grafana
- Datasource y dashboard **aprovisionados desde archivos** (`monitoring/grafana/`): si Grafana se recrea, todo vuelve solo.
- **Dashboard *Admin-Proyectos (Railway Cloud)***, con 10 paneles:
  - disponibilidad, CPU, pool HikariCP, peticiones por segundo y memoria heap;
  - latencia media, **p95** (línea del SLO de 800 ms) y **errores 5xx**;
  - **alertas FIRING** y tabla de detalle.
- **Logs:** se ven en Railway (*Deploy Logs* / *HTTP Logs*), no en Grafana. No hay Loki: es una limitación declarada.

### 3.10 Terraform + Ansible
- **Terraform** (`iac/terraform/`): `railway.tf` declara los 8 servicios, 3 volúmenes y 7 colecciones de variables, e `imports.tf` adopta lo que ya existía.

  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\iac\terraform"
  ```
  ```powershell
  $env:TF_VAR_railway_token = "<token>"   # escríbelo ANTES de proyectar la pantalla
  ```
  ```powershell
  terraform plan
  ```
  → Debe responder: **`No changes. Your infrastructure matches the configuration.`**
- **Ansible** (WSL Ubuntu):
  ```bash
  cd "/mnt/c/INGENIERIA_4_AGOSTO-DIC2026/ENRIQUE/UNIDAD I/admin-proyectos/iac/ansible"
  ansible-playbook -i inventory.ini playbook-verify-cloud.yml
  ```
  → `ok=17 changed=0 unreachable=0 failed=0` en unos 30 s.

### 3.11 k6
```powershell
cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos"
```
```powershell
k6 run -e FRONTEND_URL=https://web-gestor-frontend-production.up.railway.app -e BACKEND_URL=https://api-gestor-backend-production.up.railway.app performance/k6-load-test.js
```
- **Escenario:** 50 s, de 0 a 20 usuarios virtuales.
- **Resultados:**
  - 1.ª corrida: 1710 peticiones, 33.8 req/s, **0 % de errores**, **p95 98.23 ms**, p99 150.56 ms.
  - 2.ª corrida: p95 **97.04 ms**.
- **Análisis completo:** `docs/ANALISIS_RENDIMIENTO_K6.md`.

---

## 4. Prueba de extremo a extremo (ensayo del jueves)

Hazla completa una vez el **jueves 3** para llegar segura al viernes:

| # | Paso | Resultado esperado |
|---|---|---|
| 1 | Railway: vista del proyecto | 8 servicios en verde (*Online*) |
| 2 | Frontend: login → crear proyecto → tarea → comentario | Todo se guarda; la fila aparece en MySQL → *Data* |
| 3 | Jenkins: *Build Now* en **MicroservicioBackend** y, cuando termine, en **MicroservicioFrontend** | Las 6 etapas en verde en ambos |
| 4 | SonarQube | Análisis con la fecha de hoy; Quality Gate Passed |
| 5 | Prometheus `/targets` y `/alerts` | 2/2 UP · Inactive (3) |
| 6 | k6 con Grafana abierto | Pico visible en RPS; umbrales ✓ |
| 7 | `terraform plan` | *No changes* |
| 8 | `ansible-playbook … verify-cloud` | `ok=17 failed=0` |

Si algún paso falla, revisa la sección 7 o la bitácora del informe: probablemente ya pasó antes y está documentado cómo se resolvió.

---

## 5. Preparación de la defensa

### 5.1 La noche anterior
- [ ] Haz la prueba de extremo a extremo (sección 4).
- [ ] Deja **un build reciente en verde** en cada job de Jenkins: es tu respaldo si en vivo tarda o falla.
- [ ] Ten **impreso o en PDF** el informe con las capturas: es tu plan B si no hay internet.
- [ ] Crea un token de Railway para la demo, guárdalo en tu gestor de contraseñas y **revócalo después** de la defensa.
- [ ] Revisa que tengas instalado y funcionando: k6, Terraform y Ansible en WSL.

### 5.2 Treinta minutos antes
1. Abre **dos ventanas de PowerShell** y una de WSL **antes de conectar el proyector**:
   - PowerShell 1: `cd …\iac\terraform` y define `$env:TF_VAR_railway_token`. **El token no debe verse en la pantalla proyectada.** Después ejecuta `Clear-Host`.
   - PowerShell 2: `cd …\admin-proyectos` (para k6).
   - WSL: `cd …/iac/ansible`.
2. Abre estas pestañas en el navegador, en este orden:

   | # | Pestaña |
   |---|---|
   | 1 | Railway (vista del proyecto) |
   | 2 | Frontend `/login` |
   | 3 | Jenkins (dashboard) |
   | 4 | SonarQube (Projects) |
   | 5 | Prometheus `/alerts` |
   | 6 | Grafana (dashboard, *Last 15 minutes*, refresco 5 s) |
   | 7 | GitHub (PRs cerrados) |
   | 8 | El informe |

3. Entra al frontend y a Grafana **una vez**, para que estén "despiertos" y no tarden en cargar.
4. Cierra todo lo personal: correo, chats, notificaciones.

---

## 6. Guion de la demostración (15 min)

**Consejo general:** narra el **flujo**, no las herramientas. Por cada componente di *qué problema resuelve* y *qué evidencia lo prueba*.

| Min | Qué haces en pantalla | Qué dices (idea clave) | Criterio |
|---|---|---|---|
| **0–1** | **Lanza `Build Now` en MicroservicioBackend** (corre mientras hablas). Muestra el diagrama del informe. | "Este es el circuito: GitHub → Railway (CD) → Jenkins (CI y calidad) → Prometheus/Grafana → k6 → retroalimentación. Todo está definido como código." | Arquitectura 6 % |
| **1–3** | Railway: los 8 servicios, sus volúmenes y las variables con `${{…}}` (sin mostrar valores). | "Cada servicio tiene su origen (imagen o carpeta del repo). Las credenciales viajan por referencia y nunca están escritas en el código." | Cloud 8 % |
| **3–5** | Frontend: login → crear proyecto → tarea. Railway → MySQL → *Data*: la fila nueva. Backend `/actuator/health` con `db: UP`. | "El navegador solo habla con el frontend; el frontend llama al backend por la red privada, y el backend guarda en MySQL. Aquí está la fila que acabo de crear." | Integración 8 % |
| **5–7** | PowerShell: `terraform plan` → **No changes**. Abre `railway.tf` e `imports.tf`. WSL: `ansible-playbook` → **ok=17 failed=0**. | "Terraform describe los 8 servicios, volúmenes y variables; el plan confirma que la nube es igual al código. Ansible verifica el circuito completo en 30 segundos." | IaC 12 % |
| **7–10** | Jenkins: el build que lanzaste (*Stage View*), *Test Result* y artefactos de Semgrep y Trivy. SonarQube: Overview de los 2 proyectos. | "65 y 49 pruebas, 100 % de cobertura obligatoria, el Quality Gate bloquea el build, Semgrep revisa OWASP y Trivy las dependencias. Este hallazgo de Semgrep lo clasificamos como riesgo aceptado porque…" | CI/CD 10 % |
| **10–13** | Prometheus `/alerts`. **Falla en vivo:** Railway → frontend → ⋮ → **Remove**. Mientras esperas el *Pending/Firing*, muestra Grafana (CPU, memoria, p95, errores). Luego **Redeploy**. | "Simulo una caída: en 30 segundos la alerta pasa a Firing y Grafana marca DOWN. Reviso los logs en Railway, redespliego y se resuelve sola." | Monitoreo 7 % |
| **13–14** | PowerShell: corre **k6** (50 s) con Grafana visible. | "20 usuarios concurrentes: p95 alrededor de 98 ms contra un SLO de 800, 0 % de errores. La latencia es casi toda red; el servidor tarda unos 20 ms." | Rendimiento 7 % |
| **14–15** | Bitácora del informe: 2 o 3 incidencias. Cierre. | "Las fallas más interesantes fueron de plataforma: disco lleno, falta de Docker daemon y rate limiting. Y el `terraform plan` nos evitó romper SonarQube antes de aplicar." | Informe y defensa 10 % |

**Incidencias recomendadas para contar** (elige 2 o 3; cada una en 30 segundos con el esquema problema → evidencia → causa → solución → resultado):
1. **El plan que habría roto SonarQube (incidencia 22).** Demuestra para qué sirve `terraform plan`.
2. **Disco lleno en Jenkins (14 y 19).** Diagnóstico con métricas, carpeta por carpeta, y prevención en el código.
3. **Falso positivo de alerta (5).** Configuración local mezclada con la de la nube.

**Si sobra tiempo:** muestra un PR (por ejemplo, el #13) para enseñar la trazabilidad: descripción de la incidencia, corrección y verificación.

---

## 7. Plan B si algo falla en vivo

| Si pasa esto… | Haz esto |
|---|---|
| El build de Jenkins tarda demasiado o falla | Muestra el **último build en verde** (dejaste uno la noche anterior) y explica que el CI tarda unos 4 min. Si falla, lee el error: es una oportunidad para mostrar diagnóstico. |
| Jenkins dice *Waiting for next available executor* | Disco lleno o nodo offline. Explica la incidencia 14 y muestra la captura del Script Console. |
| La alerta tarda en pasar a Firing | Espera unos 45 s (scrape de 15 s + `for: 30s`) mientras explicas Grafana. Si no hay tiempo, muestra las capturas C19–C24. |
| El frontend no vuelve tras el Redeploy | Railway → frontend → Deployments → **Redeploy** del último *Success*. Mientras tanto, sigue con k6 contra el backend. |
| `terraform plan` muestra cambios | No apliques en vivo. Explica qué detectó (es justo para lo que sirve) y muestra la captura C5 (*No changes*). |
| Falla el internet o Railway | Usa el informe en PDF con las 30 capturas y narra el flujo con el diagrama. |
| El profe pide ver un secreto | No lo muestres: explica que vive en Railway o en las credenciales de Jenkins y que el repo no lo contiene. Eso también se evalúa. |

---

## 8. Banco de preguntas del profesor

### Arquitectura y cloud
- **¿Por qué Railway y no AWS/Azure?**
  - PaaS que construye desde el `Dockerfile` y despliega desde GitHub.
  - Red privada, HTTPS automático, volúmenes y healthchecks sin administrar servidores.
  - Para el alcance del proyecto da lo necesario a costo bajo. Además tiene provider de Terraform, así que la infraestructura también es código.
- **¿Por qué el frontend no llama directo al backend desde el navegador?**
  - Patrón *Backend for Frontend*: el frontend reenvía con `RestTemplate`.
  - El backend no se expone al navegador, no hay CORS y la comunicación interna va por la red privada.
- **¿Qué pasa si se cae el backend?**
  - Railway lo reinicia (`ON_FAILURE`, 5 reintentos).
  - El healthcheck impide publicar una versión que no arranca.
  - Prometheus dispara `MicroservicioCaido` en unos 30–45 s.
- **¿Cómo se comunican los servicios y cómo encuentran sus direcciones?**
  - Por la red privada de Railway, con nombres `*.railway.internal`.
  - Las direcciones se inyectan con variables de referencia como `${{api-gestor-backend.RAILWAY_PRIVATE_DOMAIN}}`, así que nunca están escritas a mano.

### IaC
- **¿Por qué Terraform y Ansible, si parecen hacer lo mismo?**
  - Terraform **aprovisiona y configura recursos** de forma declarativa y con estado (qué existe).
  - Ansible **ejecuta tareas y verificaciones** sin agente (si funciona).
  - Son complementarios.
- **¿Los servicios se crearon con Terraform?**
  - Una primera versión los aprovisionó con el provider 0.4 (su estado mostraba 14 recursos).
  - Al actualizar a 0.6.3 los **importamos** con bloques `import`, sin recrearlos.
  - Hoy `terraform plan` dice *No changes*: el código es la fuente de verdad.
- **¿Qué es el estado de Terraform y dónde está?**
  - Es el registro de qué recursos administra Terraform y con qué atributos (`terraform.tfstate`).
  - Es local y está en `.gitignore`, porque puede contener valores sensibles.
  - Mejora futura: un *backend remoto* con bloqueo.
- **¿Cómo manejas los secretos en Terraform?**
  - El token entra por variable de entorno (`TF_VAR_railway_token`).
  - Las credenciales entre servicios son referencias, y las 3 contraseñas literales viven solo en Railway.
  - Comprobamos en el código del provider que solo toca las variables listadas.
- **¿Qué es la idempotencia y cómo la demuestras?**
  - Aplicar varias veces da el mismo resultado.
  - Evidencia: el segundo `terraform plan` dice *No changes*, y Ansible da `changed=0`.

### CI/CD, calidad y seguridad
- **¿Dónde está el CD si Jenkins no despliega?**
  - La integración GitHub → Railway despliega cada push a `main`, con *watch patterns* por servicio y healthcheck.
  - Jenkins es la compuerta de calidad (CI) y verifica el despliegue con los smoke tests.
- **¿Por qué 100 % de cobertura? ¿No es excesivo?**
  - Es una política del curso: el perfil `cobertura-100` mide **métodos**.
  - La única exclusión es `*Application.java`, que solo tiene `main`.
  - Ojo: cobertura alta no garantiza buenas pruebas. Por eso hay pruebas de integración con H2 y MockMvc.
- **¿Qué diferencia hay entre SonarQube, Semgrep y Trivy?**
  - **SonarQube:** calidad y SAST, con historial y Quality Gate.
  - **Semgrep:** SAST con reglas OWASP, Java y de secretos.
  - **Trivy:** SCA (vulnerabilidades de dependencias), secretos y misconfiguraciones.
- **El backend tiene seguridad D en SonarQube, ¿por qué pasa el Quality Gate?**
  - El gate *Sonar way* evalúa el **código nuevo**, y esos issues son del código heredado.
  - Están clasificados en el informe (7.3); el siguiente paso es corregirlos.
- **¿Qué hiciste con el hallazgo de Semgrep?**
  - Riesgo aceptado: solo se exponen `health`, `info`, `metrics` y `prometheus`.
  - Railway y Prometheus los necesitan, y no se exponen `env`, `heapdump` ni `shutdown`.
- **¿Por qué no se usa Docker dentro de Jenkins?**
  - Railway no ofrece Docker daemon dentro de los contenedores.
  - Las herramientas van instaladas en la imagen, y la construcción de imágenes la hace Railway.

### Monitoreo y rendimiento
- **¿Qué es el p95 y por qué lo usan?**
  - El 95 % de las peticiones tarda eso o menos.
  - Refleja la experiencia de casi todos los usuarios sin que un caso aislado lo distorsione, como pasa con el promedio.
- **¿Cómo sabe Prometheus que algo está caído?**
  - Si no puede leer `/actuator/prometheus`, la métrica `up` vale 0.
  - Si sigue así 30 s (`for`), la alerta pasa a Firing.
- **¿Por qué Grafana marca ~7 req/s y k6 34 req/s?**
  - El panel separa por endpoint: 5 endpoints × ~7 ≈ 34.
  - Además, Grafana promedia en ventanas de 1 min.
- **¿Qué mejorarías?**
  - Paginación en `findAll()`, índices en `tareas.id_proyecto` y `open-in-view=false`.
  - Alertmanager para notificar, OpenTelemetry para trazas y Loki para logs.
  - k6 dentro del pipeline.
- **¿Por qué no hiciste una prueba de estrés más fuerte?**
  - La rúbrica pide carga **controlada** en entornos propios y sin afectar a terceros.
  - La prueba demostró que se cumplen los SLO; buscar el punto de quiebre es el siguiente paso.

### Proceso
- **¿Cuál fue el problema más difícil?**
  - El disco de 5 GB de Jenkins: el repo pesa ~2.2 GB por copia por las imágenes y videos del frontend.
  - Se diagnosticó por carpeta con el Script Console y se resolvió con *shallow clone*, `deleteDir()` y el borrado de copias.
- **¿Cómo garantizas trazabilidad?**
  - Cada cambio entró por un PR con incidencia, causa y verificación (#1–#14).
  - La bitácora del informe enlaza cada incidencia con su PR.

---

## 9. Checklist de entrega (lunes 7)

- [ ] **Informe** (`INFORME_TECNICO_UNIDAD_III.docx`):
  - [ ] portada completa;
  - [ ] 30 capturas pegadas en el Anexo 12.3;
  - [ ] resultados de Trivy anotados;
  - [ ] issues de SonarQube clasificados;
  - [ ] índice actualizado (clic derecho → Actualizar campo).
- [ ] Exportar el informe a **PDF**: Archivo → Exportar.
- [ ] **Repositorio:** todos los PRs en `main` y sin secretos.
- [ ] **Reportes originales:**
  - [ ] `performance/k6-summary.json` y `k6-report.html`;
  - [ ] artefactos de Jenkins (Semgrep, Trivy, JaCoCo) descargados de *Build Artifacts*.
- [ ] **Portafolio** (Unidades I, II y III): evidencias ordenadas, con fecha y contexto técnico; no bastan capturas sueltas.
- [ ] **Seguridad:**
  - [ ] token de demo revocado;
  - [ ] las capturas no muestran valores de variables, contraseñas ni tokens.
