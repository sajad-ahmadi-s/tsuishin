import { GoogleAuth } from "npm:google-auth-library@10";

const url = Deno.env.get("SUPABASE_URL")!;
const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const secret = Deno.env.get("PUSH_WEBHOOK_SECRET");
const headers = { apikey: key, Authorization: "Bearer " + key };
async function select(query: string) {
  const res = await fetch(url + "/rest/v1/" + query, { headers });
  if (!res.ok) throw new Error("Database request failed");
  return await res.json();
}

async function sender() {
  const credentials = JSON.parse(Deno.env.get("FCM_SERVICE_ACCOUNT")!);
  const auth = new GoogleAuth({
    credentials,
    scopes: ["https://www.googleapis.com/auth/firebase.messaging"],
  });
  const bearer = await auth.getAccessToken();
  const endpoint = "https://fcm.googleapis.com/v1/projects/" +
    credentials.project_id + "/messages:send";
  return { endpoint, bearer };
}

async function validateSender() {
  const { endpoint, bearer } = await sender();
  const check = await fetch(endpoint, {
    method: "POST",
    headers: {
      Authorization: "Bearer " + bearer,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      validate_only: true,
      message: { topic: "tsuishin-config-validation", data: { test: "true" } },
    }),
  });
  return Response.json({ fcm_status: check.status }, {
    status: check.ok ? 200 : 502,
  });
}

export async function notify(req: Request) {
  const stamp = req.headers.get("x-push-time") ?? "";
  const signature = req.headers.get("x-push-signature") ?? "";
  if (
    req.method !== "POST" || !secret || !/^\d{10}$/.test(stamp) ||
    Math.abs(Date.now() / 1000 - Number(stamp)) > 60 ||
    !/^[a-f0-9]{64}$/.test(signature)
  ) return new Response(null, { status: 403 });
  const event = await req.json();
  const id = event.record?.id;
  const utf8 = new TextEncoder();
  const signingKey = await crypto.subtle.importKey(
    "raw",
    utf8.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["verify"],
  );
  const bytes = Uint8Array.from(
    signature.match(/../g)!,
    (hex) => parseInt(hex, 16),
  );
  const payload = event.type === "VALIDATE" ? "VALIDATE" : "INSERT." + id;
  if (
    !await crypto.subtle.verify(
      "HMAC",
      signingKey,
      bytes,
      utf8.encode(stamp + "." + payload),
    )
  ) return new Response(null, { status: 403 });
  if (event.type === "VALIDATE") return validateSender();
  if (
    event.type !== "INSERT" || event.schema !== "public" ||
    event.table !== "messages" || typeof id !== "string" ||
    !/^[a-f0-9-]{36}$/i.test(id)
  ) return new Response(null, { status: 400 });
  const [message] = await select(
    "messages?select=conversation_id,sender_id&id=eq." + id +
      "&deleted=eq.false",
  );
  if (!message) return new Response(null, { status: 204 });
  const chat = message.conversation_id;
  const members = await select(
    "conversation_members?select=account_id&conversation_id=eq." + chat +
      "&account_id=neq." + message.sender_id,
  );
  if (!members.length) return new Response(null, { status: 204 });
  const devices = await select(
    "push_devices?select=token&muted=not.cs.{" + chat + "}&account_id=in.(" +
      members.map((m: { account_id: string }) => m.account_id).join(",") + ")",
  );
  if (!devices.length) return new Response(null, { status: 204 });
  const { endpoint, bearer } = await sender();
  for (let offset = 0; offset < devices.length; offset += 10) {
    await Promise.all(
      devices.slice(offset, offset + 10).map(
        async ({ token }: { token: string }) => {
          const response = await fetch(endpoint, {
            method: "POST",
            headers: {
              Authorization: "Bearer " + bearer,
              "Content-Type": "application/json",
            },
            body: JSON.stringify({
              message: {
                token,
                notification: { title: "Tsuishin", body: "New message" },
                data: { chat },
              },
            }),
          });
          if (response.ok) {
            await response.body?.cancel();
            return;
          }
          const failure = await response.json();
          if (
            failure.error?.details?.some((d: { errorCode: string }) =>
              d.errorCode === "UNREGISTERED"
            )
          ) {
            const deleted = await fetch(
              url + "/rest/v1/push_devices?token=eq." +
                encodeURIComponent(token),
              { method: "DELETE", headers },
            );
            if (deleted.ok) return;
          }
          throw new Error("Delivery failed");
        },
      ),
    );
  }
  return new Response(null, { status: 204 });
}
if (import.meta.main) {
  Deno.serve((req) =>
    notify(req).catch(() => new Response(null, { status: 502 }))
  );
}
