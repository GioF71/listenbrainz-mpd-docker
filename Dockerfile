ARG DEBIAN_VERSION
FROM rust:slim-${DEBIAN_VERSION:-trixie} as builder

RUN apt-get update
RUN apt-get install -y pkg-config
RUN apt-get install -y libssl-dev
RUN apt-get install -y libsqlite3-dev
RUN cargo install listenbrainz-mpd

ARG DEBIAN_VERSION
FROM debian:${DEBIAN_VERSION:-trixie}-slim AS INTERM

RUN apt-get update
RUN apt-get install -y openssl
RUN apt-get install -y libssl3t64
RUN apt-get install -y ca-certificates
RUN apt-get install -y sqlite3
RUN rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/cargo/bin/listenbrainz-mpd /usr/bin/listenbrainz-mpd

FROM scratch
COPY --from=INTERM / /

LABEL maintainer="GioF71"
LABEL source="https://github.com/GioF71/listenbrainz-mpd-docker"

# if not set, the default value is used (https://listenbrainz.org/api)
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

ENTRYPOINT [ "/app/bin/run.sh" ]

