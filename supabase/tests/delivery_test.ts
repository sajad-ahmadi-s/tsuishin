Deno.env.set("SUPABASE_URL", "https://test.invalid");
Deno.env.set("PUSH_WEBHOOK_SECRET", "fake");
Deno.env.set("OPENAI_API_KEY", "test-only");
const { language } = await import("../functions/message-language/index.ts");
const { notify } = await import("../functions/message-push/index.ts");
const id = "a0000000-0000-0000-0000-000000000011";
const request = (
  data: unknown,
  headers: Record<string, string> = { authorization: "Bearer sample" },
) =>
  new Request("https://test.invalid", {
    method: "POST",
    headers,
    body: JSON.stringify(data),
  });
function check(ok: boolean) {
  if (!ok) throw Error("Unexpected delivery behavior");
}
async function mock(handler: typeof fetch, test: () => Promise<void>) {
  const real = globalThis.fetch;
  try {
    globalThis.fetch = handler;
    await test();
  } finally {
    globalThis.fetch = real;
  }
}
Deno.test("only visible text reaches translation and storage is disabled", async () => {
  let calls = 0;
  await mock(async (url, opts) => {
    calls++;
    if (String(url).includes("/messages?")) {
      return Response.json([{ body: "Hello", direct_attachments: null }]);
    }
    if (String(url).endsWith("reserve_language_request")) {
      return Response.json(true);
    }
    check(String(url) === "https://api.openai.com/v1/responses");
    const data = JSON.parse(String(opts?.body));
    check(data.store === false && data.input === "Hello");
    return Response.json({
      output: [{ type: "message", content: [{ text: "Bonjour" }] }],
    });
  }, async () => {
    const r = await language(
      request({ id, target: "French", body: "ignored" }),
    );
    check((await r.json()).text === "Bonjour" && calls === 3);
  });
});
Deno.test("transcription fetches the authorized voice clip only", async () => {
  await mock(
    async (url, opts) => {
      if (String(url).includes("/messages?")) {
        return Response.json([{
          direct_attachments: {
            content_type: "audio/mp4",
            file_name: "voice-message.m4a",
            object_path: "folder/voice",
            size_bytes: 5,
          },
        }]);
      }
      if (String(url).endsWith("reserve_language_request")) {
        return Response
          .json(true);
      }
      if (String(url).endsWith("/direct-attachments/folder/voice")) {
        check(
          new Headers(opts?.headers).get("authorization") === "Bearer sample",
        );
        return new Response("audio");
      }
      check(
        String(url).endsWith("/audio/transcriptions") &&
          opts?.body instanceof FormData,
      );
      return Response.json({ text: "Hi" });
    },
    async () =>
      check(
        (await (await language(request({ id, target: null }))).json()).text ===
          "Hi",
      ),
  );
});
Deno.test("no provider request for inaccessible messages, invalid webhooks or muted devices", async () => {
  let calls = 0;
  await mock(async (url) => {
    calls++;
    if (String(url).includes("conversation_members?")) {
      check(String(url).includes("account_id=neq.sender"));
      return Response.json([{ account_id: "recipient" }]);
    }
    if (String(url).includes("push_devices?")) {
      check(String(url).includes("muted=not.cs.{chat}"));
    }
    return Response.json(
      calls === 2 ? [{ conversation_id: "chat", sender_id: "sender" }] : [],
    );
  }, async () => {
    check((await language(request({ id, target: "English" }))).status === 404);
    const event = {
      type: "INSERT",
      schema: "public",
      table: "messages",
      record: { id },
    };
    check((await notify(request(event))).status === 403);
    const utf8 = new TextEncoder();
    const key = await crypto.subtle.importKey(
      "raw",
      utf8.encode("fake"),
      { name: "HMAC", hash: "SHA-256" },
      false,
      ["sign"],
    );
    const stamp = String(Math.floor(Date.now() / 1000));
    const sig = await crypto.subtle.sign(
      "HMAC",
      key,
      utf8.encode(stamp + ".INSERT." + id),
    );
    const headers = {
      "x-push-time": stamp,
      "x-push-signature": Array.from(
        new Uint8Array(sig),
        (b) => b.toString(16).padStart(2, "0"),
      ).join(""),
    };
    check(
      (await notify(request({ ...event, record: { id: "other" } }, headers)))
        .status === 403,
    );
    check(
      (await notify(
        request(event, { ...headers, "x-push-time": "1234567890" }),
      )).status === 403,
    );
    check(
      (await notify(request(event, headers))).status === 204 && calls === 4,
    );
  });
});
