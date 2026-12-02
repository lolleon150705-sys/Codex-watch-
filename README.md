# Codex Watch 6

Android-Dateiinstaller für die **Redmi Watch 6 / Watch 6 NFC (M2523W1)**, globale Variante `miwear.watch.p65gl`, 432 × 514. Ziel-Firmware für den Gerätetest ist `3.200.085`. Die App basiert auf Gadgetbridge 2026.11.1 und nutzt dessen Bluetooth-Classic-Verbindung sowie die vorhandenen Übertragungsdienste.

## Android installieren und koppeln

1. Das GitHub-Actions-Artefakt **codex-watch6-android** herunterladen, entpacken und die APK installieren. Die APK ist debug-signiert. Weitere APKs entstehen unter **Actions → Android Watch 6 APK**. Für Updates aus verschiedenen CI-Läufen kann Android wegen eines wechselnden Debug-Schlüssels eine Neuinstallation verlangen. [Geprüftes APK-Artefakt](https://github.com/lolleon150705-sys/Codex-watch-/actions/runs/46993822134/artifacts/15666918286)
2. Die bestehende Kopplung in Mi Fitness behalten. Mi Fitness nach der Synchronisierung auf dem Android-Telefon zwangsbeenden, damit die App die Bluetooth-Verbindung freigibt. Die Uhr gekoppelt lassen und nicht zurücksetzen.
3. **Codex Watch 6** über das Gadgetbridge-Symbol im Launcher öffnen, den Zugriff auf Geräte in der Nähe erlauben und über **+** die `Redmi Watch 6` bzw. `Redmi Watch 6 NFC` wählen. Den 16-Byte-Auth-Key dieser Uhr ausschließlich im lokalen Kopplungsdialog eingeben. Dafür werden 32 Hex-Zeichen benötigt. Beim Hinweis zur bestehenden Bindung kannst du im Kopplungsdialog fortfahren. Falls Mi Fitness den lokalen Key nicht anzeigt und er dir nicht bereits vorliegt, ist die Gadgetbridge-Kopplung noch nicht möglich. Der Installer verwendet keinen Xiaomi-Login. [Gadgetbridge-Hinweise zum Auth-Key](https://gadgetbridge.org/basics/pairing/huami-xiaomi-server/)

## Watchface und Quick-App importieren

- **Watchface (.bin)** – Im Menü der verbundenen Uhr **Datei Installer** öffnen und genau eine lokal gespeicherte Datei wählen. Die Vorschau prüfen, das Zielmodell bestätigen und installieren. Danach das Zifferblatt über die Uhr auswählen. Der Import akzeptiert das erkannte V2-Format mit lesbarer Watchface-ID und einer Vorschau mit 259 × 308 oder 432 × 514 Pixeln. V3-Pakete und andere Vorschaugrößen werden abgelehnt.
- **Quick-App (.rpk)** – Im selben Menü die lokale `.rpk` wählen, den angezeigten App-Namen und das Zielmodell bestätigen und installieren. Danach die App im Menü der Uhr öffnen. Eine App, die nur im AIoT-Emulator läuft, kann auf der Uhr weiterhin an Signatur, Laufzeitversion oder Geräte-APIs scheitern.

Verwende nur Dateien, die für die Standard-Watch-6 oder Watch 6 NFC erstellt wurden. Redmi Watch 5, Active-/Lite-Modelle und Smart Bands haben eigene Paketformate oder Gerätevorgaben. Gleiche Abmessungen oder eine lesbare RPK-Metadatei belegen die Kompatibilität nicht. Der Import auf der Watch 6 sperrt den Firmwarepfad auch im Bluetooth-Dienst. Die App hat keine Android-Internetberechtigung. Xiaomi-Sitzungsschlüssel und Rohdaten des Bluetooth-Classic-Handshakes werden aus den betroffenen Debug-Ausgaben entfernt.

## Prüfergebnisse

| Prüfung | Stand |
| --- | --- |
| Upstream-Quelle und Watch-6-Erkennung | Der gepinnte Release-Commit enthält die Erkennung beider Bluetooth-Gerätenamen sowie die Übertragungsdienste für Watchfaces und RPK. |
| GitHub Actions | Xiaomi-Unit-Tests, APK-Build und Prüfung der APK-Signatur, Paketkennung sowie Internetberechtigung bestanden. [Build-Lauf](https://github.com/lolleon150705-sys/Codex-watch-/actions/runs/46993822134) |
| Cloud-Build | JDK, Gradle und Android-SDK geprüft. Die Abhängigkeitsauflösung wurde durch HTTP 403 für `jitpack.io` blockiert. |
| Android-15-Emulator | APK-Installation erfolgreich. Android meldete den Startversuch als erfolgreich. Ein ANR-Dialog der Systemoberfläche blockierte die Kontrolle des App-Fensters. [Emulator-Lauf](https://github.com/lolleon150705-sys/Codex-watch-/actions/runs/46997426938) |
| Redmi Watch 6, Firmware `3.200.085` | Kopplung, Anzeige eines importierten Zifferblatts und Start einer installierten Quick-App stehen auf der echten Uhr aus. |

AstroBox-NG stellt öffentlich Protokollmodule bereit, führt das Android-Tauri-App-Modul aber als privat. Die Mi-Fitness-Mod und Notify sind keine quelloffenen Build-Grundlagen. Ein eigener Protokoll-Client wäre ein zusätzlicher Implementierungsweg, wenn der vorhandene Gadgetbridge-Transport auf der Ziel-Firmware scheitert. [AstroBox-NG Modulübersicht](https://github.com/AstralSightStudios/AstroBox-NG/blob/4d2e9324d6dbadb45d24b3d62f597096208067df/repos.xml)

## Aus Quellcode bauen

Benötigt werden JDK 21, das Android-SDK mit `platforms;android-37.0` und `build-tools;36.0.0` sowie Zugriff auf die Gradle- und Maven-Paketquellen einschließlich JitPack.

```sh
./scripts/prepare-gadgetbridge.sh
cd .build/gadgetbridge
./gradlew :app:assembleMainlineDebug
```

Das Skript holt den F-Droid-Release-Commit `0a56a2c2a2e9c1ceb0b80703bd35b5cb28e5647f`, prüft dessen Hash und wendet [den Patch](patches/watch6.patch) an. Der Quellstand und der Patch stehen unter AGPL-3.0. [Gadgetbridge](https://codeberg.org/Freeyourgadget/Gadgetbridge) · [F-Droid Build-Metadaten](https://github.com/f-droid/fdroiddata/blob/master/metadata/nodomain.freeyourgadget.gadgetbridge.yml)
