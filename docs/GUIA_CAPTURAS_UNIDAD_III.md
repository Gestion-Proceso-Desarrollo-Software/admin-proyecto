# Guía paso a paso para tomar las capturas de evidencia (C1–C30)

Esta guía explica **cómo obtener de nuevo cada captura** del Anexo 12.3 del informe (`INFORME_TECNICO_UNIDAD_III.docx`), por si te falta alguna. Están en el mismo orden que el informe.

---

## 0. Antes de empezar

### Cómo tomar y pegar una captura
1. Presiona **Windows + Shift + S** y arrastra un rectángulo sobre la zona que quieres.
2. La captura queda copiada. En el Word, haz clic **dentro del recuadro** de esa captura, borra el texto guía `[ Pegar aquí… ]` y presiona **Ctrl + V**.
3. Si quieres guardarla también como archivo, haz clic en la notificación que aparece abajo a la derecha → **💾 Guardar** → usa el nombre sugerido de cada captura (ej. `C07_backend-health.png`) en una carpeta `capturas/`.

### Reglas de seguridad (obligatorias según la rúbrica)
- ❌ **Nunca** debe verse: tokens (`rlwy_…`, `squ_…`), contraseñas ni el valor de una variable con el 👁 abierto.
- ✅ En Railway → *Variables*, los valores aparecen como `*******`: así sí se pueden capturar.
- ✅ Antes de capturar una terminal donde escribiste el token, ejecuta `Clear-Host` para limpiarla.
- Si algo sensible se coló en una imagen, en Word: clic derecho sobre la imagen → **Recortar**, o tápalo con una forma rectangular negra (*Insertar → Formas*).

### Tener a mano
| Qué | Dónde |
|---|---|
| Carpeta del proyecto | `C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos` (haz `git pull` antes) |
| Railway | https://railway.com/project/4f5d54cb-3de0-4dd3-99e6-d09adad22445 |
| Frontend | https://web-gestor-frontend-production.up.railway.app |
| Backend | https://api-gestor-backend-production.up.railway.app |
| Jenkins | https://jenkins-production-e6a0bb43.up.railway.app |
| SonarQube | https://sonarqube-production-0d300f7b.up.railway.app |
| Prometheus | https://prometheus-production-4d1c2021.up.railway.app |
| Grafana | https://grafana-production-01a76bf0.up.railway.app |

---

## Bloque A — Infraestructura como Código (C1–C6)

Abre **PowerShell** y entra a la carpeta de Terraform:
```powershell
cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\iac\terraform"
```

### C1 — `terraform state list` del estado previo (14 recursos, provider 0.4)
El estado viejo quedó guardado con otro nombre. Para listarlo **sin tocar nada**:
```powershell
terraform state list -state="terraform.tfstate.v04-evidencia"
```
**Debe verse:** 14 líneas como `railway_service.backend[0]`, `railway_variable_collection.backend_vars[0]`, etc.
**Si dice que no existe el archivo:** ejecuta `Get-ChildItem *.v04*` para ver el nombre exacto que le pusiste. Si lo borraste, omite C1 y en el informe escribe "estado previo no conservado".
📸 Nombre sugerido: `C01_state-previo-v04.png`

### C2 — `terraform init -upgrade` + `terraform validate`
```powershell
terraform init -upgrade
```
```powershell
terraform validate
```
**Debe verse:** `Terraform has been successfully initialized!` y `Success! The configuration is valid.` (las dos en la misma captura si caben).
📸 `C02_init-validate.png`

### C3 — `terraform plan` con import (15 to import, 7 to change, 0 to destroy)
Este plan **ya no se puede repetir** porque ya se aplicó. Opciones, en este orden:
1. Si guardaste la captura en su momento, úsala.
2. Si existen los archivos que generamos, ábrelos y captura el final:
   ```powershell
   notepad plan.txt
   ```
   Baja al final del archivo (**Ctrl + Fin**) y captura la línea `Plan: 15 to import, 0 to add, 7 to change, 0 to destroy.` También sirve `notepad cambios.txt`, que muestra los 7 cambios revisados.
3. Si no existen: usa la descripción del PR #13 en GitHub, que documenta ese plan, y en el informe pon "evidencia en PR #13".

📸 `C03_plan-import.png`

### C4 — `terraform apply` (15 imported, 7 changed, 0 destroyed)
Tampoco se puede repetir. Si no la tienes, **reemplázala por estas dos capturas**, que prueban lo mismo:
1. La lista de lo que Terraform administra hoy (no necesita token):
   ```powershell
   terraform state list
   ```
   **Debe verse:** 15 líneas: 8 `railway_service.*` + 7 `railway_variable_collection.*`.
