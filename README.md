# listenbrainz-mpd-docker

A docker image for [listenbrainz-mpd](https://codeberg.org/elomatreb/listenbrainz-mpd), available for amd64, armv7 and arm64v8 platforms.
A big thank you goes to the author, who also very quickly solved two issues that have probably gone unnoticed in normal use, but that I encountered while building this docker image.

## Links

REPOSITORY TYPE|LINK
:---|:---
Git Repository|[GitHub](https://github.com/GioF71/listenbrainz-mpd-docker)
Docker Images|[Docker Hub](https://hub.docker.com/repository/docker/giof71/listenbrainz-mpd)


## Build

From the repository directory, you can build your own image using the following:

```code
docker build . -t giof71/listenbrainz-mpd
```

Please note that this will take a while, because the code will be compiled by [cargo](https://doc.rust-lang.org/cargo/).

## Configuration

### Environment Variables

VARIABLE|DESCRIPTION
:---|:---
LISTENBRAINZ_TOKEN|Listenbrainz token, alternative to `LISTENBRAINZ_TOKEN_FILE`
LISTENBRAINZ_TOKEN_FILE|Listenbrainz token file, alternative to `LISTENBRAINZ_TOKEN`
API_URL|Base URL of the ListenBrainz-compatible API, e.g. `https://api.listenbrainz.org` (default) or your own instance; do not append `/1/submit-listens`
ENABLE_CACHE|Enables submission caching (YES/NO, Y/N, True/False, case insensitive)
CACHE_DIRECTORY|Submission caching directory, defaults to `/cache`
CACHE_FILE|Submission caching file, defaults to `cache.sqlite3`
MPD_ADDRESS|ip/hostname and port of mpd, defaults to `localhost:6600`
MPD_PASSWORD|MPD password, alternative to `MPD_PASSWORD_FILE`
MPD_PASSWORD_FILE|MPD password file, alternative to `MPD_PASSWORD`
LISTENBRAINZ_MPD_LOG|Log level (trace,debug,info,warn,error,off)
GENRE_AS_FOLKSONOMY|Submit genre tags on the played songs as folksonomy tags
GENRE_SEPARATOR|Split genres at the given separator character, defaults to `;`
PUID|Run the application using that uid, defaults to `0`
PGID|Run the application using that gid, defaults to `0`

### Volumes

VOLUME|DESCRIPTION
:---|:---
/cache|Submission cache directory

### Container shutdown

`listenbrainz-mpd` only handles `SIGINT` (Ctrl+C) and does not handle `SIGTERM`.
Since `PID 1` in a container ignores every signal it has no handler for, the image runs
[tini](https://github.com/krallin/tini) as `PID 1` and sets `STOPSIGNAL SIGINT`.
As a result `docker stop` (and `docker compose stop`) forwards `SIGINT` to the
application, which shuts down gracefully and immediately, instead of Docker waiting the
default 10 seconds and killing the container with `SIGKILL`.
`SIGTERM` (e.g. when the container is stopped by Kubernetes) is forwarded by `tini` as
well and terminates the application right away.

## Examples

### Compose file

```text
---
version: '3.3'

services:
  lb-d10-vanilla:
    image: giof71/listenbrainz-mpd
    container_name: lb-d10-vanilla
    network_mode: host
    user: "${PUID:-1000}:${PGID:-1000}"
    environment:
      - MPD_ADDRESS=localhost:6600
      - LISTENBRAINZ_TOKEN=your-listenbrainz-token
    restart: unless-stopped
```

Please note that the fact you need `network_mode: host` depends on how this container can reach the target mpd.
If you have set a docker network for mpd, you can avoid using host networking, but you will have to specify `MPD_ADDRESS` accordingly.

## Change history

DATE|DESCRIPTION
:---|:---
2026-12-29|Building with version [2.6.2](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.6.2)
2026-12-13|Fixed slow container shutdown: stop signals are now forwarded to the application (`tini` as PID 1, `STOPSIGNAL SIGINT`)
2026-12-12|Building with version [2.6.1](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.6.1)
2026-11-21|Building with version [2.6.0](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.6.0)
2025-08-07|Building with version [2.3.9](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.3.9)
2024-11-15|Fixed handling of GENRE_AS_FOLKSONOMY, see [this thread](https://moodeaudio.org/forum/showthread.php?tid=7083)
2024-08-20|Building with version [2.3.8](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.3.8)
2024-06-06|Building with version [2.3.7](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.3.7)
2024-05-19|Building with version [2.3.6](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.3.6)
2024-04-20|Building with version [2.3.5](https://codeberg.org/elomatreb/listenbrainz-mpd/releases/tag/v2.3.5)
2024-04-14|Support genre-related features
2024-04-13|Initial Release
