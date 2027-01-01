# Setup Raspberry-PI

## SD-Karte flashen
### Pi Imager installieren
https://www.raspberrypi.com/software/

### Ubuntu 26.04 Image flashen
1. Micro-SD-Karte mit Adapter in PC oder SD-Karten-Leser stecken
2. Modell wählen (z. B. Raspberry Pi 4 oder 5).
   ![01_setup_rbp_01.png](../img/01_setup_rbp_01.png)
3. Unter Betriebssystem wählen zu Other general-purpose OS → Ubuntu gehen.
   ![01_setup_rbp_02.png](../img/01_setup_rbp_02.png)
4. Ubuntu Desktop 26.04 LTS auswählen
   ![01_setup_rbp_03.png](../img/01_setup_rbp_03.png)
5. Speichermedium auswählen
   ![01_setup_rbp_04.png](../img/01_setup_rbp_04.png)
6. Image auf Karte schreiben
   ![01_setup_rbp_05.png](../img/01_setup_rbp_05.png)
7. SD-Karte aus Computer ziehen

## Raspberry Pi booten und einrichten
Für die Ersteinrichtung brauchen wir Maus, Tastatur und einen Monitor am Raspberry Pi.
Eine Verbindung zum Internet über Netzwerkkabel oder WLAN muss möglich sein.
Spannungsversorgung erfolgt für die Einrichtung am besten über ein geeignetes USB-C-Netzteil mit 5 V/3 A für den Pi 4
bzw. 5 V/5 A für den Pi5.

1. Micro-SD-Karte in den Raspberry-Pi stecken. (Achtung: Kontakte müssen nach oben zeigen)
2. Spannungsversorgung anschalten
3. Sprache einstellen -> Deutsch
4. Texteingabe / Tastaturbelegung -> German
5. Zeitzone auswählen -> Berlin
6. WLAN auswählen, falls kein Netzwerkkabel verwendet wird
7. WLAN-Passwort eingeben
8. Eventuelle Abfragen zu Datenschutz/Standort und Online-Konten kannst du überspringen
9. Name, Benutzername und Passwort festlegen
10. Assistent abschließen, der Desktop erscheint

## System updaten
Auf dem Desktop:
1. Terminal öffnen
2. Internetverbindung prüfen mit `ping heise.de`
3. System aktualisieren mit 
   `sudo apt update && sudo apt upgrade`
4. SSH einrichtenmit 
   `sudo apt install openssh-server`
   `sudo systemctl enable --now ssh`
5. Raspberry neu starten