2. Railway → **api-gestor-backend → Settings**. Baja hasta **Watch Paths**: debe decir `Ejercicio5MyAPIGestor/**`. Ese valor lo puso Terraform.

📸 `C04_state-list-actual.png` y `C04b_watch-paths.png`

### C5 — `terraform plan` → *No changes*
Necesita el token. **Escríbelo cuando nadie esté viendo tu pantalla**:
```powershell
$env:TF_VAR_railway_token = "PEGA_TU_TOKEN"; Clear-Host
```
```powershell
terraform plan
```
**Debe verse:** `No changes. Your infrastructure matches the configuration.`
Si sale algo distinto, **no apliques nada**: revisa qué cambió (alguien modificó una variable en el panel de Railway).
📸 `C05_plan-no-changes.png`

### C6 — Ansible: tarea 17 (resumen) + PLAY RECAP
1. En PowerShell escribe `wsl` y Enter.
2. Entra a la carpeta y ejecuta el playbook:
   ```bash
   cd "/mnt/c/INGENIERIA_4_AGOSTO-DIC2026/ENRIQUE/UNIDAD I/admin-proyectos/iac/ansible"
   ansible-playbook -i inventory.ini playbook-verify-cloud.yml
   ```
3. **Debe verse:** al final, la tarea `17. Resumen de verificacion Cloud` con 8 líneas de estado y `PLAY RECAP … ok=17 changed=0 unreachable=0 failed=0`.
4. Si no cabe, maximiza la ventana o toma dos capturas: una de la tarea 17 y otra del RECAP.

📸 `C06_ansible-ok17.png`

---

## Bloque B — Despliegue cloud e integración (C7–C9, C29)

### C7 — `/actuator/health` del backend con `db: UP`
1. Abre en el navegador: https://api-gestor-backend-production.up.railway.app/actuator/health
2. Si el navegador muestra opción **"Dar formato al texto"** o **"Pretty-print"**, márcala.
3. **Debe verse:** `"status":"UP"` y dentro de `components` → `"db":{"status":"UP","details":{"database":"MySQL"…`
4. Que se vea la **URL completa** en la barra de direcciones.

📸 `C07_backend-health.png`

### C8 — Frontend: login, inicio con proyectos, proyecto con tareas
Toma **3 capturas** (puedes pegarlas juntas en el mismo recuadro):
1. https://web-gestor-frontend-production.up.railway.app/login → la pantalla de inicio de sesión.
2. Inicia sesión con tu usuario de prueba → la pantalla **Inicio** con las tarjetas de proyectos.
3. Clic en un proyecto (ej. *My API Rest*) → la vista del proyecto con sus **tareas** y algún **comentario**.

Si no tienes usuario: en `/register` crea uno de prueba (ej. `demo@prueba.com`). No uses tus datos personales.
📸 `C08a_login.png`, `C08b_inicio.png`, `C08c_proyecto.png`

### C9 — Railway → MySQL → *Data* con el registro creado
1. En el frontend, crea un proyecto nuevo con un nombre fácil de reconocer, por ejemplo `Demo DevOps 4-dic`.
2. Ve a Railway → servicio **MySQL** → pestaña **Data**.
3. Abre la tabla **`proyectos`**. Si no aparece el registro, dale al botón de recargar.
4. **Debe verse:** la fila con `Demo DevOps 4-dic`.

📸 `C09_mysql-data.png`

### C29 — Railway: vista del proyecto con los 8 servicios
1. Abre https://railway.com/project/4f5d54cb-3de0-4dd3-99e6-d09adad22445
2. Cierra cualquier panel lateral abierto (la ✕ de arriba a la derecha).
3. Con la rueda del mouse aleja el lienzo hasta que se vean **las 8 tarjetas**. Todas deben decir **Online** y mostrar los volúmenes (`mysql-volume`, `sonar-db-volume`, `jenkins-volume`) debajo de su servicio.

📸 `C29_railway-8-servicios.png`

---

## Bloque C — CI/CD, calidad y seguridad (C10–C15, C30)

