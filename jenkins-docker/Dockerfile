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

# Semgrep reciente: compatible con Python 3.13 (la base de jenkins/jenkins:lts-jdk21)
ARG SEMGREP_VERSION=1.187.0

USER root

COPY --from=trivy /usr/local/bin/trivy /usr/local/bin/trivy

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv unzip \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/semgrep \
    && /opt/semgrep/bin/pip install --no-cache-dir "semgrep==${SEMGREP_VERSION}" "setuptools<81"

# `semgrep` invoca internamente a `pysemgrep`: todo el venv debe estar en el PATH
ENV PATH="/opt/semgrep/bin:${PATH}"

# Verificacion: la construccion falla aqui si alguna herramienta no quedo instalada
RUN trivy --version && semgrep --version

USER jenkins
