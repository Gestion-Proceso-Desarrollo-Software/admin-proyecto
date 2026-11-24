# Guía Maestra del Proyecto Integrador (Unidad III): Ciclo DevOps + IaC + Cloud

Este documento ha sido diseñado para que **domines al 100% qué se va a hacer en tu proyecto `admin-proyectos`, por qué se hace así y cómo explicarlo**, combinando una **explicación simple (con analogías reales)** y una **explicación técnica (de nivel Ingeniería/Arquitectura)** para tu defensa presencial.

---

## 1. El Panorama General: ¿Qué tenemos hoy y a dónde vamos?

### Explicación Simple
Hoy tu proyecto (`Ejercicio5MyAPIGestor` y `Ejercicio5Cliente`) funciona como dos programas que solo saben vivir en tu computadora: el Frontend busca al Backend en `"http://localhost:8081"` y el Backend busca la base de datos en `"localhost:3306"` con usuario `root` y contraseña `linux`. Si subes eso a Internet (a la nube de **Railway**), **nada va a funcionar**, porque en la nube cada servicio vive en su propia caja (contenedor) y `"localhost"` significa *"buscar dentro de mi propia caja"*.

Lo que vamos a hacer es convertir tu proyecto en un sistema **Cloud-Native (nativo de la nube)** con un circuito automatizado (**DevOps**):
1. **Preparar el código** para que funcione tanto en tu PC como en Railway sin cambiar ni una línea después.
2. **Empaquetarlo en cajas ligeras (Docker)** listas para subir a Internet.
3. **Automatizar la creación de la nube y su configuración (Terraform + Ansible)** para no hacer todo a mano.
4. **Conectar una línea de ensamblaje automática (Jenkins)** que pruebe el código, revise su calidad/seguridad y lo despliegue solo.
5. **Ponerle cámaras y sensores (Prometheus + Grafana)** y hacerle una **prueba de resistencia (k6)**.

### Explicación Técnica
Aplicaremos la metodología **The Twelve-Factor App** (específicamente el *Factor III: Configuración en el entorno*) sobre los dos microservicios en **Java 21 / Spring Boot 3.2.5**. Integraremos instrumentación de telemetría con **Spring Boot Actuator** y **Micrometer Prometheus**, contenerización **Multi-Stage con Alpine Linux**, aprovisionamiento declarativo con **Terraform**, gestión de configuración y *smoke testing* con **Ansible**, un pipeline **CI/CD declarativo en Jenkins** (con JUnit 5, JaCoCo al 100%, SonarQube SAST y Trivy SCA/Secrets), observabilidad con **Prometheus + Grafana** y pruebas de carga con **k6**.

```mermaid
flowchart LR
    A["1. Refactor Cloud-Native\n(Variables + Actuator)"] --> B["2. Docker Multi-Stage\n+ Railway Config"]
    B --> C["3. IaC: Terraform\n+ Ansible"]
    C --> D["4. Pipeline CI/CD\n(Jenkins + Sonar + Trivy)"]
    D --> E["5. Monitoreo\n(Prometheus + Grafana)"]
    E --> F["6. Pruebas de Carga\n(k6 SLO p95 < 800ms)"]
```

---

## 2. Desglose Etapa por Etapa (Simple vs. Técnico)

---

### ETAPA 1: Refactorización Cloud-Native y Observabilidad en tus Microservicios

#### ¿Qué vamos a hacer?
1. Quitar las contraseñas fijas y los puertos fijos de los dos archivos `application.properties`.
2. Quitar las 18 veces que aparece `"http://localhost:8081"` dentro de `GestorController.java`.
3. Agregar 2 librerías en ambos `pom.xml` (`actuator` y `micrometer-registry-prometheus`).

#### Explicación Simple (Para entenderlo fácil)
- **Variables con plan de respaldo (*Fallback*):** En lugar de escribir `server.port=8081`, escribiremos `server.port=${PORT:8081}`. Eso en español significa: *"Si estás en Railway y la nube te da una variable llamada `PORT`, úsala; pero si estás en mi laptop o en Jenkins y nadie te da `PORT`, usa `8081` por defecto"*. Así **nunca se rompen tus pruebas locales**.
- **Los sensores médicos (`Actuator` + `Prometheus`):** Agregar esas dos dependencias en el `pom.xml` es como ponerle un monitor cardíaco a tus microservicios. Automáticamente se crean dos rutas nuevas:
  - `/actuator/health`: Responde `{"status": "UP"}` (sirve para que Railway sepa que tu app está viva).
  - `/actuator/prometheus`: Escupe estadísticas en tiempo real (cuánta memoria RAM usa Java, cuántas peticiones por segundo llegan, cuánto tardan).

