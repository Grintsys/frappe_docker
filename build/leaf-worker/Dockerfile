FROM --platform=linux/amd64 python:3.7-slim-buster

# Update obsolete Debian Buster repositories to archive.debian.org
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list \
    && sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list \
    && sed -i '/buster-updates/d' /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until

# Add non root user without password
RUN useradd -ms /bin/bash frappe

ARG FRAPPE_REPO=https://github.com/Grintsys/frappe
ARG FRAPPE_BRANCH=version-12
ARG ERPNEXT_REPO=https://github.com/Grintsys/erpnext
ARG ERPNEXT_BRANCH=v12
ARG LEAF_REPO=https://github.com/Grintsys/leaf_develop
ARG LEAF_BRANCH=master

ENV PYTHONUNBUFFERED=1
ENV NVM_DIR=/home/frappe/.nvm
ENV NODE_VERSION=12.22.12
ENV PATH="/home/frappe/.nvm/versions/node/v${NODE_VERSION}/bin/:${PATH}"

WORKDIR /home/frappe/frappe-bench

# Install system dependencies
RUN apt-get update -y && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    mariadb-client \
    postgresql-client \
    gettext-base \
    wget \
    wait-for-it \
    # for PDF / wkhtmltopdf
    fontconfig \
    libjpeg62-turbo \
    libx11-6 \
    libxcb1 \
    libxext6 \
    libxrender1 \
    libssl-dev \
    fonts-cantarell \
    xfonts-75dpi \
    xfonts-base \
    libxml2 \
    libxml2-dev \
    libxslt1-dev \
    libffi-dev \
    libjpeg-dev \
    zlib1g-dev \
    # For psycopg2 / mysqlclient
    libpq-dev \
    default-libmysqlclient-dev \
    pkg-config \
    gcc \
    g++ \
    make \
    && wget -q https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6-1/wkhtmltox_0.12.6-1.buster_amd64.deb \
    && apt-get install -y ./wkhtmltox_0.12.6-1.buster_amd64.deb \
    && rm -f wkhtmltox_0.12.6-1.buster_amd64.deb \
    && wget -q https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh -O /home/frappe/install_nvm.sh \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && chown -R frappe:frappe /home/frappe

USER frappe

# Install nvm with Node 12
RUN bash /home/frappe/install_nvm.sh \
    && . "$NVM_DIR/nvm.sh" \
    && nvm install ${NODE_VERSION} \
    && nvm use v${NODE_VERSION} \
    && nvm alias default v${NODE_VERSION} \
    && rm -f /home/frappe/install_nvm.sh

# Create frappe-bench directories
RUN mkdir -p apps logs commands sites /home/frappe/backups

# Setup python virtual environment and install frappe, erpnext, leaf_develop
RUN python -m venv env \
    && . env/bin/activate \
    && pip3 install --no-cache-dir --upgrade "pip<24" "setuptools<60" wheel \
    && cd apps \
    && git clone --depth 1 -o upstream ${FRAPPE_REPO} --branch ${FRAPPE_BRANCH} frappe \
    && git clone --depth 1 -o upstream ${ERPNEXT_REPO} --branch ${ERPNEXT_BRANCH} erpnext \
    && git clone --depth 1 -o upstream ${LEAF_REPO} --branch ${LEAF_BRANCH} leaf_develop \
    && pip3 install --no-cache-dir -e /home/frappe/frappe-bench/apps/frappe \
    && pip3 install --no-cache-dir -e /home/frappe/frappe-bench/apps/erpnext \
    && pip3 install --no-cache-dir -e /home/frappe/frappe-bench/apps/leaf_develop

# Pin plaid-python for ERPNext v12 compatibility (v8+ removed plaid.Client)
RUN . env/bin/activate \
    && pip3 install --no-cache-dir "plaid-python==7.2.1"

USER root

# Copy scripts and templates
COPY build/common/commands/* /home/frappe/frappe-bench/commands/
COPY build/common/common_site_config.json.template /opt/frappe/common_site_config.json.template
COPY build/common/worker/install_app.sh /usr/local/bin/install_app
COPY build/common/worker/bench /usr/local/bin/bench
COPY build/common/worker/healthcheck.sh /usr/local/bin/healthcheck.sh
COPY build/common/worker/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/install_app /usr/local/bin/bench /usr/local/bin/healthcheck.sh /usr/local/bin/docker-entrypoint.sh \
    && ln -s /usr/local/bin/docker-entrypoint.sh /

# Ensure apps.txt has proper order on first boot
RUN printf "frappe\nerpnext\nleaf_develop\n" > /opt/frappe/apps.txt \
    && sed -i 's|find /home/frappe/frappe-bench/apps -mindepth 1 -maxdepth 1 -type d -printf '\''%f\\n'\'' \| sort -r > /home/frappe/frappe-bench/sites/apps.txt|cp /opt/frappe/apps.txt /home/frappe/frappe-bench/sites/apps.txt|' /usr/local/bin/docker-entrypoint.sh

WORKDIR /home/frappe/frappe-bench/sites

RUN chown -R frappe:frappe /home/frappe/frappe-bench/sites /home/frappe/frappe-bench/commands

VOLUME [ "/home/frappe/frappe-bench/sites", "/home/frappe/backups" ]

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["start"]
