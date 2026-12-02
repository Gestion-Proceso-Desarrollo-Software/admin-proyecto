# Guion de la demostración en vivo — Proyecto integrador Unidad III

**Duración:** 15 minutos · **Fecha:** viernes 4 de diciembre de 2026

Este guion te dice, momento por momento, **qué mostrar en pantalla** y **qué decir**. No tienes que memorizarlo palabra por palabra: entiende la idea de cada bloque y dila con tus palabras.

**Cómo leer este guion:**
- 🖥️ **PANTALLA:** lo que debe verse proyectado y lo que haces con el mouse.
- 🗣️ **DICES:** frases sugeridas. Lo que está entre corchetes `[ ]` son datos que señalas en pantalla.
- 💡 **TIP:** consejos de presentación.
- 🎯 **RÚBRICA:** el criterio que estás cubriendo, para que el profesor lo note.

---

## Antes de empezar: cómo pararte y moverte

- **Si presentas sola:** ponte **a un lado de la pantalla**, mirando al profesor, con el mouse o laptop a la mano. Habla hacia él, no hacia la pantalla. Cuando señales algo, mira la pantalla un segundo y regresa la vista.
- **Si son dos personas:** una **opera** (mouse y teclado) y la otra **narra** a un lado de la pantalla. Quien narra da la indicación ("muéstranos Jenkins, por favor") y quien opera solo hace clic. Así nadie habla de espaldas.
- **Ritmo:** cada bloque sigue la misma estructura: **"Aquí ven X → esto lo hicimos así → esta es la evidencia"**. El profesor evalúa *funcionamiento real*, así que **muestra antes de explicar**.
- **Si te interrumpen con una pregunta:** responde corto (2–3 frases) y regresa: *"…y eso lo pueden ver justo aquí, que es lo siguiente que les iba a mostrar."* Las respuestas largas están en el manual (`docs/MANUAL_CONEXION_COMPONENTES_RAILWAY.md`, sección 8).

### Preparación (30 minutos antes, sin proyector)
1. **PowerShell 1:** `cd …\admin-proyectos\iac\terraform`, define `$env:TF_VAR_railway_token = "…"` y luego `Clear-Host`. **El token nunca debe aparecer proyectado.**
2. **PowerShell 2:** `cd …\admin-proyectos` (para k6).
3. **WSL:** `cd "/mnt/c/…/admin-proyectos/iac/ansible"`.
4. Abre estas pestañas en el navegador, en este orden:

   | # | Pestaña |
   |---|---|
   | 1 | Informe (Figura 1) |
   | 2 | Railway |
   | 3 | Frontend `/login` |
   | 4 | Backend `/actuator/health` |
   | 5 | Jenkins |
   | 6 | SonarQube |
   | 7 | Prometheus `/alerts` |
   | 8 | Grafana |
   | 9 | GitHub (PRs cerrados) |

5. Abre el frontend y Grafana una vez para que carguen rápido. Silencia las notificaciones de la PC y del celular.

---

## Bloque 0 · Apertura (0:00 – 1:00)

🖥️ **PANTALLA:**
1. Pestaña **Jenkins** → job **MicroservicioBackend** → **Build with Parameters → Build**. Hazlo *antes* de empezar a hablar: tardará ~4 min y lo veremos terminado en el bloque 4.
2. Cambia a la pestaña del **informe** con la **Figura 1** (diagrama de arquitectura).

🗣️ **DICES:**
> "Buenos días. Les voy a presentar el circuito DevOps completo de nuestro proyecto *admin-proyectos*: un gestor de proyectos con un frontend y un backend en Spring Boot y una base de datos MySQL.
>
> Acabo de lanzar el pipeline de Jenkins para que lo veamos terminar en vivo más adelante.
>
> En este diagrama está todo el flujo. **Aquí** el desarrollador sube su cambio a **GitHub**. **Railway**, que es nuestra nube, detecta el cambio y redespliega solo el servicio que cambió. En paralelo, **Jenkins** compila, ejecuta las pruebas y pasa los análisis de calidad y seguridad. **Aquí abajo**, Prometheus vigila los servicios y Grafana lo muestra. Y **a la derecha**, Terraform y Ansible: toda esta infraestructura está escrita como código."

