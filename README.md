# Jigvanta Jigsaw Puzzles

Godot 4.4.1 offline jigsaw puzzle game, with English, Arabic, Brazilian Portuguese, Russian and Turkish interfaces. Includes 28 licensed photographs, family and classic collections, and classic puzzle sizes up to 500 pieces.

## Android test APK
Open the Android test APK workflow in Actions and download the Jigvanta-Android-APK artifact from a successful run. Extract the ZIP and install Jigvanta-test.apk. This is a debug-signed test build, not a store release. Android signatures can change between runs; a production release needs a separately managed persistent signing key. Do not uninstall an existing build with saved progress without backing up that data.

Screenshot workflows exercise the game on Linux; they do not replace testing on a real Android phone.

## Production signing
The Android Release candidate workflow runs gameplay gates and exports a non-debuggable APK. The permanent owner-managed key is required for a publishable signed APK. Set repository Actions secrets JIGVANTA_KEYSTORE_BASE64 (base64 of your keystore), JIGVANTA_KEYSTORE_PASSWORD, JIGVANTA_KEY_ALIAS, JIGVANTA_KEY_PASSWORD. Preserve the same key securely for all store updates; never commit it to this repository. The unsigned candidate must not be uploaded to a store. After setting secrets, manually run the release workflow. Verify certificate fingerprint and test installation before submission.

## Version 1.1.0 — optional Petal Ads
Native Android Godot bridge uses ads-prime 3.4.91.300 with production banner f63j2bmqfk and interstitial x8durrjr1v (debug uses Huawei test units). Ads are disabled initially; adults may opt in from Settings and withdraw there. All requests use child protection, under-age protection, non-personalised and W content settings. Banner on home/classic gameplay only, interstitial after at least three classic completions and a two-minute cooldown. Kids/family modes remain ad-free. Offline play remains available. Privacy: https://mhmmad444410aa-ai.github.io/Privacy-Policies/jigvanta.html. SDK integration and consent behaviour require real Android testing and jurisdiction-specific review before distribution. CI verifies the native plugin, ad IDs and original release certificate.
