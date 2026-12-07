# ADR-0012 — The `[Wstunnel]` Section Takes Optional Keys, The App Does Not Validate The Values

## Status

Proposed — 2026-12-07

This record captures a new decision. It does not narrow an accepted record.

- Feature: optional [Wstunnel] keys reach the wstunnel client ([69e694c](https://github.com/ARAS-Workspace/phantom-wg/commit/69e694cdfee289b5dbc92e36001abaa14dd52047))

## Context

**Source:** `Phantom-WG-MacOS/Domain/Parsing/ConfParser.swift`, `Phantom-WG-MacOS/Models/Drafts/TunnelDrafts.swift`, `Phantom-WG-MacOS/Domain/Configuration/TunnelConfig.swift`, `Phantom-WG-MacOS/Shared/WstunnelBridge.swift`, `PhantomTunnel/Features/WstunnelTunnel/WstunnelLifecycle.swift`. Commit [`69e694c`](https://github.com/ARAS-Workspace/phantom-wg/commit/69e694cdfee289b5dbc92e36001abaa14dd52047).

In Ghost mode wstunnel carries the WireGuard connection. The app read three keys from the `[Wstunnel]` section: `Url`, `Secret` and `Tunnel`. The tunnel extension made three calls to the wstunnel client: the server address, the path prefix and the UDP tunnel. The client's other settings stayed at the library's defaults.

These three keys are enough for Phantom-WG's own setup. They are not enough for a user who sets up the wstunnel server themselves and puts a reverse proxy in front of it. [Issue 4](https://github.com/ARAS-Workspace/phantom-wg/issues/4) came from such a setup. According to the report the tunnel opened, data went out and no reply came back. Another client could connect to the same server only with frame masking on. The proxy's source code shows that it reads and rewrites WebSocket frames and refuses an unmasked client frame.

The request was for a single key. The decision was not limited to one key, because other setups of the same kind lose the connection at the same place. A proxy can ask for credentials or for a particular header in the upgrade request. A front end can expect another SNI name in the TLS handshake. A network can drop an idle connection in less than 30 seconds. The wstunnel library carries all of these settings. The app did not call them.

There were two ways to treat the values. The first was to validate them in the app: to check the header name, the form of the credentials and the SNI name. The second was to keep the app as a carrier only and to pass the value to wstunnel as it is. The first way turns the app into a client specific to wstunnel and produces a second copy of the library's rules. The second way was chosen.

### Keys

| Key                      | Value                              | Without the key                                                    | When written                                       |
|--------------------------|------------------------------------|--------------------------------------------------------------------|----------------------------------------------------|
| `Url`                    | Required                           |                                                                    |                                                    |
| `Tunnel`                 | Required                           |                                                                    |                                                    |
| `Secret`                 | Optional                           | The path prefix call is not made, the library's default `v1` stays | The path prefix becomes that value                 |
| `WebSocketMaskFrame`     | `true` or `false`                  | Frames are sent unmasked                                           | With `true`, frames are sent masked                |
| `WebSocketPingFrequency` | Seconds, an integer                | Pings are sent at the library's 30 seconds                         | Pings are sent at that interval                    |
| `TlsSniOverride`         | Text                               | The SNI is the name in the `Url` value                             | That name is sent in the TLS handshake             |
| `HttpUpgradeCredentials` | Text, `user:password`              | No credentials are sent                                            | The upgrade request carries `Authorization: Basic` |
| `HttpHeader`             | `Name: Value`, the line can repeat | No extra header is sent                                            | Each line adds a header to the request             |

### Measurements

- **Harness, ConfigContract (2026-12-07):** a `[Wstunnel]` section that carries no new key writes the same `.conf` text that was written before the keys existed, and gives wstunnel the same three calls in the same order. The keys survive `validate()`, the encoding and decoding of the vault payload, and the written `.conf` text. A payload written before the keys existed decodes without any of them. All 203 steps in the catalogue passed.
- **Real extension (2026-12-07):** the data frames of a Ghost tunnel that carries `WebSocketMaskFrame = true` arrived masked at a listener that refuses an unmasked frame. The harness's Ghost tunnel completed its handshake with its own server through the new extension.
- **On the wire, outside the extension (2026-12-07):** the app's bridge code and the call list were linked to the library and run against a local listener. The credentials arrived as `Authorization: Basic`, the two headers as written, the SNI name in the TLS handshake, and the pings at the written interval. Without `Secret` the request path was `/v1/events`.
- **Reading by the earlier version (2026-12-07):** the payload model of 2.2.1 decoded a payload that carries the new keys and ignored those keys. It could not decode a payload that carries no `secret` key.

## Decision

The `[Wstunnel]` section takes the settings of wstunnel's carrier connection as optional keys. The app reads these values only structurally and passes them to wstunnel as they are. Concretely:

1. **The app is not a client specific to wstunnel.** wstunnel is the front carrier of the WireGuard connection. Only the settings of the carrier connection enter the section. TCP and SOCKS5 tunnels, the connection pool and the HTTP proxy are outside this scope.

2. **A key that is not written keeps today's behaviour.** Without the key the matching call is not made at all and the library's default stays in force. In a configuration that carries no new key, the calls that go to wstunnel and the written `.conf` text do not change. An empty value reads as if the key were absent.

3. **`Secret` is optional.** A configuration that connects to a server with no path restriction does not have to carry `Secret`. Configurations that carry `Secret` are read as before.

4. **The app does not validate values.** The reading is structural. `WebSocketMaskFrame` reads only as `true` or `false`. `WebSocketPingFrequency` is an integer between 0 and 4294967295. `HttpHeader` is split into a name and a value at the first colon. Beyond these the content of a value is not examined. An invalid header name or SNI name meets the result wstunnel gives it. The user is responsible for the configuration.

5. **`HttpHeader` lines are kept separate.** Repeated `HttpHeader` lines are stored one by one in their order in the file and are not joined with commas. The other new keys are singular, and repeating one is an error. The new keys are recognised only under `[Wstunnel]`.

6. **The call list is produced in one place.** The configuration gives the calls to be made to the wstunnel client as an ordered list (`WstunnelConfig.clientCalls`). The extension applies this list as it is. The list is compiled into the app target too, so its order and content are checked in the harness.

7. **Values that carry secrets do not show on the detail screen.** The `HttpUpgradeCredentials` value is shown as a fingerprint, like `Secret`. Only the names of the headers are shown. These values are not written to the app's own log lines. The copied and exported `.conf` text carries them in the clear. The detail screen shows an optional row only when it has a value.

8. **The vault payload carries the new keys.** The `wstunnel` part of the payload gains the `websocket_mask_frame`, `websocket_ping_frequency`, `tls_sni_override`, `http_upgrade_credentials` and `http_headers` keys. The `secret` key becomes optional. A payload written without these keys decodes without an error.

## Consequences

- A wstunnel server behind a reverse proxy can be reached by writing the masking, credentials, header or SNI name the proxy asks for into the configuration.
- Existing configurations work unchanged. Their copied and exported text does not change either.
- The app does not repeat wstunnel's rules. The outcome of a mistyped value is wstunnel's behaviour, and the app does not correct it.
- An inline `#` comment is not dropped in the `[Wstunnel]` section ([ADR-0011](0011-config-reading-follows-wireguardkit.md)), so the line `WebSocketMaskFrame = true # note` is refused.
- The vault payload gained two fields that carry secrets: the upgrade credentials and the header values. Both sit in the same payload as the other secrets.
- Installed extensions of 2.2.1 and earlier do not pass the new keys to wstunnel. The keys take effect once the new version's extension is installed.
- A tunnel saved without `Secret` cannot be read after going back to 2.2.1.

## Related Records

- [ADR-0011](0011-config-reading-follows-wireguardkit.md): the configuration reading rules. An unknown key and a repeated singular key remain errors. `HttpHeader` joins the three merged keys as a repeatable key that is kept separate. The record's decision did not change.
- [ADR-0005](0005-system-keychain-tunnel-vault.md): the model of the vault payload. The model gained five keys, and `secret` became optional. The record's decision did not change.
- [ADR-0001](0001-architectural-decision-records.md) item 6: the scope of this record. The record holds only the decision on the keys of the `[Wstunnel]` section. It does not describe the whole structure of the parser and the bridge.
