variable "project_name" {
  description = "Nombre del proyecto en Railway para el Gestor de Proyectos"
  type        = string
  default     = "admin-proyectos-devops"
}

variable "github_repo" {
  description = "Repositorio GitHub en formato usuario/repositorio"
  type        = string
  default     = "tu-usuario/admin-proyectos"
}

variable "db_password" {
  description = "Password seguro para la base de datos MariaDB en Railway"
  type        = string
  sensitive   = true
}