#### Explicación Técnica (Para decirle al profesor)
- **Externalización de configuración:** Se parametrizan `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD`, `PORT` y `BACKEND_URL` mediante *Property Placeholders* de Spring Boot con valores por defecto (`${ENV_VAR:default}`).
- **Inyección segura en `GestorController` sin romper JaCoCo (`-Pcobertura-100`):**
  - Tus pruebas unitarias en `GestorControllerTest.java` no levantan Spring completo, sino que hacen `new GestorController(restTemplate)` con `MockMvcBuilders.standaloneSetup(...)`.
  - Si solo pusiéramos `@Value("${backend.url}") private String backendUrl;` sin darle un valor inicial en Java, en los tests valdría `null` y fallarían las 25 pruebas. Y si creáramos un segundo constructor, JaCoCo bajaría de 100% a 96% porque un constructor quedaría sin usar en el test.
  - Por eso declaramos:
    ```java
    @Value("${backend.url:http://localhost:8081}")
    private String backendUrl = "http://localhost:8081";
    ```
    Así funciona en los tests sin Spring (`http://localhost:8081`), mantiene el **100% de cobertura en JaCoCo**, y cuando corre en Railway con Spring Boot, `@Value` lo reemplaza por la URL real del Backend en la nube.

---

### ETAPA 2: Contenedorización (`Dockerfile`) y Despliegue en Railway (8%)

#### ¿Qué vamos a hacer?
1. Crear un `Dockerfile` en `Ejercicio5MyAPIGestor/` y otro en `Ejercicio5Cliente/`.
2. Crear un `railway.json` en cada microservicio.
3. Configurar los 3 servicios en Railway (Base de Datos MariaDB/MySQL, Backend y Frontend).

#### Explicación Simple (Para entenderlo fácil)
- **¿Qué es un `Dockerfile` Multi-Stage (de dos etapas)?**
  Imagina que vas a hornear un pastel para venderlo:
  - En la **Etapa 1 (La Cocina / `builder`)**, tienes harina, cáscaras de huevo, batidora y moldes sucios (eso es el **JDK 21** y Maven con todas las carpetas de código fuente). Ahí cocinas el archivo final `.jar`.
  - En la **Etapa 2 (La Caja de Entrega / `runtime`)**, no le entregas al cliente la cocina sucia ni la batidora; solo pasas el pastel terminado (`app.jar`) a una caja limpia y ligera (**JRE 21 Alpine**). Eso hace que tu contenedor pese menos de la mitad, arranque más rápido en Railway y sea mucho más seguro.
- **¿Qué hace `railway.json`?** Es una hoja de instrucciones para Railway que le dice: *"Construye este servicio usando mi `Dockerfile` y antes de darle paso a los usuarios, revisa `/actuator/health` para confirmar que arrancó bien"*.

#### Explicación Técnica (Para decirle al profesor)
- Se implementan contenedores **Multi-Stage Build** basados en `eclipse-temurin:21-jdk-alpine` (compilación con caché de capas Maven `./mvnw dependency:go-offline`) y `eclipse-temurin:21-jre-alpine` (ejecución).
- **Hardening de Seguridad:** Se crea un grupo y usuario sin privilegios (`USER spring:spring`) para evitar la ejecución como `root` dentro del contenedor (mitigando vulnerabilidades reportadas por Trivy), y se añaden flags de JVM para contenedores (`-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0`) para evitar muertes por exceso de memoria (*OOMKilled*) en Railway.

---

### ETAPA 3: Infraestructura como Código - Terraform + Ansible (12%)

#### ¿Qué vamos a hacer?
1. Crear la carpeta `iac/terraform/` con 4 archivos (`providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`).
2. Crear la carpeta `iac/ansible/` con 3 archivos (`inventory.ini`, `playbook-infra.yml`, `playbook-verify-cloud.yml`).

