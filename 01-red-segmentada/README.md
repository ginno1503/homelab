# Lab 1 · Red segmentada

> **Estado:** firewall y segmentación terminados y probados. En curso: hardening del servidor Ubuntu.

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

## Problemas y soluciones

| Problema | Causa | Solución |
| --- | --- | --- |
| La VM de OPNsense se creó con perfil de Windows 11, EFI y Secure Boot | Tipo de sistema mal elegido al crearla | Cambiar a FreeBSD (64-bit) y desactivar EFI antes de instalar |
| El instalador de OPNsense dejó de responder al confirmar la contraseña de root | No identificada | Comprobar que el sistema ya estaba copiado al disco, apagar la VM, quitar la ISO y arrancar desde el disco. La contraseña se cambia desde la consola |
| WAN y LAN quedaron cruzadas | OPNsense asigna las placas por orden y no sabe a qué red está conectada cada una | Reasignarlas por consola: `em0` a WAN, `em1` a LAN y `em2` a DMZ |
| Las reglas de la DMZ aparecían como flotantes | No tenían una interfaz elegida | Asignarles la interfaz DMZ |

![Interfaces cruzadas](capturas/03-menu-wan-lan-cruzadas.png)
![Interfaces corregidas](capturas/05-tres-zonas-configuradas.png)

## Próximos pasos

- [ ] Hardening de Ubuntu: SSH con llave, `ufw`, `fail2ban`, actualizaciones automáticas y backup con `cron`
- [ ] Limitar la salida de la DMZ a los puertos necesarios
- [ ] Sumar IPv6 con las mismas reglas entre zonas
