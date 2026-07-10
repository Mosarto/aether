## Why

The app repository currently exposes production infrastructure identifiers, logs authentication data, and includes internal agent artifacts. These issues must be resolved before publishing the project as a safe reference implementation.

## What Changes

- Remove sensitive authentication and payload logging.
- Make the API endpoint build-time configurable.
- Restrict shared Firestore writes to trusted backend administrators.
- Remove stale Firebase client metadata and internal agent evidence from version control.
- Document safe Firebase setup and public repository usage.
- Replace debug release signing guidance with an explicit production requirement.

## Capabilities

### New Capabilities

- `public-release-safety`: Defines safe logging, configurable infrastructure, Firestore authorization, and repository hygiene requirements for a public app repository.

### Modified Capabilities

None.

## Impact

Affected areas include the API client, notification service, Firebase rules/configuration, Android build configuration, repository ignores, documentation, and Git-tracked development artifacts.
