# Setup Raspberry-PI
## SD-Karte flashen
### Pi Imager installieren
https://www.raspberrypi.com/software/

### Ubuntu 26.04 Image flashen
1. Modell wählen (z. B. Raspberry Pi 4 oder 5).
    ![01_setup_rbp_01.png](../img/01_setup_rbp_01.png)
2. Unter Betriebssystem wählen auf Other general-purpose OS → Ubuntu gehen.
    ![01_setup_rbp_02.png](../img/01_setup_rbp_02.png)
3. Ubuntu Desktop 26.04 oder Ubuntu Server 26.04
    ![01_setup_rbp_03.png](../img/01_setup_rbp_03.png)
4. Speichermedium auswählen
### ROS2 Lyrical installieren

#### 1. System einrichten

**Locale einstellen**

Stelle sicher, dass eine Locale mit UTF-8-Unterstützung eingestellt ist. In einer minimalen Umgebung (z. B. einem Docker-Container) ist womöglich nur eine einfache Locale wie `POSIX` gesetzt. Getestet wird mit den folgenden Einstellungen, eine andere Locale mit UTF-8-Unterstützung sollte aber ebenfalls funktionieren.

```bash
locale  # auf UTF-8 prüfen
sudo apt update && sudo apt install locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
locale  # Einstellungen überprüfen
```

**Benötigte Repositories aktivieren**

Das apt-Repository von ROS 2 muss zum System hinzugefügt werden.

1. Stelle sicher, dass das Ubuntu-Universe-Repository aktiviert ist.

   ```bash
   sudo apt install software-properties-common
   sudo add-apt-repository universe
   ```

2. Installiere die [ros-apt-source](https://github.com/ros-infrastructure/ros-apt-source/)-Pakete. Sie liefern die Schlüssel und die apt-Quellenkonfiguration für die verschiedenen ROS-Repositories.

   ```bash
   sudo apt update && sudo apt install curl -y
   export ROS_APT_SOURCE_VERSION=$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/ros-infrastructure/ros-apt-source/releases/latest | awk -F/ '{print $NF}')
   curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
   sudo dpkg -i /tmp/ros2-apt-source.deb
   ```

   Die Installation des Pakets `ros2-apt-source` richtet die ROS-Repositories auf dem System ein. Die Repository-Konfiguration wird automatisch aktualisiert, sobald neue Versionen dieses Pakets in den ROS-Repositories erscheinen.

**Optional: Entwicklungswerkzeuge installieren**

Zum Bauen von Paketen und für andere ROS-Entwicklungsarbeiten `ros-dev-tools` installieren:

```bash
sudo apt update && sudo apt install ros-dev-tools
```

#### 2. ROS installieren

Aktualisiere den Cache der apt-Repositories.

```bash
sudo apt update
```

Stelle sicher, dass das System aktuell ist. ROS-Pakete werden auf häufig aktualisierten Ubuntu-Systemen gebaut. Bringe das System immer auf den neuesten Stand, bevor du neue Pakete installierst.

```bash
sudo apt upgrade
```

Installiere ROS mit einer der folgenden Varianten:

- **Desktop-Installation (empfohlen):** ROS, RViz, Demos, Tutorials.

  ```bash
  sudo apt install ros-lyrical-desktop
  ```

- **ROS-Base-Installation (Minimalumfang):** Kommunikationsbibliotheken, Message-Pakete, Kommandozeilenwerkzeuge. Keine GUI-Werkzeuge.

  ```bash
  sudo apt install ros-lyrical-ros-base
  ```

**Optional: Weitere RMW-Implementierungen installieren**

Optionale RMW-Pakete kannst du installieren, wenn dein Projekt statt des Standards einen anderen unterstützten DDS- oder Zenoh-Anbieter benötigt. ROS 2 verwendet standardmäßig die Middleware Fast DDS, die Middleware (RMW) lässt sich aber zur Laufzeit austauschen. Siehe dazu die [Anleitung zur Arbeit mit mehreren RMWs](https://docs.ros.org/en/lyrical/Get-Started/Installation/RMW-Implementations/Working-with-multiple-RMW-implementations.html).

#### 3. Umgebung einrichten

Richte die Umgebung ein, indem du die folgende Datei per `source` lädst.

```bash
source /opt/ros/lyrical/setup.bash
```

Das gilt nur für das aktuelle Terminal. Damit die Umgebung in jedem neuen Terminal automatisch geladen wird, trage den Befehl einmalig in die `~/.bashrc` ein:

```bash
echo "source /opt/ros/lyrical/setup.bash" >> ~/.bashrc
```

> **Hinweis:** Wenn du nicht bash verwendest, ersetze `.bash` durch deine Shell. Mögliche Werte sind: `setup.bash`, `setup.sh`, `setup.zsh`.

#### 4. Installation testen

Wenn du `ros-lyrical-desktop` installiert hast, kannst du mit einigen Beispielen prüfen, ob die Installation erfolgreich war.

Lade in einem Terminal die Setup-Datei und starte dann einen C++-Talker:

```bash
source /opt/ros/lyrical/setup.bash
ros2 run demo_nodes_cpp talker
```

Lade in einem weiteren Terminal die Setup-Datei und starte dann einen Python-Listener:

```bash
source /opt/ros/lyrical/setup.bash
ros2 run demo_nodes_py listener
```

Der Talker sollte nun melden, dass er Nachrichten veröffentlicht, und der Listener, dass er sie empfängt. Damit ist bestätigt, dass sowohl die C++- als auch die Python-API richtig funktionieren.

Bei Problemen mit der Installation hilft die [Anleitung zur Fehlerbehebung](https://docs.ros.org/en/lyrical/Get-Started/Installation/Installation-Troubleshooting.html).

Wenn du andere RMW-Implementierungen verwenden möchtest, sieh in der [entsprechenden Anleitung](https://docs.ros.org/en/lyrical/Get-Started/Installation/RMW-Implementations.html) nach.

## Zugriff auf den Motorcontroller

Das OpenRB-150 ist per USB angeschlossen und erscheint als `/dev/ttyACM0`. Damit du ohne
`sudo` darauf zugreifen kannst, muss dein User in der Gruppe `dialout` sein:

```bash
sudo usermod -aG dialout $USER
```

Melde dich danach ab und wieder an.

## Build
    
    colcon build
    source install/setup.bash


## Trouble Shooting
### Check camera status

    v4l2-ctl --list-devices

Die Launch-Files erwarten die USB-Webcam unter `/dev/video0` und nutzen 640×480 Pixel im
Format YUYV. Ob deine Kamera das unterstützt, zeigt dir:

    v4l2-ctl --device /dev/video0 --list-formats-ext


## Quellen
https://docs.ros.org/en/lyrical/Get-Started/Installation/Ubuntu-Install-Debs.html