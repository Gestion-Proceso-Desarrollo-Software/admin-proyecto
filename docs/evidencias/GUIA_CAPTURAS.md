# Guía Maestra de Capturas de Pantalla y Evidencias
## Práctica 3: Desarrollo e Integración Continua (Actualización a Java 21, Jenkins, SonarQube, Trivy y Pipelines CI)
### Documento destino: `Evidencias_Instrumento_DIC_Practica3.docx`

---

## 1. Antes de empezar

Esta guía está diseñada paso a paso para que cualquier alumno, aun sin experiencia previa en servidores de integración o análisis estático de código, pueda tomar y organizar **todas y cada una de las evidencias visuales y comandos** requeridos en el documento Word `Evidencias_Instrumento_DIC_Practica3.docx`. Siguiendo esta lista en orden estricto, **no faltará ninguna evidencia** ante la rúbrica de evaluación.

### 1.1 Glosario rápido de conceptos clave (la primera vez que los ves)
* **JDK 21 (Java Development Kit 21):** Versión moderna de soporte a largo plazo (**LTS** - *Long Term Support*) del lenguaje Java. Provee el compilador (`javac`) y el entorno de ejecución (`java`).
* **Maven (`mvn`):** Herramienta de automatización de compilación y gestión de dependencias en Java basada en un archivo llamado `pom.xml`.
* **Surefire (`maven-surefire-plugin`):** Plugin de Maven encargado de buscar y ejecutar automáticamente las pruebas unitarias (JUnit) y generar reportes en formato XML y texto.
* **JaCoCo (`jacoco-maven-plugin`):** Herramienta que mide la **cobertura de código** (*Code Coverage*). Analiza qué porcentaje de métodos, líneas e instrucciones fueron realmente ejecutadas por las pruebas automatizadas.
* **SonarQube:** Plataforma de inspección continua de calidad de código. Escanea el código fuente para detectar **Bugs** (errores), **Vulnerabilidades** (fallos de seguridad), **Security Hotspots** (zonas sensibles que requieren revisión) y **Code Smells** (malas prácticas de programación).
* **SonarScanner (`sonar-maven-plugin`):** Complemento de Maven que recopila los archivos compilados y los resultados de JaCoCo y los envía al servidor SonarQube.
* **Trivy:** Escáner de seguridad para contenedores, sistemas de archivos y dependencias. Detecta librerías con vulnerabilidades conocidas (CVE) en el proyecto.
* **Jenkins:** Servidor de automatización e Integración Continua (**CI** - *Continuous Integration*). Ejecuta tareas automáticas denominadas **Pipelines**.
* **Pipeline / Jenkinsfile:** Guión declarativo que describe las fases de construcción de un proyecto (descargar código, compilar, probar, analizar y empaquetar).
* **Modo Incógnito / Privado:** Ventana de navegador web que no comparte cookies ni sesiones activas. Permite comprobar que los enlaces a repositorios sean públicos y accesibles por el profesor sin requerir credenciales personales.

---

### 1.2 Requisitos previos en tu equipo (Windows con PowerShell)
Antes de tomar la primera captura, asegúrate de tener activos los siguientes servicios:
1. **Docker Desktop:** Iniciado y en estado *"Engine running"*.
2. **Contenedor de Jenkins activo:** Ejecutándose en Docker (usualmente en el puerto `8080`).
3. **Contenedor de SonarQube activo:** Ejecutándose en Docker (puerto `9000`).
4. **Red Docker compartida:** Ambos contenedores deben poder comunicarse entre sí (por ejemplo, en la red `cinet` o similar).
5. **Navegador web listo:** Google Chrome, Edge o Firefox con soporte para navegación en modo incógnito.

---

### 1.3 Reglas de oro para la toma de capturas válidas
Una captura rechazada en una auditoría suele deberse a recortes excesivos. Sigue siempre estas tres reglas:
1. **Incluir la barra de direcciones (URL):** Toda captura de navegador (Jenkins, SonarQube, GitHub, Video) **debe mostrar obligatoriamente la barra de direcciones superior con la URL completa y visible**.
2. **Mostrar la fecha y hora del sistema:** En la esquina inferior derecha de Windows (barra de tareas), la fecha y hora deben ser visibles siempre que sea posible. Esto demuestra autenticidad y coincidencia temporal.
3. **No recortar el contexto ni la consola:** En capturas de terminal PowerShell o CMD, asegúrate de que se aprecie:
   - El comando completo ejecutado.
   - La carpeta donde estás parado (`PS C:\...\admin-proyectos>`).
   - El resultado completo en pantalla (por ejemplo, `BUILD SUCCESS`, `Total time`, `Finished at`).

---

## 2. Convención de nombres de archivos

Todas las capturas deben guardarse obligatoriamente en la carpeta:
`docs/evidencias/capturas/`

La nomenclatura sigue el patrón:
`[SECCION]-[NUMERO]_[descripcion-corta-en-kebab-case].png`

* **`P1-xx_...`**: Evidencias de la **Parte 1** del Word (Actualización tecnológica a Java 21 y configuración base de Jenkins).
* **`P2-xx_...`**: Evidencias de la **Parte 2** del Word (Pruebas unitarias, JaCoCo, SonarQube, Trivy, Pipelines y Video).
* **`R6-xx_...`**: Evidencias de la **Sección 6** del Word (Tablas de control, versiones, métricas comparativas e incidencias I-01 a I-08).

Formato de imagen recomendado: **PNG** (captura nítida sin compresión borrosa de texto). En Windows puedes presionar `Windows + Shift + S` para seleccionar el área o `Alt + Impr Pant` para capturar la ventana activa.

---

## 3. Checklist numerada de evidencias (Orden estricto del documento Word)

---

### PARTE 1: Actualización Tecnológica a Java 21 y Configuración de Jenkins (Word: Criterios 1.1 a 1.7)

---

#### Evidencia P1-01: Compilación exitosa del microservicio Frontend (`Ejercicio5Cliente`)
* **Archivo:** `P1-01_build-success-frontend.png`
* **Sección Word:** *Parte 1, Criterio: "Ambos microservicios migrados y compilando con Java 21"*
* **Qué debe aparecer:**
  - Consola PowerShell mostrando la ruta `admin-proyectos\Ejercicio5Cliente`.
  - El comando `mvn clean compile` o `mvn clean verify`.
  - El bloque final con el texto `[INFO] BUILD SUCCESS` destacado.
  - La línea que indique la versión de Java utilizada (Java 21).
* **Paso a paso en PowerShell:**
  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\Ejercicio5Cliente"
  mvn clean compile
  ```
  *(Equivalente en CMD: mismo comando tras `cd Ejercicio5Cliente`. En Linux/Bash: `./mvnw clean compile`).*
* **Qué NO debe faltar:** El letrero verde o texto `BUILD SUCCESS`, el tiempo total de ejecución y la ausencia de errores (`BUILD FAILURE`).
* **Dato para la tabla del Word:**
  - *Microservicio:* `Ejercicio5Cliente` (Frontend)
  - *Versión Java:* Java 21 LTS
  - *Resultado:* `BUILD SUCCESS`
  - *Tiempo de compilación:* Tomar el dato real de la consola (ej. `3.450 s`).

---

#### Evidencia P1-02: Compilación exitosa del microservicio Backend (`Ejercicio5MyAPIGestor`)
* **Archivo:** `P1-02_build-success-backend.png`
* **Sección Word:** *Parte 1, Criterio: "Ambos microservicios migrados y compilando con Java 21"*
* **Qué debe aparecer:**
  - Consola PowerShell en la ruta `admin-proyectos\Ejercicio5MyAPIGestor`.
  - El comando ejecutado y el letrero `[INFO] BUILD SUCCESS`.
  - El uso de `maven-compiler-plugin` compilando con JDK 21.
* **Paso a paso en PowerShell:**
  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\Ejercicio5MyAPIGestor"
  mvn clean compile
  ```
