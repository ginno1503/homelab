# Lab 1 · Red segmentada

> **Estado:** terminado y probado.

## Objetivo

Separar los equipos internos (LAN) de los servidores expuestos (DMZ) con un firewall, para que un servidor comprometido no pueda iniciar conexiones hacia la red interna.

## Arquitectura

```mermaid
flowchart TB
    NET((Internet)) --- NAT[NAT de VirtualBox]
    NAT ---|WAN · em0| FW[OPNsense 26.7]
    FW ---|LAN · em1 · 10.10.10.0/24| KALI[Kali Linux · cliente]
    FW ---|DMZ · em2 · 10.10.20.0/24| SRV[Ubuntu Server 26.04 · ubuntu-dmz]
```

| Equipo | Interfaz | Red de VirtualBox | Dirección |
| --- | --- | --- | --- |
| OPNsense | WAN (`em0`) | NAT | DHCP |
| OPNsense | LAN (`em1`) | Red interna `lab-lan` | 10.10.10.1/24 |
| OPNsense | DMZ (`em2`) | Red interna `lab-dmz` | 10.10.20.1/24 |
| Kali Linux | `eth0` | Red interna `lab-lan` | DHCP (10.10.10.100 a .200) |
| Ubuntu Server | `enp0s8` | Red interna `lab-dmz` | 10.10.20.10/24 (fija) |

La LAN usa DHCP porque sus equipos cambian. El servidor tiene IP fija para que las reglas apunten siempre a la misma máquina.

## Tecnologías

VirtualBox 7.2 · OPNsense 26.7 · Ubuntu Server 26.04 LTS · Kali Linux 2026.3

## Implementación

1. VM de OPNsense con tres placas: una en NAT y dos en redes internas aisladas.
2. Asignación de WAN, LAN y DMZ por consola, con DHCP solo en la LAN.
3. Reglas de la DMZ. Se aplica la primera que coincide, así que el orden importa:

| # | Acción | Protocolo | Destino | Motivo |
| --- | --- | --- | --- | --- |
| 1 | Bloquear (con log) | Todos | Red LAN | Evita el movimiento lateral hacia la red interna |
| 2 | Permitir | TCP/UDP 53 | OPNsense | El servidor necesita resolver nombres |
| 3 | Bloquear (con log) | Todos | OPNsense | La administración del firewall no queda al alcance de la DMZ |
| 4 | Permitir | Todos | Cualquiera | Salida a internet para actualizaciones |

![Reglas de la DMZ](capturas/07-reglas-dmz.png)

Las reglas exportadas están en [`reglas-firewall.xml`](config/reglas-firewall.xml). En ese archivo, `opt1` es la DMZ, `opt1ip` es la IP del firewall en esa red y `(self)` son todas las IP del firewall.

### Hardening del servidor

El firewall filtra lo que cruza entre redes, pero no el tráfico dentro de la misma DMZ. Por eso el servidor tiene además sus propias defensas:

| Medida | Configuración | Motivo |
| --- | --- | --- |
| SSH | Solo con clave Ed25519, sin `root` y solo para el usuario de administración | La fuerza bruta de contraseñas deja de servir |
| `ufw` | Entrada bloqueada por defecto; puerto 22 abierto solo a la LAN | Protege también frente a otros equipos de la DMZ |
| `fail2ban` | 3 fallos en 10 minutos bloquean la IP durante 10 minutos | Frena a quien insiste y deja registro |
| `unattended-upgrades` | Revisión e instalación diarias | Los parches de seguridad no dependen de que alguien se acuerde |
| Backup con `cron` | Diario, con retención de 7 días: [`backup-config.sh`](scripts/backup-config.sh) | Permite recuperar la configuración |

SSH sigue en el puerto 22: solo se accede desde la LAN y con clave, así que cambiarlo no sumaría una protección real.

### Backup del firewall

La configuración completa se exporta desde *System → Configuration → Backups*, cifrada con AES-256. Incluye el hash de la contraseña de root y la clave privada del certificado web, así que se guarda fuera del repositorio. Acá se publica solo un extracto con las reglas.

Para comprobar que el backup se puede abrir y está completo, se descifró y se comparó con una exportación sin cifrar, sin guardar el resultado en disco:

