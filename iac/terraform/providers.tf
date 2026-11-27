terraform {
  required_version = ">= 1.5.0"

  required_providers {
    railway = {
      source  = "terraform-community-providers/railway"
      version = "~> 0.4.0"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.2"
    }
  }
}

# 1. Proveedor Cloud: Railway (usa RAILWAY_TOKEN o var.railway_token)
provider "railway" {
  token = var.railway_token != "" ? var.railway_token : "pending-railway-account-token"
}

# 2. Proveedor Local/On-Premise: Docker Engine (gestiona Jenkins, SonarQube, Prometheus y Grafana)
provider "docker" {}
