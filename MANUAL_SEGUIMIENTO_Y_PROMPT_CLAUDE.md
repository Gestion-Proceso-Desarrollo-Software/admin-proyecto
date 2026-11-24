# MANUAL DE SEGUIMIENTO Y PROMPT PARA CLAUDE

Este documento contiene:
1. **El Prompt e Inventario Real del Código Fuente** (para que se lo pegues a Claude y reescriba/mejore el manual adaptándolo 100% a tus clases reales, sin usar nombres genéricos como `MiService` o `Item`).
2. **El Manual Actual + Estado de Avance y Rúbrica Oficial** listos para referencia.

---

# PARTE A: PROMPT PARA PEGARLE A CLAUDE

> Copia todo el bloque siguiente (o sube este archivo `.md` completo a Claude) y pídele: *"Con base en este documento, genera la versión mejorada, detallada y 100% personalizada del Manual de Seguimiento paso a paso para mi repositorio real"*.

```markdown
Hola Claude. Necesito que mejores y reescribas el **Manual de Seguimiento (Práctica 3: Java 21, Jenkins, SonarQube y Pipelines CI)** que se incluye más abajo en este archivo, para que sea una guía **100% personalizada al código real de mi repositorio** y me lleve de la mano paso a paso desde donde estoy hoy hasta terminar toda la Parte 1 y Parte 2 con calificación de 10/10 según la rúbrica oficial.

## 1. Qué quiero que mejores en el manual
En el manual base que tenías antes dijiste: *"No tengo acceso a tu repositorio... por eso los ejemplos usan nombres genéricos como MiServicio o MiController"*. **Ahora sí tienes todo el contexto real de mi proyecto aquí abajo.** Por favor:

1. **Elimina todos los ejemplos genéricos (`MiService`, `MiController`, `Item`, `MiVistaController`)** y reemplázalos por el código real de mis microservicios (`Ejercicio5MyAPIGestor` y `Ejercicio5Cliente`).
2. **En el Capítulo 5 (Cerrar Parte 1 al 100%):**
   - Actualmente mis `pom.xml` solo tienen `<java.version>21</java.version>` y `spring-boot-maven-plugin`. **Faltan los 3 plugins obligatorios** (`sonar-maven-plugin:5.5.0.6356`, `jacoco-maven-plugin:0.8.12`, `maven-surefire-plugin:3.2.5`).
   - Dame el **XML completo y exacto** de ambos `pom.xml` listos para copiar y pegar en `Ejercicio5Cliente/pom.xml`, `Ejercicio5MyAPIGestor/pom.xml` y en `evidencias/actualizados/`.
   - Dame también el texto completo actualizado de mi `DOCUMENTO_ACTUALIZACION_JAVA21.md` corrigiendo las observaciones (quitando la ambigüedad de Maven "3.10.0 (o 3.9.x)" para dejar una versión exacta como `3.9.9`, agregando la explicación y justificación técnica de los 3 plugins y la tabla comparativa ANTES/AHORA).
3. **En el Capítulo 6 (Pruebas Automatizadas y Cobertura 100% JaCoCo):**
   - **Problema arquitectónico real en mi Frontend (`Ejercicio5Cliente`):** Mi controlador `GestorController.java` hace `RestTemplate template = new RestTemplate();` dentro de cada método (por ejemplo en `setSaveUsuario`, `consultarProyectos`, `eliminarProyecto`, etc.) apuntando a `http://localhost:8081/...`. Si no inyecto `RestTemplate` (o no lo extraigo / mockeo), no podré usar MockRestServiceServer o `@MockitoBean`/`@MockBean` fácilmente en las pruebas unitarias sin que intente conectarse al puerto 8081 real. Explícame el cambio mínimo e indoloro en `GestorController.java` (ej. agregar un atributo `private RestTemplate template = new RestTemplate();` con constructor o `@Autowired` opcional) para poder probar el **100% de los 19 métodos de `GestorController`** con `MockMvc` o pruebas unitarias + `Mockito`, incluyendo **casos de éxito y de fracaso con aserciones reales**.
   - **Problema real en el paquete de test del Frontend:** El test actual está en `src/test/java/com/mx/cbtis/bromitas/Ejercicio5ClienteApplicationTests.java`, mientras que la aplicación está en el paquete `com.mx.cbtis` (`Ejercicio5ClienteApplication.java`). Indícame cómo corregir el paquete para que `@SpringBootTest` / `@WebMvcTest` encuentre la configuración sin fallar.
   - **En mi Backend (`Ejercicio5MyAPIGestor`):** No tengo capa `Service`; los 5 `@RestController` inyectan directamente los 5 `CrudRepository` con `@Autowired` (paquete `com.mx.cbtis.gestor`). Además, en métodos como `addAsignacion`, hacen `if(!asignacion.equals(null))` (lo cual nunca es `false` porque si fuera `null` lanzaría `NullPointerException`, y SonarQube lo marcará como Bug/Code Smell). Dame la tabla completa de inventario de métodos reales y el **código completo de las clases de prueba (`*ControllerTest` y `*RepositoryTest`)** para los 5 controladores y repositorios, asegurando el **100% de cobertura de métodos evaluables** en JaCoCo y explicando qué excluir en JaCoCo (`**/*Application.class` y si conviene excluir o probar `modelo/**`) con su justificación para la rúbrica.
