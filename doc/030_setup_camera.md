    v4l2-ctl --list-devices

Die Launch-Files erwarten die USB-Webcam unter `/dev/video0` und nutzen 640×480 Pixel im
Format YUYV. Ob deine Kamera das unterstützt, zeigt dir:

    v4l2-ctl --device /dev/video0 --list-formats-ext