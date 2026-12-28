import { createCleanupHandler } from "./handler.ts";

const threadId = "11111111-1111-4111-8111-111111111111";
const userId = "22222222-2222-4222-8222-222222222222";
const attachmentId = "33333333-3333-4333-8333-333333333333";
const path = `${threadId}/${userId}/${attachmentId}`;
const config = {
  url: "https://example.test",
  publishableKey: "fixture-anon",
  serviceKey: "fixture-service",
};

function check(value: boolean, message: string) {
  if (!value) throw new Error(message);
}
function input() {
  return new Request("https://example.test/cleanup", {
    method: "POST",
    headers: { authorization: "Bearer fixture-user" },
    body: JSON.stringify({ threadId, attachmentId }),
  });
}

Deno.test("claims as user, deletes only claimed object, and finalizes as user", async () => {
  const calls: string[] = [];
  const mock: typeof fetch = async (request, init) => {
    const url = String(request);
    calls.push(url);
    const headers = new Headers(init?.headers);
    if (url.endsWith("/auth/v1/user")) return Response.json({ id: userId });
    if (url.endsWith("/claim_direct_attachment_cleanup")) {
      check(
        headers.get("authorization") === "Bearer fixture-user",
        "claim must use user credentials",
      );
      return Response.json(path);
    }
    if (url.endsWith("/storage/v1/object/direct-attachments")) {
      check(
        headers.get("authorization") === "Bearer fixture-service",
        "storage cleanup must use server credentials",
      );
      check(
        init?.body === JSON.stringify({ prefixes: [path] }),
        "wrong storage object",
      );
      return Response.json([]);
    }
    if (url.endsWith("/cancel_direct_attachment")) {
      check(
        headers.get("authorization") === "Bearer fixture-user",
        "finalize must use user credentials",
      );
      return new Response(null, { status: 204 });
    }
    throw new Error("unexpected request");
  };
  const response = await createCleanupHandler(config, mock)(input());
  check(response.status === 204, "cleanup failed");
  check(calls.length === 4, "unexpected number of calls");
});

Deno.test("rejects a mismatched claimed path before using server credentials", async () => {
  let usedService = false;
  const mock: typeof fetch = async (request, init) => {
    const url = String(request);
    if (
      new Headers(init?.headers).get("authorization") ===
        "Bearer fixture-service"
    ) usedService = true;
    if (url.endsWith("/auth/v1/user")) return Response.json({ id: userId });
    return Response.json("another/path");
  };
  const response = await createCleanupHandler(config, mock)(input());
  check(response.status === 502, "wrong path was not rejected");
  check(!usedService, "server credential was used for an unverified path");
});

Deno.test("rejects unauthorized callers before claiming a path", async () => {
  let calls = 0;
  const mock: typeof fetch = async () => {
    calls++;
    return new Response(null, { status: 401 });
  };
  const response = await createCleanupHandler(config, mock)(input());
  check(
    response.status === 401 && calls === 1,
    "unauthorized caller reached cleanup",
  );
});

Deno.test("storage failure leaves the claim for a safe retry", async () => {
  let finalized = false;
  const mock: typeof fetch = async (request) => {
    const url = String(request);
    if (url.endsWith("/auth/v1/user")) return Response.json({ id: userId });
    if (url.endsWith("/claim_direct_attachment_cleanup")) {
      return Response.json(path);
    }
    if (url.endsWith("/storage/v1/object/direct-attachments")) {
      return new Response(null, { status: 503 });
    }
    finalized = true;
    return new Response(null, { status: 204 });
  };
  const response = await createCleanupHandler(config, mock)(input());
  check(response.status === 502, "storage failure was not reported");
  check(!finalized, "reservation removed before object cleanup");
});

Deno.test("completed cleanup retries succeed without using server credentials", async () => {
  let calls = 0;
  const mock: typeof fetch = async (request) => {
    calls++;
    return String(request).endsWith("/auth/v1/user")
      ? Response.json({ id: userId })
      : Response.json(null);
  };
  const response = await createCleanupHandler(config, mock)(input());
  check(
    response.status === 204 && calls === 2,
    "cleanup retry was not idempotent",
  );
});