4. **En el Capítulo 7 (SonarQube, Trivy e Incidencias Reales):**
   - Ya identifiqué hallazgos reales en mi código que SonarQube y Trivy van a detectar (credenciales `root` / `linux` en texto plano en `Ejercicio5MyAPIGestor/src/main/resources/application.properties`, `!objeto.equals(null)` en los 5 controladores del backend, `System.out.println` en `GestorController`, campos `@Autowired` por campo en lugar de constructor, y comentarios de código muerto). Incluye una guía exacta de cómo documentarlos en la tabla de incidencias reales (cuáles corregir con commit antes/después y cuáles justificar) y cómo configurar la exclusión `**/target/**` sin excluir `src`.
5. **En el Capítulo 8 (Los 3 Pipelines en Jenkins):**
   - Verifica mis 3 `Jenkinsfile` (`Ejercicio5MyAPIGestor/Jenkinsfile`, `Ejercicio5Cliente/Jenkinsfile`, y `Jenkinsfile.calidad`) considerando que estoy en **Windows** con Docker Desktop (contenedor `jenkins/jenkins:lts-jdk21` en Linux) y dame los comandos exactos en **PowerShell** para mi máquina anfitriona.

---

## 2. Inventario Exacto de mi Repositorio (`admin-proyectos`)

### 2.1 Estructura actual de carpetas
- **Sistema Operativo donde trabajo:** Windows (PowerShell).
- **Contenedor Jenkins:** `jenkins/jenkins:lts-jdk21` (`JAVA_HOME=/opt/java/openjdk`).
- **Maven Wrapper en ambos proyectos:** Maven `3.9.9`.

### 2.2 Microservicio 1: `Ejercicio5MyAPIGestor` (Backend - Puerto 8081)
- **GroupId / ArtifactId:** `com.mx.cbtis` / `Ejercicio5MyAPIGestor` (Spring Boot `3.2.5`, Java `21`).
- **Paquete base:** `com.mx.cbtis.gestor`
- **Clase principal:** `com.mx.cbtis.gestor.Ejercicio5MyApiGestorApplication`
- **Propiedades de producción (`src/main/resources/application.properties`):**
  ```properties
  spring.application.name=Ejercicio5MyAPIGestor
  server.port=8081
  spring.datasource.url=jdbc:mariadb://localhost:3306/dbgestor
  spring.datasource.username=root
  spring.datasource.password=linux
  spring.datasource.driver-class-name=org.mariadb.jdbc.Driver
  spring.jpa.show-sql=true
  spring.jpa.hibernate.ddl-auto=update
  ```
- **Propiedades de prueba (`src/test/resources/application-test.properties`):**
  ```properties
  spring.datasource.url=jdbc:h2:mem:gestor;MODE=MariaDB;DB_CLOSE_DELAY=-1;DB_CLOSE_ON_EXIT=FALSE
  spring.datasource.username=sa
  spring.datasource.password=
  spring.datasource.driver-class-name=org.h2.Driver
  spring.jpa.hibernate.ddl-auto=create-drop
  spring.jpa.show-sql=false
  ```
- **Modelos (`com.mx.cbtis.gestor.modelo` - entidades JPA `@Entity` con constructores vacíos, con parámetros, y getters/setters):**
  1. `Asignaciones` (`Integer id_asignacion`, `Integer id_usuario`, `Integer id_tarea`, `String fecha_asignacion`)
  2. `Comentarios` (`Integer id_comentario`, `String id_usuario`, `Integer id_tarea`, `String texto_comentario`, `String fecha_hora`)
  3. `Proyectos` (`Integer id_proyecto`, `String nombre`, `String descripcion`, `String fecha_inicio`, `String fecha_finalizacion`, `String estado_proyecto`, `String fondo`)
  4. `Tareas` (`Integer id_tarea`, `String nombre`, `String descripcion`, `String fecha_vencimiento`, `String lista`, `String estado`, `Integer id_proyecto`)
  5. `Usuario` (`Integer id_usuario`, `String nombre`, `String correo_electronico`, `String contrasena`, `String rol`, `String imagen_usuario`)
