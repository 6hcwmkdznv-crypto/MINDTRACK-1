import Foundation
import CryptoKit
import Security

final class EncryptedStore {
    private let fileName = "mindtrack-data.enc"
    private let keyAccount = "mindtrack-aes-key-v1"
    private let service = Bundle.main.bundleIdentifier ?? "app.mindtrack.ios"

    private var fileURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent(fileName)
    }

    func save<T: Encodable>(_ value: T) throws {
        let data = try JSONEncoder.mindtrack.encode(value)
        let key = try loadOrCreateKey()
        let box = try AES.GCM.seal(data, using: key)
        guard let combined = box.combined else { throw StoreError.encryptionFailed }
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try combined.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }

    func load<T: Decodable>(_ type: T.Type) throws -> T? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let encrypted = try Data(contentsOf: fileURL)
        let key = try loadExistingKey()
        let box = try AES.GCM.SealedBox(combined: encrypted)
        let clear = try AES.GCM.open(box, using: key)
        return try JSONDecoder.mindtrack.decode(type, from: clear)
    }

    func eraseAll() throws {
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: service,
                                    kSecAttrAccount as String: keyAccount]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw StoreError.keychain(status) }
    }

    private func loadOrCreateKey() throws -> SymmetricKey {
        do { return try loadExistingKey() }
        catch StoreError.keyMissing {
            if FileManager.default.fileExists(atPath: fileURL.path) { throw StoreError.keyMissing }
            var bytes = Data(count: 32)
            let status = bytes.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!) }
            guard status == errSecSuccess else { throw StoreError.keyGeneration }
            let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                        kSecAttrService as String: service,
                                        kSecAttrAccount as String: keyAccount,
                                        kSecValueData as String: bytes,
                                        kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
            let add = SecItemAdd(query as CFDictionary, nil)
            guard add == errSecSuccess else { throw StoreError.keychain(add) }
            return SymmetricKey(data: bytes)
        }
    }

    private func loadExistingKey() throws -> SymmetricKey {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                    kSecAttrService as String: service,
                                    kSecAttrAccount as String: keyAccount,
                                    kSecReturnData as String: true,
                                    kSecMatchLimit as String: kSecMatchLimitOne]
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { throw StoreError.keyMissing }
        guard status == errSecSuccess else { throw StoreError.keychain(status) }
        guard let data = result as? Data, data.count == 32 else { throw StoreError.invalidKey }
        return SymmetricKey(data: data)
    }
}

enum StoreError: LocalizedError {
    case keyMissing, invalidKey, keyGeneration, encryptionFailed, storageLocked, unsupportedSchema(Int), keychain(OSStatus)
    var errorDescription: String? {
        switch self {
        case .keyMissing: "Encryption key is missing. Existing data was not overwritten."
        case .invalidKey: "Encryption key is invalid."
        case .keyGeneration: "Could not generate encryption key."
        case .encryptionFailed: "Could not encrypt data."
        case .storageLocked: "Storage is locked after a loading error. Export or recover the original data before writing new records."
        case .unsupportedSchema(let version): "This data was created by a newer app version (schema \(version)). Update MINDTRACK before opening or editing it."
        case .keychain(let status): "Keychain error: \(status)."
        }
    }
}

extension JSONEncoder {
    static var mindtrack: JSONEncoder {
        let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601; encoder.outputFormatting = [.sortedKeys]; return encoder
    }
}
extension JSONDecoder {
    static var mindtrack: JSONDecoder {
        let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .iso8601; return decoder
    }
}
