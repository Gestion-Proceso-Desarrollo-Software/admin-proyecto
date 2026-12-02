# ==============================================================================
# BLOQUE B: INFRAESTRUCTURA EN RAILWAY CLOUD (proyecto ingenious-solace)
#
#  Servicio              Origen                         Volumen
#  --------------------  -----------------------------  ---------------------------
#  MySQL                 imagen mysql:8                 mysql-volume    /var/lib/mysql
#  api-gestor-backend    GitHub: Ejercicio5MyAPIGestor  -
#  web-gestor-frontend   GitHub: Ejercicio5Cliente      -
#  sonar-db              imagen postgres:15-alpine      sonar-db-volume /var/lib/postgresql/data
#  sonarqube             imagen sonarqube community     -
#  jenkins               GitHub: jenkins-docker         jenkins-volume  /var/jenkins_home
#  prometheus            GitHub: monitoring             -
#  grafana               GitHub: monitoring/grafana     -
#
# Los servicios ya existian (creados desde el panel); se incorporan al estado de
# Terraform con los bloques `import` de imports.tf, sin recrearlos.
#
# SECRETOS: Terraform no maneja contrasenas literales. Las credenciales de las
# aplicaciones se pasan por REFERENCIA de Railway (${{Servicio.VARIABLE}}), y las
# contrasenas literales (POSTGRES_PASSWORD de sonar-db, SONAR_JDBC_PASSWORD de
# SonarQube y GF_SECURITY_ADMIN_PASSWORD de Grafana) se definen solo en el panel
# de Railway. El provider solo modifica las variables listadas en cada coleccion,
# asi que esas contrasenas nunca se tocan ni quedan en el estado de Terraform.
# En HCL "$${{" produce el texto literal "${{" que Railway resuelve.
# ==============================================================================

locals {
  regions = [{ region = var.railway_region, num_replicas = 1 }]
}

# ------------------------------------------------------------------------------
# Base de datos de la aplicacion
# ------------------------------------------------------------------------------
resource "railway_service" "mysql" {
  name          = "MySQL"
  project_id    = var.railway_project_id
  source_image  = "mysql:8"
  start_command = "docker-entrypoint.sh mysqld --innodb-use-native-aio=0 --disable-log-bin --performance_schema=0 --innodb-buffer-pool-size=1G"
  regions       = local.regions

  volume = {
    name       = "mysql-volume"
    mount_path = "/var/lib/mysql"
  }
}

# ------------------------------------------------------------------------------
# Microservicios (CD: Railway construye el Dockerfile en cada push a main)
# ------------------------------------------------------------------------------
resource "railway_service" "backend" {
  name                       = "api-gestor-backend"
  project_id                 = var.railway_project_id
  source_repo                = var.github_repo
  source_repo_branch         = var.github_branch
  root_directory             = "Ejercicio5MyAPIGestor"
  watch_patterns             = ["Ejercicio5MyAPIGestor/**"]
  restart_policy_type        = "ON_FAILURE"
  restart_policy_max_retries = 5
  regions                    = local.regions
}

resource "railway_variable_collection" "backend" {
  environment_id = var.railway_environment_id
  service_id     = railway_service.backend.id

  variables = [
    { name = "PORT", value = "8081" },
    { name = "JPA_DDL_AUTO", value = "update" },
    { name = "SPRING_DATASOURCE_URL", value = "jdbc:mariadb://$${{MySQL.MYSQLHOST}}:$${{MySQL.MYSQLPORT}}/$${{MySQL.MYSQLDATABASE}}" },
    { name = "SPRING_DATASOURCE_USERNAME", value = "$${{MySQL.MYSQLUSER}}" },
    { name = "SPRING_DATASOURCE_PASSWORD", value = "$${{MySQL.MYSQLPASSWORD}}" },
  ]
}

resource "railway_service" "frontend" {
  name                       = "web-gestor-frontend"
  project_id                 = var.railway_project_id
  source_repo                = var.github_repo
  source_repo_branch         = var.github_branch
  root_directory             = "Ejercicio5Cliente"
  watch_patterns             = ["Ejercicio5Cliente/**"]
  restart_policy_type        = "ON_FAILURE"
  restart_policy_max_retries = 5
  regions                    = local.regions
}

resource "railway_variable_collection" "frontend" {
  environment_id = var.railway_environment_id
  service_id     = railway_service.frontend.id

  variables = [
    { name = "PORT", value = "8080" },
    { name = "BACKEND_URL", value = "http://$${{api-gestor-backend.RAILWAY_PRIVATE_DOMAIN}}:8081" },
  ]
}

# ------------------------------------------------------------------------------
# Calidad: SonarQube + su base de datos PostgreSQL
# ------------------------------------------------------------------------------
resource "railway_service" "sonar_db" {
  name         = "sonar-db"
  project_id   = var.railway_project_id
  source_image = "postgres:15-alpine"
  regions      = local.regions

  volume = {
    name       = "sonar-db-volume"
    mount_path = "/var/lib/postgresql/data"
  }
}

