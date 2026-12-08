FROM --platform=linux/amd64 node:12-buster-slim

# Update obsolete Debian Buster repositories to archive.debian.org
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list \
    && sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list \
    && sed -i '/buster-updates/d' /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until

RUN useradd -ms /bin/bash frappe

RUN mkdir -p /home/frappe/frappe-bench/sites /home/frappe/frappe-bench/apps/frappe \
    && chown -R frappe:frappe /home/frappe

COPY build/frappe-socketio/package.json /home/frappe/frappe-bench/apps/frappe

ARG FRAPPE_BRANCH=version-12
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
    && cd /home/frappe/frappe-bench/apps/frappe \
    && curl -fsSL "https://raw.githubusercontent.com/Grintsys/frappe/${FRAPPE_BRANCH}/socketio.js" \
        --output /home/frappe/frappe-bench/apps/frappe/socketio.js \
    && curl -fsSL "https://raw.githubusercontent.com/Grintsys/frappe/${FRAPPE_BRANCH}/node_utils.js" \
        --output /home/frappe/frappe-bench/apps/frappe/node_utils.js \
    && apt-get purge -y curl && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

RUN cd /home/frappe/frappe-bench/apps/frappe \
    && npm install --only=production \
    && node --version \
    && npm --version

COPY build/frappe-socketio/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh \
    && ln -s /usr/local/bin/docker-entrypoint.sh /

WORKDIR /home/frappe/frappe-bench/sites

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["start"]
