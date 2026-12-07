## Phantom-WG Mac {{VERSION}}

---

### 🇺🇸

#### New in this version

- The `[Wstunnel]` section takes optional keys. They are for setups where the
  wstunnel server sits behind a reverse proxy. The proxy can expect masked
  frames, credentials, a particular header or another SNI name (#4).

  | Key                      | Value                              | When it is written                                        |
  |--------------------------|------------------------------------|-----------------------------------------------------------|
  | `Secret`                 | Text, optional from this version   | The path prefix becomes that value, without it `v1` stays |
  | `WebSocketMaskFrame`     | `true` or `false`                  | With `true`, frames are sent masked                       |
  | `WebSocketPingFrequency` | Seconds                            | Pings are sent at that interval, `0` turns them off       |
  | `TlsSniOverride`         | Text                               | That name is sent in the TLS handshake                    |
  | `HttpUpgradeCredentials` | `user:password`                    | The upgrade request carries `Authorization: Basic`        |
  | `HttpHeader`             | `Name: Value`, the line can repeat | Each line adds a header to the upgrade request            |

  A key that is not written keeps the behaviour of earlier versions. Existing
  configurations work as they are. The app reads the form of a value, does not
  check its content and passes it to wstunnel as written. A configuration that
  carries one of the new keys, or leaves `Secret` out, cannot be imported into
  2.2.1 or earlier.
- When the server refuses the tunnel, for example on a wrong `Secret`, the
  client waits before it tries again. The wait starts at 1 second, doubles after
  each refusal and stops at 30 seconds. Earlier versions tried again at once.
- A TLS handshake that fails is now written to the tunnel's logs.
- The wstunnel library is [`10.5.2+Phantom.Patch.2`](https://github.com/ARAS-Workspace/wstunnel/releases/tag/mac-v10.5.2%2BPhantom.Patch.2).

#### ⚠️ Upgrading from 2.1.2 or earlier

Since 2.1.3, builds are signed by **ARTEK İnovasyon Ar-Ge Sanayi ve Ticaret
Limited Şirketi** (Team ID `GZUHTM7439`). 2.1.2 and earlier were signed under
`9C5SL5H7CM`. The app and its bundle identifiers are unchanged, but macOS
scopes saved tunnels, the tunnel vault keys, the app group container and the
system extension approval to the signing team — none of them carry over.

> The uninstall dialog in 2.1.2 states that configurations and keys come back on
> reinstall. That holds within one signing identity, not across this change.

The Homebrew cask is retired. The last version it offered was 2.1.2, so a copy
installed with Homebrew takes these steps too.

1. Keep the `.conf` file of every tunnel you use, or export it again from your
   server. A key that exists only inside the app cannot be migrated.
2. Disconnect any active tunnel.
3. In 2.1.2 open **Settings → Uninstall System Extensions…**, confirm, then move
   the app to the Trash.
4. Install this version, approve the system extensions when macOS asks, and
   import your configurations again.

If you already moved the old app to the Trash, its extensions are still
registered. Remove them under System Settings → General → Login Items &
Extensions → Network Extensions before installing.

Your server is not affected — re-importing the same `.conf` restores the
connection.

#### Downloads

| Architecture | File |
|---|---|
| Apple Silicon (M1/M2/M3/M4) | `Phantom-WG-MacOS-{{VERSION}}-arm64.dmg` |
| Intel | `Phantom-WG-MacOS-{{VERSION}}-x86_64.dmg` |

#### Installation

1. Download the DMG for your architecture
2. Drag **Phantom-WG Mac** to the **Applications** folder
3. On first launch, approve the system extension:
   - System Settings → General → Login Items & Extensions → Network Extensions
4. Import your tunnel configuration (.conf) and connect

#### Requirements

- macOS 15.1 (Sequoia) or later

---

### 🇹🇷

#### Bu sürümdeki yenilikler

- `[Wstunnel]` bölümü isteğe bağlı anahtarlar alıyor. Bu anahtarlar, wstunnel
  sunucusunun önünde bir ters vekil (reverse proxy) duran kurulumlar içindir.
  Vekil maskeli çerçeve, kimlik bilgisi, belirli bir başlık ya da başka bir SNI
  adı bekleyebilir (#4).

  | Anahtar                  | Değer                                    | Yazılınca                                                       |
  |--------------------------|------------------------------------------|-----------------------------------------------------------------|
  | `Secret`                 | Metin, bu sürümden itibaren isteğe bağlı | Yol öneki (path prefix) o değer olur, yazılmazsa `v1` kalır     |
  | `WebSocketMaskFrame`     | `true` ya da `false`                     | `true` ise çerçeveler maskeli gider                             |
  | `WebSocketPingFrequency` | Saniye                                   | Ping o aralıkla gider, `0` ping'i kapatır                       |
  | `TlsSniOverride`         | Metin                                    | TLS el sıkışmasında o ad gider                                  |
  | `HttpUpgradeCredentials` | `kullanıcı:parola`                       | Yükseltme isteği (upgrade request) `Authorization: Basic` taşır |
  | `HttpHeader`             | `Ad: Değer`, satır tekrarlanabilir       | Her satır yükseltme isteğine bir başlık ekler                   |

  Yazılmayan anahtar önceki sürümlerin davranışını korur. Var olan
  yapılandırmalar olduğu gibi çalışır. Uygulama değerin biçimine bakar,
  içeriğini denetlemez ve wstunnel'e olduğu gibi verir. Yeni anahtarlardan
  birini taşıyan ya da `Secret` yazılmamış bir yapılandırma 2.2.1 ve önceki
  sürümlerde içe aktarılamaz.
- Sunucu tüneli reddettiğinde, örneğin `Secret` yanlışsa, istemci yeniden
  denemeden önce bekler. Bekleme 1 saniyeyle başlar, her retten sonra ikiye
  katlanır ve 30 saniyede durur. Önceki sürümler beklemeden yeniden deniyordu.
- Başarısız olan TLS el sıkışması artık tünelin günlüklerine yazılıyor.
- wstunnel kütüphanesi [`10.5.2+Phantom.Patch.2`](https://github.com/ARAS-Workspace/wstunnel/releases/tag/mac-v10.5.2%2BPhantom.Patch.2).

#### ⚠️ 2.1.2 ve öncesinden yükseltme

2.1.3'ten bu yana sürümler **ARTEK İnovasyon Ar-Ge Sanayi ve Ticaret Limited
Şirketi** adına imzalanıyor (Team ID `GZUHTM7439`). 2.1.2 ve önceki sürümler
`9C5SL5H7CM` ile imzalanmıştı. Uygulama ve paket tanımlayıcıları değişmedi,
ancak macOS kayıtlı tünelleri, tunnel vault anahtarlarını, app group
kapsayıcısını ve sistem uzantısı onayını imzalayan takıma bağlı tutuyor —
hiçbiri taşınmaz.

> 2.1.2'deki kaldırma diyaloğu yapılandırmaların ve anahtarların yeniden
> kurulumda geri geleceğini söyler. Bu, aynı imza kimliği içinde geçerlidir; bu
> değişiklikte geçerli değildir.

Homebrew cask'ı kaldırıldı. Sunduğu son sürüm 2.1.2 olduğu için Homebrew ile
kurulmuş bir kopya da bu adımları izler.

1. Kullandığınız her tünelin `.conf` dosyasını saklayın ya da sunucunuzdan
   yeniden dışa aktarın. Yalnızca uygulamanın içinde duran bir anahtar taşınamaz.
2. Bağlı tünel varsa bağlantıyı kesin.
3. 2.1.2'de **Ayarlar → Sistem Uzantılarını Kaldır…** adımını açıp onaylayın,
   ardından uygulamayı Çöp Kutusu'na taşıyın.
4. Bu sürümü kurun, macOS sorduğunda sistem uzantılarını onaylayın ve
   yapılandırmalarınızı yeniden içe aktarın.

Eski uygulamayı zaten Çöp Kutusu'na taşıdıysanız uzantıları hâlâ kayıtlıdır.
Kurulumdan önce Sistem Ayarları → Genel → Oturum Açma Öğeleri ve Uzantılar →
Ağ Uzantıları altından kaldırın.

Sunucu tarafı etkilenmiyor — aynı `.conf` dosyasını yeniden içe aktarmak
bağlantıyı geri getirir.

#### İndirmeler

| Mimari | Dosya |
|---|---|
| Apple Silicon (M1/M2/M3/M4) | `Phantom-WG-MacOS-{{VERSION}}-arm64.dmg` |
| Intel | `Phantom-WG-MacOS-{{VERSION}}-x86_64.dmg` |

#### Kurulum

1. Mimarinize uygun DMG dosyasını indirin
2. **Phantom-WG Mac** uygulamasını **Applications** klasörüne sürükleyin
3. İlk çalıştırmada sistem uzantısını onaylayın:
   - Sistem Ayarları → Genel → Oturum Açma Öğeleri ve Uzantılar → Ağ Uzantıları
4. Tünel yapılandırmanızı (.conf) içe aktarın ve bağlanın

#### Gereksinimler

- macOS 15.1 (Sequoia) veya üzeri
