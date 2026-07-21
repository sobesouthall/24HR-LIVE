import { createAudienceCanonHttpHandler } from "../../src/http_handler.mjs";

const handler = createAudienceCanonHttpHandler();

export default async function canonize(request, response) {
  return handler(request, response);
}

