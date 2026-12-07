import Foundation

// MARK: - WstunnelDraft

struct WstunnelDraft: Equatable {
    var url: String
    var secret: String              // empty → no secret
    var localHost: String
    var localPort: String
    var remoteHost: String
    var remotePort: String
    var maskFrame: String           // "true" or "false"; empty → false
    var pingFrequency: String       // seconds; empty → the library's default
    var sniOverride: String         // empty → the URL's host
    var upgradeCredentials: String  // empty → none
    var httpHeaders: [String]       // one "Name: Value" line per header

    init(
        url: String,
        secret: String,
        localHost: String,
        localPort: String,
        remoteHost: String,
        remotePort: String,
        maskFrame: String = "",
        pingFrequency: String = "",
        sniOverride: String = "",
        upgradeCredentials: String = "",
        httpHeaders: [String] = []
    ) {
        self.url = url
        self.secret = secret
        self.localHost = localHost
        self.localPort = localPort
        self.remoteHost = remoteHost
        self.remotePort = remotePort
        self.maskFrame = maskFrame
        self.pingFrequency = pingFrequency
        self.sniOverride = sniOverride
        self.upgradeCredentials = upgradeCredentials
        self.httpHeaders = httpHeaders
    }

    /// @witness ConfigContract.wstunnelOptionalKeys
    init(from config: WstunnelConfig) {
        self.url = config.url.textual
        self.secret = config.secret ?? ""
        self.localHost = config.localHost
        self.localPort = String(config.localPort)
        self.remoteHost = config.remoteHost
        self.remotePort = String(config.remotePort)
        self.maskFrame = config.maskFrame ? "true" : ""
        self.pingFrequency = config.pingFrequency.map { String($0) } ?? ""
        self.sniOverride = config.sniOverride ?? ""
        self.upgradeCredentials = config.upgradeCredentials ?? ""
        self.httpHeaders = config.httpHeaders.map { "\($0.name): \($0.value)" }
    }

    /// The optional keys are read structurally and no further: `true` or
    /// `false`, a whole number of seconds, a header split at its first
    /// colon. Their values go to wstunnel as written.
    /// @witness ConfigContract.wstunnelOptionalKeys
    func validate() -> (WstunnelConfig?, [TunnelDraft.Field: FieldValidationError]) {
        var errors: [TunnelDraft.Field: FieldValidationError] = [:]

        let parsedURL = parseURL(into: &errors)

        // Hosts (simple non-empty checks — IP parsing is flexible here
        // because wstunnel accepts both IPs and hostnames for forwarding).
        let trimmedLocalHost = localHost.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedLocalHost.isEmpty {
            errors[.wstunnelLocalHost] = .empty
        }
        let trimmedRemoteHost = remoteHost.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedRemoteHost.isEmpty {
            errors[.wstunnelRemoteHost] = .empty
        }

        // Ports
        let parsedLocalPort = parsePort(localPort, into: &errors, field: .wstunnelLocalPort)
        let parsedRemotePort = parsePort(remotePort, into: &errors, field: .wstunnelRemotePort)

        // Optional keys
        let parsedMaskFrame = parseBool(maskFrame, into: &errors, field: .wstunnelMaskFrame)
        let trimmedPing = pingFrequency.trimmingCharacters(in: .whitespaces)
        let parsedPing = trimmedPing.isEmpty
            ? nil
            : parseInt(trimmedPing, range: 0...Int(UInt32.max), default: 0, into: &errors, field: .wstunnelPingFrequency)
        let parsedHeaders = parseHeaders(httpHeaders, into: &errors, field: .wstunnelHttpHeaders)

        guard errors.isEmpty,
              let parsedURL,
              let parsedLocalPort,
              let parsedRemotePort,
              let parsedMaskFrame,
              let parsedHeaders else {
            return (nil, errors)
        }

        return (
            WstunnelConfig(
                url: parsedURL,
                secret: nonEmpty(secret),
                localHost: trimmedLocalHost,
                localPort: parsedLocalPort,
                remoteHost: trimmedRemoteHost,
                remotePort: parsedRemotePort,
                maskFrame: parsedMaskFrame,
                pingFrequency: parsedPing.map { UInt32($0) },
                sniOverride: nonEmpty(sniOverride),
                upgradeCredentials: nonEmpty(upgradeCredentials),
                httpHeaders: parsedHeaders
            ),
            [:]
        )
    }

    private func parseURL(into errors: inout [TunnelDraft.Field: FieldValidationError]) -> WstunnelURL? {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            errors[.wstunnelUrl] = .empty
            return nil
        }
        do {
            return try WstunnelURL(parsing: trimmed)
        } catch let err as WstunnelURL.ParseError {
            errors[.wstunnelUrl] = .wstunnelURL(err)
            return nil
        } catch {
            return nil
        }
    }
}

// MARK: - Wstunnel Parsers

private func parsePort(
    _ input: String,
    into errors: inout [TunnelDraft.Field: FieldValidationError],
    field: TunnelDraft.Field
) -> UInt16? {
    let trimmed = input.trimmingCharacters(in: .whitespaces)
    if trimmed.isEmpty {
        errors[field] = .empty
        return nil
    }
    guard let value = Int(trimmed) else {
        errors[field] = .intNotParsed(raw: trimmed)
        return nil
    }
    guard value > 0, value <= 65535 else {
        errors[field] = .intOutOfRange(value: value, min: 1, max: 65535)
        return nil
    }
    return UInt16(value)
}

private func nonEmpty(_ input: String) -> String? {
    let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}

private func parseBool(
    _ input: String,
    into errors: inout [TunnelDraft.Field: FieldValidationError],
    field: TunnelDraft.Field
) -> Bool? {
    let trimmed = input.trimmingCharacters(in: .whitespaces)
    switch trimmed.lowercased() {
    case "", "false":
        return false
    case "true":
        return true
    default:
        errors[field] = .boolNotParsed(raw: trimmed)
        return nil
    }
}

// An empty line is no header; a line without a colon names its place.
private func parseHeaders(
    _ lines: [String],
    into errors: inout [TunnelDraft.Field: FieldValidationError],
    field: TunnelDraft.Field
) -> [WstunnelHTTPHeader]? {
    var result: [WstunnelHTTPHeader] = []
    for (index, line) in lines.enumerated() {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { continue }
        guard let colon = trimmed.firstIndex(of: ":") else {
            errors[field] = .headerFormat(atIndex: index)
            return nil
        }
        result.append(WstunnelHTTPHeader(
            name: trimmed[..<colon].trimmingCharacters(in: .whitespaces),
            value: trimmed[trimmed.index(after: colon)...].trimmingCharacters(in: .whitespaces)
        ))
    }
    return result
}
