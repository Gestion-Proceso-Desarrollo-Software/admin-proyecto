# ------------------------------------------------------------------------------
# Railway (nube)
# ------------------------------------------------------------------------------
variable "railway_token" {
  description = "Account/Workspace token de Railway (https://railway.com/account/tokens). Definir con $env:TF_VAR_railway_token; nunca en el repo."
  type        = string
  sensitive   = true
}

variable "railway_project_id" {
  description = "ID del proyecto de Railway (ingenious-solace). No es secreto."
  type        = string
  default     = "4f5d54cb-3de0-4dd3-99e6-d09adad22445"
}

variable "railway_environment_id" {
  description = "ID del entorno production del proyecto. No es secreto."
  type        = string
  default     = "d5776eb7-2902-4995-ae04-2e3da3838e3b"
}

variable "railway_region" {
  description = "Region de Railway donde corren los servicios"
  type        = string
  default     = "us-west2"
}

variable "github_repo" {
  description = "Repositorio GitHub del proyecto (fuente de los servicios construidos desde Dockerfile)"
  type        = string
  default     = "Gestion-Proceso-Desarrollo-Software/admin-proyecto"
}

variable "github_branch" {
  description = "Rama que Railway despliega automaticamente (CD)"
  type        = string
  default     = "main"
}

# ------------------------------------------------------------------------------
# Stack local opcional (Prometheus + Grafana en Docker Desktop)
# ------------------------------------------------------------------------------
variable "enable_local_stack" {
  description = "Crear tambien Prometheus + Grafana locales en Docker (requiere Docker Desktop encendido)"
  type        = bool
  default     = false
}

variable "prometheus_config_path" {
  description = "Ruta absoluta a monitoring/prometheus.local.yml. Vacio = se calcula desde este directorio."
  type        = string
  default     = ""
}

variable "prometheus_alerts_path" {
  description = "Ruta absoluta a monitoring/alerts.yml. Vacio = se calcula desde este directorio."
  type        = string
  default     = ""
}

variable "grafana_admin_password" {
  description = "Password de admin para el Grafana LOCAL (solo si enable_local_stack = true). Definir con $env:TF_VAR_grafana_admin_password."
  type        = string
  default     = ""
  sensitive   = true
}
