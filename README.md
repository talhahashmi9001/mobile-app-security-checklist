# Mobile App Security & Store Compliance Checklist (2026)

A practical, engineering-first release checklist for **Android (`.apk` / `.aab`)** and **iOS (`.ipa`)** apps covering **OWASP MASVS v2**, leaked API/AI key prevention, **Android 15+ 16 KB ELF page alignment**, **Android 16 Target SDK 36**, and **Apple `PrivacyInfo.xcprivacy`** manifests.

Works across native **Kotlin/Java**, **Swift/Objective-C**, **Flutter (`libapp.so`)**, and **React Native / Expo**.

---

## Quick Verification

- **Local 16 KB ELF script:** Run `./scripts/check_16kb_elf.sh path/to/app-release.aab` (requires `unzip` + `readelf` or `llvm-readelf`).
- **Automated 60-second cloud checkup (zero Docker, zero GitHub repo access, 15-min auto-wipe):** [AppGuard Checkup](https://appguardscan.com/?utm_source=github&utm_medium=readme&utm_campaign=masvs_checklist) audits compiled `.apk`, `.aab`, and `.ipa` binaries against every check below and outputs copy-paste code diffs.
- **Need hands-on remediation or manual OWASP MASVS / Frida hardening?** [AppGuard Mobile App Cyber Security Experts](https://appguardscan.com/hire-expert?utm_source=github&utm_medium=readme&utm_campaign=masvs_checklist) offer NDA-ready, fixed-scope fixes and store rejection rescue.

---

## 1. Secrets & API Key Hygiene (`MASVS-STORAGE-1` / `CWE-798`)

Treat every compiled mobile binary as public. Attackers run `jadx`, `strings`, and `blutter` on Play Store and App Store builds within hours of release.

- [ ] **No LLM / AI keys in client binaries:** Zero hardcoded Google Gemini (`AIzaSy...` bound to Generative Language API), OpenAI (`sk-proj-...`), or Anthropic (`sk-ant-...`) keys inside `BuildConfig`, `strings.xml`, `Info.plist`, `--dart-define`, or `.env` bundled into JS. Proxy AI calls through a backend endpoint authenticated with short-lived user tokens.
- [ ] **No privileged backend keys:** Zero Stripe `sk_live_`, AWS `AKIA...`, Supabase `service_role` JWTs, Twilio auth tokens, or Firebase Admin credentials in compiled assets.
- [ ] **Flutter `libapp.so` audit:** Remember `--dart-define` and `flutter_dotenv` values are compiled directly into `libapp.so` / `App.framework` and are trivially recoverable.
- [ ] **React Native bundle audit:** Verify `index.android.bundle` / `main.jsbundle` and Expo `app.config` extra fields contain only public keys, never private secrets.
- [ ] **Firebase & Supabase lockdown:** Enforce strict Firestore/Storage Security Rules and Supabase RLS policies; enable **Firebase App Check** (Play Integrity on Android, App Attest on iOS).

---

## 2. Google Play 2026 Release Gates (Android 15/16)

- [ ] **16 KB ELF `PT_LOAD` page alignment (`PLAY_01`):** Every 64-bit native shared library (`lib/arm64-v8a/*.so`, `lib/x86_64/*.so`) — including transitive third-party SDKs, Flutter engine plugins, and React Native Nitro/TurboModules — links with `p_align >= 16384` (`0x4000`, NDK r27+ / AGP 8.5+ or `-Wl,-z,max-page-size=16384`).
- [ ] **Target SDK 36 (`PLAY_02`):** Final merged `AndroidManifest.xml` inside the signed `.aab` declares `targetSdkVersion >= 35/36` and handles mandatory Android 16 edge-to-edge layout insets cleanly.
- [ ] **Foreground service types (`PLAY_03`):** Every foreground service declares an explicit `android:foregroundServiceType` and matching permission.
- [ ] **Release manifest hardening:** `android:debuggable="false"`, `android:allowBackup="false"` (or strict `dataExtractionRules`), and explicit `android:exported="false"` on internal Activities, Services, BroadcastReceivers, and ContentProviders.
- [ ] **UGC safety & Data Safety parity:** Even apps without chat that display public player usernames/nicknames provide in-app report and block controls, plus accurate Play Console Data Safety disclosures.

---

## 3. Apple App Store & iOS `.ipa` Readiness

- [ ] **`PrivacyInfo.xcprivacy` manifests:** Both the main app bundle and embedded third-party `.framework` bundles declare required-reason API usage (`NSPrivacyAccessedAPITypes` for `UserDefaults`, file timestamps, system boot time, disk space) and accurate tracking disclosures.
- [ ] **App Transport Security (ATS):** No blanket `NSAllowsArbitraryLoads = true` in `Info.plist`.
- [ ] **Keychain accessibility:** Sensitive tokens use `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly` or stricter (never `kSecAttrAccessibleAlways`, never plain `UserDefaults`).
- [ ] **WebView & URL schemes:** Restrict `WKWebView` navigation delegates and validate incoming Universal Links / custom URL scheme parameters.

---

## 4. Network, Crypto & Billing Resilience (`MASVS-NETWORK` / `MASVS-RESILIENCE`)

- [ ] **Strict TLS:** Android `network_security_config.xml` sets `cleartextTrafficPermitted="false"` and rejects user-installed CAs in release builds; zero empty `X509TrustManager` or `ALLOW_ALL_HOSTNAME_VERIFIER` stubs.
- [ ] **Server-side subscription & IAP verification:** Never gate paid features purely on a local boolean (`isPro`, `SharedPreferences`, `UserDefaults`, or unverified client receipt). Validate Play Billing purchase tokens and StoreKit 2 signed JWS transactions server-side.
- [ ] **Runtime hardening:** Enable R8/ProGuard shrinking & obfuscation on Android (`minifyEnabled true`), strip debug symbols, and pair sensitive payment/AI endpoints with **Play Integrity API** / **Apple App Attest**.
- [ ] **Automated CI/CD gate:** Run a static binary security check on every release tag before uploading to Play Console or App Store Connect.

---

## License

MIT — pull requests and additional OWASP MASVS / store-policy rules are welcome.
