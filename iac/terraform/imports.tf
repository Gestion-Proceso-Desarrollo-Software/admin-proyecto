# ==============================================================================
# IMPORTACION DECLARATIVA (Terraform >= 1.5)
#
# Los 8 servicios ya existian en Railway. Estos bloques los incorporan al estado
# de Terraform en el primer `terraform plan/apply`, sin recrearlos ni borrar datos.
# Despues de un `terraform apply` exitoso pueden quedarse (son idempotentes).
#
#   Servicio:               <service_id>
#   Coleccion de variables: <service_id>:<nombre_entorno>:<VAR1>:<VAR2>:...
# ==============================================================================

# ------------------------------- Servicios ------------------------------------
import {
  to = railway_service.mysql
  id = "bbaf727b-40f7-4197-a5f3-b94f9e4da792"
}

import {
  to = railway_service.backend
  id = "60a10499-fec2-428b-a08d-ebca2094f98a"
}

import {
  to = railway_service.frontend
  id = "705e7c62-93d2-4883-a9ea-512f9923002c"
}

import {
  to = railway_service.sonar_db
  id = "eeb190e6-2651-492c-bbc5-ed0c52431e82"
}

import {
  to = railway_service.sonarqube
  id = "8e3713d3-834e-44c0-a516-c26a40c6e59b"
}

import {
  to = railway_service.jenkins
  id = "c9908da2-eff9-4c42-8d41-e61abe263838"
}

import {
  to = railway_service.prometheus
  id = "3fe47b13-efce-4e14-853e-a4104a5e5974"
}

import {
  to = railway_service.grafana
  id = "460c9ebc-4f13-4fb7-869a-3c477268fa3c"
}

# ------------------------- Colecciones de variables ---------------------------
import {
  to = railway_variable_collection.backend
  id = "60a10499-fec2-428b-a08d-ebca2094f98a:production:PORT:JPA_DDL_AUTO:SPRING_DATASOURCE_URL:SPRING_DATASOURCE_USERNAME:SPRING_DATASOURCE_PASSWORD"
}

import {
  to = railway_variable_collection.frontend
  id = "705e7c62-93d2-4883-a9ea-512f9923002c:production:PORT:BACKEND_URL"
}

import {
  to = railway_variable_collection.sonar_db
  id = "eeb190e6-2651-492c-bbc5-ed0c52431e82:production:POSTGRES_USER:POSTGRES_DB:PGDATA"
}

import {
  to = railway_variable_collection.sonarqube
  id = "8e3713d3-834e-44c0-a516-c26a40c6e59b:production:PORT:SONAR_ES_BOOTSTRAP_CHECKS_DISABLE:SONAR_JDBC_URL:SONAR_JDBC_USERNAME:SONAR_JDBC_PASSWORD"
}

import {
  to = railway_variable_collection.jenkins
  id = "c9908da2-eff9-4c42-8d41-e61abe263838:production:PORT:RAILWAY_RUN_UID:SONAR_HOST_URL"
}

import {
  to = railway_variable_collection.prometheus
  id = "3fe47b13-efce-4e14-853e-a4104a5e5974:production:PORT"
}

import {
  to = railway_variable_collection.grafana
  id = "460c9ebc-4f13-4fb7-869a-3c477268fa3c:production:PORT:GF_SERVER_HTTP_PORT:GF_SECURITY_ADMIN_USER:GF_USERS_ALLOW_SIGN_UP:PROMETHEUS_URL"
}