* **Qué NO debe faltar:** La leyenda `BUILD SUCCESS`, el nombre del artefacto `Ejercicio5MyAPIGestor-0.0.1-SNAPSHOT` y la marca de tiempo de finalización.
* **Dato para la tabla del Word:**
  - *Microservicio:* `Ejercicio5MyAPIGestor` (Backend)
  - *Versión Java:* Java 21 LTS
  - *Resultado:* `BUILD SUCCESS`
  - *Tiempo de compilación:* Tomar el dato real de la consola (ej. `4.120 s`).

---

#### Evidencia P1-03: Versión de Java dentro del contenedor de Jenkins
* **Archivo:** `P1-03_jenkins-java-version.png`
* **Sección Word:** *Parte 1, Criterio: "Jenkins configurado para utilizar JDK 21"*
* **Qué debe aparecer:**
  - Terminal PowerShell ejecutando `docker exec` contra el contenedor de Jenkins `[POR CONFIRMAR si el contenedor se llama 'jenkins']`.
  - La salida oficial de `openjdk version "21..."` o `Temurin-21...` demostrando que Jenkins corre sobre runtime Java 21.
* **Paso a paso en PowerShell:**
  ```powershell
  docker ps
  docker exec jenkins java -version
  ```
  *(Nota: Si tu contenedor tiene otro nombre en `docker ps`, sustituye `jenkins` por el nombre real).*
* **Qué NO debe faltar:** La línea exacta `openjdk version "21.x.x"` y la ruta de runtime.
* **Dato para la tabla del Word:**
  - *Entorno:* Contenedor Docker Jenkins (`jenkins/jenkins:lts-jdk21`)
  - *Versión detectada:* Escribir la versión exacta devuelta por el comando (ej. `21.0.12.1` o la que aparezca en pantalla).

---

#### Evidencia P1-04: Configuración de JDK 21 en la interfaz web de Jenkins
* **Archivo:** `P1-04_jenkins-tools-jdk21.png`
* **Sección Word:** *Parte 1, Criterio: "Jenkins configurado para utilizar JDK 21"*
* **Qué debe aparecer:**
  - Navegador web con URL visible: `http://localhost:8080/manage/configureTools/` (o Administrar Jenkins > Tools).
  - La sección desplegada **JDK installations** o **Instalaciones de JDK**.
  - El campo **Name:** `JDK21`.
  - El campo **JAVA_HOME:** `/opt/java/openjdk` (o la ruta interna del JDK 21 en el contenedor).
* **Paso a paso:**
  1. Abre el navegador y entra a `http://localhost:8080`.
  2. En el menú lateral izquierdo haz clic en **Administrar Jenkins** (*Manage Jenkins*).
  3. Haz clic en **Herramientas** (*Tools*).
  4. Localiza el apartado **JDK** y despliega los detalles de `JDK21`.
  5. Toma la captura asegurándote de que se vea la URL y ambos campos.
* **Qué NO debe faltar:** La URL completa en la barra de direcciones y la casilla *Install automatically* desmarcada (ya que usa la ruta local del contenedor).
* **Dato para la tabla del Word:**
  - *Identificador de herramienta:* `JDK21`
  - *Ruta JAVA_HOME asignada:* `/opt/java/openjdk`

---

#### Evidencia P1-05: Versión de Maven ejecutada en Jenkins
* **Archivo:** `P1-05_jenkins-mvn-version.png`
* **Sección Word:** *Parte 1, Criterio: "Maven compatible con Java 21 configurado en Jenkins"*
* **Qué debe aparecer:**
  - Consola PowerShell consultando la versión de Maven instalada o accesible dentro de Jenkins.
  - La versión de Apache Maven (ej. `3.9.9` o compatible con JDK 21 >= 3.8.8) y la asociación con Java 21.
* **Paso a paso en PowerShell:**
  ```powershell
  # Si Maven está instalado en el PATH del contenedor:
  docker exec jenkins mvn -v
  # O si fue configurado como herramienta automática en el directorio de herramientas:
  docker exec jenkins /var/jenkins_home/tools/hudson.tasks.Maven_MavenInstallation/Maven21/bin/mvn -v
  ```
* **Qué NO debe faltar:** La línea `Apache Maven 3.x.x` vinculada a `Java version: 21`.
* **Dato para la tabla del Word:**
  - *Versión de Maven:* Tomar el dato exacto (ej. `Apache Maven 3.9.9`).
  - *Compatibilidad comprobada:* Soporta compilación en Java 21 sin errores de bytecode.

---

#### Evidencia P1-06: Configuración de Maven en la interfaz de Jenkins (Tools)
* **Archivo:** `P1-06_jenkins-tools-maven.png`
* **Sección Word:** *Parte 1, Criterio: "Maven compatible con Java 21 configurado en Jenkins"*
* **Qué debe aparecer:**
  - Navegador web en `http://localhost:8080/manage/configureTools/`.
  - El bloque **Maven installations** o **Instalaciones de Maven**.
  - El campo **Name:** `Maven21`.
  - La opción seleccionada (ej. *Install automatically* desde Apache versión `3.9.9` o ruta directa `MAVEN_HOME`).
* **Paso a paso:**
  1. En `Manage Jenkins > Tools`, baja hasta la sección **Maven**.
  2. Despliega la configuración del Maven nombrado `Maven21`.
  3. Captura la pantalla mostrando la URL del navegador y la versión elegida.
* **Qué NO debe faltar:** Nombre de la herramienta (`Maven21`) y la versión de Maven seleccionada.
* **Dato para la tabla del Word:**
  - *Identificador:* `Maven21`
  - *Método de provisión:* Instalación automática Apache Maven 3.9.9.

---

#### Evidencia P1-07: Identificación de los 4 archivos POM en el repositorio
* **Archivo:** `P1-07_cuatro-pom-archivos.png`
* **Sección Word:** *Parte 1, Criterio: "Dos POM originales y dos actualizados, identificados en el repositorio"*
* **Qué debe aparecer:**
  - Vista del explorador de Windows o del explorador de GitHub mostrando las carpetas reales:
    1. `evidencias/originales/pom-Cliente-original.xml`
    2. `evidencias/originales/pom-MyAPIGestor-original.xml`
    3. `evidencias/actualizados/pom-Cliente-actualizado.xml`
    4. `evidencias/actualizados/pom-MyAPIGestor-actualizado.xml`
