FROM --platform=linux/amd64 python:3.7-slim-buster AS builder

# Update obsolete Debian Buster repositories to archive.debian.org
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list \
    && sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list \
    && sed -i '/buster-updates/d' /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until

ENV NVM_DIR=/root/.nvm
ENV NODE_VERSION=12.22.12
ENV PATH="/root/.nvm/versions/node/v${NODE_VERSION}/bin/:${PATH}"

RUN apt-get update -y \
    && apt-get install -y --no-install-recommends ca-certificates curl wget python2 git build-essential \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && wget -q https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh \
    && chmod +x install.sh \
    && ./install.sh \
    && . "$NVM_DIR/nvm.sh" \
    && nvm install ${NODE_VERSION} \
    && nvm use v${NODE_VERSION} \
    && npm install -g yarn@1.22.19 \
    && rm -f install.sh

ARG FRAPPE_REPO=https://github.com/Grintsys/frappe
ARG FRAPPE_BRANCH=version-12
ARG ERPNEXT_REPO=https://github.com/Grintsys/erpnext
ARG ERPNEXT_BRANCH=v12
ARG LEAF_REPO=https://github.com/Grintsys/leaf_develop
ARG LEAF_BRANCH=master

WORKDIR /home/frappe/frappe-bench

RUN mkdir -p /home/frappe/frappe-bench/sites/assets/css \
    /home/frappe/frappe-bench/sites/assets/js \
    /home/frappe/frappe-bench/apps \
    && printf "frappe\nerpnext\nleaf_develop\n" > /home/frappe/frappe-bench/sites/apps.txt

RUN cd apps \
    && git clone --depth 1 ${FRAPPE_REPO} --branch ${FRAPPE_BRANCH} frappe \
    && git clone --depth 1 ${ERPNEXT_REPO} --branch ${ERPNEXT_BRANCH} erpnext \
    && git clone --depth 1 ${LEAF_REPO} --branch ${LEAF_BRANCH} leaf_develop

RUN cd /home/frappe/frappe-bench/apps/frappe \
    && yarn \
    && yarn run production \
    && yarn install --production=true

RUN git clone --depth 1 https://github.com/frappe/bench /tmp/bench \
    && mkdir -p /var/www/error_pages/templates \
    && if [ -d /tmp/bench/bench/config/templates ]; then cp -r /tmp/bench/bench/config/templates/* /var/www/error_pages/templates/; fi \
    && rm -rf /tmp/bench

RUN mkdir -p /home/frappe/frappe-bench/sites/assets/frappe \
    /home/frappe/frappe-bench/sites/assets/erpnext \
    /home/frappe/frappe-bench/sites/assets/leaf_develop \
    && cp -R /home/frappe/frappe-bench/apps/frappe/frappe/public/* /home/frappe/frappe-bench/sites/assets/frappe/ \
    && cp -R /home/frappe/frappe-bench/apps/frappe/node_modules /home/frappe/frappe-bench/sites/assets/frappe/ \
    && if [ -d /home/frappe/frappe-bench/apps/erpnext/erpnext/public ]; then cp -R /home/frappe/frappe-bench/apps/erpnext/erpnext/public/* /home/frappe/frappe-bench/sites/assets/erpnext/ 2>/dev/null || true; fi \
    && if [ -d /home/frappe/frappe-bench/apps/leaf_develop/leaf_develop/public ]; then cp -R /home/frappe/frappe-bench/apps/leaf_develop/leaf_develop/public/* /home/frappe/frappe-bench/sites/assets/leaf_develop/ 2>/dev/null || true; fi

FROM --platform=linux/amd64 nginx:1.25-bookworm

COPY --from=builder /home/frappe/frappe-bench/sites /var/www/html/
COPY --from=builder /var/www/error_pages /var/www/
COPY build/common/nginx-leaf.conf.template /etc/nginx/conf.d/default.conf.template
COPY build/frappe-nginx/docker-entrypoint.sh /

RUN apt-get update && apt-get install -y --no-install-recommends rsync && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && printf '#!/bin/bash\nrsync -a --delete /var/www/html/assets/erpnext /assets\nrsync -a --delete /var/www/html/assets/leaf_develop /assets\n' > /rsync \
    && chmod +x /rsync /docker-entrypoint.sh

# Allow FRAPPE_SITE_NAME envsubst in entrypoint
RUN sed -i 's|\${HTTP_TIMEOUT}|${HTTP_TIMEOUT}\n    ${FRAPPE_SITE_NAME}|' /docker-entrypoint.sh

VOLUME [ "/assets" ]

ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
