# Messaging delivery and language tools

## Client behavior

- Tap the folder icon in Chats. Type a folder name or pick an existing one and tap chats to assign them. Use the cross to clear an assignment. Each chat has one local folder per account.
- Texts and replies are saved to the account database before sending. Open Outbox to retry or cancel pending deliveries. The app retries on startup and every 30 seconds while running with pending work. Attachments keep their existing upload flow.
- Hold Send on a plain text message to choose the local delivery date and time. The server accepts schedules up to one year ahead. Tap the clock in the thread header to review or cancel them. Scheduling requires connectivity.
- Hold a message and choose Translate or Transcribe. Approve each request before processing. Results stay in the current session. The database limits language requests to 30 per account per UTC hour.
- On Android, turn on Push notifications in Settings. Notifications display a generic message and exclude the sender and chats muted on the receiving device.

## Supabase

1. Review the migration list with `supabase db push --remote --dry-run`. Apply the delivery, webhook and signing migrations in order. The database uses Cron, pg_net, pgcrypto and Vault. The job `tsuishin-send` processes up to 100 due texts each minute. Check its runs in Supabase Cron.
2. Configure Edge Function secrets `OPENAI_API_KEY`, `FCM_SERVICE_ACCOUNT` (Google service account JSON with FCM send permission), and `PUSH_WEBHOOK_SECRET` (an independent random secret). Store the same signing secret in Vault as `tsuishin_push_webhook` and the full message-push function URL as `tsuishin_push_url`. Keep these server-side.
3. Deploy `message-language` with the signed-in user's authorization header. The function reads the message and voice file under the caller's row and storage policies. It uses GPT-4.1 mini for translation and GPT-4o mini Transcribe for voice clips.
4. Deploy `message-push` with `--no-verify-jwt`. The migration installs the INSERT trigger on `public.messages`. It queues only the message ID and event metadata for eligible recipients. The function verifies a timestamped HMAC signature before accessing the database. Requests expire after 60 seconds. The signed VALIDATE event runs an FCM validation without delivering a message.
5. Run `supabase/tests/delivery.sql` on an isolated test database. It invokes the scheduler inside a rolled-back transaction. For local function tests run `deno test --allow-env supabase/tests/delivery_test.ts`. The tests mock network requests.

## Firebase

Firebase is optional. Register your own Firebase app for the package ID `app.tsuishin.tsuishin`. Set the following environment variables to your project and app IDs before running the Firebase CLI. Both output files are ignored by Git.

```sh
firebase apps:sdkconfig ANDROID "$ANDROID_APP_ID" --project "$FIREBASE_PROJECT" --out android/app/google-services.json
firebase apps:sdkconfig IOS "$IOS_APP_ID" --project "$FIREBASE_PROJECT" --out ios/Runner/GoogleService-Info.plist
flutter run --dart-define-from-file=config/dev.json
```

Android exposes the opt-in push setting by default. To hide it, add `--dart-define=TSUISHIN_FCM=false`. On iOS, the Runner target bundles the configuration when present with Firebase Messaging auto-initialization off. It requests no APNs entitlement or remote notification background mode. Simulator builds need no developer account. For a physical iPhone use a Personal Team in Xcode with a provisioning profile for the bundle ID.

Verify background delivery on an Android device with Google Play services. Check mute and unmute, logout, denied permission, and token refresh. Schedule a message, terminate the sender app and confirm the recipient receives one copy. Use non-sensitive samples when testing the language tools.