* **Paso a paso en PowerShell (si deseas capturar terminal):**
  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos"
  Get-ChildItem -Recurse evidencias\*.xml | Select-Object FullName
  ```
  *(O abre la carpeta `admin-proyectos\evidencias` en el Explorador de Archivos de Windows o en la web de GitHub y captura la ventana completa).*
* **Qué NO debe faltar:** Que se distingan con total claridad las subcarpetas `originales/` y `actualizados/` y los nombres de los 4 archivos `.xml`.
* **Dato para la tabla del Word:**
  - *Rutas originales:* `evidencias/originales/pom-Cliente-original.xml` (Java 17) y `evidencias/originales/pom-MyAPIGestor-original.xml` (Java 17).
  - *Rutas actualizadas:* `evidencias/actualizados/pom-Cliente-actualizado.xml` (Java 21) y `evidencias/actualizados/pom-MyAPIGestor-actualizado.xml` (Java 21).

---

#### Evidencia P1-08: Bloques de plugins en el POM del Frontend (`Ejercicio5Cliente`)
* **Archivo:** `P1-08_pom-plugins-frontend.png`
* **Sección Word:** *Parte 1, Criterio: "Plugins SonarScanner, JaCoCo y Surefire configurados"*
* **Qué debe aparecer:**
  - El archivo `Ejercicio5Cliente/pom.xml` abierto en el editor de código (VS Code, IntelliJ o Notepad++).
  - El bloque `<plugins>` mostrando:
    1. `maven-surefire-plugin` (versión `3.2.5`).
    2. `jacoco-maven-plugin` (versión `0.8.12` o `0.8.13`).
    3. `sonar-maven-plugin` (versión obligatoria `5.5.0.6356`).
* **Paso a paso:**
  1. Abre `admin-proyectos\Ejercicio5Cliente\pom.xml` en tu editor.
  2. Ubica las líneas entre `<build><plugins>` y `</plugins></build>`.
  3. Asegúrate de que las versiones de los 3 plugins queden visibles en una sola captura.
* **Qué NO debe faltar:** El número de versión explícito de cada plugin y la propiedad `<java.version>21</java.version>`.
* **Dato para la tabla del Word:**
  - *Surefire:* `3.2.5`
  - *JaCoCo:* `0.8.12` / `0.8.13`
  - *SonarScanner:* `5.5.0.6356`

---

#### Evidencia P1-09: Bloques de plugins en el POM del Backend (`Ejercicio5MyAPIGestor`)
* **Archivo:** `P1-09_pom-plugins-backend.png`
* **Sección Word:** *Parte 1, Criterio: "Plugins SonarScanner, JaCoCo y Surefire configurados"*
* **Qué debe aparecer:**
  - El archivo `Ejercicio5MyAPIGestor/pom.xml` abierto en el editor de código.
  - El bloque `<plugins>` con `maven-surefire-plugin:3.2.5`, `jacoco-maven-plugin:0.8.13` (o `0.8.12`) con exclusión de `**/*Application.class`, y `sonar-maven-plugin:5.5.0.6356`.
* **Paso a paso:**
  1. Abre `admin-proyectos\Ejercicio5MyAPIGestor\pom.xml`.
  2. Ajusta el zoom para que se aprecien las etiquetas `<plugin>` de Surefire, JaCoCo y SonarScanner.
  3. Captura la ventana del editor.
* **Qué NO debe faltar:** Las etiquetas `<groupId>`, `<artifactId>` y `<version>` de los 3 plugins en el microservicio backend.
* **Dato para la tabla del Word:**
  - Confirmación de las 3 versiones de plugins configuradas en el backend.

---

#### Evidencia P1-10: Reportes generados en disco de Surefire y JaCoCo
* **Archivo:** `P1-10_reportes-generados-carpetas.png`
* **Sección Word:** *Parte 1, Criterio: "Reportes generados de JaCoCo y Surefire"*
* **Qué debe aparecer:**
  - Explorador de archivos de Windows o PowerShell listando las carpetas de salida tras compilar:
    - `target/surefire-reports/` conteniendo archivos `TEST-*.xml` o `.txt`.
    - `target/site/jacoco/` conteniendo `index.html` y `jacoco.xml`.
* **Paso a paso en PowerShell:**
  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\Ejercicio5MyAPIGestor"
  Get-ChildItem target\surefire-reports, target\site\jacoco | Select-Object FullName
  ```
* **Qué NO debe faltar:** La presencia física del archivo `index.html` (JaCoCo) y de los reportes `TEST-*.xml` (Surefire).
* **Dato para la tabla del Word:**
  - *Ruta reporte JaCoCo:* `Ejercicio5MyAPIGestor/target/site/jacoco/index.html`
  - *Ruta reportes Surefire:* `Ejercicio5MyAPIGestor/target/surefire-reports/`

---

#### Evidencia P1-11: Enlaces de GitHub abiertos en ventana de Incógnito (Sin sesión)
* **Archivo:** `P1-11_github-repos-incognito.png`
* **Sección Word:** *Parte 1, Criterio: "Dos ligas de GitHub con cambios y proyectos utilizables"*
* **Qué debe aparecer:**
  - Ventana de incógnito del navegador (ícono de incógnito/privado visible).
  - Barra de direcciones con la URL pública del repositorio:
    `https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto`
    `[POR CONFIRMAR si el alumno utiliza este repo monorepo o dos URLs independientes en su perfil personal]`.
  - El botón superior derecho debe decir **"Sign in"** (demostrando que NO hay sesión iniciada y que cualquier evaluador puede acceder libremente).
* **Paso a paso:**
  1. Presiona `Ctrl + Shift + N` en Chrome/Edge para abrir una ventana privada/incógnito.
  2. Pega la URL del repositorio de GitHub.
  3. Captura la pantalla completa asegurando que se vea la URL y el botón *Sign in*.
* **Qué NO debe faltar:** Ícono de incógnito, barra de URL legible y ausencia de avatar de usuario logueado.
* **Dato para la tabla del Word:**
  - *URL del repositorio:* Escribir la URL pública real.
  - *Estado de acceso:* Público (verificado sin credenciales).

---

#### Evidencia P1-12: Historial de commits en GitHub de la actualización
* **Archivo:** `P1-12_github-commits-actualizacion.png`
* **Sección Word:** *Parte 1, Criterio: "Dos ligas de GitHub con cambios y proyectos utilizables"*
* **Qué debe aparecer:**
  - Pantalla del historial de commits en GitHub (`https://github.com/.../commits/main`).
  - Los mensajes de commit donde se actualizó a Java 21 (ej. `feat: upgrade microservices to Java 21...`, `Configurar JaCoCo...`, etc.).
  - Los hashes de commit cortos y la fecha.
* **Paso a paso:**
  1. En GitHub, entra al repositorio y haz clic en el reloj de **commits**.
  2. Captura la lista con los commits de la actualización.
* **Qué NO debe faltar:** Mensajes de commit descriptivos y fechas recientes.
* **Dato para la tabla del Word:**
  - *Hashes de commit relevantes:* Tomar los hashes reales (ej. `7bda72b`, `127dae8`, `6ed3d26`, `970247e`).

---

---

### PARTE 2: Pruebas, Cobertura, Seguridad y Pipelines CI (Word: Criterios 2.1 a 2.6)

---

#### Evidencia P2-01: Ejecución de pruebas del Backend con 0 fallos (`mvn verify`)
* **Archivo:** `P2-01_pruebas-fallos-cero-backend.png`
* **Sección Word:** *Parte 2, Criterio: "Pruebas automatizadas completas de métodos y casos relevantes"*
* **Qué debe aparecer:**
  - Consola PowerShell tras ejecutar las pruebas en `Ejercicio5MyAPIGestor`.
  - El resumen final de Surefire:
    `Tests run: X, Failures: 0, Errors: 0, Skipped: 0`.
  - El mensaje final `BUILD SUCCESS`.
* **Paso a paso en PowerShell:**
  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\Ejercicio5MyAPIGestor"
  mvn clean verify
  ```
* **Qué NO debe faltar:** El número total de pruebas (`Tests run`), `Failures: 0`, `Errors: 0` y `BUILD SUCCESS`.
* **Dato para la tabla del Word:**
  - *Total de pruebas ejecutadas:* Número real reportado en consola (ej. 23 pruebas).
  - *Fallos:* 0
  - *Errores:* 0

---

#### Evidencia P2-02: Ejecución de pruebas del Frontend con 0 fallos (`mvn verify`)
* **Archivo:** `P2-02_pruebas-fallos-cero-frontend.png`
* **Sección Word:** *Parte 2, Criterio: "Pruebas automatizadas completas de métodos y casos relevantes"*
* **Qué debe aparecer:**
  - Consola PowerShell tras ejecutar las pruebas en `Ejercicio5Cliente`.
  - El resumen de pruebas: `Tests run: Y, Failures: 0, Errors: 0, Skipped: 0`.
  - El mensaje final `BUILD SUCCESS`.
* **Paso a paso en PowerShell:**
  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\Ejercicio5Cliente"
  mvn clean verify
  ```
* **Qué NO debe faltar:** Conteo de pruebas, 0 fallos y `BUILD SUCCESS`.
* **Dato para la tabla del Word:**
  - *Total de pruebas ejecutadas Frontend:* Dato real reportado.
  - *Fallos:* 0

---

#### Evidencia P2-03: Reporte JaCoCo del Backend con cobertura de métodos evaluables
* **Archivo:** `P2-03_jacoco-cobertura-metodos-backend.png`
* **Sección Word:** *Parte 2, Criterio: "Reporte JaCoCo y evidencias de cobertura"*
* **Qué debe aparecer:**
  - Navegador web abriendo el archivo local:
    `file:///C:/INGENIERIA_4_AGOSTO-DIC2026/ENRIQUE/UNIDAD I/admin-proyectos/Ejercicio5MyAPIGestor/target/site/jacoco/index.html`.
  - Tabla de paquetes (`com.mx.cbtis.gestor.controller`, `com.mx.cbtis.gestor.repository`, `modelo`).
  - La columna **Method** mostrando el porcentaje de cobertura de métodos evaluables (meta: 100% de métodos evaluables con exclusión de `*Application.class`).
* **Paso a paso:**
  1. En PowerShell abre el reporte en tu navegador predeterminado:
     ```powershell
     Start-Process "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\Ejercicio5MyAPIGestor\target\site\jacoco\index.html"
     ```
  2. Captura la pantalla mostrando la barra de direcciones local y la tabla de resumen.
* **Qué NO debe faltar:** La columna "Missed Methods / Cov." y las exclusiones técnicas justificadas (la clase de arranque `Ejercicio5MyApiGestorApplication.java` que solo invoca `SpringApplication.run`).
* **Dato para la tabla del Word:**
  - *Porcentaje de métodos cubiertos:* Tomar el dato exacto de la tabla (ej. `100%`).
  - *Líneas cubiertas:* Tomar el dato exacto (ej. `92%` o el real obtenido).

---

#### Evidencia P2-04: Reporte JaCoCo del Frontend con cobertura de métodos evaluables
* **Archivo:** `P2-04_jacoco-cobertura-metodos-frontend.png`
* **Sección Word:** *Parte 2, Criterio: "Reporte JaCoCo y evidencias de cobertura"*
* **Qué debe aparecer:**
  - Navegador web con el reporte:
    `file:///C:/INGENIERIA_4_AGOSTO-DIC2026/ENRIQUE/UNIDAD I\admin-proyectos\Ejercicio5Cliente\target\site\jacoco\index.html`.
  - Cobertura de métodos en `com.mx.cbtis.controller` (`GestorController`).
* **Paso a paso:**
  ```powershell
  Start-Process "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos\Ejercicio5Cliente\target\site\jacoco\index.html"
  ```
* **Qué NO debe faltar:** Vista desglosada por paquetes y porcentaje de métodos.
* **Dato para la tabla del Word:**
  - *Porcentaje de métodos cubiertos:* Dato real obtenido en el Frontend.

---

#### Evidencia P2-05: Ejecución de Trivy excluyendo carpetas `target`
* **Archivo:** `P2-05_trivy-comando-exclusion-target.png`
* **Sección Word:** *Parte 2, Criterio: "Escaneo de vulnerabilidades excluyendo carpetas target"*
* **Qué debe aparecer:**
  - Terminal PowerShell con el comando exacto ejecutando Trivy con el parámetro `--skip-dirs "**/target"` o `--skip-dirs "target"`.
  - La salida escaneando el sistema de archivos del proyecto sin entrar a los binarios temporales de `target/`.
  - Resumen de vulnerabilidades detectadas por severidad (`UNKNOWN`, `LOW`, `MEDIUM`, `HIGH`, `CRITICAL`).
