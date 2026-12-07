// ██████╗ ██╗  ██╗ █████╗ ███╗   ██╗████████╗ ██████╗ ███╗   ███╗
// ██╔══██╗██║  ██║██╔══██╗████╗  ██║╚══██╔══╝██╔═══██╗████╗ ████║
// ██████╔╝███████║███████║██╔██╗ ██║   ██║   ██║   ██║██╔████╔██║
// ██╔═══╝ ██╔══██║██╔══██║██║╚██╗██║   ██║   ██║   ██║██║╚██╔╝██║
// ██║     ██║  ██║██║  ██║██║ ╚████║   ██║   ╚██████╔╝██║ ╚═╝ ██║
// ╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝ ╚═╝     ╚═╝
//
// Copyright (c) 2025 Rıza Emre ARAS <r.emrearas@proton.me>
// Licensed under AGPL-3.0 - see LICENSE file for details
// WireGuard® is a registered trademark of Jason A. Donenfeld.
//
// Config Contract — The Optional [Wstunnel] Keys
//
// Step F of `ConfigContractWorkflow`; the registry lives in the main file.
// No session is raised and no store is touched. A row reads `.conf` text
// through `ConfParser.parse` and `TunnelDraft.validate()`, the way the
// import and edit screens run it, and names itself, so a red line says
// which rule regressed.
//
//   W1-W6    A key that is not written changes nothing: the options stay
//            at rest, the written `.conf` is the text written before the
//            keys existed, and wstunnel is sent the same three calls in
//            the same order. `Secret` is optional, and an empty value
//            reads as an absent key.
//   W7-W17   Each key reads structurally and only under `[Wstunnel]`:
//            `true` or `false`, a whole number of seconds, a header split
//            at its first colon. Values are otherwise kept as written.
//   W18-W24  The keys survive the vault payload and the written `.conf`,
//            a payload written before they existed decodes with none of
//            them, the calls keep their order, and the credentials show
//            as a fingerprint equal to an HMAC-SHA256 value computed
//            outside this app (Python's `hmac`, 2026-12-07).
//   W25-W26  The two sentences an editor shows for these keys print their
//            numbers whole.

#if DEBUG
import CryptoKit
import Foundation

private struct WstunnelRow {
    let config: TunnelConfig?
    let errors: [TunnelDraft.Field: FieldValidationError]
    let parseError: ConfParser.ParseError?

    var wstunnel: WstunnelConfig? { config?.wstunnel }
}

private struct WstunnelText {
    static let url = "Url = wss://192.0.2.2:443"
    static let secret = "Secret = phantom-test-secret"
    static let tunnel = "Tunnel = udp://127.0.0.1:51999:192.0.2.2:51820"
    static let every = [
        "WebSocketMaskFrame = true",
        "WebSocketPingFrequency = 15",
        "TlsSniOverride = front.example.test",
        "HttpUpgradeCredentials = probe-user:probe-pass",
        "HttpHeader = Host: front.example.test",
        "HttpHeader = X-Probe: a: b",
    ]

    let privateKey = Curve25519.KeyAgreement.PrivateKey().rawRepresentation.base64EncodedString()
    let publicKey = Curve25519.KeyAgreement.PrivateKey().publicKey.rawRepresentation.base64EncodedString()

    func conf(_ wstunnel: [String], interface: [String] = []) -> String {
        let head = ["[Wstunnel]"] + wstunnel
        let body = ["", "[Interface]", "PrivateKey = \(privateKey)", "Address = 10.99.99.2/32"] + interface
        let tail = ["", "[Peer]", "PublicKey = \(publicKey)", "AllowedIPs = 192.0.2.0/24"]
        return (head + body + tail).joined(separator: "\n")
    }

    func withKeys(_ keys: [String]) -> String {
        conf([Self.url, Self.secret, Self.tunnel] + keys)
    }
}

private func wstunnelRow(_ text: String) -> WstunnelRow {
    do {
        var draft = try ConfParser.parse(text)
        draft.name = "TE-Wstunnel"
        let result = draft.validate()
        return WstunnelRow(config: result.config, errors: result.errors, parseError: nil)
    } catch let error as ConfParser.ParseError {
        return WstunnelRow(config: nil, errors: [:], parseError: error)
    } catch {
        return WstunnelRow(config: nil, errors: [:], parseError: nil)
    }
}

