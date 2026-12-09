
# syntax=docker/dockerfile:1

FROM node:22-bookworm

WORKDIR /app

ENV NODE_ENV=production

RUN npm install -g awwwards-mcp supergateway playwright ffmpeg-static \
    && playwright install --with-deps chromium

RUN cat > /app/network-check.mjs <<'EOF'
import dns from "node:dns/promises";

const urls = [
  "https://example.com/",
  "https://www.google.com/",
  "https://www.awwwards.com/"
];

for (const url of urls) {
  console.log(`=== TESTING ${url} ===`);

  try {
    const response = await fetch(url, {
      signal: AbortSignal.timeout(15000),
      redirect: "follow"
    });

    console.log("HTTPS SUCCESS:", response.status);
    console.log("FINAL URL:", response.url);
    await response.body?.cancel();
  } catch (error) {
    console.error("HTTPS FAILED:", error.name, error.message);
    console.error("ERROR DETAILS:", error.stack);

    let cause = error.cause;
    while (cause) {
      console.error("NETWORK CAUSE:", cause.code || "", cause.message || cause);
      cause = cause.cause;
    }
  }
}

try {
  const addresses = await dns.lookup("www.awwwards.com", { all: true });
  console.log("DNS SUCCESS:", JSON.stringify(addresses));
} catch (error) {
  console.error("DNS FAILED:", error.code, error.message);
}
EOF

EXPOSE 10000

CMD ["sh", "-c", "node /app/network-check.mjs && exec supergateway --stdio 'awwwards-mcp' --outputTransport streamableHttp --port ${PORT:-10000} --host 0.0.0.0 --apiKey \"$MCP_API_KEY\""]
