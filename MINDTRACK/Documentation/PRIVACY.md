# Privacy and safety notes

- Data remains on the device in this build; no analytics SDK or advertising SDK is included.
- The primary data file is encrypted using AES-GCM. The key is stored in the iOS Keychain and is device-bound.
- The app offers explicit local data deletion and user-initiated export.
- Exported CSV/PDF files are not encrypted by the app; the system share sheet may send them to another app or service selected by the user.
- Notifications may reveal their title/body on the lock screen. Users should consider their device notification preview settings.
- Cloud sync is not active.
- A real release needs a privacy policy, threat model, security review, accessibility review, and jurisdiction-specific legal review (including GDPR where applicable).
