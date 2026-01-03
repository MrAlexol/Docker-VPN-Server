FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && \
    apt install -y \
      strongswan strongswan-pki \
      libcharon-extra-plugins libcharon-extauth-plugins \
      libstrongswan-extra-plugins \
      iproute2 \
      gettext-base && \
    apt clean

# Шаблоны конфигурации
COPY config /config

# EntryPoint
COPY docker-entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]
