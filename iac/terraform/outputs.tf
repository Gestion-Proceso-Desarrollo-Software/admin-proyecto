output "railway_project_id" {
  description = "ID del proyecto aprovisionado en Railway"
  value       = railway_project.admin_proyectos.id
}

output "railway_environment_id" {
  description = "ID del ambiente production en Railway"
  value       = railway_project.admin_proyectos.default_environment.id
}

output "services_provisioned" {
  description = "IDs de los 3 microservicios aprovisionados"
  value = {
    database = railway_service.mariadb.id
    backend  = railway_service.backend.id
    frontend = railway_service.frontend.id
  }
}
