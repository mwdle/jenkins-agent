FROM docker.io/jenkins/inbound-agent:3396.ve02b_5cde31b_2-5-jdk25@sha256:f4199977fecfc539e8e79158e962531845f241d8f7b0b32ee5fc1369f7144c16

COPY --from=docker.io/aquasec/trivy:0.76.2@sha256:8f6bb947dbc528902e11f2f5be52f7b519f6a39d5d148f41166f2040499768fb /usr/local/bin/trivy /usr/local/bin/trivy

USER root

RUN <<EOF
set -e
apt-get update
apt-get install -y --no-install-recommends podman-remote python3 python3-venv rsync
rm -rf /var/lib/apt/lists/*
EOF

USER jenkins

COPY --chown=jenkins:jenkins requirements.txt requirements.yaml ./

ENV PATH="/home/jenkins/.venv/bin:$PATH"

RUN <<EOF
set -e
python3 -m venv /home/jenkins/.venv
pip install --no-cache-dir -r requirements.txt
ansible-galaxy collection install -r requirements.yaml
rm requirements.txt requirements.yaml
EOF

# Override TZ defined in base image to allow local timezone instead of UTC
ENV TZ=:/etc/localtime