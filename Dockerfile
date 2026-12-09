
# syntax=docker/dockerfile:1

FROM node:22-bookworm

WORKDIR /app

ENV NODE_ENV=production
ENV NODE_OPTIONS=--dns-result-order=ipv4first

RUN npm install -g awwwards-mcp supergateway playwright ffmpeg-static \
    && playwright install --with-deps chromium

RUN cat > /app/network-check.mjs <<'EOF'
import dns from "node:dns/promises";
import https from "node:https";

const host = "www.awwwards.com";

console.log("=== AWWWARDS CONNECTION TEST ===");

try {
  const addresses = await dns.lookup(host, { all: true });

  console.log("DNS SUCCESS:", JSON.stringify(addresses));

  for (const address of addresses) {
    console.log(`=== TESTING IPv${address.family}: ${address.address} ===`);

    await new Promise((resolve) => {
      const req = https.request({
        hostname: host,
        path: "/",
        method: "GET",
        timeout: 15000,
        agent: false,
        lookup: (_hostname, options, callback) => {
          callback(null, address.address, address.family);
        }
      }, (res) => {
        console.log(`HTTPS SUCCESS IPv${address.family}:`, res.statusCode);
        res.resume();
        resolve();
      });

      req.on("error", (error) => {
        console.error(
          `HTTPS FAILED IPv${address.family}:`,
          error.code,
          error.message
        );
        resolve();
      });

      req.on("timeout", () => {
        console.error(`HTTPS TIMEOUT IPv${address.family}`);
        req.destroy();
      });

      req.end();
    });
  }
} catch (error) {
  console.error("DNS FAILED:", error.code, error.message);
}

console.log("=== END AWWWARDS CONNECTION TEST ===");
EOF

EXPOSE 10000

CMD ["sh", "-c", "node /app/network-check.mjs; exec supergateway --stdio 'awwwards-mcp' --outputTransport streamableHttp --port ${PORT:-10000} --host 0.0.0.0 --apiKey \"$MCP_API_KEY\""]
