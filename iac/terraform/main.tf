# ==============================================================================
# BLOQUE A: INFRAESTRUCTURA LOCAL DE OBSERVABILIDAD (PROMETHEUS + GRAFANA)
# ==============================================================================

resource "docker_network" "devops_monitoring_net" {
  name   = "gestor-devops-net"
  driver = "bridge"
}

resource "docker_image" "prometheus" {
  name         = "prom/prometheus:v2.51.0"
  keep_locally = true
}

resource "docker_container" "prometheus" {
  name    = "gestor-prometheus"
  image   = docker_image.prometheus.image_id
  restart = "unless-stopped"

  ports {
    internal = 9090
    external = 9090
  }

  networks_advanced {
    name = docker_network.devops_monitoring_net.name
  }

  volumes {
    host_path      = var.prometheus_config_path
    container_path = "/etc/prometheus/prometheus.yml"
    read_only      = true
  }

  volumes {
    host_path      = var.prometheus_alerts_path
    container_path = "/etc/prometheus/alerts.yml"
    read_only      = true
  }

  command = [
    "--config.file=/etc/prometheus/prometheus.yml",
    "--storage.tsdb.path=/prometheus",
    "--web.enable-lifecycle"
  ]
}

resource "docker_image" "grafana" {
  name         = "grafana/grafana:10.4.1"
  keep_locally = true
}

resource "docker_container" "grafana" {
  name    = "gestor-grafana"
  image   = docker_image.grafana.image_id
  restart = "unless-stopped"

  ports {
    internal = 3000
    external = 3000
  }

  networks_advanced {
    name = docker_network.devops_monitoring_net.name
  }

  env = [
    "GF_SECURITY_ADMIN_USER=admin",
    "GF_SECURITY_ADMIN_PASSWORD=${var.grafana_admin_password}",
    "GF_USERS_ALLOW_SIGN_UP=false"
  ]

  depends_on = [docker_container.prometheus]
}

# ==============================================================================
# BLOQUE B: APROVISIONAMIENTO COMPLETO EN RAILWAY CLOUD (LOS 8 SERVICIOS)
# 1. MySQL/MariaDB (dbgestor) [Ya aprovisionado en el proyecto]
# 2. api-gestor-backend (Backend Spring Boot 3.2.5)
# 3. web-gestor-frontend (Frontend Spring Boot 3.2.5 + Thymeleaf)
# 4. sonar-db (PostgreSQL 15 para SonarQube)
# 5. sonarqube (SonarQube Community)
# 6. jenkins (Jenkins LTS JDK 21 + Docker CLI)
# 7. prometheus (Prometheus TSDB Server)
# 8. grafana (Grafana Observability Server con Dashboard auto-provisionado)
# ==============================================================================

# 2. Backend Microservice
resource "railway_service" "backend" {
  count              = var.enable_railway_cloud ? 1 : 0
  name               = "api-gestor-backend"
  project_id         = var.railway_project_id
  source_repo        = var.github_repo
  source_repo_branch = "main"
  root_directory     = "Ejercicio5MyAPIGestor"
}

resource "railway_variable_collection" "backend_vars" {
  count          = var.enable_railway_cloud ? 1 : 0
  environment_id = var.railway_environment_id
  service_id     = railway_service.backend[0].id

  variables = [
    { name = "PORT", value = "8081" },
    { name = "SPRING_DATASOURCE_URL", value = "jdbc:mariadb://$${{MySQL.MYSQLHOST}}:$${{MySQL.MYSQLPORT}}/$${{MySQL.MYSQLDATABASE}}" },
    { name = "SPRING_DATASOURCE_USERNAME", value = "$${{MySQL.MYSQLUSER}}" },
    { name = "SPRING_DATASOURCE_PASSWORD", value = "$${{MySQL.MYSQLPASSWORD}}" },
    { name = "JPA_DDL_AUTO", value = "update" }
  ]
}

# 3. Frontend Microservice
resource "railway_service" "frontend" {
  count              = var.enable_railway_cloud ? 1 : 0
  name               = "web-gestor-frontend"
  project_id         = var.railway_project_id
  source_repo        = var.github_repo
  source_repo_branch = "main"
  root_directory     = "Ejercicio5Cliente"
}

resource "railway_variable_collection" "frontend_vars" {
  count          = var.enable_railway_cloud ? 1 : 0
  environment_id = var.railway_environment_id
  service_id     = railway_service.frontend[0].id

  variables = [
    { name = "PORT", value = "8080" },
    { name = "BACKEND_URL", value = "http://$${{api-gestor-backend.RAILWAY_PRIVATE_DOMAIN}}:8081" }
  ]
}

