import CryptoKit
import Foundation

/// Short fingerprints of the two wstunnel secrets — what the tunnel
/// detail shows in place of the values themselves. HMAC-SHA256 of the
/// value keyed by the tunnel's private key, first 8 bytes, as four
/// groups of four hex digits. `nil` for a missing or empty value or an
/// undecodable key.
extension WstunnelConfig {

    /// @witness ConfigContract.secretlessDetail
    func secretFingerprint(keyedBy key: WireGuardKey) -> String? {
        Self.fingerprint(of: secret, keyedBy: key)
    }

    /// @witness ConfigContract.wstunnelOptionalKeys
    func upgradeCredentialsFingerprint(keyedBy key: WireGuardKey) -> String? {
        Self.fingerprint(of: upgradeCredentials, keyedBy: key)
    }

    private static func fingerprint(of value: String?, keyedBy key: WireGuardKey) -> String? {
        guard let value, !value.isEmpty, let raw = Data(base64Encoded: key.base64) else {
            return nil
        }
        let code = HMAC<SHA256>.authenticationCode(for: Data(value.utf8), using: SymmetricKey(data: raw))
        let bytes = Array(Array(code).prefix(8))
        return stride(from: 0, to: bytes.count, by: 2)
            .map { String(format: "%02x%02x", bytes[$0], bytes[$0 + 1]) }
            .joined(separator: " ")
    }
}