💡 **TIP:** recorre el diagrama con el puntero de arriba abajo mientras hablas. No leas las cajas: di para qué sirve cada zona.
🎯 **RÚBRICA:** Arquitectura DevOps (6 %): diagrama, conexiones, flujo y justificación.

---

## Bloque 1 · La nube: Railway (1:00 – 3:00)

🖥️ **PANTALLA:**
1. Pestaña **Railway**, vista del proyecto con las 8 tarjetas.
2. Señala con el mouse los grupos: aplicación, calidad y monitoreo.
3. Clic en **api-gestor-backend → Variables** (deben verse como `*******`).
4. Cierra el panel y señala los **volúmenes** bajo MySQL, sonar-db y Jenkins.

🗣️ **DICES:**
> "Aquí está todo desplegado en **Railway**: son **8 servicios**, todos en *Online*. Tenemos:
> - el **frontend**, el **backend** y su base de datos **MySQL**;
> - **Jenkins**, **SonarQube** y su base de datos para la calidad;
> - **Prometheus** y **Grafana** para el monitoreo.
>
> Elegimos Railway porque construye cada servicio directamente desde su `Dockerfile` en GitHub. Además nos da una red privada entre servicios, HTTPS automático y un *healthcheck*: si la versión nueva no responde sano, no la publica.
>
> Aquí ven las variables del backend. **No hay ninguna contraseña escrita**: usamos *referencias* como `${{MySQL.MYSQLPASSWORD}}`, y Railway inyecta el valor real. Así ningún secreto vive en el código.
>
> Y aquí abajo están los **volúmenes**: MySQL, la base de datos de SonarQube y Jenkins guardan sus datos aquí, para no perderlos cuando se redespliegan. Eso lo aprendimos por las malas: está en nuestra bitácora."

💡 **TIP:** **nunca** hagas clic en el 👁 de una variable. Si el profesor pide ver un valor: *"Por seguridad no lo mostramos; vive solo en Railway y el repositorio no lo contiene."*
🎯 **RÚBRICA:** Despliegue cloud (8 %).

---

## Bloque 2 · La aplicación funcionando de punta a punta (3:00 – 5:00)

🖥️ **PANTALLA:**
1. Pestaña **Frontend** → inicia sesión.
2. Crea un proyecto llamado `Demo en vivo 4-dic`.
3. Ábrelo, crea una tarea y agrega un comentario.
4. Cambia a **Railway → MySQL → Data → tabla `proyectos`** y recarga: aparece la fila.
5. Pestaña **Backend `/actuator/health`**: señala `"db":{"status":"UP"}`.

🗣️ **DICES:**
> "Ahora la aplicación real. Inicio sesión… creo un proyecto que se llama *Demo en vivo*… le agrego una tarea y un comentario.
>
> Lo importante es **cómo viaja esto**: el navegador solo habla con el **frontend**. El frontend llama al **backend** por la red privada de Railway, y el backend guarda en **MySQL**. A esto se le llama patrón *Backend for Frontend*: el backend nunca queda expuesto al navegador.
>
> Y aquí está la prueba: en la base de datos **aparece la fila que acabo de crear**.
>
> Además, cada servicio expone su estado. Aquí el backend dice `UP` y su base de datos también `UP`. Ese mismo endpoint lo usa Railway como *healthcheck*."

💡 **TIP:** si la página tarda, no te quedes callada: *"Mientras carga, les comento que…"* y adelanta lo de `/actuator/health`.
🎯 **RÚBRICA:** Frontend, backend y base de datos operativos e integrados (8 %).

---

