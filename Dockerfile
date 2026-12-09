FROM node:22-bookworm-slim

WORKDIR /app

ENV NODE_ENV=production

EXPOSE 10000

CMD ["sh", "-c", "npx -y supergateway --stdio 'npx -y awwwards-mcp' --outputTransport streamableHttp --port ${PORT:-10000} --host 0.0.0.0 --apiKey \"$MCP_API_KEY\""]