private func wstunnelRow(keys: String...) -> WstunnelRow {
    wstunnelRow(WstunnelText().withKeys(keys))
}

extension ConfigContractWorkflow {

    func wstunnelOptionalKeys() async {
        absentKeysChangeNothing()
        eachKeyReadsStructurally()
        keysAreRefusedWhereTheyDoNotBelong()
        keysSurviveThePayloadAndTheText()
        editorSentencesPrintTheirNumbers()
    }

    // MARK: - W1-W6

    private func absentKeysChangeNothing() {
        let text = WstunnelText()
        let plain = wstunnelRow(text.withKeys([]))
        let rest = plain.wstunnel
        check(rest != nil && rest?.maskFrame == false && rest?.pingFrequency == nil && rest?.sniOverride == nil
                && rest?.upgradeCredentials == nil && rest?.httpHeaders.isEmpty == true,
              "W1 a [Wstunnel] with none of the new keys reads with every option at rest")
        let before = [
            "[Wstunnel]", WstunnelText.url, WstunnelText.secret, WstunnelText.tunnel, "",
            "[Interface]", "PrivateKey = \(text.privateKey)", "Address = 10.99.99.2/32", "MTU = 0", "",
            "[Peer]", "PublicKey = \(text.publicKey)", "AllowedIPs = 192.0.2.0/24", "PersistentKeepalive = 0",
        ].joined(separator: "\n")
        check(plain.config?.asConfString() == before,
              "W2 its written .conf is the text written before the keys existed")
        check(rest?.clientCalls == [
            .remoteURL("wss://192.0.2.2:443"),
            .httpUpgradePathPrefix("phantom-test-secret"),
            .tunnelUDP(localHost: "127.0.0.1", localPort: 51999, remoteHost: "192.0.2.2", remotePort: 51820),
        ], "W3 it sends wstunnel the same three calls in the same order")

        let bare = wstunnelRow(text.conf([WstunnelText.url, WstunnelText.tunnel]))
        check(bare.config != nil && bare.wstunnel?.secret == nil,
              "W4 a [Wstunnel] without Secret reads, and carries no secret")
        check(bare.config?.asConfString().contains("Secret") == false && bare.wstunnel?.clientCalls == [
            .remoteURL("wss://192.0.2.2:443"),
            .tunnelUDP(localHost: "127.0.0.1", localPort: 51999, remoteHost: "192.0.2.2", remotePort: 51820),
        ], "W5 it writes no Secret line and makes no path prefix call")

        let empty = wstunnelRow(text.conf([
            WstunnelText.url, "Secret =", WstunnelText.tunnel, "WebSocketMaskFrame =", "WebSocketPingFrequency =",
            "TlsSniOverride =", "HttpUpgradeCredentials =", "HttpHeader =",
        ]))
        check(empty.wstunnel != nil && empty.wstunnel == bare.wstunnel,
              "W6 a key with an empty value reads as an absent key")
    }

    // MARK: - W7-W15

