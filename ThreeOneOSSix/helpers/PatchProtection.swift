import Foundation
import Security

/// Central gate for destructive patch application.
///
/// UI state is intentionally not trusted here: a patched UI or a stale cached
/// screen must not be enough to start a write transaction. The gate checks the
/// server-controlled Keychain policy and the current runtime environment again
/// immediately before PatchTransaction.apply is entered.
enum PatchProtectionError: LocalizedError {
    case licenseRequired
    case licenseExpired
    case injectionDisabled
    case tamperedRuntime
    case jailbreakDetected
    case authorizationStale

    var errorDescription: String? {
        switch self {
        case .licenseRequired:
            return "Patch blocked: a valid server authorization is required."
        case .licenseExpired:
            return "Patch blocked: the license has expired."
        case .injectionDisabled:
            return "Patch blocked: the API package does not allow injection."
        case .tamperedRuntime:
            return "Patch blocked: an untrusted runtime component was detected."
        case .jailbreakDetected:
            return "Patch blocked: modified or jailbroken runtime detected."
        case .authorizationStale:
            return "Patch blocked: authorization must be refreshed before applying."
        }
    }
}

enum PatchProtection {
    private static let keychainService = "com.ath.external-ios.activation.v2"
    private static let policyAccount = "license-injection-allowed"
    private static let expiryAccount = "license-expiry"
    private static let verifiedAccount = "license-verified-at"
    private static let maxAuthorizationAge: TimeInterval = 15 * 60

    /// Must be called immediately before any new patch write transaction.
    static func assertCanApplyPatch() throws {
        guard let policy = keychainString(policyAccount), policy == "true" else {
            throw PatchProtectionError.licenseRequired
        }

        guard let verified = keychainDate(verifiedAccount),
              Date().timeIntervalSince(verified) <= maxAuthorizationAge else {
            throw PatchProtectionError.authorizationStale
        }

        if let expiry = keychainDate(expiryAccount), expiry <= Date() {
            throw PatchProtectionError.licenseExpired
        }

        // Re-check the runtime at the write boundary. This is independent of
        // the login screen and prevents a bypassed UI from enabling writes.
        if !APONLicenseSDK.externalRuntimeDylibs().isEmpty {
            throw PatchProtectionError.tamperedRuntime
        }
        if JailbreakDetector.isJailbroken() {
            throw PatchProtectionError.jailbreakDetected
        }
    }

    private static func keychainString(_ account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private static func keychainDate(_ account: String) -> Date? {
        guard let raw = keychainString(account) else { return nil }
        return ISO8601DateFormatter().date(from: raw)
    }
}