## Bloque 3 · Infraestructura como Código (5:00 – 7:30)

🖥️ **PANTALLA:**
1. Abre en el editor `iac/terraform/railway.tf` y muestra el bloque `railway_service "backend"` y su `railway_variable_collection`.
2. Abre `imports.tf` y muestra un bloque `import`.
3. **PowerShell 1** (ya tiene el token): `terraform plan` → **No changes**.
4. **WSL:** `ansible-playbook -i inventory.ini playbook-verify-cloud.yml` → espera ~30 s → **ok=17 failed=0**.

🗣️ **DICES:**
> "Todo lo que vieron en Railway está **escrito como código**. En este archivo, `railway.tf`, están los 8 servicios con:
> - de dónde se construyen;
> - en qué región corren;
> - su política de reinicio y sus volúmenes;
> - sus variables, todas por referencia, sin contraseñas.
>
> Algo interesante: algunos servicios los habíamos creado antes desde el panel. En lugar de borrarlos y recrearlos, usamos estos bloques `import` para que Terraform los **adoptara** sin perder datos.
>
> Ahora ejecuto `terraform plan`, que compara el código con lo que está realmente en la nube… y dice **'No changes'**: la infraestructura es **exactamente** lo que dice el código. Eso es la reproducibilidad.
>
> Terraform y Ansible hacen cosas distintas. **Terraform aprovisiona**: decide qué existe y cómo está configurado. **Ansible verifica y configura**. Este *playbook* revisa 17 puntos del circuito: que el backend y MySQL estén arriba, que el frontend reciba datos reales del backend, que Prometheus vea todos sus targets, que Grafana, SonarQube y Jenkins respondan…
>
> …y aquí está: **17 ok, 0 fallas**."

💡 **TIP:** mientras corre Ansible (30 s), explica las tareas señalándolas conforme aparecen en verde.
💡 **TIP:** si el plan saliera con cambios, **no apliques**. Di: *"Justo para esto sirve el plan: detecta que alguien cambió algo a mano. Antes de aplicar se revisa."* Y muestra la captura C5.
🎯 **RÚBRICA:** Infraestructura como Código (12 %): código versionado, automatización, ejecución y reproducibilidad.

---

## Bloque 4 · CI/CD, calidad y seguridad (7:30 – 10:00)

🖥️ **PANTALLA:**
1. Pestaña **Jenkins** → **MicroservicioBackend**: el build que lanzaste al inicio, ya en verde (*Stage View*).
2. Entra al build → **Tests**: 65 pruebas, 0 fallas.
3. **Build Artifacts** → `reportes/semgrep-backend.txt`.
4. Pestaña **SonarQube** → **Admin Proyectos Backend**: Quality Gate **Passed**, Coverage **100 %**.

🗣️ **DICES:**
> "Este es el pipeline que lancé al empezar, y ya terminó **en verde**. Tiene 6 etapas:
> 1. verifica el entorno: Java 21, Maven, Semgrep y Trivy;
> 2. compila y corre las pruebas: **65 en el backend y 49 en el frontend**, todas pasan;
> 3. **JaCoCo** mide la cobertura, y si un solo método queda sin probar, **el build falla**: tenemos el **100 %**;
> 4. manda el código a **SonarQube**, y si no pasa el *Quality Gate*, el build también falla;
> 5. **Semgrep** busca vulnerabilidades en el código con reglas OWASP;
> 6. **Trivy** revisa las dependencias y busca secretos, y al final un *smoke test* comprueba que lo desplegado en Railway responde.
>
> El despliegue continuo lo hace Railway: cada vez que algo entra a `main`, redespliega solo el servicio que cambió. Jenkins funciona como la **compuerta de calidad**.
>
> Aquí Semgrep encontró un hallazgo: dice que tenemos endpoints de Actuator expuestos. Lo **clasificamos como riesgo aceptado**: solo exponemos `health` y `prometheus`, que los necesitan Railway y el monitoreo, y no exponemos los peligrosos como `env` o `heapdump`.
>
> Y aquí SonarQube: **Quality Gate aprobado y 100 % de cobertura**."

