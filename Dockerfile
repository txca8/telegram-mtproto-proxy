
FROM debian:bookworm AS build

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    build-essential \
    libssl-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

RUN git clone --depth 1 \
    https://github.com/TelegramMessenger/MTProxy.git .

RUN make

FROM debian:bookworm-slim AS runtime

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    libssl3 \
    zlib1g \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /src/objs/bin/mtproto-proxy /usr/local/bin/mtproto-proxy

COPY scripts/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/mtproto-proxy \
    /usr/local/bin/entrypoint.sh \
    && mkdir -p /data

ENV PUBLIC_PORT=443
ENV STATS_PORT=8888
ENV WORKERS=1
ENV DATA_DIR=/data

VOLUME ["/data"]

EXPOSE 443/tcp

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
