## Context

The app currently embeds a live Firebase project and production API URL, logs token fragments and response payloads, permits broad shared collection writes, and tracks internal agent tooling. Public source must be safe by default while remaining easy to configure for development.

## Goals / Non-Goals

**Goals:**
- Make a fresh checkout inert against production infrastructure.
- Prevent authentication and user payload leakage through logs.
- Enforce trusted shared-content writes.
- Keep setup reproducible for contributors.

**Non-Goals:**
- Redesign authentication or application features.
- Change private user document paths.
- Ship production signing credentials.

## Decisions

- Use placeholder Firebase client configuration committed to source. Contributors regenerate it with FlutterFire for their own project; production values remain outside the public repository.
- Resolve the backend URL from `AETHER_API_URL` at compile time, defaulting to local development.
- Remove token/body/push-payload logging entirely instead of relying on build-mode guards because debug logs can still be collected and shared.
- Permit shared reflection writes only for tokens carrying an `admin` custom claim. Backend service accounts remain unaffected by client rules.
- Remove internal agent and evidence directories from Git and ignore them going forward.

## Risks / Trade-offs

- [Existing local builds stop targeting production automatically] -> Document required `flutterfire configure` and `--dart-define` commands.
- [Admin claim is not currently provisioned] -> Shared writes fail closed until backend provisioning exists.
- [Placeholder Android configuration can compile but cannot access Firebase] -> Document setup as a required local step.

## Migration Plan

1. Commit safe placeholder configuration and rules.
2. Deploy updated Firestore rules before distributing a build.
3. Configure production builds through private CI values and generated Firebase files.
4. Roll back by restoring prior configuration only in private deployment infrastructure, never public Git.

## Open Questions

None.
