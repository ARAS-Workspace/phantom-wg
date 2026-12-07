# ADR-0012 — `[Wstunnel]` Bölümü İsteğe Bağlı Anahtarlar Alır, Değerleri Uygulama Doğrulamaz

## Durum

Kabul Edildi — 2026-12-07

Bu kayıt yeni bir karar kaydeder. Kabul edilmiş bir kaydı daraltmaz.

- Feature: optional [Wstunnel] keys reach the wstunnel client ([69e694c](https://github.com/ARAS-Workspace/phantom-wg/commit/69e694cdfee289b5dbc92e36001abaa14dd52047))

## Bağlam

**Kaynak:** `Phantom-WG-MacOS/Domain/Parsing/ConfParser.swift`, `Phantom-WG-MacOS/Models/Drafts/TunnelDrafts.swift`, `Phantom-WG-MacOS/Domain/Configuration/TunnelConfig.swift`, `Phantom-WG-MacOS/Shared/WstunnelBridge.swift`, `PhantomTunnel/Features/WstunnelTunnel/WstunnelLifecycle.swift`. Commit [`69e694c`](https://github.com/ARAS-Workspace/phantom-wg/commit/69e694cdfee289b5dbc92e36001abaa14dd52047).

Ghost modda WireGuard bağlantısını wstunnel taşır. Uygulama `[Wstunnel]` bölümünden üç anahtar okuyordu: `Url`, `Secret` ve `Tunnel`. Tünel uzantısı wstunnel istemcisine üç çağrı yapıyordu: sunucu adresi, yol öneki (path prefix) ve UDP tüneli. İstemcinin öteki ayarları kütüphanenin varsayılanlarında kalıyordu.

Bu üç anahtar Phantom-WG'nin kendi kurulumuna yetiyor. wstunnel sunucusunu kendisi kuran ve önüne bir ters vekil (reverse proxy) koyan kullanıcıya yetmiyor. [Issue 4](https://github.com/ARAS-Workspace/phantom-wg/issues/4) böyle bir kurulumdan geldi. Bildirime göre tünel açılıyor, veri gidiyor, yanıt gelmiyordu. Aynı sunucuya başka bir istemci yalnız çerçeve maskesi (frame masking) açıkken bağlanabiliyordu. Vekilin kaynak kodu, WebSocket çerçevelerini okuyup yeniden yazdığını ve maskesiz istemci çerçevesini reddettiğini gösteriyor.

İstenen tek bir anahtardı. Karar tek anahtarla sınırlı tutulmadı, çünkü aynı sınıftan başka kurulumlar da bağlantıyı aynı yerde kaybeder. Vekil, yükseltme isteğinde (upgrade request) kimlik bilgisi ya da belirli bir başlık isteyebilir. Ön uç, TLS el sıkışmasında başka bir SNI adı bekleyebilir. Ağ, boşta kalan bağlantıyı 30 saniyeden kısa sürede düşürebilir. wstunnel kütüphanesi bu ayarların hepsini taşıyor. Uygulama onları çağırmıyordu.

Değerler için iki yol vardı. Birincisi onları uygulamada doğrulamaktı: başlık adını, kimlik bilgisinin biçimini ve SNI adını denetlemek. İkincisi uygulamayı yalnız taşıyıcı olarak tutmak ve değeri wstunnel'e olduğu gibi vermekti. Birinci yol uygulamayı wstunnel'e özel bir istemciye çevirir ve kütüphanenin kurallarının ikinci bir kopyasını üretir. İkinci yol seçildi.

### Anahtarlar

| Anahtar                  | Değer                              | Anahtar yokken                                                  | Yazılınca                                     |
|--------------------------|------------------------------------|-----------------------------------------------------------------|-----------------------------------------------|
| `Url`                    | Zorunlu                            |                                                                 |                                               |
| `Tunnel`                 | Zorunlu                            |                                                                 |                                               |
| `Secret`                 | İsteğe bağlı                       | Yol öneki çağrısı yapılmaz, kütüphanenin varsayılanı `v1` kalır | Yol öneki o değer olur                        |
| `WebSocketMaskFrame`     | `true` ya da `false`               | Çerçeveler maskesiz gider                                       | `true` ise çerçeveler maskeli gider           |
| `WebSocketPingFrequency` | Saniye, tam sayı                   | Ping kütüphanenin 30 saniyesiyle gider                          | Ping o aralıkla gider                         |
| `TlsSniOverride`         | Metin                              | SNI, `Url` değerindeki addır                                    | TLS el sıkışmasında o ad gider                |
| `HttpUpgradeCredentials` | Metin, `kullanıcı:parola`          | Kimlik bilgisi gitmez                                           | Yükseltme isteği `Authorization: Basic` taşır |
| `HttpHeader`             | `Ad: Değer`, satır tekrarlanabilir | Ek başlık gitmez                                                | Her satır isteğe bir başlık ekler             |

### Ölçülenler

- **Harness, ConfigContract (2026-12-07):** yeni anahtar taşımayan bir `[Wstunnel]` bölümü, anahtarlar eklenmeden önce yazılan `.conf` metnini aynen yazıyor ve wstunnel'e aynı üç çağrıyı aynı sırayla veriyor. Anahtarlar `validate()`, kasa yükünün (payload) kodlanıp çözülmesi ve yazılan `.conf` metni boyunca korunuyor. Anahtarlar eklenmeden önce yazılmış bir yük hiçbiri olmadan çözülüyor. Katalogdaki 203 adımın hepsi geçti.
- **Gerçek uzantı (2026-12-07):** `WebSocketMaskFrame = true` taşıyan bir Ghost tünelinin veri çerçeveleri, maskesiz çerçeveyi reddeden bir dinleyiciye maskeli ulaştı. Harness'ın Ghost tüneli yeni uzantıyla kendi sunucusuyla el sıkıştı.
- **Tel üstü, uzantının dışında (2026-12-07):** uygulamanın köprü kodu ve çağrı listesi kütüphaneye bağlanıp yerel bir dinleyiciye karşı koşuldu. Kimlik bilgisi `Authorization: Basic` olarak, iki başlık yazıldığı gibi, SNI adı TLS el sıkışmasında, ping yazılan aralıkla ulaştı. `Secret` yokken istek yolu `/v1/events` oldu.
- **Eski sürümün okuması (2026-12-07):** 2.2.1'in yük modeli, yeni anahtarları taşıyan bir yükü çözdü ve o anahtarları yok saydı. `secret` anahtarı taşımayan bir yükü çözemedi.

## Karar

`[Wstunnel]` bölümü, wstunnel'in taşıyıcı bağlantısına ait ayarları isteğe bağlı anahtarlar olarak alır. Uygulama bu değerleri yalnız yapısal olarak okur ve wstunnel'e olduğu gibi verir. Somut olarak:

1. **Uygulama wstunnel'e özel bir istemci değildir.** wstunnel, WireGuard bağlantısını taşıyan ön taşıyıcıdır. Bölüme yalnız taşıyıcı bağlantının ayarları girer. TCP ve SOCKS5 tünelleri, bağlantı havuzu ve HTTP vekili bu kapsamın dışındadır.

2. **Yazılmayan anahtar bugünkü davranışı korur.** Anahtar yoksa ilgili çağrı hiç yapılmaz ve kütüphanenin varsayılanı geçerli kalır. Yeni anahtar taşımayan bir yapılandırmada wstunnel'e giden çağrılar ve yazılan `.conf` metni değişmez. Boş değer, anahtar yokmuş gibi okunur.

3. **`Secret` isteğe bağlıdır.** Yol kısıtı olmayan bir sunucuya bağlanan yapılandırma `Secret` taşımak zorunda değildir. `Secret` taşıyan yapılandırmalar eskisi gibi okunur.

4. **Uygulama değer doğrulamaz.** Okuma yapısaldır. `WebSocketMaskFrame` yalnız `true` ya da `false` okunur. `WebSocketPingFrequency` 0 ile 4294967295 arasında bir tam sayıdır. `HttpHeader` ilk iki noktadan ad ve değere bölünür. Bunların dışında değerin içeriğine bakılmaz. Geçersiz bir başlık adı ya da SNI adı, wstunnel'in ona verdiği sonuçla karşılaşır. Yapılandırmadan kullanıcı sorumludur.

5. **`HttpHeader` satırları ayrı tutulur.** Tekrar eden `HttpHeader` satırları dosyadaki sırasıyla tek tek saklanır ve virgülle birleştirilmez. Öteki yeni anahtarlar tekildir, tekrarı hatadır. Yeni anahtarlar yalnız `[Wstunnel]` altında tanınır.

6. **Çağrı listesi tek yerde üretilir.** Yapılandırma, wstunnel istemcisine yapılacak çağrıları sıralı bir liste olarak verir (`WstunnelConfig.clientCalls`). Uzantı bu listeyi olduğu gibi uygular. Liste uygulama hedefinde de derlenir, bu yüzden sırası ve içeriği harness'ta denetlenir.

7. **Sır taşıyan değerler ayrıntı ekranında görünmez.** `HttpUpgradeCredentials` değeri `Secret` gibi parmak iziyle gösterilir. Başlıkların yalnız adları gösterilir. Bu değerler uygulamanın kendi günlük satırlarına yazılmaz. Kopyalanan ve dışa aktarılan `.conf` metni onları açık taşır. Ayrıntı ekranı isteğe bağlı bir satırı yalnız değer varken gösterir.

8. **Kasa yükü yeni anahtarları taşır.** Yükün `wstunnel` bölümü `websocket_mask_frame`, `websocket_ping_frequency`, `tls_sni_override`, `http_upgrade_credentials` ve `http_headers` anahtarlarını kazanır. `secret` anahtarı isteğe bağlı olur. Bu anahtarlar olmadan yazılmış bir yük hatasız çözülür.

## Sonuçlar

- Ters vekil arkasındaki bir wstunnel sunucusuna, vekilin istediği maske, kimlik bilgisi, başlık ya da SNI adı yapılandırmaya yazılarak bağlanılabilir.
- Var olan yapılandırmalar değişmeden çalışır. Kopyalanan ve dışa aktarılan metinleri de değişmez.
- Uygulama wstunnel'in kurallarını yinelemez. Yanlış yazılmış bir değerin sonucu wstunnel'in davranışıdır ve uygulama onu düzeltmez.
- `[Wstunnel]` bölümünde satır içi `#` yorumu atılmadığı için ([ADR-0011](0011-config-reading-follows-wireguardkit.md)) `WebSocketMaskFrame = true # not` satırı reddedilir.
- Kasa yükü sır taşıyan iki alan kazandı: yükseltme kimlik bilgisi ve başlık değerleri. İkisi de öteki sırlarla aynı yükte durur.
- Kurulu 2.2.1 ve öncesi uzantılar yeni anahtarları wstunnel'e vermez. Anahtarlar yeni sürümün uzantısı kurulduğunda etkili olur.
- `Secret` taşımadan kaydedilen bir tünel, 2.2.1'e dönüldüğünde okunamaz.

## İlgili Kayıtlar

- [ADR-0011](0011-config-reading-follows-wireguardkit.md): yapılandırma okuma kuralları. Bilinmeyen anahtar ve tekrar eden tekil anahtar hata olmaya devam eder. `HttpHeader`, birleştirilen üç anahtarın yanına ayrı tutulan bir tekrar anahtarı olarak eklenir. Kaydın kararı değişmedi.
- [ADR-0005](0005-system-keychain-tunnel-vault.md): kasa yükünün modeli. Model beş anahtar kazandı, `secret` isteğe bağlı oldu. Kaydın kararı değişmedi.
- [ADR-0001](0001-architectural-decision-records.md) madde 6: bu kaydın kapsamı. Kayıt yalnız `[Wstunnel]` bölümünün anahtarlarına ilişkin kararı tutar. Ayrıştırıcının ve köprünün bütün yapısını tarif etmez.