# 4. Sonar-DB (PostgreSQL 15 para SonarQube)
resource "railway_service" "sonar_db" {
  count        = var.enable_railway_cloud ? 1 : 0
  name         = "sonar-db"
  project_id   = var.railway_project_id
  source_image = "postgres:15-alpine"
}

resource "railway_variable_collection" "sonar_db_vars" {
  count          = var.enable_railway_cloud ? 1 : 0
  environment_id = var.railway_environment_id
  service_id     = railway_service.sonar_db[0].id

  variables = [
    { name = "POSTGRES_USER", value = "sonar" },
    { name = "POSTGRES_PASSWORD", value = var.sonar_db_password },
    { name = "POSTGRES_DB", value = "sonarqube" },
    { name = "PGDATA", value = "/var/lib/postgresql/data/pgdata" }
  ]

  lifecycle {
    precondition {
      condition     = length(var.sonar_db_password) >= 12
      error_message = "Define sonar_db_password (minimo 12 caracteres) en terraform.tfvars o TF_VAR_sonar_db_password."
    }
  }
}

# 5. SonarQube Server
resource "railway_service" "sonarqube" {
  count        = var.enable_railway_cloud ? 1 : 0
  name         = "sonarqube"
  project_id   = var.railway_project_id
  source_image = "sonarqube:lts-community"
}

resource "railway_variable_collection" "sonarqube_vars" {
  count          = var.enable_railway_cloud ? 1 : 0
  environment_id = var.railway_environment_id
  service_id     = railway_service.sonarqube[0].id

  variables = [
    { name = "PORT", value = "9000" },
    { name = "SONAR_ES_BOOTSTRAP_CHECKS_DISABLE", value = "true" },
    { name = "SONAR_JDBC_URL", value = "jdbc:postgresql://$${{sonar-db.RAILWAY_PRIVATE_DOMAIN}}:5432/$${{sonar-db.POSTGRES_DB}}" },
    { name = "SONAR_JDBC_USERNAME", value = "$${{sonar-db.POSTGRES_USER}}" },
    { name = "SONAR_JDBC_PASSWORD", value = "$${{sonar-db.POSTGRES_PASSWORD}}" }
  ]
}

# 6. Jenkins CI/CD Server (JDK 21 + Docker CLI)
resource "railway_service" "jenkins" {
  count              = var.enable_railway_cloud ? 1 : 0
  name               = "jenkins"
  project_id         = var.railway_project_id
  source_repo        = var.github_repo
  source_repo_branch = "main"
  root_directory     = "jenkins-docker"
}

resource "railway_variable_collection" "jenkins_vars" {
  count          = var.enable_railway_cloud ? 1 : 0
  environment_id = var.railway_environment_id
  service_id     = railway_service.jenkins[0].id

  variables = [
    { name = "PORT", value = "8080" },
    { name = "SONAR_HOST_URL", value = "http://$${{sonarqube.RAILWAY_PRIVATE_DOMAIN}}:9000" }
  ]
}

# 7. Prometheus Server en Railway
resource "railway_service" "prometheus_cloud" {
  count              = var.enable_railway_cloud ? 1 : 0
  name               = "prometheus"
  project_id         = var.railway_project_id
  source_repo        = var.github_repo
  source_repo_branch = "main"
  root_directory     = "monitoring"
}

resource "railway_variable_collection" "prometheus_cloud_vars" {
  count          = var.enable_railway_cloud ? 1 : 0
  environment_id = var.railway_environment_id
  service_id     = railway_service.prometheus_cloud[0].id

  variables = [
    { name = "PORT", value = "9090" }
  ]
}

# 8. Grafana Server en Railway (Auto-provisionado con Prometheus y Dashboard)
resource "railway_service" "grafana_cloud" {
  count              = var.enable_railway_cloud ? 1 : 0
  name               = "grafana"
  project_id         = var.railway_project_id
  source_repo        = var.github_repo
  source_repo_branch = "main"
  root_directory     = "monitoring/grafana"
}

resource "railway_variable_collection" "grafana_cloud_vars" {
  count          = var.enable_railway_cloud ? 1 : 0
  environment_id = var.railway_environment_id
  service_id     = railway_service.grafana_cloud[0].id

  variables = [
    { name = "PORT", value = "3000" },
    { name = "GF_SERVER_HTTP_PORT", value = "3000" },
    { name = "GF_SECURITY_ADMIN_USER", value = "admin" },
    { name = "GF_SECURITY_ADMIN_PASSWORD", value = var.grafana_admin_password },
    { name = "GF_USERS_ALLOW_SIGN_UP", value = "false" },
    # Referencia dinamica: no se desfasa si Railway regenera el dominio de Prometheus
    { name = "PROMETHEUS_URL", value = "https://$${{prometheus.RAILWAY_PUBLIC_DOMAIN}}" }
  ]
}
