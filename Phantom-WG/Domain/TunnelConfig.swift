import Foundation

// MARK: - Tunnel Config

/// Top-level tunnel configuration. All nested fields are pre-validated:
/// once a `TunnelConfig` exists it is guaranteed well-formed.
/// Drafts (`TunnelDraft`) hold raw user-edited strings and are converted
/// into this type via `.validate()` before storage.
///
/// Persisted as a single JSON blob inside the Keychain (via the
/// `NETunnelProviderProtocol+Keychain` extension); only a persistent
/// reference to that blob lives in `providerConfiguration`.
struct TunnelConfig: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var createdAt: Date
    var wireguard: WireguardConfig
    var wstunnel: WstunnelConfig?

    /// Ghost mode when wstunnel is present, standalone WireGuard otherwise.
    var isGhostMode: Bool { wstunnel != nil }

    enum CodingKeys: String, CodingKey {
        case id, name
        case createdAt = "created_at"
        case wireguard, wstunnel
    }

    init(
        id: UUID = UUID(),
        name: String,
        createdAt: Date = Date(),
        wireguard: WireguardConfig,
        wstunnel: WstunnelConfig? = nil
    ) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.wireguard = wireguard
        self.wstunnel = wstunnel
    }

    /// Defensive decoder — `createdAt` may be absent in legacy blobs
    /// written before the typed refactor. Missing timestamps fall back
    /// to "now" so the tunnel still loads and sorts somewhere sensible.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        self.createdAt = (try? container.decode(Date.self, forKey: .createdAt)) ?? Date()
        self.wireguard = try container.decode(WireguardConfig.self, forKey: .wireguard)
        self.wstunnel = try container.decodeIfPresent(WstunnelConfig.self, forKey: .wstunnel)
    }

    // MARK: - Serialization

    /// Serializes the config into the `.conf` textual format accepted by
    /// `ConfParser.parse(...)`. Matches what the Copy Config action produces.
    /// @witness ConfigContract.searchDomainsAndListenPort
    /// @witness TunnelTransfer.theDetailExportHandsTheConfBytes
    /// @witness TunnelTransfer.anExportedArchiveImportsBackTheSame
    func asConfString() -> String {
        var lines: [String] = []

        if let ws = wstunnel {
            lines.append(contentsOf: ws.confLines)
            lines.append("")
        }

        lines.append("[Interface]")
        lines.append("PrivateKey = \(wireguard.interface.privateKey.textual)")
        if let listenPort = wireguard.interface.listenPort {
            lines.append("ListenPort = \(listenPort)")
        }
        lines.append("Address = \(wireguard.interface.addresses.map(\.textual).joined(separator: ", "))")
        // WireGuardKit's DNS line carries the servers and then the
        // search domains, the way it reads them back.
        let dns = wireguard.interface.dnsServers.map(\.textual) + wireguard.interface.dnsSearch
        if !dns.isEmpty {
            lines.append("DNS = \(dns.joined(separator: ", "))")
        }
        lines.append("MTU = \(wireguard.interface.mtu)")
        lines.append("")

        lines.append("[Peer]")
        lines.append("PublicKey = \(wireguard.peer.publicKey.textual)")
        if let psk = wireguard.peer.presharedKey {
            lines.append("PresharedKey = \(psk.textual)")
        }
        lines.append("AllowedIPs = \(wireguard.peer.allowedIPs.map(\.textual).joined(separator: ", "))")
        // Ghost rule: the endpoint is system-defined from the wstunnel
        // listener, so it is never serialized next to a [Wstunnel]
        // section — not even when a legacy config still carries one.
        if wstunnel == nil, let endpoint = wireguard.peer.endpoint {
            lines.append("Endpoint = \(endpoint.textual)")
        }
        lines.append("PersistentKeepalive = \(wireguard.peer.persistentKeepalive)")

        return lines.joined(separator: "\n")
    }
}

// MARK: - WireGuard Config

struct WireguardConfig: Codable, Equatable {
    var interface: InterfaceConfig
    var peer: PeerConfig
}

struct InterfaceConfig: Codable, Equatable {
    var privateKey: WireGuardKey
    var addresses: [AddressWithPrefix]
    var dnsServers: [IPAddressEntry]
    var mtu: Int
    var dnsSearch: [String] = []
    var listenPort: UInt16?

    enum CodingKeys: String, CodingKey {
        case privateKey = "private_key"
        case addresses
        case dnsServers = "dns_servers"
        case mtu
        case dnsSearch = "dns_search"
        case listenPort = "listen_port"
    }
}

extension InterfaceConfig {
    /// A payload written before `dns_search` and `listen_port` existed
    /// decodes with no search domains and no listen port.
    /// @witness ConfigContract.searchDomainsAndListenPort
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        privateKey = try container.decode(WireGuardKey.self, forKey: .privateKey)
        addresses = try container.decode([AddressWithPrefix].self, forKey: .addresses)
        dnsServers = try container.decode([IPAddressEntry].self, forKey: .dnsServers)
        mtu = try container.decode(Int.self, forKey: .mtu)
        dnsSearch = try container.decodeIfPresent([String].self, forKey: .dnsSearch) ?? []
        listenPort = try container.decodeIfPresent(UInt16.self, forKey: .listenPort)
    }
}

