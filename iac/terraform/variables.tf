variable "enable_railway_cloud" {
  description = "Activar aprovisionamiento directo en Railway Cloud (requiere RAILWAY_TOKEN)"
  type        = bool
  default     = false
}

variable "railway_token" {
  description = "Account/Team Token de Railway (https://railway.com/account/tokens)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "railway_project_id" {
  description = "ID de tu proyecto existente en Railway (donde ya tienes el servicio MySQL)"
  type        = string
  default     = ""
}

variable "railway_environment_id" {
  description = "ID del environment (production) de tu proyecto en Railway"
  type        = string
  default     = ""
}

variable "github_repo" {
  description = "Repositorio GitHub real del proyecto"
  type        = string
  default     = "Gestion-Proceso-Desarrollo-Software/admin-proyecto"
}

variable "prometheus_config_path" {
  description = "Ruta absoluta al archivo prometheus.yml"
  type        = string
  default     = "c:/INGENIERIA_4_AGOSTO-DIC2026/ENRIQUE/UNIDAD I/admin-proyectos/monitoring/prometheus.yml"
}

variable "prometheus_alerts_path" {
  description = "Ruta absoluta al archivo alerts.yml"
  type        = string
  default     = "c:/INGENIERIA_4_AGOSTO-DIC2026/ENRIQUE/UNIDAD I/admin-proyectos/monitoring/alerts.yml"
}

variable "grafana_admin_password" {
  description = "Password de administrador para Grafana"
  type        = string
  default     = "admin_devops"
  sensitive   = true
}
