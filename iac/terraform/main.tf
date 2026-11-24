resource "railway_project" "admin_proyectos" {
  name        = var.project_name
  description = "Proyecto Integrador Unidad III - Ciclo DevOps + IaC + Cloud"
}

# 1. Servicio de Base de Datos MariaDB
resource "railway_service" "mariadb" {
  name         = "dbgestor-mariadb"
  project_id   = railway_project.admin_proyectos.id
  source_image = "mariadb:11.3"
}

resource "railway_variable_collection" "mariadb_vars" {
  project_id     = railway_project.admin_proyectos.id
  environment_id = railway_project.admin_proyectos.default_environment.id
  service_id     = railway_service.mariadb.id

  variables = [
    { name = "MARIADB_DATABASE", value = "dbgestor" },
    { name = "MARIADB_ROOT_PASSWORD", value = var.db_password }
  ]
}

# 2. Servicio Backend Spring Boot (Ejercicio5MyAPIGestor)
resource "railway_service" "backend" {
  name           = "api-gestor-backend"
  project_id     = railway_project.admin_proyectos.id
  source_repo    = var.github_repo
  root_directory = "Ejercicio5MyAPIGestor"
}

resource "railway_variable_collection" "backend_vars" {
  project_id     = railway_project.admin_proyectos.id
  environment_id = railway_project.admin_proyectos.default_environment.id
  service_id     = railway_service.backend.id

  variables = [
    { name = "PORT", value = "8081" },
    { name = "SPRING_DATASOURCE_URL", value = "jdbc:mariadb://$${{dbgestor-mariadb.RAILWAY_PRIVATE_DOMAIN}}:3306/dbgestor" },
    { name = "SPRING_DATASOURCE_USERNAME", value = "root" },
    { name = "SPRING_DATASOURCE_PASSWORD", value = var.db_password },
    { name = "JPA_DDL_AUTO", value = "update" }
  ]
}

# 3. Servicio Frontend Spring Boot + Thymeleaf (Ejercicio5Cliente)
resource "railway_service" "frontend" {
  name           = "web-gestor-frontend"
  project_id     = railway_project.admin_proyectos.id
  source_repo    = var.github_repo
  root_directory = "Ejercicio5Cliente"
}

resource "railway_variable_collection" "frontend_vars" {
  project_id     = railway_project.admin_proyectos.id
  environment_id = railway_project.admin_proyectos.default_environment.id
  service_id     = railway_service.frontend.id

  variables = [
    { name = "PORT", value = "8080" },
    { name = "BACKEND_URL", value = "http://$${{api-gestor-backend.RAILWAY_PRIVATE_DOMAIN}}:8081" }
  ]
}
