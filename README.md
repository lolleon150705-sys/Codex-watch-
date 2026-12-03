# Codex Watch 6

Android-Dateiinstaller für die **Redmi Watch 6 / Watch 6 NFC (M2523W1)**, globale Variante `miwear.watch.p65gl`, 432 × 514. Ziel-Firmware für den Gerätetest ist `3.200.085`. Die App basiert auf Gadgetbridge 2026.11.1 und nutzt dessen Bluetooth-Classic-Verbindung sowie die vorhandenen Übertragungsdienste.

## Android installieren und koppeln

1. Unter **Actions → Android Watch 6 APK** den neuesten erfolgreichen Lauf öffnen, das Artefakt **codex-watch6-android** entpacken und die APK installieren. Die APK ist debug-signiert. Bei abweichender Signatur verlangt Android eine Neuinstallation. Das Löschen der Android-App entfernt ihre lokale Kopplungskonfiguration. [APK für watch6.2](https://github.com/lolleon150705-sys/Codex-watch-/actions/runs/47005153812/artifacts/15673350251)
2. Die bestehende Kopplung in Mi Fitness behalten. Nach der Synchronisierung Mi Fitness in den Android-App-Einstellungen zwangsbeenden, damit die App die Bluetooth-Verbindung freigibt. Die Uhr gekoppelt lassen und nicht zurücksetzen.
3. **Codex Watch 6** öffnen, den Zugriff auf Geräte in der Nähe erlauben und über **+** die `Redmi Watch 6` bzw. `Redmi Watch 6 NFC` wählen. Wenn Android die bestehende Bindung meldet, im Kopplungsdialog fortfahren.
4. Den 16-Byte-Auth-Key dieser Uhr im maskierten Eingabefeld auf dem Telefon eingeben. Verwende 32 Hex-Zeichen (`0–9`, `a–f`, `A–F`), optional mit `0x` davor. Wenn dir der Auth-Key nicht lokal vorliegt, kann die App die Bluetooth-Verbindung noch nicht authentifizieren. Bei einem Verbindungsfehler zuerst prüfen, ob Mi Fitness wieder läuft. [Gadgetbridge-Hinweise zum Auth-Key](https://gadgetbridge.org/basics/pairing/huami-xiaomi-server/)

## Watchface und Quick-App importieren

- **Watchface (.bin)** – Im Menü der verbundenen Uhr **Zifferblatt oder Quick-App installieren** öffnen und genau eine lokal gespeicherte Datei wählen. Die Vorschau prüfen, das Zielmodell bestätigen und installieren. Nach der Übertragung das Zifferblatt an der Uhr auswählen. Die App sendet bei der Watch 6 keinen automatischen Aktivierungsbefehl. Der Import akzeptiert das erkannte V2-Format mit lesbarer Watchface-ID, Bilddaten und einer Vorschau mit 259 × 308 oder 432 × 514 Pixeln. V3-Pakete und andere Vorschaugrößen werden abgelehnt.
- **Quick-App (.rpk)** – Im selben Menü die lokale `.rpk` wählen, den angezeigten App-Namen und das Zielmodell bestätigen und installieren. Danach die App im Menü der Uhr öffnen. Eine App, die nur im AIoT-Emulator läuft, kann auf der Uhr weiterhin an Signatur, Laufzeitversion oder Geräte-APIs scheitern.

Verwende nur Dateien, die für die Standard-Watch-6 oder Watch 6 NFC erstellt wurden. Redmi Watch 5, Active-/Lite-Modelle und Smart Bands haben eigene Paketformate oder Gerätevorgaben. Gleiche Abmessungen oder eine lesbare RPK-Metadatei belegen die Kompatibilität nicht. Der Import auf der Watch 6 sperrt den Firmwarepfad auch im Bluetooth-Dienst. Die App hat keine Android-Internetberechtigung. Xiaomi-Sitzungsschlüssel und Rohdaten des Bluetooth-Classic-Handshakes werden aus den betroffenen Debug-Ausgaben entfernt.

## Prüfergebnisse

| Prüfung | Stand |
| --- | --- |
| Upstream-Quelle und Watch-6-Erkennung | Der gepinnte Release-Commit enthält die Erkennung beider Bluetooth-Gerätenamen sowie die Übertragungsdienste für Watchfaces und RPK. |
| GitHub Actions `2026.11.1-watch6.2` | Xiaomi-Tests, APK-Build, Signaturprüfung und Veröffentlichung des Build-Artefakts erfolgreich. [Build-Lauf](https://github.com/lolleon150705-sys/Codex-watch-/actions/runs/47005153812) |
| Cloud-Build `2026.11.1-watch6.2` | 49 gezielte Tests bestanden. APK gebaut und Signatur, Paketkennung sowie fehlende Android-Internetberechtigung geprüft. |
| Android-15-Emulator `2026.11.1-watch6.2` | GitHub-Artefakt installiert, APK-Prüfsumme verglichen und Willkommensbildschirm bei zwei Vordergrundprüfungen bestätigt. [Emulator-Lauf](https://github.com/lolleon150705-sys/Codex-watch-/actions/runs/47006085553) |
| Redmi Watch 6, Firmware `3.200.085` | Kopplung, Anzeige eines importierten Zifferblatts und Start einer installierten Quick-App stehen auf der echten Uhr aus. |

AstroBox-NG stellt öffentlich Protokollmodule bereit, führt das Android-Tauri-App-Modul aber als privat. Die Mi-Fitness-Mod und Notify sind keine quelloffenen Build-Grundlagen. Ein eigener Protokoll-Client wäre ein zusätzlicher Implementierungsweg, wenn der vorhandene Gadgetbridge-Transport auf der Ziel-Firmware scheitert. [AstroBox-NG Modulübersicht](https://github.com/AstralSightStudios/AstroBox-NG/blob/4d2e9324d6dbadb45d24b3d62f597096208067df/repos.xml)

## Aus Quellcode bauen und starten

Benötigt werden JDK 21, das Android-SDK mit `platforms;android-37.0` und `build-tools;36.0.0` sowie Zugriff auf die Gradle- und Maven-Paketquellen einschließlich JitPack.

```sh
./scripts/prepare-gadgetbridge.sh
cd .build/gadgetbridge
./gradlew :app:assembleMainlineDebug
```

Das Skript holt den F-Droid-Release-Commit `0a56a2c2a2e9c1ceb0b80703bd35b5cb28e5647f`, prüft dessen Hash und wendet [den Patch](patches/watch6.patch) an. Der Quellstand und der Patch stehen unter AGPL-3.0. Wenn ein älterer Patch im generierten Ordner `.build/gadgetbridge` liegt, verschiebe den Ordner zur Seite und führe das Vorbereitungsskript erneut aus. [Gadgetbridge](https://codeberg.org/Freeyourgadget/Gadgetbridge) · [F-Droid Build-Metadaten](https://github.com/f-droid/fdroiddata/blob/master/metadata/nodomain.freeyourgadget.gadgetbridge.yml)


Für einen Android-Starttest einen frischen Android-Emulator booten und `ANDROID_HOME` auf das SDK setzen. Das Skript kontrolliert zuerst, ob Android Einstellungen anzeigen kann. Danach installiert es die APK und prüft, ob das App-Fenster sichtbar bleibt.

```sh
./scripts/smoke-test-android.sh /pfad/zur/app-mainline-debug.apk
```
