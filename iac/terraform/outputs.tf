output "railway_services" {
  description = "IDs de los servicios de Railway administrados por Terraform"
  value = {
    mysql      = railway_service.mysql.id
    backend    = railway_service.backend.id
    frontend   = railway_service.frontend.id
    sonar_db   = railway_service.sonar_db.id
    sonarqube  = railway_service.sonarqube.id
    jenkins    = railway_service.jenkins.id
    prometheus = railway_service.prometheus.id
    grafana    = railway_service.grafana.id
  }
}

output "railway_volumes" {
  description = "Volumenes persistentes declarados (nombre -> tamano en MB)"
  value = {
    (railway_service.mysql.volume.name)    = railway_service.mysql.volume.size
    (railway_service.sonar_db.volume.name) = railway_service.sonar_db.volume.size
    (railway_service.jenkins.volume.name)  = railway_service.jenkins.volume.size
  }
}

output "public_urls" {
  description = "URLs publicas de verificacion (las usa tambien el playbook de Ansible)"
  value = {
    frontend   = "https://web-gestor-frontend-production.up.railway.app"
    backend    = "https://api-gestor-backend-production.up.railway.app"
    jenkins    = "https://jenkins-production-e6a0bb43.up.railway.app"
    sonarqube  = "https://sonarqube-production-0d300f7b.up.railway.app"
    prometheus = "https://prometheus-production-4d1c2021.up.railway.app"
    grafana    = "https://grafana-production-01a76bf0.up.railway.app"
  }
}

output "local_stack_endpoints" {
  description = "Endpoints del stack local de Docker (solo si enable_local_stack = true)"
  value = var.enable_local_stack ? {
    prometheus = "http://localhost:9090"
    grafana    = "http://localhost:3000"
  } : {}
}
