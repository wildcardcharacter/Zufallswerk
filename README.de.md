# Zufallswerk

**Zufallswerk** ist ein lokaler Passwort- und Passphrasen-Generator für Linux.
Die Anwendung nutzt Haskell und GTK 3. [English documentation](README.md).

## Funktionen

- Passwörter mit 4 bis 256 Zeichen und wählbaren Zeichengruppen
- Wortpassphrasen mit 2 bis 36 Wörtern
- Deutsche oder englische Wortliste mit jeweils 7.776 Wörtern; die Auswahl bleibt gespeichert
- Zufällige Zeichenblöcke mit einstellbarer Anzahl und Länge
- PINs mit 4 bis 12 Ziffern; die zuletzt gewählte Länge bleibt gespeichert
- Mehrere PINs auf einmal erzeugen und einzeln kopieren
- PINs standardmäßig verbergen, gleiche Nachbarziffern vermeiden und 0/1 optional ausschließen
- Lange PINs optional in Vierergruppen formatieren
- Automatisches Kopieren in die Zwischenablage
- Update-Prüfung über den neuesten GitHub-Release; Debian-Installationen können Updates nach Systemauthentifizierung installieren
- Deutsche und englische Oberfläche; Spracheinstellung bleibt erhalten
- Theoretische Entropieanzeige und Stärke-Klassifizierung

## Screenshots

### Hauptfenster

<p align="center">
  <img src="assets/screenshots/main-window.png"
       width="700"
       alt="Zufallswerk-Hauptfenster mit PIN-Generator">
</p>

### PIN-Generator

<p align="center">
  <img src="assets/screenshots/pin.png"
       width="450"
       alt="PIN-Generator mit Sichtbarkeits- und Erzeugungsoptionen">
</p>

### Über Zufallswerk

<p align="center">
  <img src="assets/screenshots/about.png"
       width="600"
       alt="Über-Zufallswerk-Dialog">
</p>

Die Entropie ist ein theoretischer Schätzwert. Bei Passwörtern wird eine
gleichverteilte, unabhängige Auswahl aus dem gewählten Zeichensatz angenommen.
Bei Wortpassphrasen wird mit Zurücklegen aus der Wortliste gezogen. Der Wert
bewertet weder Nutzergewohnheiten noch Implementierungsfehler und ersetzt
keine unabhängige Sicherheitsprüfung.

Die englische Liste stammt von der [Electronic Frontier Foundation](https://www.eff.org/dice)
und steht unter [CC BY 3.0 US](https://creativecommons.org/licenses/by/3.0/us/).
Beide Wortlisten sind im Debian-Paket enthalten: `words_de.txt` und die
englische EFF-Liste `words_en_eff.txt`. Installiert werden sie unter
`/usr/share/zufallswerk/words/`. Lizenz und Namensnennung der EFF-Liste liegen
ebenfalls der Paketdokumentation bei.

## Installation und Start

Das Debian-Paket wird im Projektordner mit `./build-deb.sh` erstellt und kann
anschließend mit `sudo apt install ./zufallswerk_2.1.3_amd64.deb` installiert
werden. Die Paketabhängigkeiten umfassen GTK 3 sowie `wl-clipboard` oder
`xclip` für die Zwischenablage sowie Python 3 für die Update-Prüfung. Unter
Wayland wird `wl-copy`, unter X11 `xclip` verwendet.

Der Button **Updates prüfen** sucht nach dem neuesten GitHub-Release. Bei einer
Installation aus einem Debian-Paket kann das passende Paket nach Bestätigung
der Systemauthentifizierung heruntergeladen und installiert werden. Bei einem
Start aus dem Quellcode öffnet der Button stattdessen die Release-Seite.

Falls die Update-Prüfung in Version **2.1.1** oder **2.1.2** hängen bleibt oder
eine ungültige Versionsnummer meldet, installiere **2.1.3 einmal manuell**:
[Debian-Paket herunterladen](https://github.com/wildcardcharacter/Zufallswerk/releases/download/v2.1.3/zufallswerk_2.1.3_amd64.deb)
und mit `sudo apt install ./zufallswerk_2.1.3_amd64.deb` installieren. Danach
funktioniert die Update-Prüfung wieder.

Ein Versions-Tag wie `v2.1.3` baut automatisch ein Debian-Paket und erstellt
oder aktualisiert den passenden GitHub-Release.

Aus dem Quellcode bauen und starten:

```sh
cabal build
cabal run
```

Voraussetzungen sind Linux, GHC 9.6.x, Cabal und GTK-3-Entwicklungsdateien.
Entwickelt und getestet wird auf Debian 13 (Trixie).

## Tests und Mitarbeit

```sh
cabal test all
```

GitHub Actions baut das Projekt und führt die Core-Tests bei Pushes und Pull
Requests aus. Fehlerberichte und Verbesserungsvorschläge sind willkommen.

## Sicherheit

Zufallsdaten werden lokal aus `/dev/urandom` gelesen; Passwörter werden nicht
an einen Online-Dienst gesendet. Das Projekt wurde nicht unabhängig
sicherheitsüberprüft. Für Hochsicherheits- oder regulierte Umgebungen sollte
geeignet geprüfte Software verwendet werden.

Lizenz: MIT. Quellcode und Projektinformationen: [GitHub](https://github.com/wildcardcharacter/Zufallswerk).
