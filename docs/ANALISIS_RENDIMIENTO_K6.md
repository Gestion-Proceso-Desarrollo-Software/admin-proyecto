# Evaluación del rendimiento con k6
### Proyecto integrador DevOps + IaC + Cloud — `admin-proyectos` en Railway

| Dato | Valor |
|---|---|
| Fecha de ejecución | 1 de diciembre de 2026, 15:05 (hora local, UTC-6) |
| Herramienta | k6 v2.4.0 (Grafana Labs), ejecutado desde una PC local con Windows 11 |
| Script | [`performance/k6-load-test.js`](../performance/k6-load-test.js) |
| Reportes originales | [`performance/k6-summary.json`](../performance/k6-summary.json) (resumen exportado) y [`performance/k6-report.html`](../performance/k6-report.html) (web dashboard de k6 con gráficas) |
| Entorno probado | Railway, proyecto `ingenious-solace`, entorno `production`, región `us-west2` |
| Servicios bajo prueba | `web-gestor-frontend` (Spring Boot + Thymeleaf) y `api-gestor-backend` (Spring Boot REST + JPA → MySQL 8) |

Comando ejecutado:

```powershell
$env:K6_WEB_DASHBOARD="true"; $env:K6_WEB_DASHBOARD_EXPORT="performance/k6-report.html"; k6 run -e FRONTEND_URL=https://web-gestor-frontend-production.up.railway.app -e BACKEND_URL=https://api-gestor-backend-production.up.railway.app --summary-export performance/k6-summary.json performance/k6-load-test.js
```

> **Entorno propio y carga controlada.** La prueba se ejecutó solo contra servicios del propio proyecto, con un máximo de 20 usuarios virtuales durante 50 segundos y sin operaciones de escritura, para no afectar servicios de terceros ni alterar los datos.

---

## 1. Escenario

**Perfil de carga** (rampa en 4 etapas, 50 s en total):

| Etapa | Duración | Usuarios virtuales (VUs) | Propósito |
|---|---|---|---|
| Calentamiento | 10 s | 0 → 5 | Abrir conexiones TLS y calentar la JVM |
| Carga sostenida | 25 s | 5 → 15 | Uso normal concurrente |
| Pico controlado | 10 s | 15 → 20 | Estrés suave |
| Enfriamiento | 5 s | 20 → 0 | Bajada ordenada |

**Flujo de cada usuario virtual** (1 iteración = 5 peticiones + 1 s de espera, que simula el tiempo de lectura del usuario):

| # | Grupo | Petición | Componente | Validación (check) |
|---|---|---|---|---|
| 1 | Frontend | `GET /login` | Thymeleaf | HTTP 200 y el HTML contiene el formulario |
| 2 | Backend | `POST /buscarProyectos` | API → MySQL | HTTP 200 y la respuesta es un arreglo JSON |
| 3 | Backend | `GET /buscarProyecto?id_proyecto=197` | API → MySQL | HTTP 200 |
| 4 | Backend | `POST /buscarUsuarios` | API → MySQL | HTTP 200 |
| 5 | Backend | `POST /getTarea` con `{"id_proyecto":197}` | API → MySQL | HTTP 200 |

**Umbrales (SLO) definidos antes de la prueba:**

| Métrica | Umbral | Justificación |
|---|---|---|
| `http_req_failed` | < 2 % | Tolerancia máxima de errores HTTP |
| `errores_funcionales` | < 2 % | Además del código HTTP, el contenido debe ser correcto |
| `http_req_duration` p95 | < 800 ms | Mismo valor que la alerta `AltaLatenciaHTTPP95` de Prometheus |
| `http_req_duration` p99 | < 1500 ms | Límite para la cola de la distribución |
| `latencia_buscar_proyectos` p95 | < 600 ms | Endpoint principal de la pantalla de inicio |

---

## 2. Resultados

### 2.1 Umbrales