struct PeerConfig: Codable, Equatable {
    var publicKey: WireGuardKey
    var presharedKey: WireGuardKey?
    var allowedIPs: [AddressWithPrefix]
    /// Absent in Ghost mode: with a wstunnel bridge in front, the
    /// WireGuard endpoint is system-defined as the bridge's local
    /// listener (`localHost:localPort`) and is never user data.
    /// Legacy blobs that still carry one decode fine; the value is
    /// simply not consulted while a `[Wstunnel]` section exists.
    var endpoint: IPEndpoint?
    var persistentKeepalive: Int

    enum CodingKeys: String, CodingKey {
        case publicKey = "public_key"
        case presharedKey = "preshared_key"
        case allowedIPs = "allowed_ips"
        case endpoint
        case persistentKeepalive = "persistent_keepalive"
    }
}

// MARK: - Wstunnel Config

/// The wstunnel carrier in front of the WireGuard connection. `url` and
/// the four tunnel fields are required. Every other field is optional:
/// a key the `.conf` does not write keeps the library's own default.
struct WstunnelConfig: Codable, Equatable {
    var url: WstunnelURL
    var secret: String?
    var localHost: String
    var localPort: UInt16
    var remoteHost: String
    var remotePort: UInt16
    var maskFrame: Bool = false
    var pingFrequency: UInt32?
    var sniOverride: String?
    var upgradeCredentials: String?
    var httpHeaders: [WstunnelHTTPHeader] = []

    enum CodingKeys: String, CodingKey {
        case url, secret
        case localHost = "local_host"
        case localPort = "local_port"
        case remoteHost = "remote_host"
        case remotePort = "remote_port"
        case maskFrame = "websocket_mask_frame"
        case pingFrequency = "websocket_ping_frequency"
        case sniOverride = "tls_sni_override"
        case upgradeCredentials = "http_upgrade_credentials"
        case httpHeaders = "http_headers"
    }
}

struct WstunnelHTTPHeader: Codable, Equatable {
    var name: String
    var value: String
}

extension WstunnelConfig {
    /// A payload written before the optional keys existed decodes with
    /// none of them, and a payload without a secret decodes with none.
    /// @witness ConfigContract.wstunnelOptionalKeys
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        url = try container.decode(WstunnelURL.self, forKey: .url)
        secret = try container.decodeIfPresent(String.self, forKey: .secret)
        localHost = try container.decode(String.self, forKey: .localHost)
        localPort = try container.decode(UInt16.self, forKey: .localPort)
        remoteHost = try container.decode(String.self, forKey: .remoteHost)
        remotePort = try container.decode(UInt16.self, forKey: .remotePort)
        maskFrame = try container.decodeIfPresent(Bool.self, forKey: .maskFrame) ?? false
        pingFrequency = try container.decodeIfPresent(UInt32.self, forKey: .pingFrequency)
        sniOverride = try container.decodeIfPresent(String.self, forKey: .sniOverride)
        upgradeCredentials = try container.decodeIfPresent(String.self, forKey: .upgradeCredentials)
        httpHeaders = try container.decodeIfPresent([WstunnelHTTPHeader].self, forKey: .httpHeaders) ?? []
    }

    /// The `[Wstunnel]` section as `asConfString()` writes it. An optional
    /// key is written only when it carries a value.
    /// @witness ConfigContract.wstunnelOptionalKeys
    var confLines: [String] {
        var lines = ["[Wstunnel]", "Url = \(url.textual)"]
        if let secret {
            lines.append("Secret = \(secret)")
        }
        lines.append("Tunnel = udp://\(localHost):\(localPort):\(remoteHost):\(remotePort)")
        if maskFrame {
            lines.append("WebSocketMaskFrame = true")
        }
        if let pingFrequency {
            lines.append("WebSocketPingFrequency = \(pingFrequency)")
        }
        if let sniOverride {
            lines.append("TlsSniOverride = \(sniOverride)")
        }
        if let upgradeCredentials {
            lines.append("HttpUpgradeCredentials = \(upgradeCredentials)")
        }
        lines += httpHeaders.map { "HttpHeader = \($0.name): \($0.value)" }
        return lines
    }
}

// MARK: - Wstunnel Client Calls

/// One setter call on the wstunnel client configuration.
enum WstunnelClientCall: Equatable {
    case remoteURL(String)
    case httpUpgradePathPrefix(String)
    case tunnelUDP(localHost: String, localPort: UInt16, remoteHost: String, remotePort: UInt16)
    case websocketMaskFrame(Bool)
    case websocketPingFrequency(UInt32)
    case tlsSNIOverride(String)
    case httpUpgradeCredentials(String)
    case httpHeader(name: String, value: String)
}

extension WstunnelConfig {
    /// The calls the tunnel extension makes on the wstunnel client, in
    /// order. A key the configuration does not carry adds no call.
    /// @witness ConfigContract.wstunnelOptionalKeys
    var clientCalls: [WstunnelClientCall] {
        var calls: [WstunnelClientCall] = [.remoteURL(url.textual)]
        if let secret {
            calls.append(.httpUpgradePathPrefix(secret))
        }
        calls.append(.tunnelUDP(
            localHost: localHost, localPort: localPort,
            remoteHost: remoteHost, remotePort: remotePort
        ))
        if maskFrame {
            calls.append(.websocketMaskFrame(true))
        }
        if let pingFrequency {
            calls.append(.websocketPingFrequency(pingFrequency))
        }
        if let sniOverride {
            calls.append(.tlsSNIOverride(sniOverride))
        }
        if let upgradeCredentials {
            calls.append(.httpUpgradeCredentials(upgradeCredentials))
        }
        calls += httpHeaders.map { .httpHeader(name: $0.name, value: $0.value) }
        return calls
    }
}
