# MINDTRACK

Native SwiftUI iOS application for personal mental-health self-observation. iOS 17+, Swift 5.9.

## Project generation

The project is configured with XcodeGen (`project.yml`). On a Mac with Xcode and XcodeGen installed:

```bash
brew install xcodegen
xcodegen generate
open MINDTRACK.xcodeproj
```

Then select a development team in Signing & Capabilities and run on a device or simulator.

## Included

- Local-first encrypted data store (AES-GCM; 256-bit key stored in Keychain).
- Symptom catalogue and custom symptoms, intensity diary and notes.
- Daily check-ins, sleep/mood/energy/anxiety tracking.
- User-entered medication list and intake history (the app does not prescribe or alter treatment).
- Custom self-observation questionnaires.
- Trend charts, calendar-style history, CSV export and PDF summary.
- Local notification reminders, theme/accent customization, RU/EN localization resources.
- Animated SwiftUI navigation, cards, transitions and charts.

## Important implementation boundaries

Cloud sync is intentionally not connected in this build. The setting is presented as unavailable until a backend, account system, consent flow, conflict resolution and server-side security review are implemented. No fake sync operation is performed.

This app is a self-observation tool, not a diagnostic or treatment service. It does not interpret symptoms as diagnoses, recommend medication changes, or replace a clinician. Clinical instruments must only be added after checking age validation, translation validation, scoring rules, licensing and source attribution.

The local store encrypts the app's data file using AES-GCM. The encryption key is stored in the device Keychain with `WhenUnlockedThisDeviceOnly`. This is a meaningful security baseline, not a guarantee against a compromised device. The app does not upload data to a server.

## Structure

- `App`: app entry point, configuration and navigation.
- `Core`: design system and reusable utilities.
- `Models`: persisted data models.
- `Features`: screens and feature-specific UI.
- `Services`: persistence, notifications, export and sync boundary.
- `Resources`: localization and asset catalog.
- `Documentation`: architecture and privacy notes.
- `Tests`: model and validation tests.

## Repair status

See `Documentation/REPAIR-NOTES.md` for the post-audit fixes and the checks that still require macOS/Xcode and a physical iPhone. The app does not provide diagnoses or treatment recommendations. Custom questionnaires are user-created self-observation tools, not validated clinical instruments.
