# B2B FCM device registration — 2026-12-29

The authenticated main page starts optional FCM synchronization. Existing sign-in, sign-out, merchant routing, customer/cart data and permission prompt timing are preserved. Unsupported platforms and unavailable Firebase configuration skip push synchronization.

## Client/API/Odoo contract

`POST B2bSale/SetFcmToken` retains `token` and `sessionId`. New clients also send `platform` (`ios` or `android`), `lang` (selected application language), `appVersion` (installed `version+buildNumber` from PackageInfo) and optional `includeSyncStatus: true`.

The API forwards the authenticated partner, token and platform to `mobil.api.b2b_register_device`. `lang` and `app_version` are optional Odoo keywords. An exact unexpected-keyword TypeError removes only the rejected optional field and retries; network, authorization and business errors never repeat the write. Older clients omit the new fields and keep their existing response envelope. No SQL schema change is introduced.

Only clients requesting `includeSyncStatus` receive the new acknowledgment in the existing `Data` slot: `Control: 1, Data: { OdooSynced: true|false }`. HTTP 200 alone is never cached as a successful Odoo registration. Failed or unacknowledged requests retry on resume, token refresh or language change, without blocking authentication. Old API versions can ignore these optional request fields; their missing acknowledgment keeps synchronization retryable.

Language changes immediately resubmit the current token. Concurrent changes coalesce into the latest language after the in-flight request. Token rotation and version changes also invalidate the successful-registration cache. Disposal removes observers; a different session cannot send requests through the old registration instance.

The existing logout request optionally receives `fcmToken` only when the cached token belongs to the same session. Its other fields and response handling remain unchanged. The API uses the existing `b2b_unregister_device(partner_id, token)` contract. Additional protection for the offline logout/user-switch interval is deferred as requested.

## Firebase and APNs

Foreground/opened-message handling retains the current behavior. Background handlers have a release entry-point annotation and isolate-safe optional Firebase initialization. Raw FCM tokens and notification contents are not printed by the updated setup/login code.

Debug APNs entitlement remains development; Release/Profile uses production. Firebase client configuration and app identities must match each brand. HA Trading uses its own app IDs in the user-approved common `b2bflutterapp` project, never Meridis client IDs. APNs private keys are excluded from source packages.

APNs for the newly created HA Trading iOS Firebase record still needs the existing team key attached for development and production. Existing active B2B iOS records were checked in Firebase and already have that key. Real device delivery, distribution signing and Odoo live acceptance must be verified separately after app/API deployment.

## Validation

18 mocked Flutter regressions cover language changes (including saved English to Dutch), token rotation, platform/version values, optional metadata failure, acknowledgment/failure handling, concurrency, session isolation, disposal and the real logout request. All nine source variants compile as debug Dart/asset bundles. API contract tests cover legacy DTOs/envelopes, optional fields, exact keyword fallback, unregister and positive/negative acknowledgments. No tests send real notifications or business writes.

## Archival workspace

The user reports this old DynamicFood workspace is no longer used. Keep these source changes for compatibility/archive only; exclude it from active distribution. Its current iOS bundle is the existing BSS identifier; the matching Firebase client file replaces the previous mismatched DynamicFood client file. No APNs attachment is needed for this unused registration.
