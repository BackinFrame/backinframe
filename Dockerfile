FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    BACKINFRAME_MEDIA_DIR=/media \
    BACKINFRAME_DATA_DIR=/data

# upgrade: pick up Debian security fixes released after the python base image was built
RUN apt-get update \
 && apt-get upgrade -y \
 && apt-get install -y --no-install-recommends ffmpeg tzdata \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY pyproject.toml README.md LICENSE ./
COPY src ./src
RUN pip install . && rm -rf /app/src

# Back in Frame runs as an unprivileged user (PUID:PGID, default 1000:1000; Unraid: 99:100).
# The entrypoint starts as root only to create /data and hand it to that user, then drops every
# privilege with setpriv. With --user / `user:` it runs as that user straight away.
RUN useradd --uid 1000 --user-group --no-create-home backinframe \
 && mkdir -p /data /media && chown backinframe:backinframe /data \
 && setpriv --version >/dev/null
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
ENV PUID=1000 PGID=1000

VOLUME ["/data"]
EXPOSE 5078 5079
HEALTHCHECK --interval=60s --timeout=5s --start-period=20s \
  CMD python -c "import urllib.request,sys; urllib.request.urlopen('http://127.0.0.1:5078/healthz', timeout=4)" || exit 1

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["backinframe"]
