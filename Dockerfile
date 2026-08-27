FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-goodies \
    xrdp \
    dbus-x11 \
    supervisor \
    sudo \
    passwd \
    curl \
    wget \
    nano \
    vim \
    htop \
    git \
    ca-certificates \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /run/xrdp

RUN printf '#!/bin/sh\n' > /etc/xrdp/startwm.sh \
    && printf 'startxfce4\n' >> /etc/xrdp/startwm.sh \
    && chmod +x /etc/xrdp/startwm.sh

COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY start.sh /start.sh

RUN chmod +x /start.sh

EXPOSE 3389

ENTRYPOINT ["/start.sh"]
