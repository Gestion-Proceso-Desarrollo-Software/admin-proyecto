output "monitoring_network" {
  description = "Red Docker dedicada para observabilidad DevOps"
  value       = docker_network.devops_monitoring_net.name
}

output "prometheus_endpoint" {
  description = "URL local de Prometheus aprovisionado por Terraform"
  value       = "http://localhost:9090"
}

output "grafana_endpoint" {
  description = "URL local de Grafana aprovisionado por Terraform"
  value       = "http://localhost:3000"
}

output "railway_services" {
  description = "IDs de los servicios aprovisionados en Railway Cloud por Terraform"
  value = var.enable_railway_cloud ? {
    backend_id    = railway_service.backend[0].id
    frontend_id   = railway_service.frontend[0].id
    sonar_db_id   = railway_service.sonar_db[0].id
    sonarqube_id  = railway_service.sonarqube[0].id
    jenkins_id    = railway_service.jenkins[0].id
    prometheus_id = railway_service.prometheus_cloud[0].id
    grafana_id    = railway_service.grafana_cloud[0].id
  } : {}
}
