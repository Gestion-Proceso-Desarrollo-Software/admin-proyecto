pipeline {
    agent any

    parameters {
        string(name: 'RAILWAY_BACKEND_URL', defaultValue: 'https://api-gestor-backend-production.up.railway.app', description: 'URL publica del Backend en Railway')
        string(name: 'RAILWAY_FRONTEND_URL', defaultValue: 'https://web-gestor-frontend-production.up.railway.app', description: 'URL publica del Frontend en Railway')
        booleanParam(name: 'DEPLOY_TO_RAILWAY', defaultValue: true, description: 'Ejecutar despliegue automatizado a Railway')
    }

    environment {
        SONAR_HOST_URL = "${env.SONAR_HOST_URL ?: 'http://sonarqube:9000'}"
        MAVEN_OPTS     = "-Dmaven.repo.local=${WORKSPACE}/.m2/repository"
    }

    stages {
        stage('1. Checkout & Prepare') {
            steps {
                checkout scm
                sh '''
                    chmod +x Ejercicio5MyAPIGestor/mvnw
                    chmod +x Ejercicio5Cliente/mvnw
                    java -version
                '''
            }
        }

        stage('2. Unit Tests & JaCoCo 100% (Backend & Frontend)') {
            parallel {
                stage('Test Backend (Ejercicio5MyAPIGestor)') {
                    steps {
                        dir('Ejercicio5MyAPIGestor') {
                            sh './mvnw clean verify -Pcobertura-100 -B'
                        }
                    }
                    post {
                        always {
                            junit 'Ejercicio5MyAPIGestor/target/surefire-reports/*.xml'
                        }
                    }
                }
                stage('Test Frontend (Ejercicio5Cliente)') {
                    steps {
                        dir('Ejercicio5Cliente') {
                            sh './mvnw clean verify -Pcobertura-100 -B'
                        }
                    }
                    post {
                        always {
                            junit 'Ejercicio5Cliente/target/surefire-reports/*.xml'
                        }
                    }
                }
            }
        }

        stage('3. SonarQube SAST & Quality Gate') {
            steps {
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    dir('Ejercicio5MyAPIGestor') {
                        sh './mvnw sonar:sonar -Dsonar.host.url=${SONAR_HOST_URL} -Dsonar.token=${SONAR_TOKEN} -B'
                    }
                    dir('Ejercicio5Cliente') {
                        sh './mvnw sonar:sonar -Dsonar.host.url=${SONAR_HOST_URL} -Dsonar.token=${SONAR_TOKEN} -B'
                    }
                }
            }
        }

        stage('4. Trivy Security Scan (Filesystem & Secrets)') {
            steps {
                sh '''
                    mkdir -p reports
                    docker run --rm -v "${WORKSPACE}:/workspace" aquasec/trivy:latest fs \
                        --scanners vuln,secret,misconfig \
                        --severity HIGH,CRITICAL \
                        --skip-dirs "**/target/**,**/.m2/**" \
                        --format table \
                        --output /workspace/reports/trivy-report.txt \
                        /workspace
                    cat reports/trivy-report.txt
                '''
            }
        }

        stage('5. Build Docker Images') {
            steps {
                sh '''
                    docker build -t cbtis/api-gestor-backend:${BUILD_NUMBER} ./Ejercicio5MyAPIGestor
                    docker build -t cbtis/web-gestor-frontend:${BUILD_NUMBER} ./Ejercicio5Cliente
                '''
            }
        }

        stage('6. Deploy to Railway Cloud') {
            when {
                expression { return params.DEPLOY_TO_RAILWAY }
            }
            steps {
                withCredentials([string(credentialsId: 'railway-token', variable: 'RAILWAY_TOKEN')]) {
                    sh '''
                        docker run --rm -e RAILWAY_TOKEN=${RAILWAY_TOKEN} \
                            -v "${WORKSPACE}/Ejercicio5MyAPIGestor:/app" -w /app \
                            ghcr.io/railwayapp/cli:latest up --service api-gestor-backend --detach

                        docker run --rm -e RAILWAY_TOKEN=${RAILWAY_TOKEN} \
                            -v "${WORKSPACE}/Ejercicio5Cliente:/app" -w /app \
                            ghcr.io/railwayapp/cli:latest up --service web-gestor-frontend --detach
                    '''
                }
            }
        }

        stage('7. Post-Deploy Smoke Tests (/actuator/health)') {
            when {
                expression { return params.DEPLOY_TO_RAILWAY }
            }
            steps {
                sh '''
                    echo "Verificando salud de Backend en Railway..."
                    for i in 1 2 3 4 5 6; do
                        STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${RAILWAY_BACKEND_URL}/actuator/health" || true)
                        if [ "$STATUS" = "200" ]; then
                            echo "Backend UP (HTTP 200)"
                            break
                        fi
                        echo "Intento $i: HTTP $STATUS - esperando 10s..."
                        sleep 10
                    done
                    curl -fsS "${RAILWAY_BACKEND_URL}/actuator/health"
                    curl -fsS "${RAILWAY_FRONTEND_URL}/actuator/health"
                '''
            }
        }
    }

    post {
        always {
            archiveArtifacts artifacts: 'reports/**, **/target/site/jacoco/**', allowEmptyArchive: true
        }
    }
}