💡 **TIP:** si el build aún no termina, muestra el **build anterior en verde** y di: *"El que lancé va por la etapa de SonarQube; este es el de hace un rato, idéntico."*
💡 **TIP:** si preguntan por la **D en seguridad** del backend: *"El Quality Gate evalúa el código nuevo; esos 18 issues son del código heredado y están clasificados en el informe como siguiente paso."*
🎯 **RÚBRICA:** CI/CD, calidad y seguridad (10 %): pipeline, compilación, pruebas, análisis de código y SAST.

---

## Bloque 5 · Monitoreo y una falla en vivo (10:00 – 13:00)

🖥️ **PANTALLA:**
1. Pestaña **Prometheus `/alerts`**: las 3 reglas en verde (**Inactive**).
2. Pestaña **Railway** → **web-gestor-frontend → Deployments** → ⋮ → **Remove**.
3. Pestaña **Grafana**: muestra el dashboard mientras esperas.
4. Regresa a **Prometheus** y recarga (F5): **PENDING** (amarillo) y luego **FIRING** (rojo).
5. **Grafana**: frontend en **DOWN** y contador en **1**.
6. **Railway** → **Redeploy** del frontend.

🗣️ **DICES:**
> "Prometheus revisa cada **15 segundos** las métricas de los dos microservicios. Tenemos **3 alertas**:
> - servicio caído;
> - latencia p95 mayor a 800 milisegundos;
> - más de 5 % de errores 5xx.
>
> Ahora mismo las tres están en verde.
>
> Les voy a **simular una caída**: apago el frontend desde Railway.
>
> Mientras la alerta reacciona, aquí está Grafana: disponibilidad, CPU, memoria de la JVM, conexiones a la base de datos, peticiones por segundo, la latencia p95 con su límite de 800 ms en rojo y la tasa de errores. Este tablero también es código: si Grafana se reinstala, el dashboard se carga solo desde el repositorio.
>
> …Regreso a Prometheus: la alerta pasó a **PENDING**. Espera 30 segundos para confirmar que no es un falso positivo… y ahora está en **FIRING**, crítica. Y Grafana ya marca el frontend en **DOWN**, con una alerta activa.
>
> Ahora lo redespliego… en un par de minutos vuelve y la alerta se resuelve sola."

💡 **TIP:** el Redeploy tarda ~2 min. **No esperes en silencio**: pasa al bloque 6 y al final regresa a mostrar que todo está en verde.
💡 **TIP:** los **logs** se muestran en Railway: *"Aquí, en Deploy Logs, vemos el arranque y los errores de cada servicio."*
🎯 **RÚBRICA:** Monitoreo y observabilidad (7 %): métricas, registros, tablero y alertas.

---

## Bloque 6 · Prueba de rendimiento (13:00 – 14:00)

🖥️ **PANTALLA:**
1. **PowerShell 2:** ejecuta k6.
   ```powershell
   k6 run -e FRONTEND_URL=https://web-gestor-frontend-production.up.railway.app -e BACKEND_URL=https://api-gestor-backend-production.up.railway.app performance/k6-load-test.js
   ```
2. Pon Grafana al lado mientras corre (50 s).
3. Al terminar, señala **THRESHOLDS** con sus ✓.

🗣️ **DICES:**
> "Para terminar, una prueba de carga **controlada** con k6, solo contra nuestros servicios: sube hasta **20 usuarios simultáneos** durante 50 segundos y consulta proyectos, usuarios y tareas.
>
> Definimos los objetivos antes de probar: que el 95 % de las peticiones tarde menos de 800 ms y que haya menos de 2 % de errores.
>
> En Grafana se ve subir el tráfico… y el resultado: **p95 de alrededor de 98 milisegundos**, 8 veces mejor que el objetivo, y **0 % de errores**. La repetimos dos veces y salió prácticamente igual.
>
> Analizándolo, casi todo ese tiempo es la red entre aquí y el servidor en Estados Unidos: el servidor procesa cada petición en unos 20 ms."

