terraform {
  # >= 1.5 por los bloques `import` declarativos (imports.tf)
  required_version = ">= 1.5.0"

  required_providers {
    railway = {
      source  = "terraform-community-providers/railway"
      version = "~> 0.6.3"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

# 1. Proveedor Cloud: Railway.
#    El token NUNCA va en archivos: se pasa con $env:TF_VAR_railway_token (PowerShell).
provider "railway" {
  token = var.railway_token
}

# 2. Proveedor local: Docker Engine (solo se usa si enable_local_stack = true).
#    Sin el stack local no exige que Docker Desktop este encendido.
provider "docker" {
  disable_docker_daemon_check = !var.enable_local_stack
}