- **Repositorios (`com.mx.cbtis.gestor.repository` - extienden `CrudRepository<Entidad, Integer>`):**
  1. `AsignacionesRepository` (sin métodos adicionales)
  2. `ProtectosRepository` (nota: escrito con 'c' `ProtectosRepository`, para `Proyectos`, sin métodos adicionales)
  3. `ComentariosRepository`:
     - `@Query(value = "select id_comentario, id_tarea, texto_comentario, fecha_hora, id_usuario from comentarios c where id_tarea = :id_tarea", nativeQuery = true) List<Comentarios> findByTarea(@Param("id_tarea") Integer id_tarea);`
  4. `TareasRepository`:
     - `@Query(value = "select id_tarea, nombre, descripcion, fecha_vencimiento, lista, estado, id_proyecto from tareas t where id_proyecto = :id_proyecto", nativeQuery = true) List<Tareas> findByIdProyecto(@Param("id_proyecto") Integer id_proyecto);`
  5. `UsuarioRepository`:
     - `@Query(value = "select id_usuario, nombre, correo_electronico, contrasena, rol, imagen_usuario from usuario u where correo_electronico = :correo_electronico and contrasena = :contrasena", nativeQuery = true) Optional<Usuario> findByCorreoPass(@Param("correo_electronico") String correo_electronico, @Param("contrasena") String contrasena);`
- **Controladores (`com.mx.cbtis.gestor.controller` - `@RestController`):**
  1. `AsignacionesController` (inyecta `AsignacionesRepository asignacionestable`):
     - `GET /buscarAsignacion` -> `getAsignacion(@RequestParam int id)`
     - `POST /addAsignacion` -> `addAsignacion(@RequestBody Asignaciones asignacion)` (retorna `int` flag 1 o 0)
     - `POST /updateAsignacion` -> `updateAsignacion(@RequestBody Asignaciones asignacion)`
     - `DELETE /deleteAsignacion` -> `deleteAsignacion(@RequestBody Asignaciones asignacion)`
     - `POST /buscarAsignaciones` -> `getAsignaciones()`
  2. `ComentariosController` (inyecta `ComentariosRepository comentariostable`):
     - `POST /getComentario` -> `getComentario(@RequestBody Comentarios idComentario)` (llama a `findByTarea(idComentario.getId_tarea())`)
     - `GET /buscarComentario` -> `getComentario(@RequestParam int id)`
     - `POST /addComentario` -> `addComentario(@RequestBody Comentarios comentario)`
     - `POST /updateComentario` -> `updateComentario(@RequestBody Comentarios comentario)`
     - `DELETE /deleteComentario` -> `deleteComentario(@RequestBody Comentarios comentario)`
     - `POST /buscarComentarios` -> `getComentarios()`
  3. `ProyectosController` (inyecta `ProtectosRepository proyectostable`):
     - `GET /buscarProyecto` -> `getProyecto(@RequestParam int id_proyecto)`
     - `POST /addProyecto` -> `addProyecto(@RequestBody Proyectos proyecto)`
     - `POST /updateProyecto` -> `updateProyecto(@RequestBody Proyectos proyecto)`
     - `DELETE /deleteProyecto` -> `deleteProyecto(@RequestBody Proyectos proyecto)`
     - `POST /buscarProyectos` -> `getProyectos()`
  4. `TareasController` (inyecta `TareasRepository tareastable`):
     - `POST /getTarea` -> `getTarea(@RequestBody Tareas id_proyecto)` (llama a `findByIdProyecto(id_proyecto.getId_proyecto())`)
     - `GET /buscarTarea` -> `getTarea(@RequestParam int id_tarea)`
     - `POST /addTareas` -> `addTareas(@RequestBody Tareas tareas)`
     - `POST /updateTareas` -> `updateTareas(@RequestBody Tareas tareas)`
     - `DELETE /deleteTareas` -> `deleteTareas(@RequestBody Tareas tareas)`
     - `POST /buscarTareas` -> `getTareas()`
  5. `UsuarioController` (inyecta `UsuarioRepository usuariotable`):
     - `POST /getUsuarioLogin` -> `getUsuarioLogin(@RequestBody Usuario userParam)` (si existe devuelve el usuario, si no existe hace `user.setNombre("000")` y lo devuelve)
     - `GET /buscarUsuario` -> `getUsuario(@RequestParam int id)`
     - `POST /addUsuario` -> `addUsuario(@RequestBody Usuario usuario)`
     - `POST /updateUsuario` -> `updateUsuario(@RequestBody Usuario usuario)`
     - `DELETE /deleteUsuario` -> `deleteUsuario(@RequestBody Usuario usuario)`
     - `POST /buscarUsuarios` -> `getUsuarios()`