| Umbral | Resultado medido | Estado |
|---|---|---|
| `http_req_failed` < 2 % | **0.00 %** (0 de 1710) | ✅ Cumple |
| `errores_funcionales` < 2 % | **0.00 %** (0 de 684) | ✅ Cumple |
| p95 < 800 ms | **98.23 ms** | ✅ Cumple (8× por debajo del límite) |
| p99 < 1500 ms | **150.56 ms** | ✅ Cumple |
| p95 de `/buscarProyectos` < 600 ms | **103.55 ms** | ✅ Cumple |

> En `k6-summary.json` cada umbral aparece como `"p(95)<800": false`. En ese formato, `false` significa **"el umbral no fue cruzado"**, es decir, que **sí se cumplió** (la terminal lo muestra como ✓).

### 2.2 Throughput, errores y validaciones

| Métrica | Valor |
|---|---|
| Peticiones HTTP totales | **1710** |
| Throughput | **33.83 peticiones/s** |
| Iteraciones completas | 342 (6.77 iteraciones/s), 0 interrumpidas |
| Checks | **2394 de 2394 correctos (100 %)** |
| Tasa de error HTTP | **0.00 %** |
| Datos recibidos / enviados | 2.1 MB (41 kB/s) / 163 kB (3.2 kB/s) |
| VUs máximos | 20 |

### 2.3 Latencia (`http_req_duration`, todas las peticiones)

| avg | min | mediana | p90 | **p95** | p99 | max |
|---|---|---|---|---|---|---|
| 87.97 ms | 63.47 ms | 83.46 ms | 93.11 ms | **98.23 ms** | 150.56 ms | 799.51 ms |

Desglose de la latencia (promedios):

| Fase | Promedio | Interpretación |
|---|---|---|
| `http_req_waiting` (TTFB) | 85.73 ms | Viaje de red + procesamiento en el servidor |
| `http_req_receiving` | 2.16 ms | Descarga de la respuesta |
| `http_req_tls_handshaking` | 1.31 ms (máx. 274.8 ms) | Solo en la primera conexión de cada VU |
| `http_req_connecting` | 0.69 ms (máx. 43.6 ms) | Conexión TCP inicial; luego se reutiliza (keep-alive) |

Endpoint principal (`POST /buscarProyectos`, métrica personalizada `latencia_buscar_proyectos`):

| avg | min | mediana | p90 | **p95** | max |
|---|---|---|---|---|---|
| 89.15 ms | 75.03 ms | 85.63 ms | 97.26 ms | **103.55 ms** | 260.43 ms |

### 2.4 Recursos en Railway (métricas del servicio, ventana de 1 h que incluye la prueba)

| Servicio | CPU máx. | Memoria máx. | Límite del plan |
|---|---|---|---|
| `api-gestor-backend` | 1.04 vCPU | 0.59 GB | 8 vCPU / 8 GB |
| `web-gestor-frontend` | 0.30 vCPU | 0.25 GB | 8 vCPU / 8 GB |

> Estos máximos son de toda la ventana de una hora, que también incluye el arranque de la JVM tras el último redespliegue, así que son una **cota superior** del consumo durante la prueba. Para ver el consumo exacto del minuto de la prueba se usan las gráficas de CPU y memoria JVM del dashboard de Grafana (capturas en los anexos).

---

## 3. Análisis

1. **El sistema cumple todos los SLO con mucho margen.** El p95 global (98 ms) es 8 veces menor que el límite de 800 ms, y el p99 (151 ms) es 10 veces menor que 1500 ms. No hubo ni un error HTTP ni un error funcional en 1710 peticiones.

2. **La mayor parte de la latencia es red, no procesamiento.** La latencia mínima (63 ms) equivale al viaje de ida y vuelta entre la PC de prueba (México) y la región `us-west2` de Railway, más el proxy HTTPS. La mediana es de 83 ms, así que el servidor añade solo unos **20 ms** de procesamiento típico, incluida la consulta a MySQL. Las fases de envío y recepción son despreciables (< 3 ms).

