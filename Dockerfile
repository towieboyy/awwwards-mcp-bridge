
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

const addresses = await dns.lookup(host, { all: true });
console.log("DNS:", JSON.stringify(addresses));

for (const address of addresses) {
  console.log(`TESTING ${address.address} IPv${address.family}`);

  await new Promise((resolve) => {
    const req = https.request({
      hostname: host,
      path: "/",
      method: "GET",
      family: address.family,
      timeout: 15000
    }, (res) => {
      console.log("SUCCESS:", address.family, res.statusCode);
      res.resume();
      resolve();
    });

    req.on("error", (error) => {
      console.log("FAILED:", address.family, error.code, error.message);
      resolve();
    });

    req.on("timeout", () => {
      console.log("TIMEOUT:", address.family);
      req.destroy();
    });

    req.end();
  });
}

console.log("=== END TEST ===");
EOF

EXPOSE 10000

CMD ["sh", "-c", "node /app/network-check.mjs; exec supergateway --stdio 'awwwards-mcp' --outputTransport streamableHttp --port ${PORT:-10000} --host 0.0.0.0 --apiKey \"$MCP_API_KEY\""]
