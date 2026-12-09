
const urls = [
  "https://example.com/",
  "https://www.google.com/",
  "https://www.awwwards.com/"
];

for (const url of urls) {
  console.log(`\n=== TESTING ${url} ===`);

  try {
    const response = await fetch(url, {
      signal: AbortSignal.timeout(15000),
      redirect: "follow"
    });

    console.log("SUCCESS:", response.status);
    console.log("FINAL URL:", response.url);
    await response.body?.cancel();
  } catch (error) {
    console.error("FAILED:", error.name, error.message);

    let cause = error.cause;
    while (cause) {
      console.error("CAUSE:", cause.code || "", cause.message || cause);
      cause = cause.cause;
    }
  }
}
