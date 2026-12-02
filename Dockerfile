FROM ghcr.io/unb-libraries/base:3.24.x

ENV APP_STARTUP_CMD=nginx
ENV APP_HOSTNAME=nginx.local
ENV APP_WEBROOT=$APP_ROOT/html
ENV NGINX_CONFD_SLUG=http.d
ENV NGINX_CONFD_DIR=/etc/nginx/$NGINX_CONFD_SLUG
ENV NGINX_APP_CONF_FILE=$NGINX_CONFD_DIR/app.conf
ENV NGINX_CONF_FILE=/etc/nginx/nginx.conf
ENV NGINX_ERROR_LOG_FILE=/proc/self/fd/2
ENV NGINX_LOG_FILE=/proc/self/fd/1
ENV NGINX_PID_DIR=/run/nginx
ENV NGINX_PID_FILE=$NGINX_PID_DIR/nginx.pid
ENV NGINX_REAL_IP_FROM=""
ENV NGINX_REAL_IP_HEADER="X-Forwarded-For"
ENV NGINX_RUN_GROUP=nginx
ENV NGINX_RUN_USER=nginx
ENV ROBOTS_TXT_REPLACE=""
ENV ROBOTS_TXT_APPEND=""

COPY ./build /build

# Site files on NFS belong to UID 100. Create nginx as 100:101 before the package does, so a
# system user added upstream cannot shift it; the build fails if those IDs are taken.
RUN addgroup -S -g 101 "$NGINX_RUN_GROUP" && \
  adduser -S -D -H -u 100 -G "$NGINX_RUN_GROUP" -g nginx -h /var/lib/nginx -s /sbin/nologin "$NGINX_RUN_USER" && \
  apk --no-cache add nginx && \
  [ "$(id -u "$NGINX_RUN_USER"):$(id -g "$NGINX_RUN_USER")" = "100:101" ] && \
  mkdir -p "$NGINX_PID_DIR" && \
  chown "$NGINX_RUN_GROUP":"$NGINX_RUN_USER" "$NGINX_PID_DIR" && \
  mkdir -p "$APP_WEBROOT" && \
  rm -rf "$NGINX_CONFD_DIR/default.conf" && \
  $RSYNC_COPY /build/conf/nginx/nginx.conf "$NGINX_CONF_FILE" && \
  $RSYNC_COPY /build/conf/nginx/app.conf "$NGINX_APP_CONF_FILE" && \
  $RSYNC_COPY /build/conf/nginx/daemon "$NGINX_CONFD_DIR/" && \
  $RSYNC_COPY /build/conf/nginx/server "$NGINX_CONFD_DIR/" && \
  $RSYNC_COPY /build/data/.well-known "$APP_WEBROOT/" && \
  $RSYNC_COPY /build/scripts/ /scripts/ && \
  chmod -R 755 /scripts

WORKDIR /app
EXPOSE 80

ENTRYPOINT ["/scripts/run.sh"]

ARG BUILD_DATE
ARG VCS_REF=3.24.x
ARG VERSION
LABEL ca.unb.lib.generator="nginx" \
  org.opencontainers.image.title="nginx" \
  org.opencontainers.image.description="docker-nginx is the base nginx image at UNB Libraries." \
  org.opencontainers.image.vendor="University of New Brunswick Libraries" \
  org.opencontainers.image.authors="UNB Libraries <libsupport@unb.ca>" \
  org.opencontainers.image.url="https://github.com/unb-libraries/docker-nginx" \
  org.opencontainers.image.source="https://github.com/unb-libraries/docker-nginx" \
  org.opencontainers.image.version="$VERSION" \
  org.opencontainers.image.revision="$VCS_REF" \
  org.opencontainers.image.created="$BUILD_DATE" \
  org.opencontainers.image.licenses="MIT"
