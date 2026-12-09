# Sombra do Monarca — Android app

Native Android idle RPG for Sombra do Monarca (Kotlin + Gradle). Auto-battle, gold, levels, upgrades, save via SharedPreferences.

## Build (requires JDK 17 + Android SDK)

```bash
cd android
./gradlew assembleDebug
```

The APK is written to `app/build/outputs/apk/debug/app-debug.apk`.

## Signing a release APK

```bash
./gradlew assembleRelease
# then sign with your keystore:
jarsigner -verbose -sigalg SHA256withRSA -digestalg SHA-256 \
  -keystore your.keystore app/build/outputs/apk/release/app-release-unsigned.apk alias
```

## Notes

- No JDK or Android SDK is installed in this workspace, so the project has not been built here.
- Art comes from `../assets/`. Copy more PNGs into `app/src/main/res/drawable/` as needed.
PY