    private func eachKeyReadsStructurally() {
        check(wstunnelRow(keys: "WebSocketMaskFrame = true").wstunnel?.maskFrame == true, "W7 WebSocketMaskFrame = true masks the frames")
        check(wstunnelRow(keys: "WebSocketMaskFrame = TRUE").wstunnel?.maskFrame == true
                && wstunnelRow(keys: "websocketmaskframe = True").wstunnel?.maskFrame == true,
              "W8 the key and its value read in any letter case")
        let unmasked = wstunnelRow(keys: "WebSocketMaskFrame = false")
        check(unmasked.wstunnel?.maskFrame == false && unmasked.config?.asConfString().contains("WebSocketMaskFrame") == false,
              "W9 WebSocketMaskFrame = false leaves the frames unmasked and writes no line")
        let neither = wstunnelRow(keys: "WebSocketMaskFrame = yes")
        check(neither.config == nil && neither.errors[.wstunnelMaskFrame] == .boolNotParsed(raw: "yes"),
              "W10 a WebSocketMaskFrame that is neither true nor false is refused on its field")

        check(wstunnelRow(keys: "WebSocketPingFrequency = 15").wstunnel?.pingFrequency == 15
                && wstunnelRow(keys: "WebSocketPingFrequency = 0").wstunnel?.pingFrequency == 0
                && wstunnelRow(keys: "WebSocketPingFrequency = 4294967295").wstunnel?.pingFrequency == UInt32.max,
              "W11 WebSocketPingFrequency reads a whole number of seconds, 0 and the largest value included")
        let word = wstunnelRow(keys: "WebSocketPingFrequency = soon")
        let negative = wstunnelRow(keys: "WebSocketPingFrequency = -1")
        let past = wstunnelRow(keys: "WebSocketPingFrequency = 4294967296")
        let ceiling = Int(UInt32.max)
        check(word.config == nil && word.errors[.wstunnelPingFrequency] == .intNotParsed(raw: "soon")
                && negative.config == nil
                && negative.errors[.wstunnelPingFrequency] == .intOutOfRange(value: -1, min: 0, max: ceiling)
                && past.config == nil
                && past.errors[.wstunnelPingFrequency] == .intOutOfRange(value: ceiling + 1, min: 0, max: ceiling),
              "W12 a WebSocketPingFrequency that is not a whole number from 0 up is refused on its field")

        let raw = wstunnelRow(keys: "TlsSniOverride = front.example.test", "HttpUpgradeCredentials = user:pa#ss word")
        check(raw.wstunnel?.sniOverride == "front.example.test" && raw.wstunnel?.upgradeCredentials == "user:pa#ss word",
              "W13 TlsSniOverride and HttpUpgradeCredentials are kept as written, # and spaces included")

        let headers = wstunnelRow(keys: "HttpHeader = Host: front.example.test", "HttpHeader = X-Probe: a: b",
                                  "HttpHeader = Accept-Language: tr, en")
        check(headers.wstunnel?.httpHeaders == [
            WstunnelHTTPHeader(name: "Host", value: "front.example.test"),
            WstunnelHTTPHeader(name: "X-Probe", value: "a: b"),
            WstunnelHTTPHeader(name: "Accept-Language", value: "tr, en"),
        ], "W14 repeated HttpHeader lines stay separate, in order, each split at its first colon and never at a comma")
        let colonless = wstunnelRow(keys: "HttpHeader = Host: front.example.test", "HttpHeader = NoColon")
        check(colonless.config == nil && colonless.errors[.wstunnelHttpHeaders] == .headerFormat(atIndex: 1),
              "W15 an HttpHeader line without a colon is refused on its field, by its place")
    }

    // MARK: - W16-W17

    private func keysAreRefusedWhereTheyDoNotBelong() {
        let text = WstunnelText()
        let misplaced = wstunnelRow(text.conf([WstunnelText.url, WstunnelText.secret, WstunnelText.tunnel],
                                       interface: ["WebSocketMaskFrame = true"]))
        check(misplaced.parseError == .unknownKey(section: "Interface", key: "WebSocketMaskFrame"),
              "W16 a new key outside [Wstunnel] is an unknown key (\(String(describing: misplaced.parseError)))")
        let singles = [
            "Secret": "phantom-test-secret", "WebSocketMaskFrame": "true", "WebSocketPingFrequency": "15",
            "TlsSniOverride": "front.example.test", "HttpUpgradeCredentials": "probe-user:probe-pass",
        ]
        for (key, value) in singles.sorted(by: { $0.key < $1.key }) {
            let twice = wstunnelRow(text.conf([WstunnelText.url, WstunnelText.tunnel, "\(key) = \(value)", "\(key) = \(value)"]))
            check(twice.parseError == .duplicateKey(section: "Wstunnel", key: key),
                  "W17 \(key) written twice is an error (\(String(describing: twice.parseError)))")
        }
    }

    // MARK: - W18-W24