#### Explicación Simple (La mejor analogía para no confundirlos nunca)
Imagina que vas a abrir un restaurante:
- **Terraform es el Arquitecto/Constructor del edificio:** Tú le das un plano (`main.tf`) que dice *"Quiero un proyecto en Railway con 3 cuartos: uno para la base de datos MariaDB, uno para el Backend y uno para el Frontend, conectados con estas tuberías (variables de entorno)"*. Terraform construye exactamente eso y guarda un registro (`terraform.tfstate`) de lo que construyó.
- **Ansible es el Gerente de Operaciones:** Una vez que el edificio ya existe, entra Ansible siguiendo una lista de pasos (`playbooks`):
  1. Enciende las cámaras de vigilancia locales (levanta Prometheus y Grafana con Docker).
  2. Mete los muebles y datos iniciales a la base de datos (importa tu archivo `dump-dbgestor-202406261453.sql`).
  3. Hace una inspección de apertura (*Smoke Tests*): toca la puerta del Backend (`/actuator/health` y `/buscarProyectos`) y del Frontend (`/login`) en Railway para comprobar que todo responde `HTTP 200 OK`.

#### Explicación Técnica (Para decirle al profesor)
- **Terraform (Aprovisionamiento Declarativo):** Define el *estado deseado* de la infraestructura en Railway mediante el proveedor `railway`, gestionando la creación del proyecto, los 3 servicios y la inyección declarativa de variables de entorno sin intervención manual en la consola web.
- **Ansible (Gestión de Configuración y Verificación Procedural Idempotente):** Opera sin agentes (*agentless*) para orquestar el stack local de monitoreo (`docker-compose.monitoring.yml`), la hidratación idempotente del esquema SQL y las pruebas de humo (*smoke tests*) automatizadas mediante el módulo `ansible.builtin.uri` con reintentos y aserciones sobre el payload JSON de `/actuator/health`.

---

### ETAPA 4: Pipeline CI/CD Completo en Jenkins (`Jenkinsfile`) (10%)

#### ¿Qué vamos a hacer?
Crear o actualizar el `Jenkinsfile` en la raíz del proyecto con 7 etapas automatizadas.

#### Explicación Simple (Para entenderlo fácil)
El `Jenkinsfile` es un robot inspector de calidad que trabaja cada vez que haces un cambio en el código:
1. **Etapa 1 (Checkout):** Descarga tu código más reciente de Git.
2. **Etapa 2 (Unit Tests & JaCoCo 100%):** Corre en paralelo las pruebas de `Ejercicio5MyAPIGestor` y `Ejercicio5Cliente`. Si un solo método no tiene prueba unitaria, el perfil `-Pcobertura-100` detiene todo.
3. **Etapa 3 (SonarQube):** Revisa que el código esté limpio, sin *bugs*, sin código duplicado ni malas prácticas.
4. **Etapa 4 (Trivy Security Scan):** Es un antivirus/escáner de seguridad que revisa tus librerías de Maven, tus `Dockerfile` y busca que no hayas dejado contraseñas olvidadas en el código.
5. **Etapa 5 (Build Docker):** Empaqueta tus dos microservicios en imágenes Docker para comprobar que los `Dockerfile` compilan sin errores.
6. **Etapa 6 (Deploy to Railway):** Si las 5 etapas anteriores salieron en verde, usa la llave segura (`RAILWAY_TOKEN`) guardada en Jenkins y sube automáticamente ambos microservicios a Railway.
7. **Etapa 7 (Post-Deploy Smoke Test):** Espera a que Railway actualice y le pregunta a `/actuator/health` si ambos servicios quedaron vivos (`HTTP 200`).

#### Explicación Técnica (Para decirle al profesor)
Es un **Declarative Pipeline (Pipeline-as-Code)** que implementa prácticas **DevSecOps (Shift-Left Security)**:
- Ejecución paralela de `mvnw clean verify -Pcobertura-100` con publicación de reportes JUnit y artefactos JaCoCo.
- Análisis estático de código (**SAST**) con `sonar-maven-plugin` autenticado mediante `withCredentials`.
- Análisis de composición de software (**SCA**), secretos y configuración (`vuln,secret,misconfig`) con **Aqua Trivy** excluyendo directorios efímeros de compilación (`--skip-dirs "**/target/**,**/.m2/**"`).
- Despliegue continuo (**CD**) con el contenedor oficial `ghcr.io/railwayapp/cli` y validación de disponibilidad post-despliegue mediante sondeo HTTP con *retry loop*.