resource "railway_variable_collection" "sonar_db" {
  environment_id = var.railway_environment_id
  service_id     = railway_service.sonar_db.id

  # POSTGRES_PASSWORD se define solo en el panel de Railway (secreto).
  variables = [
    { name = "POSTGRES_USER", value = "sonar" },
    { name = "POSTGRES_DB", value = "sonarqube" },
    { name = "PGDATA", value = "/var/lib/postgresql/data/pgdata" },
  ]
}

resource "railway_service" "sonarqube" {
  name         = "sonarqube"
  project_id   = var.railway_project_id
  source_image = "sonarqube:26.5.0.122743-community"
  regions      = local.regions
}

resource "railway_variable_collection" "sonarqube" {
  environment_id = var.railway_environment_id
  service_id     = railway_service.sonarqube.id

  variables = [
    { name = "PORT", value = "9000" },
    { name = "SONAR_ES_BOOTSTRAP_CHECKS_DISABLE", value = "true" },
    { name = "SONAR_JDBC_URL", value = "jdbc:postgresql://$${{sonar-db.RAILWAY_PRIVATE_DOMAIN}}:5432/$${{sonar-db.POSTGRES_DB}}" },
    { name = "SONAR_JDBC_USERNAME", value = "$${{sonar-db.POSTGRES_USER}}" },
    # SONAR_JDBC_PASSWORD se define solo en el panel de Railway (secreto). No se
    # referencia a sonar-db.POSTGRES_PASSWORD porque PostgreSQL solo aplica esa
    # variable al inicializar el volumen: la contrasena real de la BD es la que
    # usa SonarQube hoy, y la variable de sonar-db ya no coincide con ella.
  ]
}

# ------------------------------------------------------------------------------
# CI: Jenkins (imagen propia con Semgrep y Trivy)
# ------------------------------------------------------------------------------
resource "railway_service" "jenkins" {
  name                       = "jenkins"
  project_id                 = var.railway_project_id
  source_repo                = var.github_repo
  source_repo_branch         = var.github_branch
  root_directory             = "jenkins-docker"
  watch_patterns             = ["jenkins-docker/**"]
  restart_policy_type        = "ON_FAILURE"
  restart_policy_max_retries = 5
  regions                    = local.regions

  volume = {
    name       = "jenkins-volume"
    mount_path = "/var/jenkins_home"
  }
}

resource "railway_variable_collection" "jenkins" {
  environment_id = var.railway_environment_id
  service_id     = railway_service.jenkins.id

  variables = [
    { name = "PORT", value = "8080" },
    # El volumen de Railway se monta como root; Jenkins necesita escribir en el.
    { name = "RAILWAY_RUN_UID", value = "0" },
    { name = "SONAR_HOST_URL", value = "http://$${{sonarqube.RAILWAY_PRIVATE_DOMAIN}}:9000" },
  ]
}

# ------------------------------------------------------------------------------
# Observabilidad: Prometheus + Grafana
# ------------------------------------------------------------------------------
resource "railway_service" "prometheus" {
  name                       = "prometheus"
  project_id                 = var.railway_project_id
  source_repo                = var.github_repo
  source_repo_branch         = var.github_branch
  root_directory             = "monitoring"
  watch_patterns             = ["monitoring/prometheus.yml", "monitoring/alerts.yml", "monitoring/Dockerfile", "monitoring/railway.json"]
  restart_policy_type        = "ON_FAILURE"
  restart_policy_max_retries = 5
  regions                    = local.regions
}

resource "railway_variable_collection" "prometheus" {
  environment_id = var.railway_environment_id
  service_id     = railway_service.prometheus.id

  variables = [
    { name = "PORT", value = "9090" },
  ]
}

resource "railway_service" "grafana" {
  name                       = "grafana"
  project_id                 = var.railway_project_id
  source_repo                = var.github_repo
  source_repo_branch         = var.github_branch
  root_directory             = "monitoring/grafana"
  watch_patterns             = ["monitoring/grafana/**"]
  restart_policy_type        = "ON_FAILURE"
  restart_policy_max_retries = 5
  regions                    = local.regions
}

resource "railway_variable_collection" "grafana" {
  environment_id = var.railway_environment_id
  service_id     = railway_service.grafana.id

  # GF_SECURITY_ADMIN_PASSWORD se define solo en el panel de Railway (secreto).
  variables = [
    { name = "PORT", value = "3000" },
    { name = "GF_SERVER_HTTP_PORT", value = "3000" },
    { name = "GF_SECURITY_ADMIN_USER", value = "admin" },
    { name = "GF_USERS_ALLOW_SIGN_UP", value = "false" },
    { name = "PROMETHEUS_URL", value = "https://$${{prometheus.RAILWAY_PUBLIC_DOMAIN}}" },
  ]
}