    private func keysSurviveThePayloadAndTheText() {
        let text = WstunnelText()
        guard let full = wstunnelRow(text.withKeys(WstunnelText.every)).config, let wstunnel = full.wstunnel,
              let plain = wstunnelRow(text.withKeys([])).wstunnel,
              let bareConfig = wstunnelRow(text.conf([WstunnelText.url, WstunnelText.tunnel])).config,
              let bare = bareConfig.wstunnel,
              let data = try? JSONEncoder().encode(full), let bareData = try? JSONEncoder().encode(bareConfig) else {
            fail("W18 the payload rows could not be arranged")
            return
        }
        check((try? JSONDecoder().decode(TunnelConfig.self, from: data))?.wstunnel == wstunnel,
              "W18 the vault payload carries every key through an encode and decode")
        let stored = Self.wstunnelPayload(data)
        check(stored?["websocket_mask_frame"] as? Bool == true && stored?["websocket_ping_frequency"] as? Int == 15
                && stored?["tls_sni_override"] as? String == "front.example.test"
                && stored?["http_upgrade_credentials"] as? String == "probe-user:probe-pass"
                && (stored?["http_headers"] as? [[String: String]])?.count == 2,
              "W19 the payload names the keys websocket_mask_frame, websocket_ping_frequency, tls_sni_override, "
                + "http_upgrade_credentials and http_headers")
        let legacy = Self.withoutNewKeys(data).flatMap { try? JSONDecoder().decode(TunnelConfig.self, from: $0) }
        check(legacy?.wstunnel == plain,
              "W20 a payload written before the keys existed decodes with none of them")
        let storedBare = Self.wstunnelPayload(bareData)
        check(storedBare != nil && storedBare?["secret"] == nil
                && (try? JSONDecoder().decode(TunnelConfig.self, from: bareData))?.wstunnel == bare,
              "W21 a payload without a secret carries no secret key and decodes with none")

        let written = full.asConfString()
        var reread = try? ConfParser.parse(written)
        reread?.name = full.name
        check(reread?.validate().config?.wstunnel == wstunnel
                && written.contains(([WstunnelText.tunnel] + WstunnelText.every).joined(separator: "\n")),
              "W22 the written .conf carries every key back through the parser, in a fixed order after Tunnel")
        check(wstunnel.clientCalls == [
            .remoteURL("wss://192.0.2.2:443"),
            .httpUpgradePathPrefix("phantom-test-secret"),
            .tunnelUDP(localHost: "127.0.0.1", localPort: 51999, remoteHost: "192.0.2.2", remotePort: 51820),
            .websocketMaskFrame(true),
            .websocketPingFrequency(15),
            .tlsSNIOverride("front.example.test"),
            .httpUpgradeCredentials("probe-user:probe-pass"),
            .httpHeader(name: "Host", value: "front.example.test"),
            .httpHeader(name: "X-Probe", value: "a: b"),
        ], "W23 every key adds its own call after the three, in a fixed order")

        let fixedKey = Data((0..<32).map { UInt8(truncatingIfNeeded: 10 + 7 * $0) }).base64EncodedString()
        guard let key = try? WireGuardKey(parsing: fixedKey) else {
            fail("W24 the fingerprint rows could not be arranged")
            return
        }
        let fingerprint = wstunnel.upgradeCredentialsFingerprint(keyedBy: key)
        check(fingerprint == "fb93 2be1 d9c0 f3fd" && plain.upgradeCredentialsFingerprint(keyedBy: key) == nil
                && bare.secretFingerprint(keyedBy: key) == nil,
              "W24 the credentials show as the HMAC-SHA256 fingerprint computed outside the app (\(fingerprint ?? "nil")), "
                + "and a missing value has none")
    }

    // MARK: - W25-W26

    private func editorSentencesPrintTheirNumbers() {
        let loc = LocalizationManager.shared
        let ceiling = Int(UInt32.max)
        let range = FieldValidationError.intOutOfRange(value: ceiling + 1, min: 0, max: ceiling).localizedMessage(loc)
        check(range.contains("4294967296") && range.contains("4294967295"),
              "W25 the out-of-range sentence prints a value and a bound past 32 bits whole (\(range))")
        let header = FieldValidationError.headerFormat(atIndex: 1).localizedMessage(loc)
        check(header == loc.t("field_err_list_entry", 2, loc.t("field_err_header_format")),
              "W26 the header sentence names the line by its place, counted from one (\(header))")
    }

    // MARK: - Payload Helpers

    private static func wstunnelPayload(_ data: Data) -> [String: Any]? {
        (try? JSONSerialization.jsonObject(with: data) as? [String: Any]).flatMap { $0["wstunnel"] as? [String: Any] }
    }

    private static func withoutNewKeys(_ data: Data) -> Data? {
        guard var root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              var wstunnel = root["wstunnel"] as? [String: Any] else { return nil }
        for key in ["websocket_mask_frame", "websocket_ping_frequency", "tls_sni_override",
                    "http_upgrade_credentials", "http_headers"] {
            wstunnel[key] = nil
        }
        root["wstunnel"] = wstunnel
        return try? JSONSerialization.data(withJSONObject: root)
    }
}
#endif
