import Foundation

// swiftlint:disable nesting

enum AXID {

    // MARK: Extension Gate

    enum ExtensionGate {
        static let checkAgain      = "extension-gate.check-again"
        static let tunnelLoadError = "extension-gate.tunnel-load.error"

        static func rowActivate(_ bundleID: String) -> String {
            "extension-gate.row.\(bundleID).activate"
        }
        static func rowOpenSettings(_ bundleID: String) -> String {
            "extension-gate.row.\(bundleID).open-settings"
        }
        static func rowRetry(_ bundleID: String) -> String {
            "extension-gate.row.\(bundleID).retry"
        }
    }

    // MARK: Connection Gate

    enum ConnectionGate {
        static let checking     = "connection-gate.checking"
        static let heldMessage  = "connection-gate.held-message"
        static let openSettings = "connection-gate.open-settings"
        static let checkAgain   = "connection-gate.check-again"
    }

    // MARK: Vault Gate

    enum VaultGate {
        static let connecting  = "vault-gate.connecting"
        static let silentError = "vault-gate.silent-error"
        static let doorError   = "vault-gate.door-error"
        static let checkAgain  = "vault-gate.check-again"
    }

    // MARK: Tunnel List

    enum TunnelList {
        static let addButton            = "tunnel-list.add-button"
        static let emptyImportButton    = "tunnel-list.empty.import-button"
        static let settingsMenu         = "tunnel-list.settings.menu"
        static let settingsLanguage     = "tunnel-list.settings.language"
        static let settingsLangEN       = "tunnel-list.settings.language.en"
        static let settingsLangTR       = "tunnel-list.settings.language.tr"
        static let settingsSplitTunnel  = "tunnel-list.settings.split-tunneling"
        static let settingsUninstall    = "tunnel-list.settings.uninstall"
        static let settingsImport       = "tunnel-list.settings.import"
        static let settingsExport       = "tunnel-list.settings.export"
        static let importReportOK       = "tunnel-list.import-report.ok"
        static let uninstallConfirm     = "tunnel-list.uninstall-confirm.confirm"
        static let uninstallCancel      = "tunnel-list.uninstall-confirm.cancel"
        static let errorAlertOK         = "tunnel-list.error-alert.ok"

        static let listCount    = "tunnel-list.count"
        static let activeSection = "tunnel-list.active"
        static let activeEmpty   = "tunnel-list.active.empty"
        static let pagePrevious  = "tunnel-list.page.previous"
        static let pageNext      = "tunnel-list.page.next"
        static let pageIndicator = "tunnel-list.page.indicator"
        static let search        = "tunnel-list.search"
        static let searchNoMatch = "tunnel-list.search.no-match"
        static let reorderButton = "tunnel-list.reorder"
        static let reorderDone   = "tunnel-list.reorder.done"
        static let reorderCancel = "tunnel-list.reorder.cancel"
        static let deleteButton  = "tunnel-list.delete"
        static let deleteMarked  = "tunnel-list.delete.marked"
        static let deleteCancel  = "tunnel-list.delete.cancel"
        static let deleteSelectAll     = "tunnel-list.delete.select-all"
        static let deleteProgress      = "tunnel-list.delete.progress"
        static let deleteConfirm       = "tunnel-list.delete-confirm.confirm"
        static let deleteConfirmCancel = "tunnel-list.delete-confirm.cancel"

        static func row(_ name: String) -> String { "tunnel-row.\(name)" }
        static func rowToggle(_ name: String) -> String { "tunnel-row.\(name).toggle" }
        static func reorderRow(_ name: String) -> String { "tunnel-list.reorder.row.\(name)" }
        static func deleteRow(_ name: String) -> String { "tunnel-list.delete.row.\(name)" }
    }

    // MARK: Split Tunneling

    enum SplitTunneling {
        static let sheet             = "split-tunneling.sheet"
        static let closeButton       = "split-tunneling.close-button"
        static let enableToggle      = "split-tunneling.enable-toggle"
        static let interfacePicker   = "split-tunneling.interface.picker"
        static let interfaceAuto     = "split-tunneling.interface.auto"
        static let addAppButton      = "split-tunneling.add-app-button"
        static let emptyState        = "split-tunneling.empty-state"
        static let resetButton       = "split-tunneling.reset-button"
        static let pushFailedNotice  = "split-tunneling.push-failed-notice"
        static let stopResidueNotice = "split-tunneling.stop-residue-notice"
        static let resetConfirm      = "split-tunneling.reset-confirm.confirm"
        static let resetCancel       = "split-tunneling.reset-confirm.cancel"
        static let errorAlertOK      = "split-tunneling.error-alert.ok"

        static let logsCount         = "split-tunneling.logs-count"
        static let logsSave          = "split-tunneling.logs-save"
        static let logsClear         = "split-tunneling.logs-clear"
        static let logsTab           = "split-tunneling.logs.tab"
        static let logsTabSplit      = "split-tunneling.logs.tab.split"
        static let logsTabDns        = "split-tunneling.logs.tab.dns"
        static let mdnsToggle        = "split-tunneling.mdns-toggle"
        static let interfaceUnavailableBanner = "split-tunneling.interface-unavailable-banner"

        static func appRow(_ bundleID: String) -> String { "split-tunneling.app-row.\(bundleID)" }
        static func appRemove(_ bundleID: String) -> String { "split-tunneling.app-remove.\(bundleID)" }
    }

    // MARK: Tunnel Import

    enum TunnelImport {
        static let nameField    = "tunnel-import.name-field"
        static let confEditor   = "tunnel-import.conf-editor"
        static let pasteButton  = "tunnel-import.paste-button"
        static let submitButton = "tunnel-import.submit-button"
        static let errorBanner  = "tunnel-import.error-banner"
    }

    // MARK: Tunnel Detail

    enum TunnelDetail {
        static let statusToggle    = "tunnel-detail.status-toggle"
        static let settingsToggleNote = "tunnelDetail.settingsToggleNote"
        static let stoppingDisarm  = "tunnelDetail.stoppingDisarm"
        static let logsLink        = "tunnel-detail.logs-link"
        static let errorAlertOK    = "tunnel-detail.error-alert.ok"
        static let activationError = "tunnel-detail.status.activation-error"
        static let modeBadge       = "tunnel-detail.status.mode-badge"
        static let configUnavailable = "tunnel-detail.config-unavailable"
        static let configUnreachable = "tunnel-detail.config-unreachable"
        static let configRetry       = "tunnel-detail.config-retry"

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
        static let saveButton  = "log-view.save-button"
        static let clearButton = "log-view.clear-button"
        static let emptyState  = "log-view.empty-state"
        static let list        = "log-view.list"
        static let saveErrorOK = "log-view.save-error.ok"
    }

}

// swiftlint:enable nesting
