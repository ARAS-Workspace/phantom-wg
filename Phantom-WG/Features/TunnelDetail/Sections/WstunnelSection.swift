import SwiftUI

/// Ghost-mode section, read-only — only present when
/// `TunnelConfig.wstunnel` is non-nil. Shows the wstunnel bridge
/// fields, the secret and the upgrade credentials as fingerprints keyed
/// by the tunnel's private key (`fingerprintKey`), and an optional key
/// only when the configuration carries it; adding, changing, or
/// removing the bridge happens in `TunnelEditView`'s raw-text editor.
struct WstunnelSection: View {
    let config: WstunnelConfig
    let fingerprintKey: WireGuardKey
    @Environment(LocalizationManager.self) private var loc

    var body: some View {
        Section {
            PhantomStaticField(
                label: loc.t("detail_server_url"),
                value: config.url.textual,
                axIdentifier: AXID.TunnelDetail.Wstunnel.url
            )
            if config.secret != nil {
                PhantomStaticField(
                    label: loc.t("detail_secret_fingerprint"),
                    value: config.secretFingerprint(keyedBy: fingerprintKey) ?? "—",
                    axIdentifier: AXID.TunnelDetail.Wstunnel.secretFingerprint
                )
            }
            PhantomStaticField(
                label: loc.t("detail_local_host"),
                value: config.localHost,
                axIdentifier: AXID.TunnelDetail.Wstunnel.localHost
            )
            PhantomStaticField(
                label: loc.t("detail_local_port"),
                value: String(config.localPort),
                axIdentifier: AXID.TunnelDetail.Wstunnel.localPort
            )
            PhantomStaticField(
                label: loc.t("detail_remote_host"),
                value: config.remoteHost,
                axIdentifier: AXID.TunnelDetail.Wstunnel.remoteHost
            )
            PhantomStaticField(
                label: loc.t("detail_remote_port"),
                value: String(config.remotePort),
                axIdentifier: AXID.TunnelDetail.Wstunnel.remotePort
            )
            optionalFields
        } header: {
            Label(loc.t("detail_wstunnel"), systemImage: "network.badge.shield.half.filled")
        }
    }

    @ViewBuilder
    private var optionalFields: some View {
        if config.maskFrame {
            PhantomStaticField(
                label: loc.t("detail_mask_frame"),
                value: loc.t("detail_mask_frame_on"),
                axIdentifier: AXID.TunnelDetail.Wstunnel.maskFrame
            )
        }
        if let pingFrequency = config.pingFrequency {
            PhantomStaticField(
                label: loc.t("detail_ping_interval"),
                value: loc.t("detail_ping_interval_seconds", Int(pingFrequency)),
                axIdentifier: AXID.TunnelDetail.Wstunnel.pingInterval
            )
        }
        if let sniOverride = config.sniOverride {
            PhantomStaticField(
                label: loc.t("detail_sni_name"),
                value: sniOverride,
                axIdentifier: AXID.TunnelDetail.Wstunnel.sniName
            )
        }
        if config.upgradeCredentials != nil {
            PhantomStaticField(
                label: loc.t("detail_credentials_fingerprint"),
                value: config.upgradeCredentialsFingerprint(keyedBy: fingerprintKey) ?? "—",
                axIdentifier: AXID.TunnelDetail.Wstunnel.credentialsFingerprint
            )
        }
        if !config.httpHeaders.isEmpty {
            PhantomStaticField(
                label: loc.t("detail_http_headers"),
                value: config.httpHeaders.map(\.name).joined(separator: ", "),
                axIdentifier: AXID.TunnelDetail.Wstunnel.httpHeaders
            )
        }
    }
}

// MARK: - Previews

#Preview("Light") {
    Form {
        WstunnelSection(
            config: PreviewFixtures.ghostConfig().wstunnel!,
            fingerprintKey: PreviewFixtures.ghostConfig().wireguard.interface.privateKey
        )
    }
    .formStyle(.grouped)
    .previewEnvironment(scheme: .light)
}

#Preview("Dark") {
    Form {
        WstunnelSection(
            config: PreviewFixtures.ghostConfig().wstunnel!,
            fingerprintKey: PreviewFixtures.ghostConfig().wireguard.interface.privateKey
        )
    }
    .formStyle(.grouped)
    .previewEnvironment(scheme: .dark)
}