* **Paso a paso en PowerShell:**
  ```powershell
  cd "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos"
  # Ejecución mediante Trivy instalado localmente o dentro del contenedor:
  trivy fs --skip-dirs "**/target" --severity HIGH,CRITICAL .
  # Si usas Trivy dentro de Docker:
  docker run --rm -v "C:\INGENIERIA_4_AGOSTO-DIC2026\ENRIQUE\UNIDAD I\admin-proyectos:/root/src" aquasec/trivy:latest fs --skip-dirs "**/target" /root/src
  ```
* **Qué NO debe faltar:** El parámetro `--skip-dirs "**/target"` visible en la línea de comando y la tabla de resumen resultante.
* **Dato para la tabla del Word:**
  - *Comando aplicado:* `trivy fs --skip-dirs "**/target" --severity HIGH,CRITICAL .`
  - *Carpetas excluidas:* `**/target` (para evitar analizar artefactos compilados `.class` y enfocarse en código y dependencias).

---

#### Evidencia P2-06: Tabla o panel de incidencias identificadas en SonarQube y Trivy
* **Archivo:** `P2-06_tabla-incidencias-sonar-trivy.png`
* **Sección Word:** *Parte 2, Criterio: "Clasificación y atención de incidencias reales"*
* **Qué debe aparecer:**
  - Panel web de SonarQube (`http://localhost:9000/project/issues?id=...`) o resumen consolidado mostrando las incidencias detectadas (Bugs, Vulnerabilities, Security Hotspots y Code Smells).
* **Paso a paso:**
  1. Ingresa a `http://localhost:9000`.
  2. Haz clic en el proyecto (`Ejercicio5MyAPIGestor` o `Ejercicio5Cliente`).
  3. Dirígete a la pestaña **Issues**.
  4. Toma una captura donde se aprecie la lista de incidencias y sus tipos.
* **Qué NO debe faltar:** URL visible con el puerto 9000 y el desglose de severidad.
* **Dato para la tabla del Word:**
  - Conteo total de incidencias clasificadas por tipo y severidad.

---

#### Evidencia P2-07: Evidencia de commits de corrección o justificaciones de incidencias
* **Archivo:** `P2-07_commits-correccion-justificacion.png`
* **Sección Word:** *Parte 2, Criterio: "Clasificación y atención de incidencias reales"*
* **Qué debe aparecer:**
  - Vista de GitHub o de `git log` / `git diff` donde se evidencie la corrección aplicada a una incidencia real (ej. reemplazo de `!objeto.equals(null)` por `objeto != null`, o eliminación de credenciales duras) o la justificación técnica documentada.
* **Paso a paso en PowerShell:**
  ```powershell
  git log -n 5 --stat
  ```
  *(O captura la pantalla del pull request/commit en GitHub mostrando el diff en rojo y verde).*
* **Qué NO debe faltar:** El diff con el código antes (rojo) y después (verde), o el mensaje de commit claro.
* **Dato para la tabla del Word:**
  - *Hash del commit de corrección:* [POR CONFIRMAR por el alumno].
  - *Descripción:* Corrección de fallo de lógica / sanitización de dependencias.

---

