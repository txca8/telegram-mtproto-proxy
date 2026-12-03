
# DAKI Telegram MTProto Proxy

مشروع مستقل لإنشاء وتشغيل بروكسي Telegram MTProto.

## Official Channel
https://t.me/DakiSchule

## Features
- Official Telegram MTProxy source.
- Automatic client secret generation.
- Persistent secret storage.
- Docker-based deployment.
- Sponsored channel support through MTProxy Tag.
- GitHub Actions Docker build verification.

## Requirements
- Linux server with public IPv4.
- Public TCP port 443.
- Docker and Docker Compose.
- A hosting provider that permits public TCP connections.

## Installation

1. Clone this repository.
2. Copy `.env.example` to `.env`.
3. Configure the public port.
4. Start the service:

```bash
docker compose up -d --build
```

5. Check logs:

```bash
docker compose logs -f
```

## Telegram Proxy Link

After deployment, use:

`https://t.me/proxy?server=SERVER_IP&port=443&secret=CLIENT_SECRET`

Replace the placeholders with your actual server IP and secret.

## Sponsored Channel

1. Open @MTProxybot.
2. Send `/newproxy`.
3. Follow the registration instructions.
4. Obtain the proxy Tag.
5. Add the Tag to `PROXY_TAG` in `.env`.
6. Restart the service.
7. Use the bot's promotion settings to add:

https://t.me/DakiSchule

## Security

- Never commit `.env`.
- Never publish the client secret.
- Never publish the proxy Tag.
- Do not expose the statistics port publicly.

## Hosting Notice

GitHub Actions is only used to verify the Docker build. It is not the proxy server.

A separate Linux host with public TCP connectivity is required.

Free hosting availability is not guaranteed.