### 2.3 Microservicio 2: `Ejercicio5Cliente` (Frontend - Puerto 8080)
- **GroupId / ArtifactId:** `com.mx.cbtis` / `Ejercicio5Cliente` (Spring Boot `3.2.5`, Java `21`, Thymeleaf + Web + Bootstrap `5.3.3`).
- **Paquete base:** `com.mx.cbtis`
- **Clase principal:** `com.mx.cbtis.Ejercicio5ClienteApplication`
- **Modelos (`com.mx.cbtis.modelo` - POJOs simples con los mismos campos que en el backend):**
  `Asignaciones`, `Comentarios`, `Proyectos`, `Tareas`, `Usuario`.
- **Controlador único (`com.mx.cbtis.controller.GestorController` - `@Controller`):**
  Tiene **19 métodos** que usan vistas Thymeleaf y `RestTemplate` hacia `http://localhost:8081`:
  1. `GET /` -> `getHome()` (retorna `"home"`)
  2. `GET /tutorial` -> `getTutorial()` (retorna `"tutorial"`)
  3. `GET /manual` -> `getManual()` (retorna `"manual"`)
  4. `GET /login` -> `getLogin()` (retorna `"login"`)
  5. `GET /register` -> `getRegister(Model modelo)` (agrega `"usuario"` y retorna `"register"`)
  6. `POST /saveUsuario` -> `setSaveUsuario(@ModelAttribute Usuario usuario)` (POST a `/addUsuario`, retorna `ModelAndView("redirect:/login")`)
  7. `GET /inicio` -> `getInicio(Model modelo)` (agrega `"proyectos"` y retorna `"inicio"`)
  8. `POST /saveProyecto` -> `setSaveProyecto(@ModelAttribute Proyectos proyecto)` (POST a `/addProyecto`, retorna `ModelAndView("redirect:/inicio")`)
  9. `POST /consultarProyectos` -> `consultarProyectos(Model modelo)` (POST a `/buscarProyectos`, retorna `ResponseEntity<Object>` 200 con lista)
  10. `POST /eliminarProyecto` -> `eliminarProyecto(@RequestBody Proyectos proyecto)` (DELETE a `/deleteProyecto`, retorna `ModelAndView("redirect:/inicio")`)
  11. `POST /actualizarProyecto` -> `updateProyecto(@RequestBody Proyectos proyecto)` (GET a `/buscarProyecto?id_proyecto={id_proyecto}`, retorna `ResponseEntity<Object>` 200)
  12. `POST /verificarLogin` -> `verificarUsuario(@RequestBody Usuario paramUser)` (POST a `/getUsuarioLogin`, retorna `ResponseEntity<Usuario>`)
  13. `POST /consultarUsuarios` -> `consultarUsuarios(Model modelo)` (POST a `/buscarUsuarios`, retorna `ResponseEntity<Object>` 200)
  14. `POST /obtenerTareas` -> `obtenerTareas(@RequestBody Tareas idProyecto, Model modelo)` (POST a `/getTarea`, retorna `ResponseEntity.ok(listaTareas)`)
  15. `POST /obtenerComentarios` -> `obtenerComentarios(@RequestBody Comentarios idComentario, Model modelo)` (POST a `/getComentario`, retorna `ResponseEntity.ok(listaComentarios)`)
  16. `GET /proyecto` -> `getProyecto(Model modelo)` (agrega `"tarea"`, `"comentarios"`, llama a `/buscarUsuarios` para agregar `"listaUsuarios"`, retorna `"proyecto"`)
  17. `GET /tarea` -> `getTarea(Model modelo)` (agrega `"tareas"`, retorna `"proyecto"`)
  18. `POST /saveTarea` -> `setSaveTareas(@ModelAttribute Tareas tareas)` (POST a `/addTareas`, retorna `ModelAndView("redirect:/proyecto")` con `id_proyecto`)
  19. `POST /saveComentario` -> `setSaveComentario(@RequestBody Comentarios comentarios)` (POST a `/addComentario`, retorna `"proyecto"`)
  20. `POST /actualizarTarea` -> `updateTarea(@RequestBody Tareas tarea)` (GET a `/buscarTarea?id_tarea={id_tarea}`, retorna `ResponseEntity<Object>` 200)
  21. `POST /eliminarTarea` -> `eliminarTarea(@RequestBody Tareas tareas)` (DELETE a `/deleteTareas`, retorna `ModelAndView("redirect:/proyecto")`)
  22. `POST /verificarTarea` -> `verificarTarea(@RequestBody Tareas paramName)` (POST a `/addTareas`, retorna `ResponseEntity<Integer>`)
  23. `POST /cambiosTareas` -> `cambiosTareas(@RequestBody Tareas paramDatos)` (POST a `/addTareas`, retorna `ResponseEntity<Integer>`)
  24. `POST /consultarTareas` -> `consultarTareas()` (POST a `/buscarTareas`, retorna `ResponseEntity<Object>` 200)
  25. `POST /consultarComentarios` -> `consultarComentarios()` (POST a `/buscarComentarios`, retorna `ResponseEntity<Object>` 200)
  *(Nota: son 25 métodos públicos en total en `GestorController`).*
