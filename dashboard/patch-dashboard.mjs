// Patches the upstream dashboard source so the browser reaches the API
// through this service. Fails the build if upstream code has moved.
import { readFileSync, writeFileSync } from "node:fs";

function patch(file, find, replace) {
  const src = readFileSync(file, "utf8");
  if (!src.includes(find)) {
    console.error(`patch-dashboard: "${find.trim()}" not found in ${file}`);
    process.exit(1);
  }
  writeFileSync(file, src.replace(find, replace));
}

// 1. Proxy /backend/* to the API over the private network.
patch(
  "next.config.mjs",
  "  compress: true,\n",
  "  compress: true,\n" +
    "  async rewrites() {\n" +
    "    return [\n" +
    '      { source: "/backend/:path*", destination: `http://${process.env.API_HOSTPORT}/:path*` },\n' +
    "    ];\n" +
    "  },\n",
);

// 2. Let /backend/* through the login redirect. The API does its own auth.
patch("src/middleware.ts", '  "/api/health",\n', '  "/api/health",\n  "/backend",\n');

console.log(`Dashboard patched for API at ${process.env.API_HOSTPORT}`);