```bash
grep -vE '^----|: |^$' backup-cifrado.xml \
  | openssl enc -d -aes-256-cbc -md sha512 -pbkdf2 -iter 100000 -a \
  | diff -q - export-sin-cifrar.xml && echo IGUALES
```

## Pruebas

| Desde | Hacia | Esperado | Resultado |
| --- | --- | --- | --- |
| LAN | Internet y DNS | Pasa | 0% de pérdida |
| LAN | Servidor de la DMZ | Pasa | 0% de pérdida |
| DMZ | Internet y DNS | Pasa | 0% de pérdida |
| DMZ | Equipo de la LAN | Bloqueado | 100% de pérdida |
| DMZ | Web de OPNsense | Bloqueado | Timeout |

La LAN llega a la DMZ y recibe la respuesta, pero la DMZ no puede iniciar la conexión: el firewall trabaja con estado y recuerda quién empezó cada una.

**De la LAN a la DMZ, permitido:**

![Ping de la LAN a la DMZ](capturas/09-lan-a-dmz-permitido.png)

**Desde la DMZ, internet permitido y accesos internos bloqueados:**

![Pruebas desde la DMZ](capturas/08-dmz-bloqueos.png)

**El log identifica la regla que bloqueó cada intento:**

![Log de bloqueos](capturas/10-log-bloqueos.png)

### Hardening

| Prueba | Resultado |
| --- | --- |
| SSH con clave | Entra |
| SSH sin clave | `Permission denied (publickey)` |
| Escaneo con `nmap` desde la LAN | 22 abierto; 80 y 443 filtrados |
| Intentos repetidos con un usuario inexistente | `fail2ban` bloquea la IP |
| Backup programado | `cron` lo ejecuta solo |
| Restaurar un archivo del backup y compararlo con el original | Idénticos |
| Descifrar el backup de OPNsense y compararlo con la configuración exportada | Idénticos |

**SSH rechaza a quien no tiene la clave:**

![SSH sin clave](capturas/12-ssh-sin-password.png)

**Lo que se ve del servidor desde la LAN:**

![Escaneo con nmap](capturas/13-nmap-ufw.png)

**Ataque simulado: los intentos y el bloqueo de `fail2ban`:**

![Intentos fallidos](capturas/15-fail2ban-intentos.png)
![IP bloqueada](capturas/14-fail2ban-ban.png)

**Backup programado, y la restauración de un archivo idéntico al original:**

![Backups generados por cron](capturas/17-backup-cron.png)
![Restauración comprobada](capturas/18-restauracion-ok.png)

## Problemas y soluciones

| Problema | Causa | Solución |
| --- | --- | --- |
| La VM de OPNsense se creó con perfil de Windows 11, EFI y Secure Boot | Tipo de sistema mal elegido al crearla | Cambiar a FreeBSD (64-bit) y desactivar EFI antes de instalar |
| El instalador de OPNsense dejó de responder al confirmar la contraseña de root | No identificada | Comprobar que el sistema ya estaba copiado al disco, apagar la VM, quitar la ISO y arrancar desde el disco. La contraseña se cambia desde la consola |
| WAN y LAN quedaron cruzadas | OPNsense asigna las placas por orden y no sabe a qué red está conectada cada una | Reasignarlas por consola: `em0` a WAN, `em1` a LAN y `em2` a DMZ |
| Las reglas de la DMZ aparecían como flotantes | No tenían una interfaz elegida | Asignarles la interfaz DMZ |
| La tarea de `cron` no generaba backups y no mostraba ningún error | La ruta del script era relativa (`usr/local/...`) y `cron` la buscaba desde `/root` | Usar la ruta absoluta y probar la tarea cada 2 minutos antes de dejar el horario definitivo |

![Interfaces cruzadas](capturas/03-menu-wan-lan-cruzadas.png)
![Interfaces corregidas](capturas/05-tres-zonas-configuradas.png)

## Próximos pasos

- [ ] Copiar los backups fuera del servidor, iniciando la copia desde la LAN
- [ ] Limitar la salida de la DMZ a los puertos necesarios
- [ ] Sumar IPv6 con las mismas reglas entre zonas