---

### ETAPA 5: Monitoreo y Observabilidad con Prometheus y Grafana (7%)

#### ¿Qué vamos a hacer?
Crear `docker-compose.monitoring.yml`, `monitoring/prometheus.yml` y `monitoring/alerts.yml`.

#### Explicación Simple (Para entenderlo fácil)
- **Prometheus (El Recolector con libreta):** Cada 15 segundos visita la dirección `https://tu-app.up.railway.app/actuator/prometheus`, copia todos los números (memoria usada, CPU, visitas, errores) y los guarda con fecha y hora. También revisa `alerts.yml`: si ve que `up == 0` (tu microservicio se cayó por más de 30 segundos) o que las peticiones tardan más de `0.8 segundos`, dispara una **alerta**.
- **Grafana (La Pantalla de Televisión):** Como los números de Prometheus son puro texto feo, Grafana se conecta a Prometheus y los dibuja en gráficas de colores en tiempo real (velocímetros de CPU, gráficas de memoria RAM de Java y peticiones por segundo).

#### Explicación Técnica (Para decirle al profesor)
Arquitectura de observabilidad basada en el modelo **Pull (Scraping)** sobre series temporales (**TSDB**):
- **Prometheus** recolecta métricas expuestas por Micrometer en formato OpenMetrics a través de HTTPS (`/actuator/prometheus`) con un `scrape_interval` de `15s`.
- Se definen reglas de alerta declarativas en PromQL: disponibilidad (`up == 0`) y violación de SLO de latencia en el percentil 95 (`histogram_quantile(0.95, sum(rate(http_server_requests_seconds_bucket[1m])) by (le, job)) > 0.8`).
- **Grafana** consume el Data Source de Prometheus para visualizar métricas de la JVM (`jvm_memory_used_bytes`), pool de conexiones JDBC (`hikaricp_connections_active`), CPU (`process_cpu_usage`) y tráfico HTTP (`http_server_requests_seconds_count`).

---

### ETAPA 6: Evaluación del Rendimiento con k6 (7%)

#### ¿Qué vamos a hacer?
Crear el script `performance/k6-load-test.js` que ataca de forma controlada tus rutas reales: `GET /login`, `POST /buscarProyectos`, `GET /buscarProyecto?id_proyecto=1`, `POST /buscarUsuarios` y `POST /getTarea`.

#### Explicación Simple (Para entenderlo fácil)
Probar la página haciendo clic tú solo en el navegador no demuestra que el sistema aguante en la vida real. **k6** es un simulador que crea **20 usuarios robots (Virtual Users - VUs)** entrando al mismo tiempo a tu página de login y consultando proyectos, tareas y usuarios durante 50 segundos seguidos.
Además, le ponemos **reglas para aprobar (`thresholds`)**:
1. Que **menos del 2%** de las peticiones fallen.
2. Que el **95% de las peticiones (`p(95)`)** respondan en **menos de 800 milisegundos (0.8 segundos)**.
Cuando corres k6 mientras tienes Grafana abierto, ves cómo las gráficas de Grafana suben en vivo mientras tu sistema soporta la carga.

#### Explicación Técnica (Para decirle al profesor)
Prueba de carga y estrés controlado (*Load & Stress Testing*) escrita en ES6 JavaScript para el motor **Grafana k6**:
- Modela un perfil de carga escalonado (*Ramp-up* a 5 VUs, meseta sostenida en 15 VUs, pico de estrés en 20 VUs y *Ramp-down* a 0 VUs) con *think time* (`sleep(1)`).
- Evalúa **SLIs/SLOs (Service Level Indicators / Objectives)** mediante `thresholds` automatizados sobre `http_req_duration` (`p(95)<800`, `p(99)<1500`), tasa de fallos `http_req_failed` (`rate<0.02`) y métricas personalizadas (`Trend` para `/buscarProyectos` y `Rate` para aserciones funcionales de negocio).

---

## 3. Mapa de Archivos Nuevos y Modificados en tu Proyecto

Para que tengas control total de tu repositorio, esto es exactamente lo que vamos a tocar o agregar:

