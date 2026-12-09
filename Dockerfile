
FROM node:22-bookworm

WORKDIR /app

ENV NODE_ENV=production
ENV NODE_DEBUG=undici

RUN npm install -g awwwards-mcp playwright ffmpeg-static \
    && playwright install --with-deps chromium

RUN cat > /app/network-check.mjs <<'EOF'
import dns from "node:dns/promises";

const host = "www.awwwards.com";

console.log("=== AWWWARDS NETWORK DIAGNOSTIC ===");

try {
  const addresses = await dns.lookup(host, { all: true });
  console.log("DNS SUCCESS:", JSON.stringify(addresses));
} catch (error) {
  console.error("DNS FAILED:", error.code, error.message);
}

try {
  const response = await fetch("https://www.awwwards.com/", {
    signal: AbortSignal.timeout(15000),
    redirect: "follow"
  });

  console.log("HTTPS SUCCESS:", response.status);
  console.log("FINAL URL:", response.url);
  await response.body?.cancel();
} catch (error) {
  console.error("HTTPS FAILED:", error.name, error.message);
  if (error.cause) {
    console.error("NETWORK CAUSE:", error.cause.code || error.cause.message);
  }
}

console.log("=== END DIAGNOSTIC ===");
EOF

EXPOSE 10000

CMD ["sh", "-c", "node /app/network-check.mjs; exec npx -y supergateway --stdio 'awwwards-mcp' --outputTransport streamableHttp --port ${PORT:-10000} --host 0.0.0.0 --apiKey \"$MCP_API_KEY\""]