### C10 y C11 — Jenkins *Stage View* en verde
1. Entra a Jenkins y abre el job **MicroservicioBackend**.
2. Si el último build no está en verde, dale **Build with Parameters → Build** y espera a que termine (~4 min).
3. En la página del job, captura el cuadro de etapas (*Stage View*). Si tu Jenkins no lo muestra, entra al build (ej. **#5**) → **Pipeline Overview**.
4. **Debe verse:** las 6 etapas en verde: *Verificar Entorno, Build Test y JaCoCo, Analisis SonarQube y Quality Gate, Security Scan (SAST) Semgrep, Security Scan (SCA) Trivy, Smoke Test Railway*.
5. Repite con **MicroservicioFrontend**. No corras los dos al mismo tiempo.

📸 `C10_jenkins-backend.png`, `C11_jenkins-frontend.png`

### C12 — *Test Result* (65 y 49 pruebas)
1. Entra al último build verde de **MicroservicioBackend** → en el menú izquierdo, **Tests** o **Test Result**.
2. **Debe verse:** `65 tests`, `0 failures`.
3. Repite en **MicroservicioFrontend**: `49 tests`, `0 failures`.

📸 `C12a_tests-backend.png`, `C12b_tests-frontend.png`

### C13 — SonarQube *Overview* (Quality Gate Passed, 100 %)
1. Entra a SonarQube → **Projects**.
2. Abre **Admin Proyectos Backend**. Captura la pantalla *Overview*: **Quality Gate: Passed**, **Coverage 100 %**, calificaciones de seguridad, confiabilidad y mantenibilidad.
3. Repite con **Admin Proyectos Frontend**.

📸 `C13a_sonar-backend.png`, `C13b_sonar-frontend.png`

### C14 — Salida de Semgrep
1. En Jenkins, abre el último build verde de **MicroservicioBackend**.
2. En la página del build, busca **Build Artifacts** → `reportes/` → clic en **`semgrep-backend.txt`**.
3. **Debe verse:** `1 Code Finding` con `spring-actuator-dangerous-endpoints-enabled`.
4. Alternativa: **Console Output** → busca (**Ctrl + F**) `Scan Summary` y captura ese bloque.

📸 `C14_semgrep.png`

### C15 — Salida de Trivy
1. Mismo build → **Build Artifacts** → `reportes/` → **`trivy-backend.txt`** (y luego el de frontend).
2. **Debe verse:** la tabla de Trivy con el total de vulnerabilidades HIGH/CRITICAL, o el mensaje de que no hay hallazgos.
3. **Anota los números** en la sección 7.2 del informe (fila *Trivy*).

📸 `C15_trivy.png`

### C30 — Historial de PRs #1–#14 en GitHub
1. Abre: https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto/pulls?q=is%3Apr+is%3Aclosed
2. **Debe verse:** la lista de PRs cerrados con el ícono morado de *Merged*, del #1 al #14, con sus títulos.

📸 `C30_github-prs.png`

---

## Bloque D — Monitoreo (C16–C24)

### C16 — Prometheus *Targets* (2/2 UP)
1. Abre https://prometheus-production-4d1c2021.up.railway.app/targets
2. **Debe verse:** `railway-api-gestor-backend (1/1 up)` y `railway-web-gestor-frontend (1/1 up)`, con estado **UP** en verde.

📸 `C16_prometheus-targets.png`

### C17 — Dashboard de Grafana completo
1. Abre Grafana → **Dashboards** → **Admin-Proyectos (Railway Cloud)**.
2. Arriba a la derecha: **Last 15 minutes** y refresco **5s**.
3. Reduce el zoom del navegador (**Ctrl + −**) hasta que se vean los 10 paneles.

📸 `C17_grafana-dashboard.png`

### C18 — Railway *Deploy Logs* del backend
1. Railway → **api-gestor-backend** → **Deployments** → clic en el deployment activo → pestaña **Deploy Logs**.
2. Sube hasta el arranque, donde aparece el logo de **Spring Boot (v3.2.5)** y `Started Ejercicio5MyApiGestorApplication`.

📸 `C18_railway-logs.png`

### C19–C24 — Ciclo de la alerta (Inactive → Pending → Firing → recuperación)
Hazlo con calma; dura unos 5 minutos. Ten tres pestañas abiertas: **Prometheus /alerts**, **Grafana** (dashboard) y **Railway**.

| # | Haz esto | Captura |
|---|---|---|
| C19 | Prometheus `/alerts`: las 3 reglas en verde, **Inactive (3)** | `C19_alertas-inactive.png` |
| — | Railway → **web-gestor-frontend → Deployments** → en el deployment activo, **⋮ → Remove** | — |
| C20 | Espera ~15–30 s y recarga `/alerts` (**F5**): `MicroservicioCaido` en amarillo **PENDING** | `C20_alerta-pending.png` |
| C21 | Espera ~30 s más y recarga: en rojo **FIRING** | `C21_alerta-firing.png` |
| C22 | Grafana: frontend en **DOWN** (rojo), contador de alertas en **1** y la tabla con el detalle | `C22_grafana-down.png` |
| — | Railway → **web-gestor-frontend → Deployments** → el último deployment *Removed* o *Success* → **⋮ → Redeploy**. Espera ~2 min | — |
| C23 | Prometheus `/alerts` (**F5**): de nuevo **Inactive (3)** | `C23_alerta-resuelta.png` |
| C24 | Grafana: los 2 servicios **UP (ONLINE)** y el contador en **0** | `C24_grafana-recuperado.png` |

**Si el frontend no vuelve:** Railway → web-gestor-frontend → **Deployments** → busca el último que diga *Success* → **⋮ → Redeploy**.

---

## Bloque E — Rendimiento (C25–C28)

### C25 — Terminal de k6 (umbrales ✓)
1. Abre Grafana en el dashboard con **Last 5 minutes** (servirá para C27).
2. En PowerShell:
   ```powershell
   cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos"
   ```
   ```powershell
   k6 run -e FRONTEND_URL=https://web-gestor-frontend-production.up.railway.app -e BACKEND_URL=https://api-gestor-backend-production.up.railway.app performance/k6-load-test.js
   ```
3. Espera los 50 s. **Debe verse:** la sección **THRESHOLDS** con todas las ✓ y **TOTAL RESULTS** con `checks_succeeded 100%` y `http_req_failed 0.00%`.
4. Maximiza la ventana para que quepa todo el resumen.

📸 `C25_k6-terminal.png`

### C26 — `performance/k6-report.html`
1. En el Explorador de archivos abre `admin-proyectos\performance\k6-report.html` (doble clic; se abre en el navegador).
2. Captura la vista principal con las gráficas de usuarios virtuales, peticiones por segundo y duración.

Si no existe el archivo, genera uno nuevo:
```powershell
$env:K6_WEB_DASHBOARD="true"; $env:K6_WEB_DASHBOARD_EXPORT="performance/k6-report.html"; k6 run -e FRONTEND_URL=https://web-gestor-frontend-production.up.railway.app -e BACKEND_URL=https://api-gestor-backend-production.up.railway.app performance/k6-load-test.js
```
📸 `C26_k6-report.png`

### C27 — Grafana durante k6 (pico de RPS, p95)
Durante la corrida de C25, entre los segundos 35 y 45, captura Grafana: **Tasa de Peticiones** subiendo, **Latencia p95** muy por debajo de la línea roja de 800 ms y **Errores 5xx** en 0 %. Si no alcanzaste, captura justo al terminar k6: el "monte" queda dibujado varios minutos.

📸 `C27_grafana-k6.png`

### C28 — Railway → *Metrics* del backend durante la prueba
1. Railway → **api-gestor-backend** → pestaña **Metrics**.
2. Elige el rango **1h** (arriba a la derecha de las gráficas).
3. **Debe verse:** el pequeño pico de **CPU** y de **Network** a la hora en que corriste k6.

📸 `C28_railway-metrics.png`

---

## Checklist final de capturas

| ID | ¿Lista? | | ID | ¿Lista? |
|---|---|---|---|---|
| C1 state previo | ☐ | | C16 Targets | ☐ |
| C2 init/validate | ☐ | | C17 Grafana | ☐ |
| C3 plan import | ☐ | | C18 Logs Railway | ☐ |
| C4 apply / state list | ☐ | | C19 Inactive | ☐ |
| C5 plan No changes | ☐ | | C20 Pending | ☐ |
| C6 Ansible ok=17 | ☐ | | C21 Firing | ☐ |
| C7 health backend | ☐ | | C22 Grafana DOWN | ☐ |
| C8 frontend (3) | ☐ | | C23 Inactive otra vez | ☐ |
| C9 MySQL Data | ☐ | | C24 Grafana UP | ☐ |
| C10 Jenkins backend | ☐ | | C25 k6 terminal | ☐ |
| C11 Jenkins frontend | ☐ | | C26 k6 report | ☐ |
| C12 Test Result | ☐ | | C27 Grafana con k6 | ☐ |
| C13 SonarQube | ☐ | | C28 Railway Metrics | ☐ |
| C14 Semgrep | ☐ | | C29 Railway 8 servicios | ☐ |
| C15 Trivy | ☐ | | C30 PRs GitHub | ☐ |

Al terminar: en el Word, clic derecho sobre el índice → **Actualizar campo → Actualizar toda la tabla**, y luego **Archivo → Exportar → PDF**.
