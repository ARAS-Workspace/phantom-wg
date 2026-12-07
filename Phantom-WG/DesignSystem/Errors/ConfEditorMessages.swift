import Foundation

/// Shared message formatting for the two raw-text config surfaces —
/// `TunnelImportView` and `TunnelEditView` — and for the file import's
/// report (`TunnelBulkImport`). Maps structural `ConfParser` failures
/// and the per-field validation map to ordered, localized lines so the
/// three report identically.
enum ConfEditorMessages {

    /// Stable ordering used when listing validation errors in the
    /// banner — matches the visual order of the source `.conf` so the
    /// operator reads errors top-down.
    private static let fieldOrder: [TunnelDraft.Field] = [
        .name,
        .wstunnelUrl, .wstunnelSecret,
        .wstunnelLocalHost, .wstunnelLocalPort,
        .wstunnelRemoteHost, .wstunnelRemotePort,
        .wstunnelMaskFrame, .wstunnelPingFrequency, .wstunnelHttpHeaders,
        .interfacePrivateKey, .interfaceListenPort, .interfaceAddresses,
        .interfaceDnsServers, .interfaceMTU,
        .peerPublicKey, .peerPresharedKey,
        .peerAllowedIPs, .peerEndpoint, .peerPersistentKeepalive
    ]

    // MARK: - Parse Errors

    static func parseMessage(_ error: ConfParser.ParseError, loc: LocalizationManager) -> String {
        switch error {
        case .emptyInput:
            return loc.t("parse_err_empty_input")
        case .noInterfaceSection:
            return loc.t("parse_err_no_interface")
        case .noPeerSection:
            return loc.t("parse_err_no_peer")
        case .duplicateSection(let section):
            return loc.t("parse_err_duplicate_section", section)
        case .missingKey(let section, let key):
            return loc.t("parse_err_missing_key", section, key)
        case .invalidTunnelFormat(let section, let key):
            return loc.t("parse_err_invalid_tunnel", section, key)
        case .invalidLine(let line):
            return loc.t("parse_err_invalid_line", line)
        case .unknownKey(let section, let key):
            return loc.t("parse_err_unknown_key", section, key)
        case .duplicateKey(let section, let key):
            return loc.t("parse_err_duplicate_key", section, key)
        }
    }

    // MARK: - Field Errors

    static func fieldMessages(
        _ errors: [TunnelDraft.Field: FieldValidationError],
        loc: LocalizationManager
    ) -> [String] {
        fieldOrder.compactMap { field in
            guard let error = errors[field] else { return nil }
            return "\(fieldLabel(field, loc: loc)): \(error.localizedMessage(loc))"
        }
    }

    private static func fieldLabel(_ field: TunnelDraft.Field, loc: LocalizationManager) -> String {
        switch field {
        case .name:
            return loc.t("detail_name")
        case .interfacePrivateKey, .interfaceListenPort, .interfaceAddresses,
             .interfaceDnsServers, .interfaceMTU:
            return interfaceLabel(field, loc: loc)
        case .peerPublicKey, .peerPresharedKey, .peerAllowedIPs,
             .peerEndpoint, .peerPersistentKeepalive:
            return peerLabel(field, loc: loc)
        case .wstunnelUrl, .wstunnelSecret, .wstunnelLocalHost,
             .wstunnelLocalPort, .wstunnelRemoteHost, .wstunnelRemotePort,
             .wstunnelMaskFrame, .wstunnelPingFrequency, .wstunnelHttpHeaders:
            return wstunnelLabel(field, loc: loc)
        }
    }

    private static func interfaceLabel(_ field: TunnelDraft.Field, loc: LocalizationManager) -> String {
        switch field {
        case .interfacePrivateKey:  return loc.t("detail_private_key")
        case .interfaceListenPort:  return loc.t("detail_listen_port")
        case .interfaceAddresses:   return loc.t("detail_address")
        case .interfaceDnsServers:  return loc.t("detail_dns")
        case .interfaceMTU:         return loc.t("detail_mtu")
        default:                    return ""
        }
    }

    private static func peerLabel(_ field: TunnelDraft.Field, loc: LocalizationManager) -> String {
        switch field {
        case .peerPublicKey:            return loc.t("detail_public_key")
        case .peerPresharedKey:         return loc.t("detail_preshared_key")
        case .peerAllowedIPs:           return loc.t("detail_allowed_ips")
        case .peerEndpoint:             return loc.t("detail_endpoint")
        case .peerPersistentKeepalive:  return loc.t("detail_keepalive")
        default:                        return ""
        }
    }

    private static func wstunnelLabel(_ field: TunnelDraft.Field, loc: LocalizationManager) -> String {
        switch field {
        case .wstunnelUrl:          return loc.t("detail_server_url")
        case .wstunnelSecret:       return loc.t("detail_secret")
        case .wstunnelLocalHost:    return loc.t("detail_local_host")
        case .wstunnelLocalPort:    return loc.t("detail_local_port")
        case .wstunnelRemoteHost:   return loc.t("detail_remote_host")
        case .wstunnelRemotePort:   return loc.t("detail_remote_port")
        case .wstunnelMaskFrame:    return loc.t("detail_mask_frame")
        case .wstunnelPingFrequency: return loc.t("detail_ping_interval")
        case .wstunnelHttpHeaders:  return loc.t("detail_http_headers")
        default:                    return ""
        }
    }
}