| Archivo / Ruta | Acción | ¿Para qué sirve? |
| :--- | :--- | :--- |
| `Ejercicio5MyAPIGestor/src/main/resources/application.properties` | **Modificar** | Quitar credenciales fijas, usar variables de entorno (`PORT`, `SPRING_DATASOURCE_*`) y activar Actuator/Prometheus. |
| `Ejercicio5Cliente/src/main/resources/application.properties` | **Modificar** | Configurar `PORT`, `BACKEND_URL` y activar Actuator/Prometheus. |
| `Ejercicio5Cliente/src/main/java/com/mx/cbtis/controller/GestorController.java` | **Modificar** | Reemplazar los 18 `"http://localhost:8081"` por `backendUrl` inyectado con `@Value` sin romper `GestorControllerTest`. |
| `Ejercicio5MyAPIGestor/pom.xml` y `Ejercicio5Cliente/pom.xml` | **Modificar** | Agregar `spring-boot-starter-actuator` y `micrometer-registry-prometheus`. |
| `Ejercicio5MyAPIGestor/Dockerfile` y `Ejercicio5Cliente/Dockerfile` | **Crear** | Empaquetar ambos microservicios con Java 21 Multi-Stage (`jdk-alpine` -> `jre-alpine`). |
| `Ejercicio5MyAPIGestor/railway.json` y `Ejercicio5Cliente/railway.json` | **Crear** | Indicarle a Railway cómo construir los contenedores y verificar `/actuator/health`. |
| `iac/terraform/*.tf` (`providers.tf`, `variables.tf`, `main.tf`, `outputs.tf`) | **Crear** | Aprovisionar declarativamente el proyecto, servicios y variables en Railway con Terraform. |
| `iac/ansible/*` (`inventory.ini`, `playbook-infra.yml`, `playbook-verify-cloud.yml`) | **Crear** | Automatizar con Ansible el monitoreo, carga del SQL `dump-dbgestor` y *smoke tests* contra Railway. |
| `Jenkinsfile` | **Crear/Actualizar** | Pipeline CI/CD completo: Tests + JaCoCo 100% + SonarQube + Trivy + Docker + Deploy a Railway + Healthcheck. |
| `docker-compose.monitoring.yml`, `monitoring/prometheus.yml`, `monitoring/alerts.yml` | **Crear** | Levantar Prometheus + Grafana listos para recolectar métricas y evaluar alertas de tus microservicios. |
| `performance/k6-load-test.js` | **Crear** | Script de pruebas de carga y rendimiento sobre tus endpoints reales con exportación JSON. |

---

## 4. Resumen Ejecutivo en 5 Frases (Tu "Acordeón" para el Día de la Defensa)

Si el profesor te pide que le resumas todo tu proyecto integrador en 1 minuto, dile esto:

> 1. **Refactorización Cloud-Native:** *"Transformamos los dos microservicios (`Ejercicio5MyAPIGestor` y `Ejercicio5Cliente`) a los principios 12-Factor App externalizando credenciales y URLs mediante variables de entorno con fallback local, e instrumentamos telemetría con Spring Boot Actuator y Micrometer Prometheus sin perder el 100% de cobertura en JaCoCo."*
> 2. **Contenedorización y Cloud:** *"Contenerizamos ambos servicios con Dockerfiles Multi-Stage sobre Java 21 Alpine con usuario sin privilegios y los desplegamos junto con MariaDB en Railway Cloud con healthchecks automáticos en `/actuator/health`."*
> 3. **Infraestructura como Código (IaC):** *"Combinamos Terraform para el aprovisionamiento declarativo de los servicios y variables en Railway, y Ansible para la gestión de configuración, importación del esquema SQL y ejecución de smoke tests post-despliegue."*
> 4. **CI/CD y DevSecOps:** *"Orquestamos un pipeline declarativo en Jenkins que ejecuta pruebas unitarias en paralelo verificando el 100% de cobertura con JaCoCo, análisis SAST en SonarQube, escaneo de vulnerabilidades y secretos con Trivy, y despliegue continuo hacia Railway."*
> 5. **Observabilidad y Rendimiento:** *"Monitoreamos las métricas JVM, HikariCP y HTTP en tiempo real mediante scraping HTTPS de Prometheus visualizado en Grafana con alertas configuradas, y validamos la estabilidad bajo concurrencia con k6 cumpliendo un SLO de latencia p95 menor a 800 ms y 0% de errores."*
