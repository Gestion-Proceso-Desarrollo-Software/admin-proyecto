# =============================================================================
# Imagen de Jenkins para Railway
#
# Railway no ofrece Docker daemon dentro de los contenedores, asi que las
# herramientas de seguridad se instalan directamente en la imagen (versiones
# fijadas = construccion reproducible):
#   - Trivy    (vulnerabilidades/secretos) -> copiado de la imagen oficial
#              aquasec/trivy (los binarios de GitHub Releases de versiones
#              antiguas ya no estan disponibles: HTTP 404)
#   - Semgrep  (SAST)                      -> /opt/semgrep (venv de Python)
# =============================================================================
ARG TRIVY_VERSION=0.76.2
FROM aquasec/trivy:${TRIVY_VERSION} AS trivy

FROM jenkins/jenkins:lts-jdk21

ARG SEMGREP_VERSION=1.95.0

USER root

COPY --from=trivy /usr/local/bin/trivy /usr/local/bin/trivy

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv unzip \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/semgrep \
    && /opt/semgrep/bin/pip install --no-cache-dir "semgrep==${SEMGREP_VERSION}" \
    && ln -s /opt/semgrep/bin/semgrep /usr/local/bin/semgrep

# Verificacion: la construccion falla aqui si alguna herramienta no quedo instalada
RUN trivy --version && semgrep --version

USER jenkins
