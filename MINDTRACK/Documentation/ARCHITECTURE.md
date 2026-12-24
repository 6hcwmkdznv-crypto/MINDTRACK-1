# Architecture

MINDTRACK is a native SwiftUI application with a local-first data architecture.

## Data flow

Views read `AppDataStore` through the SwiftUI environment. Mutations are validated, applied to a candidate copy of `AppData`, encrypted and atomically written, and only then published to the UI. A storage load failure locks further writes to prevent a later action from overwriting data that could not be decrypted.

## Persistence and cryptography

`EncryptedStore` serializes the data model as JSON, encrypts it with AES-GCM using a 256-bit symmetric key, and writes the authenticated ciphertext to Application Support. The key is stored in Keychain using `WhenUnlockedThisDeviceOnly`. If an existing encrypted file has no key, the store refuses to generate a replacement key. This avoids silently making existing records inaccessible through an accidental overwrite.

The app does not claim protection against a compromised operating system, jailbroken device, screenshots, shoulder surfing, or a user who exports and shares their own records. A production release should add a documented recovery/export flow, key rotation strategy, schema migration tests, and an independent security review.

## Synchronization

Cloud sync is intentionally not implemented. A production sync system needs authenticated accounts, explicit opt-in, transport security, server-side encryption and access controls, conflict resolution, deletion propagation, data residency decisions, and a tested account deletion process. The UI clearly identifies sync as not configured rather than simulating it.

## Clinical boundaries

The app records user-entered observations. It does not diagnose, calculate clinical risk, recommend medication changes, or interpret correlation as causation. Validated questionnaires must be added individually after checking licensing, source, validated language version, age suitability, and scoring documentation.