```

---

# PARTE B: MANUAL DE SEGUIMIENTO ACTUAL (BASE A MEJORAR)

**Práctica 3: Java 21, Jenkins, SonarQube y Pipelines CI**

*Guía paso a paso para quien nunca ha usado Jenkins ni Sonar*

Desarrollo e Integración Continua – Actualización de microservicios y pipelines CI

Proyectos: `Ejercicio5Cliente` (frontend) y `Ejercicio5MyAPIGestor` (backend)

Elaborado el 23 de octubre de 2026

**Fecha límite en Classroom: 7 de noviembre, 0:01 (conviene entregar el 6 de noviembre)**

## Contenido del manual

- Capítulo 0. Léeme primero: cómo usar este manual
- Capítulo 1. Qué te piden exactamente (la rúbrica traducida)
- Capítulo 2. Glosario: qué es cada herramienta, sin tecnicismos
- Capítulo 3. Plan de trabajo sugerido (23 de octubre al 6 de noviembre)
- Capítulo 4. Preparar el entorno: Docker, SonarQube y Jenkins
- Capítulo 5. Parte 1: dejar la actualización a Java 21 perfecta
- Capítulo 6. Parte 2A: pruebas automatizadas y cobertura JaCoCo
- Capítulo 7. Parte 2B: SonarQube, escaneo de vulnerabilidades e incidencias
- Capítulo 8. Parte 2C: los tres pipelines en Jenkins
- Capítulo 9. El video: guion y cómo grabarlo
- Capítulo 10. Estructura de entrega y lista de verificación final
- Capítulo 11. Solución de problemas frecuentes
- Capítulo 12. Hoja de comandos rápidos

---

## 0. Léeme primero

Este manual está pensado para que lo sigas **en orden**, de arriba hacia abajo, marcando cada paso cuando lo termines. Cada capítulo termina con un recuadro de **evidencia**: es lo que debes guardar (captura de pantalla, archivo o enlace) porque la rúbrica pide que todo sea "verificable".

### 0.1 El objetivo en una frase

Tienes dos proyectos Spring Boot. Debes demostrar que (1) funcionan con Java 21, (2) tienen pruebas automáticas que cubren el 100% de sus métodos evaluables, (3) Jenkins los compila, los prueba y los analiza solo, sin que tú hagas nada a mano, y (4) lo explicas en un video.

### 0.2 Las tres reglas de oro

- **Captura todo mientras lo haces.** Es mucho más difícil reconstruir evidencia después. Crea desde hoy la carpeta `evidencias/` y guarda ahí cada captura con un nombre claro (por ejemplo `01-jenkins-jdk21.png`).
- **Un paso a la vez, y verifica antes de seguir.** Primero que compile local, luego que pase en Jenkins, luego Sonar. Si mezclas todo, no sabrás qué falló.
- **Haz commit de cada avance.** Los commits son parte de la evidencia que piden ("commits y repositorios GitHub").

### 0.3 Tiempo estimado

Si nunca has usado estas herramientas, calcula entre **12 y 18 horas** repartidas en dos semanas. Lo que más tiempo consume: escribir pruebas hasta llegar al 100% (cap. 6) y depurar el primer pipeline (cap. 8).

### 0.4 Importante sobre lo que ya tienes

El documento que pegaste ya contiene una versión de la **Parte 1** (cambio de `java.version` a 21, Jenkins con JDK 21, evidencias, ligas). Está bien encaminado, pero le faltan cosas que la rúbrica pide explícitamente (los tres plugins del POM, versión exacta de Maven, capturas). En el capítulo 5 se indica qué completar.

---

## 1. Qué te piden exactamente (Rúbrica Oficial e Instrumento de Evaluación)

La práctica vale **3.0 puntos** (en el instrumento global de la 2da Unidad, la Práctica 3 vale el **30%**, dividido en **15% Parte 1 + 15% Parte 2**). La Parte 1 es requisito para continuar con la sesión siguiente.

### 1.0 Ponderación Global de la 2da Unidad

| Componente | Valor |
| --- | --- |
| Práctica 1. Base de datos y endpoints | 30% |
| Práctica 2. Integración y pruebas automáticas | 30% |
| Práctica 3. Java 21, Jenkins y pipelines (Parte 1: 15% + Parte 2: 15%) | 30% |
| Asistencia (Saber ser) — *Obligatoria e insustituible* | 10% |
| **TOTAL** | **100%** |

### 1.1 Parte 1: Actualización tecnológica (1.5 pts / 15%)

| Criterio | Pts | Qué debes tener listo | Cap. |
| --- | --- | --- | --- |
| Ambos microservicios migrados y compilando con Java 21 | 0.30 | `java.version` = 21 en ambos POM; captura de `BUILD SUCCESS` con Java 21. | 5 |
| Jenkins configurado para JDK 21 | 0.20 | Captura de Manage Jenkins > Tools con JDK21, y de `java -version` mostrando 21. | 4, 5 |
| Maven compatible con Java 21 en Jenkins | 0.15 | Captura de Maven configurado (3.9.9) en Tools y del `mvn -v` dentro de Jenkins. | 4, 5 |
| Dos POM originales y dos actualizados, identificados | 0.25 | Cuatro archivos con nombres claros, en `evidencias/originales` y `evidencias/actualizados`. | 5 |
| Plugins SonarScanner, JaCoCo y Surefire configurados | 0.20 | Los tres plugins en ambos POM, con versión explícita, y comprobación de que se ejecutan. | 5 |
| Documento técnico con explicación y justificación | 0.20 | Documento Markdown/Word/PDF que explique qué cambió y por qué. | 5 |
| Dos ligas de GitHub con cambios y proyectos utilizables | 0.20 | Enlaces accesibles; que alguien pueda clonar y compilar. | 5 |

### 1.2 Parte 2: Pruebas, seguridad y pipelines (1.5 pts / 15%)

| Criterio | Pts | Qué debes tener listo | Cap. |
| --- | --- | --- | --- |
| Pruebas automatizadas completas de métodos y casos relevantes | 0.30 | Pruebas de éxito Y de fallo para cada método; aserciones que validen resultados reales. | 6 |
| Reporte JaCoCo y evidencias de cobertura | 0.20 | Capturas de `index.html` de JaCoCo mostrando 100% de métodos evaluables; exclusiones justificadas por escrito. | 6 |
| Escaneo de vulnerabilidades excluyendo carpetas target | 0.20 | Configuración de exclusión (`**/target/**`) y salida del escaneo, sin excluir `src`. | 7 |
| Clasificación y atención de incidencias reales | 0.20 | Tabla de hallazgos reales: severidad, clasificación, corrección (commit) o justificación de falso positivo. | 7 |
| Tres pipelines funcionales: frontend, backend y calidad | 0.40 | Tres jobs en Jenkins con ejecución exitosa (en verde) y capturas de cada etapa. | 8 |
| Video de ejecución y explicación del aprendizaje | 0.20 | Video mostrando ejecuciones, qué se modificó, qué problemas surgieron y cómo se verificó. | 9 |

---

## 2. Glosario: qué es cada herramienta

| Término | Qué es (en simple) | En tu práctica |
| --- | --- | --- |
| **Java 21 / JDK 21** | El lenguaje y su kit de desarrollo. 21 es versión LTS (soporte largo). | Todo debe compilar y ejecutarse con la 21. |
| **Maven y `pom.xml`** | Herramienta que descarga librerías, compila, prueba y empaqueta. | Aquí cambias la versión y agregas los plugins. |
| **Surefire** | Plugin que ejecuta tus pruebas (JUnit) durante `mvn test` y genera reportes XML. | Corre las pruebas y Jenkins lee sus resultados. |
| **JaCoCo** | Mide qué porcentaje de tu código fue ejecutado por las pruebas (cobertura). | Debes demostrar 100% de métodos evaluables. |
| **Jenkins** | Servidor de automatización. Descarga tu código, lo compila, lo prueba y lo analiza. | Tu "robot" de integración continua (CI). |
| **Pipeline y Jenkinsfile** | Pipeline = lista de etapas (stages) que Jenkins ejecuta en orden. | Haces tres: frontend, backend y calidad. |
| **SonarQube** | Servidor que lee tu código y detecta bugs, vulnerabilidades y code smells. | Corre en Docker en el puerto 9000. |
| **SonarScanner (plugin Maven)** | El "mensajero" que manda tu código y la cobertura al servidor SonarQube. | Plugin `sonar-maven-plugin` `5.5.0.6356`. |
| **Quality Gate** | Semáforo de SonarQube: aprueba o reprueba según reglas. | Lo verás en verde o rojo. |
| **Trivy** | Escáner de vulnerabilidades en dependencias y archivos. Permite excluir carpetas. | Para el escaneo que excluye `target`. |

---

## 3. Plan de trabajo sugerido

| Día | Qué hacer | Resultado esperado |
| --- | --- | --- |
| Vie 23 – Sáb 24 oct | Cap. 4 (entorno) y Cap. 5 (cerrar Parte 1: plugins, POM, documento, GitHub). | Parte 1 lista para subir a Classroom (requisito de la siguiente sesión). |
| Dom 25 – Lun 26 | Cap. 6.1 a 6.4: inventario de métodos y pruebas del backend (`Ejercicio5MyAPIGestor`). | Backend con pruebas pasando y 100% métodos en JaCoCo. |
| Mar 27 – Mié 28 | Pruebas del frontend (`Ejercicio5Cliente`); cobertura al 100% de métodos evaluables en ambos. | Reportes JaCoCo con 100%. |
| Jue 29 | Cap. 7: primer análisis en SonarQube y escaneo con Trivy. | Lista de hallazgos reales. |
| Vie 30 – Sáb 31 | Corregir hallazgos y documentarlos (commits). Volver a analizar. | Evidencia antes/después. |
| Dom 1 – Mar 3 nov | Cap. 8: los tres pipelines en Jenkins, hasta que estén en verde. | 3 jobs exitosos. |
| Mié 4 nov | Cap. 9: grabar el video. Armar la carpeta de evidencias. | Video y evidencias. |
| Jue 5 – Vie 6 nov | Cap. 10: lista de verificación y entrega en Classroom. | Entrega completa antes del límite. |

---

## 4. Preparar el entorno (Docker, SonarQube y Jenkins)

### 4.1 Verificar Jenkins en Docker
```powershell
docker ps
docker exec jenkins java -version
```

### 4.2 Crear red de Docker para conectar Jenkins y SonarQube
```powershell
docker network create cinet
docker network connect cinet jenkins
```

### 4.3 Levantar SonarQube (PowerShell)
```powershell
docker run -d --name sonarqube --network cinet -p 9000:9000 `
  -v sonar_data:/opt/sonarqube/data `
  -v sonar_extensions:/opt/sonarqube/extensions `
  -v sonar_logs:/opt/sonarqube/logs `
  sonarqube:community
```
Verificar conectividad desde Jenkins:
```powershell
docker exec jenkins curl -s http://sonarqube:9000/api/system/status
```

### 4.4 Token, Plugins y Herramientas en Jenkins
- Generar token en SonarQube (`http://localhost:9000` > My Account > Security).
- Instalar plugins en Jenkins: `Pipeline`, `Git`, `Maven Integration`, `JaCoCo`, `SonarQube Scanner`, `Credentials Binding`, `HTML Publisher`.
- Configurar en **Manage Jenkins > Tools**:
  - **JDK**: Nombre `JDK21`, `JAVA_HOME`: `/opt/java/openjdk`.
  - **Maven**: Nombre `Maven21`, instalar automáticamente desde Apache versión `3.9.9`.
- Configurar en **Manage Jenkins > Credentials**: Secret text con ID `sonar-token`.
- Configurar en **Manage Jenkins > System > SonarQube servers**: Nombre `SonarQube`, URL `http://sonarqube:9000`, token `sonar-token`.
- Configurar Webhook en SonarQube: `http://jenkins:8080/sonarqube-webhook/`.

---

## 5. Parte 1: Dejar la actualización a Java 21 perfecta

### 5.1 Propiedades y Plugins obligatorios en ambos `pom.xml`

```xml
<properties>
    <java.version>21</java.version>
    <jacoco.version>0.8.12</jacoco.version>
    <surefire.version>3.2.5</surefire.version>
    <sonar.exclusions>**/target/**</sonar.exclusions>
    <sonar.coverage.jacoco.xmlReportPaths>${project.build.directory}/site/jacoco/jacoco.xml</sonar.coverage.jacoco.xmlReportPaths>
</properties>
```

Y dentro de `<build><plugins>`:
```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-surefire-plugin</artifactId>
    <version>${surefire.version}</version>
    <configuration>
        <argLine>@{argLine}</argLine>
    </configuration>
</plugin>

<plugin>
    <groupId>org.jacoco</groupId>
    <artifactId>jacoco-maven-plugin</artifactId>
    <version>${jacoco.version}</version>
    <configuration>
        <excludes>
            <exclude>**/*Application.class</exclude>
        </excludes>
    </configuration>
    <executions>
        <execution>
            <id>prepare-agent</id>
            <goals><goal>prepare-agent</goal></goals>
        </execution>
        <execution>
            <id>report</id>
            <phase>test</phase>
            <goals><goal>report</goal></goals>
        </execution>
    </executions>
