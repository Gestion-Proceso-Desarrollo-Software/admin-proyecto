# =============================================================================
# Imagen de Jenkins para Railway
#
# Railway no ofrece Docker daemon dentro de los contenedores, asi que las
# herramientas de seguridad se instalan directamente en la imagen (versiones
# fijadas = construccion reproducible):
#   - Semgrep  (SAST)                      -> /opt/semgrep (venv de Python)
#   - Trivy    (vulnerabilidades/secretos) -> /usr/local/bin/trivy
# =============================================================================
FROM jenkins/jenkins:lts-jdk21

ARG SEMGREP_VERSION=1.95.0
ARG TRIVY_VERSION=0.58.1

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv unzip \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /opt/semgrep \
    && /opt/semgrep/bin/pip install --no-cache-dir "semgrep==${SEMGREP_VERSION}" \
    && ln -s /opt/semgrep/bin/semgrep /usr/local/bin/semgrep \
    && curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh \
       | sh -s -- -b /usr/local/bin "v${TRIVY_VERSION}" \
    && semgrep --version \
    && trivy --version

USER jenkins