💡 **TIP:** si el frontend aún no vuelve del bloque 5, k6 marcará fallas en `/login`. Dilo con naturalidad: *"El frontend sigue levantándose de la simulación; por eso fallan esas peticiones. Aquí están los resultados de la corrida de ayer."* Y muestra C25.
🎯 **RÚBRICA:** Evaluación del rendimiento (7 %): carga, latencia, p95, throughput y errores.

---

## Bloque 7 · Bitácora y cierre (14:00 – 15:00)

🖥️ **PANTALLA:**
1. Regresa a **Prometheus**: todo **Inactive** otra vez. **Grafana**: frontend **UP**.
2. Informe → sección **10. Bitácora** (o pestaña de **GitHub** con los PRs cerrados).

🗣️ **DICES:**
> "Como ven, el frontend ya volvió y la alerta se resolvió sola.
>
> Durante el proyecto documentamos **23 incidencias reales**, cada una con evidencia, diagnóstico, corrección y su *pull request*. Les cuento dos rápido:
>
> - **Primera:** el disco de Jenkins se llenó. El repositorio pesa unos 2 GB por las imágenes del frontend, y Jenkins guardaba varias copias. Lo diagnosticamos carpeta por carpeta y lo resolvimos clonando solo el último commit y borrando el espacio de trabajo al terminar cada build.
> - **Segunda, y la que más nos enseñó:** antes de aplicar Terraform, el `plan` nos mostró que iba a cambiar la contraseña con la que SonarQube se conecta a su base de datos. La comparamos, era distinta, y si la aplicábamos lo dejábamos sin acceso. Corregimos el código **antes** de tocar la nube. Para eso sirve la infraestructura como código.
>
> En resumen: el circuito está **automatizado, verificado y documentado**. Desde un `git push` hasta el monitoreo, con calidad y seguridad en medio. ¿Tienen alguna pregunta?"

🎯 **RÚBRICA:** Informe técnico (5 %) y Demostración y defensa (5 %): incidencias, fallos y soluciones.

---

## Frases útiles para cualquier momento

| Situación | Qué decir |
|---|---|
| Algo tarda en cargar | "Mientras carga, les explico qué vamos a ver…" |
| Algo falla en vivo | "Esto también es parte de DevOps: vamos a ver qué dice el log." Y abre Railway → Deploy Logs o el Console Output de Jenkins. |
| Te preguntan algo que no sabes | "Esa parte no la profundizamos. Lo que sí hicimos fue… y lo pueden ver aquí." |
| Te piden un secreto | "Por seguridad vive solo en Railway o en las credenciales de Jenkins; el repositorio no lo contiene." |
| Se acaba el tiempo | Salta al bloque 7 y di: "Tenemos todo documentado con capturas en el informe, sección X." |
| Preguntan "¿por qué así?" | Responde con el **problema que resuelve**, no con el nombre de la herramienta. |

## Errores que debes evitar
- ❌ Leer la pantalla en voz alta. ✅ Señala y explica el *para qué*.
- ❌ Dar la espalda al profesor. ✅ Párate a un lado y voltea solo para señalar.
- ❌ Esperar en silencio a que algo cargue. ✅ Adelanta la explicación del siguiente punto.
- ❌ Mostrar el token o abrir el 👁 de una variable. ✅ Prepara el token antes de proyectar y usa `Clear-Host`.
- ❌ Correr los dos pipelines de Jenkins a la vez. ✅ Uno a la vez: el disco es de 5 GB.
- ❌ Decir "no sé por qué funciona". ✅ Todo lo que se hizo tiene su razón en el informe y en los PRs.