</plugin>

<plugin>
    <groupId>org.sonarsource.scanner.maven</groupId>
    <artifactId>sonar-maven-plugin</artifactId>
    <version>5.5.0.6356</version>
</plugin>
```

---

## 6. Parte 2A: Pruebas automatizadas y cobertura JaCoCo

- Meta: **100% de cobertura de métodos evaluables** en ambos proyectos (`Ejercicio5MyAPIGestor` y `Ejercicio5Cliente`), con pruebas de éxito y fracaso y aserciones reales.
- Comando de verificación:
  ```powershell
  mvn -B clean verify
  ```
- Reporte generado en: `target/site/jacoco/index.html` y `target/site/jacoco/jacoco.xml`.

---

## 7. Parte 2B: SonarQube, vulnerabilidades e incidencias

### 7.1 Análisis en SonarQube (PowerShell)
```powershell
mvn -B clean verify sonar:sonar `
  "-Dsonar.projectKey=Ejercicio5MyAPIGestor" `
  "-Dsonar.host.url=http://localhost:9000" `
  "-Dsonar.token=TU_TOKEN" `
  "-Dsonar.exclusions=**/target/**"
```

### 7.2 Instalar y ejecutar Trivy excluyendo `target`
```powershell
docker exec -u root jenkins bash -c "curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin"
docker exec jenkins trivy --version
trivy fs --skip-dirs "**/target" --severity HIGH,CRITICAL .
```

---

## 8. Parte 2C: Los tres pipelines en Jenkins

1. **`pipeline-backend`** (`Ejercicio5MyAPIGestor/Jenkinsfile`): Verificar entorno -> Compilar -> Pruebas y cobertura (JUnit + JaCoCo) -> Empaquetar `.jar`.
2. **`pipeline-frontend`** (`Ejercicio5Cliente/Jenkinsfile`): Verificar entorno -> Compilar -> Pruebas y cobertura (JUnit + JaCoCo) -> Empaquetar `.jar`.
3. **`pipeline-calidad`** (`Jenkinsfile.calidad` en la raíz): Pruebas y cobertura Backend -> Pruebas y cobertura Frontend -> SonarQube Backend -> SonarQube Frontend -> Quality Gate -> Escaneo Trivy excluyendo `**/target`.

---

## 9. El video: guion sugerido (7 a 10 min)

- `0:00` Presentación y objetivo.
- `0:30` Comparativa de POMs (original vs actualizado con Java 21 y los 3 plugins).
- `2:00` Configuración de Jenkins (`JDK21` y `Maven21`).
- `3:00` Pruebas automatizadas y reporte JaCoCo al 100% de métodos evaluables.
- `4:30` Ejecución de `pipeline-backend` y `pipeline-frontend`.
- `6:00` Ejecución de `pipeline-calidad` (SonarQube, Quality Gate y Trivy sin `target`).
- `7:30` Tabla de incidencias reales (corregidas y falsos positivos justificados).
- `8:30` Conclusión: problemas enfrentados, cómo se verificó la solución y aprendizaje.

---

## 10. Lista de verificación final

- [ ] Ambos POM con `java.version` 21 y `mvn clean verify` en `BUILD SUCCESS`.
- [ ] Jenkins con `JDK21` y `Maven21` (3.9.9).
- [ ] 4 archivos POM en `evidencias/originales` y `evidencias/actualizados`.
- [ ] Plugins `sonar-maven-plugin` (`5.5.0.6356`), `jacoco-maven-plugin` (`0.8.12`) y `maven-surefire-plugin` (`3.2.5`) en ambos POM.
- [ ] Documento técnico actualizado con justificación y capturas.
- [ ] Pruebas unitarias/integración de éxito y fracaso con 100% de cobertura de métodos evaluables en JaCoCo.
- [ ] Escaneo SonarQube y Trivy excluyendo `**/target/**` sin excluir `src`.
- [ ] Tabla de incidencias reales clasificadas y atendidas con evidencia de commits.
- [ ] Tres pipelines en Jenkins (`pipeline-backend`, `pipeline-frontend`, `pipeline-calidad`) en verde.
- [ ] Video grabado y con enlace público/accesible en modo incógnito.