#### Evidencia P2-08: Pipeline de Backend en verde en Jenkins (`pipeline-backend`)
* **Archivo:** `P2-08_pipeline-backend-verde.png`
* **Sección Word:** *Parte 2, Criterio: "Tres pipelines funcionales: frontend, backend y calidad"*
* **Qué debe aparecer:**
  - Navegador web en la URL del job: `http://localhost:8080/job/pipeline-backend/` `[POR CONFIRMAR nombre exacto del job]`.
  - La visualización de etapas (*Stage View*) completamente en **verde**:
    - *Declarative: Checkout SCM*
    - *Verificar Entorno (Java 21)*
    - *Compilar Backend*
    - *Pruebas Unitarias y Cobertura (Surefire + JaCoCo)*
    - *Empaquetar JAR*
  - Número de ejecución (#1, #2, etc.) en estado `SUCCESS`.
* **Paso a paso:**
  1. En Jenkins, entra al trabajo del backend (`pipeline-backend`).
  2. Haz clic en **Build Now** (*Construir ahora*) y espera a que termine.
  3. Captura la pantalla mostrando la URL, el número de build y todas las etapas en verde.
* **Qué NO debe faltar:** Todas las etapas con fondo verde brillante, tiempo de cada etapa y el número de build.
* **Dato para la tabla del Word:**
  - *Nombre del Job:* `pipeline-backend`
  - *Build #:* Tomar el número real (ej. `#3`).
  - *Estado:* `SUCCESS` (Verde).
  - *Duración total:* Dato real (ej. `45 s`).

---

#### Evidencia P2-09: Archivo `Jenkinsfile` del Backend en el editor
* **Archivo:** `P2-09_jenkinsfile-backend.png`
* **Sección Word:** *Parte 2, Criterio: "Tres pipelines funcionales: frontend, backend y calidad"*
* **Qué debe aparecer:**
  - El archivo `Ejercicio5MyAPIGestor/Jenkinsfile` `[POR CONFIRMAR en repositorio]` abierto en el editor de código mostrando la sintaxis `pipeline { agent any ... tools { jdk 'JDK21'; maven 'Maven21' } ... }`.
* **Paso a paso:**
  1. Abre el archivo en VS Code o tu editor favorito.
  2. Muestra las secciones `pipeline`, `tools` y las primeras etapas (`stages`).
  3. Captura la ventana completa del editor.
* **Qué NO debe faltar:** La referencia explícita a las herramientas globales `JDK21` y `Maven21`.
* **Dato para la tabla del Word:**
  - Ruta del archivo: `Ejercicio5MyAPIGestor/Jenkinsfile`.

---

#### Evidencia P2-10: Pipeline de Frontend en verde en Jenkins (`pipeline-frontend`)
* **Archivo:** `P2-10_pipeline-frontend-verde.png`
* **Sección Word:** *Parte 2, Criterio: "Tres pipelines funcionales: frontend, backend y calidad"*
* **Qué debe aparecer:**
  - Navegador web en `http://localhost:8080/job/pipeline-frontend/` `[POR CONFIRMAR nombre exacto del job]`.
  - Vista de etapas (*Stage View*) en **verde**:
    - *Checkout*
    - *Validar Java 21*
    - *Compilar Frontend*
    - *Pruebas y Cobertura*
    - *Generar Artefacto*
  - Estado `SUCCESS`.
* **Paso a paso:**
  1. En Jenkins, abre el job `pipeline-frontend` y pulsa **Build Now**.
  2. Al terminar con éxito, captura la pantalla completa con la barra de direcciones.
* **Qué NO debe faltar:** Barra de URL, número de compilación y todas las cajas de etapa en verde.
* **Dato para la tabla del Word:**
  - *Nombre del Job:* `pipeline-frontend`
  - *Build #:* Número real ejecutado.
  - *Resultado:* `SUCCESS`.

---

#### Evidencia P2-11: Archivo `Jenkinsfile` del Frontend en el editor
* **Archivo:** `P2-11_jenkinsfile-frontend.png`
* **Sección Word:** *Parte 2, Criterio: "Tres pipelines funcionales: frontend, backend y calidad"*
* **Qué debe aparecer:**
  - El archivo `Ejercicio5Cliente/Jenkinsfile` `[POR CONFIRMAR en repositorio]` abierto en el editor.
  - Estructura declarativa con las etapas de compilación y empaquetado del Frontend.
* **Paso a paso:**
  1. Abre `Ejercicio5Cliente/Jenkinsfile`.
  2. Captura las líneas de etapas del pipeline.
* **Qué NO debe faltar:** Etapas de compilación y pruebas dirigidas a `Ejercicio5Cliente`.
* **Dato para la tabla del Word:**
  - Ruta del archivo: `Ejercicio5Cliente/Jenkinsfile`.

---

#### Evidencia P2-12: Pipeline de Calidad / Base de Datos en verde en Jenkins (`pipeline-calidad`)
* **Archivo:** `P2-12_pipeline-calidad-verde.png`
* **Sección Word:** *Parte 2, Criterio: "Tres pipelines funcionales: frontend, backend y calidad"*
* **Qué debe aparecer:**
  - Navegador web en `http://localhost:8080/job/pipeline-calidad/` `[POR CONFIRMAR nombre exacto del job]`.
  - Vista de etapas en **verde**:
    - *Pruebas y Cobertura*
    - *SonarQube Backend & Frontend*
    - *Quality Gate*
    - *Escaneo de Seguridad Trivy*
  - Estado general `SUCCESS`.
* **Paso a paso:**
  1. En Jenkins, abre el trabajo `pipeline-calidad` (o `pipeline-analisis-calidad`).
  2. Haz clic en **Build Now**.
  3. Espera la confirmación del Webhook del Quality Gate de SonarQube y el análisis de Trivy.
  4. Captura la pantalla mostrando todas las etapas completadas.
* **Qué NO debe faltar:** La etapa del *Quality Gate* y la etapa de *Trivy* exitosas sin abortar el build.
* **Dato para la tabla del Word:**
  - *Nombre del Job:* `pipeline-calidad`
  - *Build #:* Número real.
  - *Resultado:* `SUCCESS`.

---

#### Evidencia P2-13: Archivo `Jenkinsfile` del Pipeline de Calidad en el editor
* **Archivo:** `P2-13_jenkinsfile-calidad.png`
* **Sección Word:** *Parte 2, Criterio: "Tres pipelines funcionales: frontend, backend y calidad"*
* **Qué debe aparecer:**
  - El archivo `Jenkinsfile.calidad` `[POR CONFIRMAR en repositorio]` en el editor.
  - Bloques que invoquen `withSonarQubeEnv('SonarQube')`, `waitForQualityGate()` y la ejecución de `trivy fs --skip-dirs "**/target"`.
* **Paso a paso:**
  1. Abre `Jenkinsfile.calidad` en el editor.
  2. Captura el bloque donde se invocan SonarQube y Trivy.
* **Qué NO debe faltar:** El comando de exclusión de carpetas `target` y la espera del Quality Gate.
* **Dato para la tabla del Word:**
  - Ruta: `Jenkinsfile.calidad` (en la raíz del proyecto).

---

#### Evidencia P2-14: Enlace y carátula del video de ejecución en modo Incógnito
* **Archivo:** `P2-14_enlace-video-ejecucion.png`
* **Sección Word:** *Parte 2, Criterio: "Video de ejecución y explicación del aprendizaje"*
* **Qué debe aparecer:**
  - Navegador web en ventana de incógnito reproduciendo el video en YouTube, Google Drive o OneDrive `[POR CONFIRMAR enlace por el alumno]`.
  - La URL del video visible en la barra de direcciones.
  - El título del video y los primeros segundos de reproducción sin solicitar contraseña ni inicio de sesión institucional restrictivo.
* **Paso a paso:**
  1. Abre una ventana de incógnito (`Ctrl + Shift + N`).
  2. Pega el enlace público del video.
  3. Presiona Play y captura la ventana completa.
* **Qué NO debe faltar:** Barra de direcciones con el enlace al video, ícono de modo incógnito y vista del reproductor.
* **Dato para la tabla del Word:**
  - *URL del video:* Pegar el enlace exacto (ej. `https://youtu.be/...` o `https://drive.google.com/...`).
  - *Duración total:* Dato real (ej. `8 min 30 s`).

---

---

### SECCIÓN 6: Resumen de Evidencias, Tablas de Control y Verificación (Word: Sección 6)

---

#### Evidencia R6-01: Versión de Java en la máquina local (PowerShell)
* **Archivo:** `R6-01_version-java-local.png`
* **Sección Word:** *Sección 6.1: Versiones de herramientas del entorno*
* **Qué debe aparecer:** Salida de `java -version` en la terminal local del alumno en Windows mostrando Java 21 LTS.
* **Paso a paso:**
  ```powershell
  java -version
  ```
* **Qué NO debe faltar:** Texto `openjdk version "21..."` o `java version "21..."`.
* **Dato para Word:** Versión exacta y fabricante (ej. `Java 21.0.x Oracle / Temurin / Eclipse Adoptium`).

---

#### Evidencia R6-02: Versión de Java en el contenedor Jenkins
* **Archivo:** `R6-02_version-java-jenkins.png`
* **Sección Word:** *Sección 6.1: Versiones de herramientas del entorno*
* **Qué debe aparecer:** `docker exec jenkins java -version` mostrando el runtime interno de Jenkins.
* **Paso a paso:**
  ```powershell
  docker exec jenkins java -version
  ```
* **Qué NO debe faltar:** `Temurin-21...` o `openjdk version "21.x"`.
* **Dato para Word:** Versión del JDK interna del contenedor.

---

#### Evidencia R6-03: Versión de Maven en la máquina local (PowerShell)
* **Archivo:** `R6-03_version-mvn-local.png`
* **Sección Word:** *Sección 6.1: Versiones de herramientas del entorno*
* **Qué debe aparecer:** Salida de `mvn -v` en la terminal local de Windows.
* **Paso a paso:**
  ```powershell
  mvn -v
  ```
* **Qué NO debe faltar:** Versión de Apache Maven y ruta de `Java home`.
* **Dato para Word:** Versión exacta de Maven instalada en Windows (ej. `3.9.9`).

---

#### Evidencia R6-04: Versión de Maven en Jenkins
* **Archivo:** `R6-04_version-mvn-jenkins.png`
* **Sección Word:** *Sección 6.1: Versiones de herramientas del entorno*
* **Qué debe aparecer:** Versión de Maven dentro de Jenkins.
* **Paso a paso:**
  ```powershell
  docker exec jenkins mvn -v
  ```
* **Qué NO debe faltar:** Versión `3.9.x` asociada a Java 21.
* **Dato para Word:** Versión de Maven reportada en Jenkins.

---

#### Evidencia R6-05: Vista consolidada de versiones de plugins en POM
* **Archivo:** `R6-05_versiones-plugins-pom.png`
* **Sección Word:** *Sección 6.1: Versiones de herramientas del entorno*
* **Qué debe aparecer:** Captura del bloque `<properties>` o tabla comparativa del POM con:
  - `sonar-maven-plugin: 5.5.0.6356`
  - `jacoco-maven-plugin: 0.8.12` / `0.8.13`
  - `maven-surefire-plugin: 3.2.5`
* **Paso a paso:**
  Abre `Ejercicio5MyAPIGestor/pom.xml` y captura la sección de propiedades y plugins donde se definen las 3 versiones.
* **Qué NO debe faltar:** Las tres versiones de plugins claramente legibles.
* **Dato para Word:** Tabla con nombres de plugin, artefacto y versión oficial.

---

#### Evidencia R6-06: Tabla comparativa de cobertura JaCoCo por proyecto
* **Archivo:** `R6-06_tabla-cobertura-proyectos.png`
* **Sección Word:** *Sección 6.2: Cobertura por proyecto*
* **Qué debe aparecer:** Tabla comparativa (o captura de ambos reportes JaCoCo) comparando el Backend y el Frontend en:
  - Cobertura de instrucciones (Instructions)
  - Cobertura de ramas (Branches)
  - Cobertura de líneas (Lines)
  - Cobertura de métodos (Methods - Meta: 100% de métodos evaluables)
* **Paso a paso:**
  Coloca lado a lado los navegadores con los `index.html` de `Ejercicio5MyAPIGestor` y `Ejercicio5Cliente` o captura la tabla elaborada en el Word.
* **Qué NO debe faltar:** Métodos totales vs métodos cubiertos por proyecto.
* **Dato para Word:** Llenar la tabla de cobertura con los porcentajes reales de cada microservicio.

---

#### Evidencia R6-07: Tabla comparativa de pruebas por proyecto
* **Archivo:** `R6-07_tabla-pruebas-proyectos.png`
* **Sección Word:** *Sección 6.3: Pruebas unitarias y de integración por proyecto*
* **Qué debe aparecer:** Resumen consolidado de pruebas:
  - Microservicio Frontend: Pruebas ejecutadas, fallos (0), errores (0), omitidas (0), tiempo.
  - Microservicio Backend: Pruebas ejecutadas, fallos (0), errores (0), omitidas (0), tiempo.
* **Paso a paso:**
  Ejecuta `mvn test` en ambos proyectos y captura el resumen de consola de Surefire de cada uno.
* **Qué NO debe faltar:** Verificación de 0 fallos y 0 errores en ambos microservicios.
* **Dato para Word:** Cifras exactas de pruebas totales de cada proyecto.

---

#### Evidencia R6-08: Resumen de escaneo de Trivy por proyecto
* **Archivo:** `R6-08_trivy-resumen-proyectos.png`
* **Sección Word:** *Sección 6.4: Vulnerabilidades detectadas con Trivy*
* **Qué debe aparecer:** Salida del escaneo de Trivy desglosado para Backend y Frontend, comprobando que se ignoró la carpeta `target` y mostrando el conteo de vulnerabilidades por severidad.
* **Paso a paso en PowerShell:**
  ```powershell
  trivy fs --skip-dirs "**/target" Ejercicio5MyAPIGestor
  trivy fs --skip-dirs "**/target" Ejercicio5Cliente
  ```
* **Qué NO debe faltar:** El indicador de directorios omitidos (`**/target`) y el cuadro resumen de librerías escaneadas.
* **Dato para Word:** Número de vulnerabilidades clasificadas por severidad en cada proyecto.

---

#### Evidencias R6-09 a R6-16: Detalle de Incidencias Reales (I-01 a I-08)
*Nota:* Cada incidencia debe corresponder a un hallazgo genuino en SonarQube o Trivy. Captura la pantalla en SonarQube/Trivy mostrando el archivo y la línea afectada, o el commit de solución.

* **Evidencia R6-09: Incidencia I-01 (Credenciales en texto plano en Backend)**
  - *Archivo:* `R6-09_incidencia-I01.png`
  - *Descripción:* Detección de contraseña de base de datos (`password=linux`, `user=root`) en `Ejercicio5MyAPIGestor/src/main/resources/application.properties` (Security Hotspot / Vulnerability).
  - *Qué debe verse:* Línea en SonarQube o en el archivo con las credenciales expuestas.
  - *Acción:* Marcar cómo se parametrizó con variables de entorno o justificación como entorno didáctico controlado.

* **Evidencia R6-10: Incidencia I-02 (Comparación errónea con null `!equals(null)` en Controladores)**
  - *Archivo:* `R6-10_incidencia-I02.png`
  - *Descripción:* Bug detectado por SonarQube en controladores del Backend (`AsignacionesController`, `ProyectosController`, etc.) donde se hacía `if(!asignacion.equals(null))`. Esto siempre es verdadero o lanza `NullPointerException`.
  - *Qué debe verse:* La advertencia de SonarQube *"Change this condition so that it does not always evaluate to true"* o el diff del commit reemplazándolo por `if(asignacion != null)`.

* **Evidencia R6-11: Incidencia I-03 (Uso de `System.out.println` en lugar de Logger)**
  - *Archivo:* `R6-11_incidencia-I03.png`
  - *Descripción:* Code Smell en `GestorController.java` por impresión directa a consola estándar en lugar de usar un logger como `LoggerFactory.getLogger` o `@Slf4j`.
  - *Qué debe verse:* SonarQube marcando *"Replace this use of System.out or System.err by a logger"*.

* **Evidencia R6-12: Incidencia I-04 (Inyección de dependencias por campo `@Autowired`)**
  - *Archivo:* `R6-12_incidencia-I04.png`
  - *Descripción:* Code Smell en los controladores del Backend por inyección de campo en lugar de inyección por constructor.
  - *Qué debe verse:* SonarQube advirtiendo *"Remove this field injection and use constructor injection instead"*.

* **Evidencia R6-13: Incidencia I-05 (Código muerto o imports no utilizados)**
  - *Archivo:* `R6-13_incidencia-I05.png`
  - *Descripción:* Code Smell por declaraciones de librerías o variables locales que nunca se leen.
  - *Qué debe verse:* SonarQube señalando *"Remove this unused import"* o variable huérfana en el código.

* **Evidencia R6-14: Incidencia I-06 (Configuración de exclusión de carpetas de artefactos)**
  - *Archivo:* `R6-14_incidencia-I06.png`
  - *Descripción:* Detección de análisis innecesario sobre archivos compilados en `target/`.
  - *Qué debe verse:* Propiedad `<sonar.exclusions>**/target/**</sonar.exclusions>` en el `pom.xml` o parámetro `--skip-dirs "**/target"` en Trivy.

* **Evidencia R6-15: Incidencia I-07 (Vulnerabilidad de dependencia en librería externa - Trivy)**
  - *Archivo:* `R6-15_incidencia-I07.png`
  - *Descripción:* Detección de CVE en dependencias heredadas de Spring Boot o WebJars (ej. Bootstrap o Tomcat embebido) reportada por Trivy.
  - *Qué debe verse:* Tabla de Trivy con el ID del CVE (ej. `CVE-2024-...`) y severidad `HIGH`.

* **Evidencia R6-16: Incidencia I-08 (Manejo genérico de excepciones o retorno de códigos de error)**
  - *Archivo:* `R6-16_incidencia-I08.png`
  - *Descripción:* Detección de métodos que retornan enteros como flags de error en lugar de excepciones de dominio o `ResponseEntity` estructurados.
  - *Qué debe verse:* SonarQube o código fuente mostrando el método con la advertencia de diseño.

---

#### Evidencia R6-17: Tabla resumen de ejecución de Pipelines en Jenkins
* **Archivo:* `R6-17_pipeline-resumen-etapas.png`
* **Sección Word:* *Sección 6.5: Pipelines CI en Jenkins*
* **Qué debe aparecer:** Vista principal del panel de Jenkins (`http://localhost:8080`) listando los tres pipelines:
  - `pipeline-backend`
  - `pipeline-frontend`
  - `pipeline-calidad`
  Mostrando el ícono de bola azul/verde (*SUCCESS*), el último build #, la fecha de ejecución y la duración de cada uno.
* **Paso a paso:**
  1. Entra a la página de inicio de Jenkins (`http://localhost:8080`).
  2. Ajusta la vista para que aparezcan los 3 trabajos en la misma pantalla.
  3. Captura la ventana completa del navegador.
* **Qué NO debe faltar:** Los 3 nombres de jobs, sus estados en azul/verde exitoso y la URL del panel.
* **Dato para Word:** Tabla con: Job, Build #, Duración y Resultado de los tres pipelines.

---

#### Evidencia R6-18: Panel de SonarQube del Frontend (`Ejercicio5Cliente`)
* **Archivo:* `R6-18_sonarqube-panel-frontend.png`
* **Sección Word:* *Sección 6.6: Panel de SonarQube por proyecto*
* **Qué debe aparecer:**
  - Panel principal de SonarQube (`http://localhost:9000/dashboard?id=Ejercicio5Cliente`).
  - El letrero **Passed** en verde del **Quality Gate**.
  - Las métricas: Bugs (0 o justificados), Vulnerabilities (0), Hotspots Reviewed (100%), Code Smells y Coverage (%).
* **Paso a paso:**
  1. En `http://localhost:9000`, entra a `Ejercicio5Cliente`.
  2. Captura la pantalla del Dashboard con la URL visible.
* **Qué NO debe faltar:** Letrero del Quality Gate y desglose de métricas.
* **Dato para Word:** Calificaciones de confiabilidad (A), seguridad (A) y mantenibilidad (A).

---

#### Evidencia R6-19: Panel de SonarQube del Backend (`Ejercicio5MyAPIGestor`)
* **Archivo:* `R6-19_sonarqube-panel-backend.png`
* **Sección Word:* *Sección 6.6: Panel de SonarQube por proyecto*
* **Qué debe aparecer:**
  - Dashboard de `Ejercicio5MyAPIGestor` en SonarQube.
  - Quality Gate en estado **Passed** (Verde).
  - Indicadores de cobertura (JaCoCo importado) y conteo de incidencias resueltas.
* **Paso a paso:**
  1. En `http://localhost:9000`, entra a `Ejercicio5MyAPIGestor`.
  2. Captura el Dashboard completo con URL visible.
* **Qué NO debe faltar:** Nombre del proyecto coincidente y estado Passed del Quality Gate.
* **Dato para Word:** Métricas de líneas de código analizadas y porcentaje de cobertura reportado.

---

#### Evidencia R6-20: Mosaico de comprobación de enlaces verificados en modo Incógnito
* **Archivo:* `R6-20_enlaces-verificados-incognito.png`
* **Sección Word:* *Sección 6.7: Validación de accesibilidad de enlaces*
* **Qué debe aparecer:**
  - Captura donde se aprecie la apertura de los enlaces públicos en ventanas privadas/incógnito sin login:
    1. Repositorio de GitHub
    2. Enlace al Video explicativo
* **Paso a paso:**
  1. Abre una ventana de incógnito (`Ctrl + Shift + N`).
  2. Abre ambas pestañas y muestra que ambas cargan con éxito sin pedir credenciales.
* **Qué NO debe faltar:** Ícono de incógnito y visibilidad de las URLs.
* **Dato para Word:** Tabla con la lista de enlaces y casilla *"Verificado públicamente sin login: SÍ"*.

---

## 4. Paso de validación de enlaces (Protocolo en Incógnito)

Para garantizar que el docente evaluador no encuentre enlaces rotos o privados que anulen la calificación:

1. **Cierra todas las sesiones:** Abre una ventana de navegación privada o modo incógnito (`Ctrl + Shift + N` en Google Chrome o Microsoft Edge).
2. **Copia y pega cada enlace de la siguiente lista:**
   - [ ] Repositorio GitHub: `https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto`
   - [ ] Archivo `pom.xml` actualizado Frontend: `https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto/blob/main/Ejercicio5Cliente/pom.xml`
   - [ ] Archivo `pom.xml` actualizado Backend: `https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto/blob/main/Ejercicio5MyAPIGestor/pom.xml`
   - [ ] Carpeta de evidencias en GitHub: `https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto/tree/main/evidencias`
   - [ ] Enlace al video de ejecución: `[POR CONFIRMAR enlace por el alumno]`
3. **Criterio de validación:** Si la página carga de inmediato y muestra el botón *"Sign in"* (Iniciar sesión) en la esquina superior, el enlace es **100% público y válido**. Si pide iniciar sesión forzosa para ver el contenido o dice *"404 Not Found"*, el enlace es privado o incorrecto y debe corregirse antes de entregar.

---

## 5. Lista final de control (Checklist interactiva)

Marca cada casilla `[X]` conforme guardes el archivo de imagen correspondiente en `docs/evidencias/capturas/`:

### Parte 1: Actualización Tecnológica y Jenkins (12 evidencias)
- [ ] `P1-01_build-success-frontend.png`
- [ ] `P1-02_build-success-backend.png`
- [ ] `P1-03_jenkins-java-version.png`
- [ ] `P1-04_jenkins-tools-jdk21.png`
- [ ] `P1-05_jenkins-mvn-version.png`
- [ ] `P1-06_jenkins-tools-maven.png`
- [ ] `P1-07_cuatro-pom-archivos.png`
- [ ] `P1-08_pom-plugins-frontend.png`
- [ ] `P1-09_pom-plugins-backend.png`
- [ ] `P1-10_reportes-generados-carpetas.png`
- [ ] `P1-11_github-repos-incognito.png`
- [ ] `P1-12_github-commits-actualizacion.png`

### Parte 2: Pruebas, Seguridad, Pipelines y Video (14 evidencias)
- [ ] `P2-01_pruebas-fallos-cero-backend.png`
- [ ] `P2-02_pruebas-fallos-cero-frontend.png`
- [ ] `P2-03_jacoco-cobertura-metodos-backend.png`
- [ ] `P2-04_jacoco-cobertura-metodos-frontend.png`
- [ ] `P2-05_trivy-comando-exclusion-target.png`
- [ ] `P2-06_tabla-incidencias-sonar-trivy.png`
- [ ] `P2-07_commits-correccion-justificacion.png`
- [ ] `P2-08_pipeline-backend-verde.png`
- [ ] `P2-09_jenkinsfile-backend.png`
- [ ] `P2-10_pipeline-frontend-verde.png`
- [ ] `P2-11_jenkinsfile-frontend.png`
- [ ] `P2-12_pipeline-calidad-verde.png`
- [ ] `P2-13_jenkinsfile-calidad.png`
- [ ] `P2-14_enlace-video-ejecucion.png`

### Sección 6: Tablas de Control, Métricas e Incidencias (20 evidencias)
- [ ] `R6-01_version-java-local.png`
- [ ] `R6-02_version-java-jenkins.png`
- [ ] `R6-03_version-mvn-local.png`
- [ ] `R6-04_version-mvn-jenkins.png`
- [ ] `R6-05_versiones-plugins-pom.png`
- [ ] `R6-06_tabla-cobertura-proyectos.png`
- [ ] `R6-07_tabla-pruebas-proyectos.png`
- [ ] `R6-08_trivy-resumen-proyectos.png`
- [ ] `R6-09_incidencia-I01.png`
- [ ] `R6-10_incidencia-I02.png`
- [ ] `R6-11_incidencia-I03.png`
- [ ] `R6-12_incidencia-I04.png`
- [ ] `R6-13_incidencia-I05.png`
- [ ] `R6-14_incidencia-I06.png`
- [ ] `R6-15_incidencia-I07.png`
- [ ] `R6-16_incidencia-I08.png`
- [ ] `R6-17_pipeline-resumen-etapas.png`
- [ ] `R6-18_sonarqube-panel-frontend.png`
- [ ] `R6-19_sonarqube-panel-backend.png`
- [ ] `R6-20_enlaces-verificados-incognito.png`

**TOTAL DE CAPTURAS ESPERADAS: 46 CAPTURAS EXACTAS.**

---

## 6. Guía para la grabación del video de ejecución

El video de sustentación es un requisito indispensable de la Parte 2 (valor: 0.20 puntos). Debe ser fluido, profesional y conciso.

### 6.1 Especificaciones técnicas sugeridas
* **Duración total recomendada:** Entre **7 y 10 minutos** (no exceder 12 minutos).
* **Herramientas de grabación:** OBS Studio, Windows Game Bar (`Windows + G`) o Clipchamp.
* **Audio:** Micrófono claro, explicando con tus propias palabras qué ocurre en pantalla sin leer textos largos.
* **Resolución:** 1080p (Full HD) a 30 o 60 FPS para que el texto de la terminal sea perfectamente legible.

---

### 6.2 Estructura y cronograma segundo a segundo del video

```
+-----------------------------------------------------------------------------------------+
| Minuto 0:00 - 0:45  | Introducción y objetivo de la Práctica 3                          |
| Minuto 0:45 - 2:00  | Comparación de POMs y Configuración de Jenkins (JDK 21 y Maven)   |
| Minuto 2:00 - 3:45  | Pruebas automatizadas y Reporte de Cobertura JaCoCo               |
| Minuto 3:45 - 5:30  | Demostración en vivo de los tres Pipelines en Jenkins             |
| Minuto 5:30 - 7:00  | SonarQube, Quality Gate y Escaneo de Vulnerabilidades con Trivy   |
| Minuto 7:00 - 8:30  | Incidencias detectadas, correcciones aplicadas y conclusión       |
+-----------------------------------------------------------------------------------------+
```

#### Paso 1: Introducción (0:00 a 0:45)
* Preséntate con tu nombre completo y menciona la materia: *Desarrollo e Integración Continua*.
* Enuncia el objetivo: migración de dos microservicios (`Ejercicio5Cliente` y `Ejercicio5MyAPIGestor`) a Java 21 LTS, configuración del servidor CI Jenkins con Docker y análisis estático con SonarQube y Trivy.

#### Paso 2: Cambios en el código y POMs (0:45 a 2:00)
* Muestra en el editor de código la propiedad `<java.version>21</java.version>`.
* Señala la presencia de los 3 plugins obligatorios en el `pom.xml`:
  - `maven-surefire-plugin:3.2.5`
  - `jacoco-maven-plugin:0.8.12` / `0.8.13`
  - `sonar-maven-plugin:5.5.0.6356`
* Muestra la consola de Jenkins en *Manage Jenkins > Tools* con las herramientas `JDK21` y `Maven21`.

#### Paso 3: Pruebas unitarias y reporte de cobertura JaCoCo (2:00 a 3:45)
* Abre una terminal y ejecuta `mvn test` o muestra el reporte generado.
* Abre en el navegador el archivo `target/site/jacoco/index.html`.
* Explica que se alcanzó el 100% de cobertura en los métodos evaluables y menciona qué clases se excluyeron de forma justificada (`Ejercicio5MyApiGestorApplication.java` por ser solo la clase bootstrap que arranca Spring).

#### Paso 4: Ejecución de los tres pipelines en Jenkins (3:45 a 5:30)
* En la interfaz de Jenkins, muestra los tres trabajos:
  1. `pipeline-backend`: muestra las etapas en verde y el build exitoso.
  2. `pipeline-frontend`: muestra la ejecución en verde.
  3. `pipeline-calidad`: muestra cómo coordina las pruebas, el análisis de código y el Quality Gate.
* Explica brevemente la estructura del `Jenkinsfile`.

#### Paso 5: Inspección en SonarQube y escaneo con Trivy (5:30 a 7:00)
* Abre el navegador en `http://localhost:9000` y muestra el dashboard con el semáforo en verde (**Passed**) del **Quality Gate**.
* Abre la terminal y muestra la ejecución de Trivy con exclusión de la carpeta `target`:
  `trivy fs --skip-dirs "**/target" .`
* Muestra que el escaneo finaliza sin analizar binarios innecesarios.

#### Paso 6: Incidencias encontradas, verificación y cierre (7:00 a 8:30)
* Explica al menos dos incidencias reales encontradas (por ejemplo: la detección de la contraseña plana en `application.properties` y la corrección de la condición `!equals(null)` en los controladores).
* Muestra el commit de Git donde se corrigió y cómo la nueva ejecución de SonarQube validó la solución.
* Cierra con una conclusión de 30 segundos sobre lo aprendido en automatización CI/CD.

---

### 6.3 Lista de elementos marcados como [POR CONFIRMAR]

A continuación se enlistan los elementos que el alumno debe verificar y confirmar en su propio entorno, ya que dependen de su configuración particular o aún no han sido versionados en el repositorio:

1. **[POR CONFIRMAR - Repositorio GitHub]:** Verificar si el proyecto se entrega como monorepo único (`https://github.com/Gestion-Proceso-Desarrollo-Software/admin-proyecto.git`) o si el docente solicita dividirlo en dos repositorios independientes en la cuenta personal del alumno.
2. **[POR CONFIRMAR - Archivos Jenkinsfile en repositorio]:** Los tres archivos de pipeline (`Ejercicio5MyAPIGestor/Jenkinsfile`, `Ejercicio5Cliente/Jenkinsfile`, y `Jenkinsfile.calidad` en la raíz) deben ser creados y commiteados por el alumno si aún no figuran en el árbol de Git.
3. **[POR CONFIRMAR - Nombres exactos de Jobs en Jenkins]:** Los nombres asignados en Jenkins para los pipelines (sugeridos en esta guía como `pipeline-backend`, `pipeline-frontend`, y `pipeline-calidad` o `pipeline-bd-calidad`).
4. **[POR CONFIRMAR - Nombre del contenedor Docker]:** Confirmar que el contenedor de Jenkins en Docker Desktop se llame exactamente `jenkins` (de lo contrario, ajustar los comandos `docker exec <nombre_contenedor>`).
5. **[POR CONFIRMAR - Enlace público del video]:** La URL definitiva del video subido a YouTube, Google Drive o OneDrive con permisos de visualización públicos.
6. **[POR CONFIRMAR - Hashes de commits de solución de incidencias]:** Los códigos hash SHA de Git específicos donde el alumno realizó las correcciones de incidencias I-01 a I-08.
