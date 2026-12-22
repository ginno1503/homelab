# Homelab · Infraestructura, seguridad y cloud

Laboratorio personal donde armo y documento, paso a paso, la infraestructura de una empresa chica: red segmentada con firewall, servidores Linux endurecidos, servicios en contenedores con monitoreo, detección de amenazas con un SIEM y automatización con infraestructura como código en AWS.

![VirtualBox](https://img.shields.io/badge/VirtualBox-183A61?logo=virtualbox&logoColor=white)
![OPNsense](https://img.shields.io/badge/OPNsense-D94F00?logo=opnsense&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu%20Server-E95420?logo=ubuntu&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-F46800?logo=grafana&logoColor=white)
![Wazuh](https://img.shields.io/badge/Wazuh-3595F9)
![Ansible](https://img.shields.io/badge/Ansible-EE0000?logo=ansible&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?logo=amazonwebservices&logoColor=white)

## Labs

| Lab | Qué demuestra | Estado |
| --- | --- | --- |
| [01 · Red segmentada](01-red-segmentada/) | Firewall OPNsense con LAN y DMZ, reglas entre zonas y un Ubuntu Server endurecido | Terminado |
| [02 · Servicios y monitoreo](02-servicios-monitoreo/) | Docker Compose, DNS interno, proxy inverso, Prometheus + Grafana y alertas | Pendiente |
| [03 · Seguridad y SIEM](03-seguridad-siem/) | Active Directory, Wazuh y detección de ataques simulados | Pendiente |
| [04 · Automatización y cloud](04-automatizacion-cloud/) | Ansible e infraestructura como código con Terraform en AWS | Pendiente |

## Entorno

| Componente | Detalle |
| --- | --- |
| Host | PC con Windows, 32 GB de RAM y 1 TB, con VirtualBox |
| Acceso remoto | Tailscale (VPN mesh, sin puertos abiertos en el router) + Escritorio remoto desde macOS |
| Sistemas | OPNsense 26.7, Ubuntu Server 26.04 LTS, Windows Server, Kali Linux |

## Estructura

```
homelab/
├── diagramas/                 # diagramas de red (.drawio y .png)
├── 01-red-segmentada/
├── 02-servicios-monitoreo/
├── 03-seguridad-siem/
└── 04-automatizacion-cloud/
```

Cada lab tiene su propio README con objetivo, arquitectura, implementación, pruebas y la sección **Problemas y soluciones**.

---

Ginno Verdecchia · [LinkedIn](https://www.linkedin.com/in/ginno-verdecchia-a71905253) · [GitHub](https://github.com/ginno1503)
