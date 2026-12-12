# defaults to trixie so that "podman build ." does not warn about a missing
# build argument; can be overridden with --build-arg DEBIAN_VERSION=<release>
ARG DEBIAN_VERSION=trixie
FROM rust:slim-${DEBIAN_VERSION:-trixie} as builder

RUN apt-get update
RUN apt-get install -y pkg-config
RUN apt-get install -y libssl-dev
RUN apt-get install -y libsqlite3-dev
RUN cargo install listenbrainz-mpd

FROM debian:${DEBIAN_VERSION:-trixie}-slim AS INTERM

RUN apt-get update
RUN apt-get install -y openssl
RUN apt-get install -y libssl3t64
RUN apt-get install -y ca-certificates
RUN apt-get install -y sqlite3
# tini is used as PID 1 so that stop signals are forwarded to the application
RUN apt-get install -y tini
RUN rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/cargo/bin/listenbrainz-mpd /usr/bin/listenbrainz-mpd

FROM scratch
COPY --from=INTERM / /

LABEL maintainer="GioF71"
LABEL source="https://github.com/GioF71/listenbrainz-mpd-docker"

# if not set, the default value is used (https://api.listenbrainz.org)
# but nothing is written to the configuration file, so the default value is chosen by listenbrainz-mpd itself
ENV API_URL ""
ENV LISTENBRAINZ_TOKEN ""
ENV LISTENBRAINZ_TOKEN_FILE ""

# enable with yes, y, true (case insensitive)
ENV ENABLE_CACHE ""
ENV CACHE_DIRECTORY ""
ENV CACHE_FILE ""
ENV MPD_ADDRESS ""
ENV MPD_PASSWORD ""
ENV MPD_PASSWORD_FILE ""
ENV LISTENBRAINZ_MPD_LOG ""
ENV GENRE_AS_FOLKSONOMY ""
ENV GENRE_SEPARATOR ""

ENV PUID ""
ENV PGID ""

VOLUME /cache

RUN mkdir -p /app/bin
COPY app/bin/run.sh /app/bin/
RUN chmod +x /app/bin/run.sh

# listenbrainz-mpd only handles SIGINT (ctrl_c), so use tini as PID 1:
# - it forwards SIGTERM to the application, which would otherwise be ignored
#   by the kernel because PID 1 ignores signals it has no handler for, making
#   docker stop wait for the full 10s grace period before SIGKILL
# - it reaps orphaned processes
# SIGINT is used as stop signal because the application shuts down gracefully
# on it (while SIGTERM just terminates it)
STOPSIGNAL SIGINT
ENTRYPOINT [ "/usr/bin/tini", "--", "/app/bin/run.sh" ]

