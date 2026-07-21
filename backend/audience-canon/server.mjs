import http from "node:http";
import { createAudienceCanonHttpHandler } from "./src/http_handler.mjs";

const port = Number(process.env.PORT || 8787);
const host = process.env.HOST || "127.0.0.1";
const canonHandler = createAudienceCanonHttpHandler();

const server = http.createServer(async (request, response) => {
  const url = new URL(request.url, `http://${request.headers.host || host}`);
  if (url.pathname === "/api/audience/canonize") {
    await canonHandler(request, response);
    return;
  }
  if (url.pathname === "/health" && request.method === "GET") {
    response.writeHead(200, {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
    });
    response.end(JSON.stringify({ ok: true, service: "24hr-live-audience-canon" }));
    return;
  }
  response.writeHead(404, { "Content-Type": "application/json; charset=utf-8" });
  response.end(JSON.stringify({ ok: false, error_code: "not_found" }));
});

server.listen(port, host, () => {
  console.log(`Audience Canon backend listening on http://${host}:${port}`);
});

