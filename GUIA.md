# MacBook Pro 13" 2016 (MacBookPro13,2) con Linux

Guía probada en Xubuntu 26.04 LTS, kernel 7.0.0-48-generic.

## Estado

| Componente | Estado | Cómo |
|---|---|---|
| Touch Bar | Funciona | `install.sh` de este repo |
| Trackpad y teclado | Funcionan | De fábrica |
| Distribución de teclado en español | Funciona | Ver abajo |
| Bluetooth | Funciona | Blueman |
| Parlantes | Funcionan | Driver davidjo/snd_hda_macbookpro |
| Discos externos NTFS | Funcionan | ntfs-3g |
| Suspensión | Funciona | Ver abajo |
| Cámara FaceTime | Funciona | De fábrica |
| Wi-Fi interno (BCM43602) | No funciona | El firmware falla al iniciar; usa cable, adaptador USB o compartir internet desde el celular |

## Touch Bar

Revisa el [README](README.md). Al terminar, la Touch Bar queda siempre encendida, porque en kernel 7 no se despierta sola tras apagarse por inactividad.

## Teclado en español (Mac ISO)

    setxkbmap es
    sudo sed -i 's/^XKBLAYOUT=.*/XKBLAYOUT="es"/' /etc/default/keyboard

Además, en Configuración > Teclado > Distribución, elige Español. Usa Option derecha (AltGr) para escribir `[ ] { }`.

## Bluetooth

El chip (BCM20703A2) funciona de fábrica. Solo falta un programa con ventana para conectar los equipos:

    sudo apt install -y blueman

Para conectar un dispositivo, abre "Gestor de Bluetooth", haz clic en Buscar y luego empareja.

## Sonido (parlantes)

El chip CS8409 necesita un driver de la comunidad:

    sudo apt install -y gcc make patch wget git "linux-headers-$(uname -r)" "linux-source-$(uname -r | cut -d- -f1)"
    git clone https://github.com/davidjo/snd_hda_macbookpro.git
    cd snd_hda_macbookpro
    sudo ./install.cirrus.driver.sh

Después reinicia. Este driver no se reinstala solo: si el sonido desaparece tras actualizar el kernel, repite el último comando.

## Discos externos NTFS con error "volume is dirty"

    sudo apt install -y ntfs-3g
    sudo ntfsfix -d /dev/sdX1
    udisksctl mount -b /dev/sdX1

Cambia `sdX1` por tu disco; revísalo con `lsblk -f`.

## Wi-Fi interno

Se probó `feature_disable=0x82000` y un archivo NVRAM, sin éxito. Las alternativas son un adaptador USB-C a Ethernet, un adaptador Wi-Fi USB con chip MediaTek, o compartir internet desde el iPhone por cable USB.

## Suspensión (dormir al cerrar la tapa)

Síntoma: el Mac se duerme pero nunca despierta (hay que forzar el reinicio). Causa: el disco NVMe Apple S3X no vuelve del modo D3cold.

    sudo cp nvme-d3cold.service /etc/systemd/system/
    sudo systemctl enable --now nvme-d3cold.service
    sudo cp blacklist-brcmfmac.conf /etc/modprobe.d/
    sudo update-initramfs -u

Además, en Xfce la tapa viene configurada para solo apagar la pantalla. Para que se duerma:

    xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/lid-action-on-battery -n -t int -s 1
    xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/lid-action-on-ac -n -t int -s 1

## Audífonos Bluetooth

Si el Bluetooth funciona pero los audífonos no se conectan como salida de sonido, falta el módulo de audio Bluetooth de PipeWire:

    sudo apt install -y libspa-0.2-bluetooth
    systemctl --user restart wireplumber pipewire pipewire-pulse

Después se enlazan normalmente desde el ícono de Bluetooth.

## Captura de pantalla (atajos estilo Mac)

El teclado no tiene tecla Imprimir Pantalla. Con el teclado en español, Xfce lee Shift+3 como "·" y Shift+4 como "$", así que los atajos se crean así:

    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Shift><Super>periodcentered" -n -t string -s "xfce4-screenshooter -f"
    xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Shift><Super>dollar" -n -t string -s "xfce4-screenshooter -r"

- Shift + Cmd + 3: pantalla completa
- Shift + Cmd + 4: seleccionar una zona
