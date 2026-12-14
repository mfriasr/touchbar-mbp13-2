# Touch Bar en MacBook Pro 13" 2016 (MacBookPro13,2) con Linux kernel 7.x

> Guía completa del MacBook Pro 2016 con Linux (sonido, Bluetooth, teclado, discos): [GUIA.md](GUIA.md)

> Guía completa del MacBook Pro 2016 con Linux (sonido, Bluetooth, teclado, discos): [GUIA.md](GUIA.md)

Probado en Xubuntu 26.04 LTS (kernel 7.0.0-48-generic), MacBook Pro 13" 2016 con Touch Bar y chip T1.

Funciona: Esc, brillo de pantalla, brillo de teclado, multimedia y volumen. Con fn: F1-F12.

## Contenido

- `kernel7-fix.patch`: dos cambios al driver de la comunidad
  F13-Kr1pt0n/macbook-pro-touchbar-driver (rama touchbar-driver-hid-driver)
  para que compile en kernel 7.x. Desactiva el campo `touch` y la
  inicialización multitáctil del modo pantalla, pensados para MBP14,3.
- `touchbar.conf`: fuerza el modo teclado (`tb_mode_param=keyboard`).
  En modo `auto` el driver intenta el modo pantalla (cfg=2) y el chip se cuelga.
- `touchbar.service`: al arrancar pone el iBridge (05ac:8600) en la
  configuración USB 1. Sin esto el chip queda sin configurar y la Touch Bar
  no enciende. Una regla udev no sirvió porque corre antes de que cargue el driver.
- `UPSTREAM_COMMIT`: commit del driver que se probó.
- `install.sh`: instala todo.

## Instalación

    git clone https://github.com/mfriasr/touchbar-mbp13-2.git
    cd touchbar-mbp13-2
    ./install.sh
    sudo reboot

## Desinstalar

    sudo systemctl disable touchbar.service
    sudo rm /etc/systemd/system/touchbar.service /etc/modprobe.d/touchbar.conf
    sudo dkms remove appleibridge/0.1 --all
    sudo rm -rf /usr/src/appleibridge-0.1

## Notas

- El servicio asume que el iBridge está en el puerto USB interno 1-3
  (se ve en `sudo dmesg | grep iBridge`).
- DKMS recompila el driver solo cuando se actualiza el kernel.
- Créditos: driver original de Ronald Tschalär (macbook12-spi-driver),
  fork de F13-Kr1pt0n. El driver tiene licencia GPL-2.0.

## Licencia y garantía

GPL-2.0, igual que el driver original. Se entrega tal cual, sin garantía: úsalo bajo tu propio riesgo.

## Nota: apagado por inactividad

El driver apaga la Touch Bar tras 5 minutos sin uso y en kernel 7 no vuelve a despertar. Por eso esta configuración usa idle_timeout=-1 (siempre encendida) y desactiva la suspensión USB del iBridge.