3. **La distribución es estrecha y estable.** Entre la mediana (83 ms) y el p95 (98 ms) hay solo 15 ms. Al subir de 5 a 20 usuarios concurrentes la latencia no se degradó: no hay señales de saturación (colas, agotamiento del pool de conexiones de HikariCP ni timeouts).

4. **El máximo de 799 ms es un valor atípico de arranque.** Coincide con el *handshake* TLS de las primeras conexiones (máx. 274.8 ms) y con el calentamiento de la JVM (compilación JIT de las primeras rutas). Ocurre una vez por usuario virtual al inicio y no afecta los percentiles: el p99 es de 151 ms.

5. **El throughput está limitado por el diseño del escenario, no por el servidor.** Cada iteración dura ~1.45 s (5 peticiones de ~88 ms más 1 s de espera). Con 20 VUs el máximo teórico ronda 70 peticiones/s en el pico, y el promedio de toda la rampa fue de 33.8 peticiones/s. El backend usó como máximo ~1 vCPU de 8 disponibles. La capacidad real del sistema es, por tanto, **mayor que la carga probada**.

6. **`/buscarProyectos` se comporta igual que el resto.** Su p95 (103.6 ms) es prácticamente igual al global. La consulta devuelve pocos registros (1 proyecto de prueba), así que el tiempo está dominado por la red y no por la base de datos.

---

## 4. Conclusiones

- La aplicación desplegada en Railway **cumple los objetivos de rendimiento** definidos (latencia p95 < 800 ms, errores < 2 %) bajo una carga concurrente de hasta 20 usuarios, con **0 % de errores** y un **p95 de 98 ms**.
- La integración Frontend → Backend → MySQL respondió de forma estable durante toda la rampa: el 100 % de las validaciones de contenido fueron correctas.
- Los recursos asignados están muy por encima de lo que consume esta carga. El cuello de botella de la experiencia del usuario es la latencia de red hacia la región de Railway, no el procesamiento.

## 5. Limitaciones

- **Un solo punto de origen:** la latencia medida incluye internet desde una PC local; desde otra región los valores absolutos cambiarían.
- **Carga moderada:** el escenario demuestra estabilidad, no el punto de quiebre. No se buscó la capacidad máxima para respetar los recursos del plan y la regla de pruebas controladas.
- **Solo lectura:** no se incluyeron operaciones de escritura (`/addProyecto`, `/addTareas`, etc.) para no llenar la base de datos con datos de prueba.
- **Datos pequeños:** la base de datos tiene pocos registros; con miles de proyectos, las consultas sin índice podrían ser más lentas.

## 6. Mejoras propuestas

1. **Prueba de estrés escalonada** (p. ej. 20 → 50 → 100 VUs con `ramping-arrival-rate`) para encontrar el punto en que el p95 supere 800 ms, observando en Grafana el pool de HikariCP y la CPU.
2. **Histograma de latencia en el servidor:** activar `management.metrics.distribution.percentiles-histogram.http.server.requests=true` en ambos microservicios para graficar el p95 directamente en Grafana y que la alerta `AltaLatenciaHTTPP95` tenga datos de buckets.
3. **Índices en MySQL** sobre `tareas.id_proyecto` y `comentarios.id_tarea` antes de crecer los datos.
4. **Desactivar `spring.jpa.open-in-view`** (Spring Boot lo advierte en el arranque) para liberar antes las conexiones a la base de datos bajo concurrencia.
5. **Ejecutar k6 desde el pipeline de Jenkins** (etapa opcional tras el despliegue) para que el rendimiento se verifique de forma automática en cada versión.

---

## Anexos (capturas a incluir en el informe)

- [ ] A1 — Terminal con el resumen de k6 (umbrales ✓ y métricas).
- [ ] A2 — `performance/k6-report.html` abierto (gráficas de VUs, peticiones/s y duración).
- [ ] A3 — Dashboard de Grafana *Admin-Proyectos (Railway Cloud)* durante la prueba (RPS, latencia, CPU, memoria JVM, HikariCP).
- [ ] A4 — Railway → `api-gestor-backend` → *Metrics* en el minuto de la prueba.
