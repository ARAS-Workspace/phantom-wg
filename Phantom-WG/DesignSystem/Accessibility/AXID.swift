import Foundation

// swiftlint:disable nesting

/// Canonical accessibility identifiers attached to interactive UI
/// elements via `.accessibilityIdentifier(...)`. They give every
/// control a stable, human-independent address for automation and
/// accessibility tooling — think of them as Playwright's
/// `data-testid`. Treat the strings as a public contract: renaming
/// one breaks anything that queries by identifier.
///
/// Convention: `<feature>.<sub-feature>.<element>[.<variant>]`
/// Style:      dot-separated, lower-kebab segments
/// Dynamic:    row-level identifiers take the user-visible tunnel name
enum AXID {

    // MARK: Tunnel List

    enum TunnelSearch {
        static let field = "tunnel-search.field"
        static let clear = "tunnel-search.clear"
        static let close = "tunnel-search.close"
    }

    enum TunnelList {
        static let addButton         = "tunnel-list.add-button"
        static let searchButton      = "tunnel-list.search-button"
        static let transferMenu      = "tunnel-list.transfer-menu"
        static let importFilesButton = "tunnel-list.import-files"
        static let exportAllButton   = "tunnel-list.export-all"
        static let transferNoticeOK  = "tunnel-list.transfer-notice.ok"
        static let emptyImportButton = "tunnel-list.empty.import-button"
        static let languageToggle    = "tunnel-list.language-toggle"

        static let activeToggle = "tunnel-list.active.toggle"
        static let activeLink   = "tunnel-list.active.link"
        static let activeError  = "tunnel-list.active.activation-error"
        static let activeNone   = "tunnel-list.active.none"
        static let listCount    = "tunnel-list.count"
        static let searchNoMatch = "tunnel-list.search.no-match"

        static func row(_ name: String) -> String { "tunnel-row.\(name)" }
        static func rowToggle(_ name: String) -> String { "tunnel-row.\(name).toggle" }
        static func rowDelete(_ name: String) -> String { "tunnel-row.\(name).delete" }
        static let rowDeleteConfirm = "tunnel-row.delete-confirm"
        static let deleteButton        = "tunnel-list.delete"
        static let deleteMarked        = "tunnel-list.delete.marked"
        static let deleteCancel        = "tunnel-list.delete.cancel"
        static let deleteSelectAll     = "tunnel-list.delete.select-all"
        static let deleteProgress      = "tunnel-list.delete.progress"
        static let deleteConfirm       = "tunnel-list.delete-confirm.confirm"
        static let deleteConfirmCancel = "tunnel-list.delete-confirm.cancel"
        static func deleteRow(_ name: String) -> String { "tunnel-list.delete.row.\(name)" }
    }

    // MARK: Tunnel Import

    enum TunnelImport {
        static let nameField    = "tunnel-import.name-field"
        static let confEditor   = "tunnel-import.conf-editor"
        static let pasteButton  = "tunnel-import.paste-button"
        static let qrScanButton = "tunnel-import.qr-scan-button"
        static let submitButton = "tunnel-import.submit-button"
        static let errorBanner  = "tunnel-import.error-banner"

        static let vpnPermissionNote = "tunnel-import.vpn-permission-note"
        static let vpnSettingsButton = "tunnel-import.vpn-settings-button"
    }

    // MARK: QR Scanner

    enum QRScanner {
        static let cancelButton   = "qr-scanner.cancel-button"
        static let message        = "qr-scanner.message"
        static let settingsButton = "qr-scanner.settings-button"
    }

    // MARK: - Tunnel Detail

    enum TunnelDetail {
        static let statusToggle      = "tunnel-detail.status-toggle"
        static let logsLink          = "tunnel-detail.logs-link"
        static let errorAlertOK      = "tunnel-detail.error-alert.ok"
        static let activationError   = "tunnel-detail.status.activation-error"
        static let modeBadge         = "tunnel-detail.status.mode-badge"
        static let configUnavailable = "tunnel-detail.config-unavailable"

        enum Stats {
            static let handshake = "tunnel-detail.stats.handshake"
            static let rxBytes   = "tunnel-detail.stats.rx-bytes"
            static let txBytes   = "tunnel-detail.stats.tx-bytes"
        }

        enum Name {
            static let field = "tunnel-detail.name.field"
        }

        enum Wstunnel {
            static let url        = "tunnel-detail.wstunnel.url"
            static let secretFingerprint = "tunnel-detail.wstunnel.secret-fingerprint"
            static let localHost  = "tunnel-detail.wstunnel.local-host"
            static let localPort  = "tunnel-detail.wstunnel.local-port"
            static let remoteHost = "tunnel-detail.wstunnel.remote-host"
            static let remotePort = "tunnel-detail.wstunnel.remote-port"
            static let maskFrame  = "tunnel-detail.wstunnel.mask-frame"
            static let pingInterval = "tunnel-detail.wstunnel.ping-interval"
            static let sniName    = "tunnel-detail.wstunnel.sni-name"
            static let credentialsFingerprint = "tunnel-detail.wstunnel.credentials-fingerprint"
            static let httpHeaders = "tunnel-detail.wstunnel.http-headers"
        }

        enum Interface {
            static let publicKey  = "tunnel-detail.interface.public-key"
            static let addresses  = "tunnel-detail.interface.addresses"
            static let dnsServers = "tunnel-detail.interface.dns-servers"
            static let dnsSearch  = "tunnel-detail.interface.dns-search"
            static let mtu        = "tunnel-detail.interface.mtu"
            static let listenPort = "tunnel-detail.interface.listen-port"
        }

        enum Peer {
            static let publicKey    = "tunnel-detail.peer.public-key"
            static let presharedKey = "tunnel-detail.peer.preshared-key"
            static let allowedIPs   = "tunnel-detail.peer.allowed-ips"
            static let endpoint     = "tunnel-detail.peer.endpoint"
            static let keepalive    = "tunnel-detail.peer.keepalive"
        }

        enum Actions {
            static let copyButton    = "tunnel-detail.actions.copy"
            static let exportButton  = "tunnel-detail.actions.export"
            static let editButton    = "tunnel-detail.actions.edit"
            static let resetButton   = "tunnel-detail.actions.reset"
            static let deleteButton  = "tunnel-detail.actions.delete"
            static let deleteConfirm = "tunnel-detail.delete-confirm.confirm"
            static let deleteCancel  = "tunnel-detail.delete-confirm.cancel"
        }
    }

    // MARK: Tunnel Edit

    enum TunnelEdit {
        static let nameField   = "tunnel-edit.name-field"
        static let confEditor  = "tunnel-edit.conf-editor"
        static let saveButton  = "tunnel-edit.save-button"
        static let errorBanner = "tunnel-edit.error-banner"
    }

    // MARK: Log View

    enum LogView {
        static let emptyState  = "log-view.empty-state"
        static let list        = "log-view.list"
        static let copyButton  = "log-view.copy-button"
        static let clearButton = "log-view.clear-button"
    }
}

// swiftlint:enable nesting
