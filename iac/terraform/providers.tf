terraform {
  required_version = ">= 1.5.0"

  required_providers {
    railway = {
      source  = "terraform-community-providers/railway"
      version = "~> 0.4.0"
    }
  }
}

# Toma el token automaticamente de la variable de entorno RAILWAY_TOKEN
provider "railway" {}
