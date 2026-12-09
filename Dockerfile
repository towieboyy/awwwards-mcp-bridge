
FROM node:22-bookworm

WORKDIR /app

ENV NODE_ENV=production

RUN npm install -g awwwards-mcp playwright ffmpeg-static \
    && playwright install --with-deps chromium

EXPOSE 10000

CMD ["sh", "-c", "npx -y supergateway --stdio 'awwwards-mcp' --outputTransport streamableHttp --port ${PORT:-10000} --host 0.0.0.0 --apiKey \"$MCP_API_KEY\""]
