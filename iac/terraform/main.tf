# ==============================================================================
# BLOQUE A (OPCIONAL): OBSERVABILIDAD LOCAL CON DOCKER (PROMETHEUS + GRAFANA)
# Se activa con -var enable_local_stack=true (requiere Docker Desktop).
# El despliegue real del proyecto esta en railway.tf (BLOQUE B).
# ==============================================================================

locals {
  local_count = var.enable_local_stack ? 1 : 0

  prometheus_config_path = var.prometheus_config_path != "" ? var.prometheus_config_path : abspath("${path.module}/../../monitoring/prometheus.local.yml")
  prometheus_alerts_path = var.prometheus_alerts_path != "" ? var.prometheus_alerts_path : abspath("${path.module}/../../monitoring/alerts.yml")
}

resource "docker_network" "devops_monitoring_net" {
  count  = local.local_count
  name   = "gestor-devops-net"
  driver = "bridge"
}

resource "docker_image" "prometheus" {
  count        = local.local_count
  name         = "prom/prometheus:v2.51.0"
  keep_locally = true
}

resource "docker_container" "prometheus" {
  count   = local.local_count
  name    = "gestor-prometheus"
  image   = docker_image.prometheus[0].image_id
  restart = "unless-stopped"

  ports {
    internal = 9090
    external = 9090
  }

  networks_advanced {
    name = docker_network.devops_monitoring_net[0].name
  }

  volumes {
    host_path      = local.prometheus_config_path
    container_path = "/etc/prometheus/prometheus.yml"
    read_only      = true
  }

  volumes {
    host_path      = local.prometheus_alerts_path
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
  count        = local.local_count
  name         = "grafana/grafana:10.4.1"
  keep_locally = true
}

resource "docker_container" "grafana" {
  count   = local.local_count
  name    = "gestor-grafana"
  image   = docker_image.grafana[0].image_id
  restart = "unless-stopped"

  ports {
    internal = 3000
    external = 3000
  }

  networks_advanced {
    name = docker_network.devops_monitoring_net[0].name
  }

  env = [
    "GF_SECURITY_ADMIN_USER=admin",
    "GF_SECURITY_ADMIN_PASSWORD=${var.grafana_admin_password}",
    "GF_USERS_ALLOW_SIGN_UP=false"
  ]

  depends_on = [docker_container.prometheus]

  lifecycle {
    precondition {
      condition     = length(var.grafana_admin_password) >= 8
      error_message = "Define TF_VAR_grafana_admin_password (minimo 8 caracteres) para el Grafana local."
    }
  }
}
