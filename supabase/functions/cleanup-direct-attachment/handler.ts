export interface CleanupConfig {
  url: string;
  publishableKey: string;
  serviceKey: string;
}

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/// Deletes only an attachment whose owner has claimed it for cleanup.
export function createCleanupHandler(
  config: CleanupConfig,
  requestFetch: typeof fetch = fetch,
) {
  return async (request: Request): Promise<Response> => {
    if (request.method !== "POST") return new Response(null, { status: 405 });
    const auth = request.headers.get("authorization");
    if (!auth || !/^Bearer\s+\S+$/i.test(auth)) {
      return new Response(null, { status: 401 });
    }
    let body: unknown;
    try {
      body = await request.json();
    } catch {
      return new Response(null, { status: 400 });
    }
    if (typeof body !== "object" || body === null) {
      return new Response(null, { status: 400 });
    }
    const { threadId, attachmentId } = body as Record<string, unknown>;
    if (
      typeof threadId !== "string" || typeof attachmentId !== "string" ||
      !uuid.test(threadId) || !uuid.test(attachmentId)
    ) return new Response(null, { status: 400 });
    const base = config.url.replace(/\/$/, "");
    const userHeaders = {
      "apikey": config.publishableKey,
      "authorization": auth,
      "content-type": "application/json",
    };
    try {
      const identity = await requestFetch(`${base}/auth/v1/user`, {
        headers: userHeaders,
      });
      if (!identity.ok) return new Response(null, { status: 401 });
      const user = await identity.json();
      if (typeof user?.id !== "string" || !uuid.test(user.id)) {
        return new Response(null, { status: 401 });
      }
      const args = JSON.stringify({
        thread_id: threadId,
        attachment_id: attachmentId,
      });
      const claim = await requestFetch(
        `${base}/rest/v1/rpc/claim_direct_attachment_cleanup`,
        {
          method: "POST",
          headers: userHeaders,
          body: args,
        },
      );
      if (!claim.ok) return new Response(null, { status: 403 });
      const path = await claim.json();
      if (path === null) return new Response(null, { status: 204 });
      if (path !== `${threadId}/${user.id}/${attachmentId}`) {
        return new Response(null, { status: 502 });
      }
      const removed = await requestFetch(
        `${base}/storage/v1/object/direct-attachments`,
        {
          method: "DELETE",
          headers: {
            "apikey": config.serviceKey,
            "authorization": `Bearer ${config.serviceKey}`,
            "content-type": "application/json",
          },
          body: JSON.stringify({ prefixes: [path] }),
        },
      );
      if (!removed.ok) return new Response(null, { status: 502 });
      const finished = await requestFetch(
        `${base}/rest/v1/rpc/cancel_direct_attachment`,
        {
          method: "POST",
          headers: userHeaders,
          body: args,
        },
      );
      if (!finished.ok) return new Response(null, { status: 502 });
      return new Response(null, { status: 204 });
    } catch {
      return new Response(null, { status: 502 });
    }
  };
}
