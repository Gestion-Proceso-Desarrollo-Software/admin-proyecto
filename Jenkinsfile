// =============================================================================
// Pipeline CI (Jenkins en Railway) + verificacion de CD (Railway auto-deploy)
//
// Railway no ofrece Docker daemon dentro de los contenedores, por eso:
//   - Trivy se ejecuta como binario descargado en el workspace (sin `docker run`).
//   - Las imagenes NO se construyen aqui: Railway construye cada Dockerfile
//     automaticamente al hacer push a `main` (integracion GitHub -> Railway = CD).
//   - Jenkins actua como compuerta de calidad (CI) y verifica el despliegue.
//
// Requisitos en Jenkins:
//   - Manage Jenkins > System > SonarQube servers: nombre "SonarQube" + token.
//   - Plugins: Pipeline, Git, JUnit, SonarQube Scanner.
// =============================================================================
pipeline {
    agent any

    parameters {
        string(name: 'RAILWAY_BACKEND_URL', defaultValue: 'https://api-gestor-backend-production.up.railway.app', description: 'URL publica del Backend en Railway')
        string(name: 'RAILWAY_FRONTEND_URL', defaultValue: 'https://web-gestor-frontend-production.up.railway.app', description: 'URL publica del Frontend en Railway')
        booleanParam(name: 'VERIFY_RAILWAY', defaultValue: true, description: 'Ejecutar smoke tests contra el despliegue en Railway')
    }

    options {
        timeout(time: 45, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
        // Dos builds simultaneos descargaban el mismo ZIP de Maven y lo corrompian
        // ("zip END header not found"). Ademas el contenedor de Railway es pequeno.
        disableConcurrentBuilds()
    }

    environment {
        // Cache de Maven dentro del volumen persistente de Jenkins (/var/jenkins_home),
        // compartida entre builds: no se pierde al redeplegar y no depende de $HOME.
        MAVEN_USER_HOME = "${JENKINS_HOME}/.m2"
        MAVEN_OPTS      = "-Dmaven.repo.local=${JENKINS_HOME}/.m2/repository -Xmx512m"
        TRIVY_VERSION   = '0.58.1'
    }

    stages {
        stage('1. Checkout & Prepare') {
            steps {
                checkout scm
                sh '''
                    chmod +x Ejercicio5MyAPIGestor/mvnw Ejercicio5Cliente/mvnw
                    java -version
                    git log -1 --oneline

                    # Autocorreccion: si una descarga previa del Maven Wrapper quedo
                    # incompleta, el ZIP corrupto se reutiliza para siempre. Se valida
                    # cada ZIP y se elimina la carpeta del que este danado.
                    DISTS="$MAVEN_USER_HOME/wrapper/dists"
                    if [ -d "$DISTS" ]; then
                        find "$DISTS" -name '*.zip' | while read -r z; do
                            if command -v unzip >/dev/null 2>&1; then
                                unzip -tq "$z" >/dev/null 2>&1 && ok=1 || ok=0
                            else
                                jar tf "$z" >/dev/null 2>&1 && ok=1 || ok=0
                            fi
                            if [ "$ok" = "0" ]; then
                                echo "ZIP de Maven corrupto, se elimina para re-descargar: $z"
                                rm -rf -- "$(dirname -- "$z")"
                            fi
                        done
                    fi
                '''
            }
        }

        // Secuencial (no parallel) para no exceder la memoria del contenedor de Railway
        stage('2. Build, Unit Tests & JaCoCo 100% - Backend') {
            steps {
                dir('Ejercicio5MyAPIGestor') {
                    sh './mvnw clean verify -Pcobertura-100 -B'
                }
            }
            post {
                always {
                    junit allowEmptyResults: true, testResults: 'Ejercicio5MyAPIGestor/target/surefire-reports/*.xml'
                }
            }
        }

        stage('3. Build, Unit Tests & JaCoCo 100% - Frontend') {
            steps {
                dir('Ejercicio5Cliente') {
                    sh './mvnw clean verify -Pcobertura-100 -B'
                }
            }
            post {
                always {
                    junit allowEmptyResults: true, testResults: 'Ejercicio5Cliente/target/surefire-reports/*.xml'
                }
            }
        }

        // sonar.qualitygate.wait=true: el scanner espera el Quality Gate y falla
        // el build si no pasa (no requiere webhook SonarQube -> Jenkins).
        stage('4. SonarQube SAST & Quality Gate') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    dir('Ejercicio5MyAPIGestor') {
                        sh './mvnw sonar:sonar -Dsonar.qualitygate.wait=true -Dsonar.qualitygate.timeout=300 -B'
                    }
                    dir('Ejercicio5Cliente') {
                        sh './mvnw sonar:sonar -Dsonar.qualitygate.wait=true -Dsonar.qualitygate.timeout=300 -B'
                    }
                }
            }
        }

        stage('5. Trivy Security Scan (Vuln, Secrets & Misconfig)') {
            steps {
                sh '''
                    mkdir -p reports .bin
                    if [ ! -x .bin/trivy ]; then
                        curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh \
                            | sh -s -- -b ./.bin "v${TRIVY_VERSION}"
                    fi
                    ./.bin/trivy --version

                    # Reporte legible (tabla) + reporte JSON para evidencias
                    ./.bin/trivy fs --scanners vuln,secret,misconfig \
                        --severity HIGH,CRITICAL \
                        --skip-dirs "**/target" --skip-dirs ".m2" --skip-dirs ".bin" \
                        --exit-code 0 --format table --output reports/trivy-report.txt .
                    ./.bin/trivy fs --scanners vuln,secret,misconfig \
                        --severity HIGH,CRITICAL \
                        --skip-dirs "**/target" --skip-dirs ".m2" --skip-dirs ".bin" \
                        --exit-code 0 --format json --output reports/trivy-report.json .
                    cat reports/trivy-report.txt
                '''
            }
        }

        // CD: Railway redepliega backend/frontend automaticamente con cada push a main
        // (healthcheck /actuator/health en railway.json). Aqui solo se verifica.
        stage('6. Post-Deploy Smoke Tests (Railway)') {
            when {
                expression { return params.VERIFY_RAILWAY }
            }
            steps {
                sh '''
                    check() {
                        URL="$1"
                        for i in 1 2 3 4 5 6; do
                            STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$URL" || true)
                            if [ "$STATUS" = "200" ]; then
                                echo "OK  (HTTP 200) $URL"
                                return 0
                            fi
                            echo "Intento $i: HTTP $STATUS en $URL - esperando 10s..."
                            sleep 10
                        done
                        echo "FALLO: $URL no respondio 200"
                        return 1
                    }

                    check "${RAILWAY_BACKEND_URL}/actuator/health"
                    check "${RAILWAY_FRONTEND_URL}/actuator/health"
                    check "${RAILWAY_FRONTEND_URL}/login"

                    echo "== Salud del backend (incluye estado de MySQL) =="
                    curl -fsS "${RAILWAY_BACKEND_URL}/actuator/health"
                    echo
                    echo "== Prueba funcional: POST /buscarProyectos =="
                    curl -fsS -X POST -H "Content-Type: application/json" "${RAILWAY_BACKEND_URL}/buscarProyectos" | head -c 500
                    echo
                '''
            }
        }
    }

    post {
        // cleanup se ejecuta al final (despues de archivar reportes): borra el
        // workspace, porque el repo pesa ~2 GB y el volumen de Jenkins es de 5 GB.
        cleanup {
            deleteDir()
        }
        always {
            archiveArtifacts artifacts: 'reports/**, **/target/site/jacoco/**', allowEmptyArchive: true, fingerprint: true
        }
        success {
            echo 'PIPELINE COMPLETADO: pruebas, cobertura, SonarQube, Trivy y verificacion en Railway OK.'
        }
        failure {
            echo 'PIPELINE FALLIDO: revisar Console Output (registrar la incidencia en la bitacora).'
        }
    }
}
