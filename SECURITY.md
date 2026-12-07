<!--
Phantom-WG
Copyright (C) 2025 Rıza Emre ARAS <r.emrearas@proton.me>
SPDX-License-Identifier: AGPL-3.0-or-later
-->

# Security Policy / Güvenlik Politikası

---

## 🇺🇸

### Reporting a Vulnerability

If you discover a security vulnerability in Phantom-WG, please report it through the channels below. You can use the messaging key at the end of this document for encrypted communication.

### Contact

| Method       | Address                                |
|--------------|----------------------------------------|
| Email        | issue@phantom.tc, r.emrearas@proton.me |
| GitHub Issue | For non-sensitive issues only          |

### Supported Components

Each component lives on its own branch. Reports are accepted for every component
marked **Supported**, on either its release branch or its development branch.

| Component            | Branch                     | Scope                                       |
|----------------------|----------------------------|---------------------------------------------|
| Phantom-WG Modern    | `main`                     | Supported — released server product         |
| daemon + panel       | `dev/daemon`               | Supported — development branch of Modern    |
| auth-service         | `dev/auth-service`         | Supported — ships inside Modern             |
| firewall-bridge      | `dev/firewall-bridge`      | Supported — ships inside Modern             |
| wireguard-go-bridge  | `dev/wireguard-go-bridge`  | Supported — ships inside Modern             |
| Phantom-Frontmatter  | `frontmatter`              | Supported — WSS/TLS transport layer         |
| Phantom-WG Mac       | `app/mac`                  | Supported — macOS client                    |
| Phantom-WG iOS       | `app/ios`                  | Supported — iOS client                      |
| Documentation & site | `press-kit`                | Supported — www.phantom.tc and the docs     |
| compose-bridge       | `dev/tests/compose-bridge` | Out of scope — test dependency, not shipped |

---

## 🇹🇷

### Güvenlik Açığı Bildirimi

Phantom-WG'de bir güvenlik açığı keşfettiyseniz, aşağıdaki kanallar üzerinden bildirebilirsiniz. Şifreli iletişim için bu dökümanın sonundaki mesajlaşma anahtarını kullanabilirsiniz.

### İletişim

| Yöntem       | Adres                                  |
|--------------|----------------------------------------|
| E-posta      | issue@phantom.tc, r.emrearas@proton.me |
| GitHub Issue | Yalnızca hassas olmayan konular için   |

### Desteklenen Bileşenler

Her bileşen kendi dalında yaşar. **Destekleniyor** işaretli her bileşen için,
yayın dalı ya da geliştirme dalı üzerinden bildirim kabul edilir.

| Bileşen              | Dal                        | Kapsam                                        |
|----------------------|----------------------------|-----------------------------------------------|
| Phantom-WG Modern    | `main`                     | Destekleniyor — yayındaki sunucu ürünü        |
| daemon + panel       | `dev/daemon`               | Destekleniyor — Modern'in geliştirme dalı     |
| auth-service         | `dev/auth-service`         | Destekleniyor — Modern içinde dağıtılır       |
| firewall-bridge      | `dev/firewall-bridge`      | Destekleniyor — Modern içinde dağıtılır       |
| wireguard-go-bridge  | `dev/wireguard-go-bridge`  | Destekleniyor — Modern içinde dağıtılır       |
| Phantom-Frontmatter  | `frontmatter`              | Destekleniyor — WSS/TLS taşıma katmanı        |
| Phantom-WG Mac       | `app/mac`                  | Destekleniyor — macOS istemcisi               |
| Phantom-WG iOS       | `app/ios`                  | Destekleniyor — iOS istemcisi                 |
| Döküman ve site      | `press-kit`                | Destekleniyor — www.phantom.tc ve dökümanlar  |
| compose-bridge       | `dev/tests/compose-bridge` | Kapsam dışı — test bağımlılığı, dağıtılmaz    |

---

## PGP Keys / PGP Anahtarları

🇺🇸 There are two separate keys. The messaging key is for encrypted reports. The signing key only signs commits.  
🇹🇷 İki ayrı anahtar var. Mesajlaşma anahtarı şifreli bildirimler içindir. İmza anahtarı yalnız commit'leri imzalar.

### Messaging Key / Mesajlaşma Anahtarı

**Fingerprint:** `4BB951076997AC9B440F09BD00181C343E26EA294CFC84997F89C945D7CFE14A`

```
-----BEGIN PGP PUBLIC KEY BLOCK-----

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
PG1/60SGsLAaEwA=
=M7P2
-----END PGP PUBLIC KEY BLOCK-----
```

### Signing Key / İmza Anahtarı

**Fingerprint:** `9F27 149D 11B3 651F E276  668E 92C7 9989 BA17 D56B`

🇺🇸 This key signs every commit in this repository — verify authenticity with `git log --show-signature`.  
🇹🇷 Bu anahtar bu depodaki her commit'i imzalar — özgünlüğü `git log --show-signature` ile doğrulayabilirsiniz.

```
-----BEGIN PGP PUBLIC KEY BLOCK-----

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
S98vFLEMVlrYF0QaZME=
=q4Gv
-----END PGP PUBLIC KEY BLOCK-----
```