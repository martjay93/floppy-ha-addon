# Floppy's bundled image contains the app, PostgreSQL and Valkey.
# The add-on wrapper below maps their data directories into Home Assistant's
# persistent /data volume.
FROM ghcr.io/dannyvfilms/floppy:latest-bundled

ARG BUILD_VERSION=0.1.0

LABEL   io.hass.version="${BUILD_VERSION}"   io.hass.type="app"   io.hass.arch="aarch64"

RUN apk add --no-cache jq tzdata

ENV TZ=Europe/Stockholm

COPY addon-entrypoint.sh /addon-entrypoint.sh
RUN chmod 0755 /addon-entrypoint.sh

CMD ["/addon-entrypoint.sh"]
